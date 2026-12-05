package com.secretly.secretly_app

import android.content.Context
import android.os.Build
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.content.ContextCompat
import com.google.common.util.concurrent.ListenableFuture
import com.google.mlkit.genai.common.DownloadCallback
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.common.GenAiException
import com.google.mlkit.genai.proofreading.Proofreader
import com.google.mlkit.genai.proofreading.ProofreaderOptions
import com.google.mlkit.genai.proofreading.Proofreading
import com.google.mlkit.genai.proofreading.ProofreadingRequest
import com.google.mlkit.genai.rewriting.Rewriter
import com.google.mlkit.genai.rewriting.RewriterOptions
import com.google.mlkit.genai.rewriting.Rewriting
import com.google.mlkit.genai.rewriting.RewritingRequest
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutionException

/**
 * Умные правки ✨ на устройстве (Э4 «Студии текста», 29.11.2026).
 *
 * 🔴 Только ML Kit GenAI: Gemini Nano через системный AICore, текст не уходит
 * с телефона. Своей модели не качаем; системную — только по явному нажатию
 * («download»), молча — никогда.
 *
 * Умеет: fixErrors (Proofreader) и смену тона (Rewriter). asList / summary /
 * custom — нет (нет такого режима у Rewriter), Dart прячет эти кнопки по
 * полю `actions`.
 *
 * Библиотеки требуют API 26, приложение — 24: в манифесте overrideLibrary,
 * а весь код ML Kit — в [SmartEditMlKit] за проверкой SDK_INT, чтобы на 24–25
 * его классы даже не загружались.
 */
object SmartEditChannel {
    private const val NAME = "secretly/smart_edit"

    fun register(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            try {
                handle(app, call, result)
            } catch (t: Throwable) {
                Log.w("SmartEdit", "handler failed: " + t.javaClass.simpleName)
                MainActivity.tryReply(result, mapOf("error" to "failed"))
            }
        }
    }

    private fun handle(app: Context, call: MethodCall, result: MethodChannel.Result) {
        val language = call.argument<String>("language") ?: ""
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            when (call.method) {
                "availability" -> MainActivity.tryReply(
                    result, mapOf("available" to false, "reason" to "os_too_old"),
                )
                "run" -> MainActivity.tryReply(result, mapOf("error" to "os_too_old"))
                "download" -> MainActivity.tryReply(result, false)
                else -> result.notImplemented()
            }
            return
        }
        when (call.method) {
            "availability" -> SmartEditMlKit.availability(app, language) {
                MainActivity.tryReply(result, it)
            }
            "run" -> {
                val text = call.argument<String>("text") ?: ""
                val action = call.argument<String>("action") ?: ""
                SmartEditMlKit.run(app, text, action, language) {
                    MainActivity.tryReply(result, it)
                }
            }
            "download" -> SmartEditMlKit.download(app, language) {
                MainActivity.tryReply(result, it)
            }
            else -> result.notImplemented()
        }
    }
}

@RequiresApi(Build.VERSION_CODES.O)
private object SmartEditMlKit {
    private const val TAG = "SmartEdit"

    /** Что делает Proofreader. */
    private val proofActions = listOf("fixErrors")

    /** Действия Rewriter → его режим. */
    private val rewriteTypes = linkedMapOf(
        "shorter" to RewriterOptions.OutputType.SHORTEN,
        "clearer" to RewriterOptions.OutputType.REPHRASE,
        "formal" to RewriterOptions.OutputType.PROFESSIONAL,
        "friendly" to RewriterOptions.OutputType.FRIENDLY,
    )

    /** Скачивания, начатые пользователем: клиенты живут до конца загрузки. */
    private val downloads = mutableSetOf<Any>()

    /** Язык ML Kit (одни и те же числа у Proofreader и Rewriter). null — нет. */
    private fun mlLanguage(code: String): Int? =
        when (code.lowercase().substringBefore('-').substringBefore('_')) {
            "en" -> ProofreaderOptions.Language.ENGLISH
            "ja" -> ProofreaderOptions.Language.JAPANESE
            "ko" -> ProofreaderOptions.Language.KOREAN
            "de" -> ProofreaderOptions.Language.GERMAN
            "fr" -> ProofreaderOptions.Language.FRENCH
            "it" -> ProofreaderOptions.Language.ITALIAN
            "es" -> ProofreaderOptions.Language.SPANISH
            else -> null
        }

    private fun proofreader(ctx: Context, lang: Int): Proofreader =
        Proofreading.getClient(
            ProofreaderOptions.builder(ctx)
                .setInputType(ProofreaderOptions.InputType.KEYBOARD)
                .setLanguage(lang)
                .build(),
        )

    private fun rewriter(ctx: Context, lang: Int, type: Int): Rewriter =
        Rewriting.getClient(
            RewriterOptions.builder(ctx)
                .setOutputType(type)
                .setLanguage(lang)
                .build(),
        )

    /** Итог будущего — на главном потоке; ошибка — без исключения. */
    private fun <T> ListenableFuture<T>.whenDone(
        ctx: Context,
        block: (T?, Throwable?) -> Unit,
    ) {
        addListener({
            var value: T? = null
            var error: Throwable? = null
            try {
                value = get()
            } catch (e: ExecutionException) {
                error = e.cause ?: e
            } catch (t: Throwable) {
                error = t
            }
            block(value, error)
        }, ContextCompat.getMainExecutor(ctx))
    }

    private fun statusOf(ctx: Context, future: () -> ListenableFuture<Int>, done: (Int) -> Unit) {
        try {
            future().whenDone(ctx) { v, e ->
                if (e != null) {
                    val code = (e as? GenAiException)?.errorCode
                    Log.i(TAG, "status failed: code=$code")
                    // 604 — нужна новая система: отдаём как «нет», причину ниже.
                    done(if (code == GenAiException.ErrorCode.NEEDS_SYSTEM_UPDATE) -604 else FeatureStatus.UNAVAILABLE)
                } else {
                    done(v ?: FeatureStatus.UNAVAILABLE)
                }
            }
        } catch (t: Throwable) {
            done(FeatureStatus.UNAVAILABLE)
        }
    }

    fun availability(ctx: Context, language: String, reply: (Map<String, Any?>) -> Unit) {
        val lang = mlLanguage(language)
        if (lang == null) {
            reply(mapOf("available" to false, "reason" to "unsupported_language"))
            return
        }
        val proof = proofreader(ctx, lang)
        val rewrite = rewriter(ctx, lang, RewriterOptions.OutputType.REPHRASE)
        statusOf(ctx, { proof.checkFeatureStatus() }) { p ->
            statusOf(ctx, { rewrite.checkFeatureStatus() }) { r ->
                proof.close()
                rewrite.close()
                reply(summarize(p, r))
            }
        }
    }

    private fun summarize(proof: Int, rewrite: Int): Map<String, Any?> {
        val actions = mutableListOf<String>()
        if (proof == FeatureStatus.AVAILABLE) actions += proofActions
        if (rewrite == FeatureStatus.AVAILABLE) actions += rewriteTypes.keys
        val statuses = listOf(proof, rewrite)
        val downloadable = statuses.any { it == FeatureStatus.DOWNLOADABLE }
        val downloading = statuses.any { it == FeatureStatus.DOWNLOADING }
        if (actions.isNotEmpty()) {
            return mapOf(
                "available" to true,
                "actions" to actions,
                "downloadable" to downloadable,
                "downloading" to downloading,
            )
        }
        val reason = when {
            downloadable || downloading -> "model_not_ready"
            statuses.any { it == -604 } -> "needs_system_update"
            else -> "unsupported_device"
        }
        return mapOf(
            "available" to false,
            "reason" to reason,
            "downloadable" to downloadable,
            "downloading" to downloading,
        )
    }

    fun run(ctx: Context, text: String, action: String, language: String, reply: (Any?) -> Unit) {
        val lang = mlLanguage(language)
        if (lang == null) {
            reply(mapOf("error" to "unsupported_language"))
            return
        }
        if (text.isBlank()) {
            reply(mapOf("error" to "empty"))
            return
        }
        when {
            action in proofActions -> {
                val client = proofreader(ctx, lang)
                infer(ctx, { client.close() }, { client.checkFeatureStatus() }, {
                    client.runInference(ProofreadingRequest.builder(text).build())
                }, { it.results.firstOrNull()?.text }, reply)
            }
            rewriteTypes.containsKey(action) -> {
                val client = rewriter(ctx, lang, rewriteTypes.getValue(action))
                infer(ctx, { client.close() }, { client.checkFeatureStatus() }, {
                    client.runInference(RewritingRequest.builder(text).build())
                }, { it.results.firstOrNull()?.text }, reply)
            }
            else -> reply(mapOf("error" to "unsupported_action"))
        }
    }

    /** Модель должна уже стоять (AVAILABLE): сами ничего не качаем. */
    private fun <R> infer(
        ctx: Context,
        close: () -> Unit,
        status: () -> ListenableFuture<Int>,
        start: () -> ListenableFuture<R>,
        pick: (R) -> String?,
        reply: (Any?) -> Unit,
    ) {
        statusOf(ctx, status) { s ->
            if (s != FeatureStatus.AVAILABLE) {
                closeQuietly(close)
                reply(mapOf("error" to "model_not_ready"))
                return@statusOf
            }
            try {
                start().whenDone(ctx) { value, error ->
                    closeQuietly(close)
                    if (error != null || value == null) {
                        reply(mapOf("error" to errorCode(error)))
                    } else {
                        val out = try { pick(value) } catch (t: Throwable) { null }
                        reply(out ?: mapOf("error" to "empty_result"))
                    }
                }
            } catch (t: Throwable) {
                closeQuietly(close)
                reply(mapOf("error" to errorCode(t)))
            }
        }
    }

    private fun errorCode(error: Throwable?): String =
        when ((error as? GenAiException)?.errorCode) {
            GenAiException.ErrorCode.REQUEST_TOO_LARGE -> "too_long"
            GenAiException.ErrorCode.REQUEST_TOO_SMALL -> "too_short"
            GenAiException.ErrorCode.BUSY -> "busy"
            GenAiException.ErrorCode.NOT_AVAILABLE -> "model_not_ready"
            GenAiException.ErrorCode.NEEDS_SYSTEM_UPDATE -> "needs_system_update"
            GenAiException.ErrorCode.AICORE_INCOMPATIBLE -> "unsupported_device"
            else -> "failed"
        }

    /**
     * Загрузка системной модели — ТОЛЬКО по явному нажатию в интерфейсе.
     * true — загрузка пошла (или уже шла); готовность смотреть availability.
     */
    fun download(ctx: Context, language: String, reply: (Boolean) -> Unit) {
        val lang = mlLanguage(language)
        if (lang == null) {
            reply(false)
            return
        }
        val proof = proofreader(ctx, lang)
        val rewrite = rewriter(ctx, lang, RewriterOptions.OutputType.REPHRASE)
        statusOf(ctx, { proof.checkFeatureStatus() }) { p ->
            statusOf(ctx, { rewrite.checkFeatureStatus() }) { r ->
                var started = false
                if (p == FeatureStatus.DOWNLOADABLE) {
                    started = startDownload(ctx, proof, { proof.close() }) { proof.downloadFeature(it) } || started
                } else {
                    proof.close()
                }
                if (r == FeatureStatus.DOWNLOADABLE) {
                    started = startDownload(ctx, rewrite, { rewrite.close() }) { rewrite.downloadFeature(it) } || started
                } else {
                    rewrite.close()
                }
                reply(started || p == FeatureStatus.DOWNLOADING || r == FeatureStatus.DOWNLOADING)
            }
        }
    }

    private fun startDownload(
        ctx: Context,
        client: Any,
        close: () -> Unit,
        begin: (DownloadCallback) -> ListenableFuture<Void>,
    ): Boolean {
        val callback = object : DownloadCallback {
            override fun onDownloadStarted(bytesToDownload: Long) {
                Log.i(TAG, "download started: $bytesToDownload bytes")
            }
            override fun onDownloadProgress(totalBytesDownloaded: Long) {}
            override fun onDownloadCompleted() {
                Log.i(TAG, "download completed")
            }
            override fun onDownloadFailed(e: GenAiException) {
                Log.w(TAG, "download failed: code=${e.errorCode}")
            }
        }
        return try {
            synchronized(downloads) { downloads += client }
            begin(callback).whenDone(ctx) { _, _ ->
                synchronized(downloads) { downloads -= client }
                closeQuietly(close)
            }
            true
        } catch (t: Throwable) {
            synchronized(downloads) { downloads -= client }
            closeQuietly(close)
            false
        }
    }

    private fun closeQuietly(close: () -> Unit) {
        try {
            close()
        } catch (_: Throwable) {
        }
    }
}
