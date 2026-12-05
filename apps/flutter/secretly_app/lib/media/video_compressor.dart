// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../build_variant.dart';
import '../diagnostics/diag_log.dart';
import 'h264_encoder.dart';

/// Telegram-style outgoing-video compression.
///
/// A raw phone capture (4K / 50-60 Mbps HEVC or H.264) is huge, so on a slow
/// uplink it "sends forever". Telegram re-encodes to H.264 at a capped
/// resolution + sane bitrate before upload — visually very close, a fraction of
/// the bytes. We do the same: cap the LONGER edge at 1920 (1080p), CRF 25,
/// `veryfast`, AAC 128k, `+faststart`. Rotation is baked into pixels by the
/// re-encode so the receiver sees it upright.
class VideoCompressor {
  VideoCompressor._();

  /// Skip files already this small — re-encoding them saves little and only
  /// costs CPU/time. Public so the upload worker can predict whether a compress
  /// phase will run (and thus reserve the first half of the progress ring).
  ///
  /// 🔴 В облегчённой сборке порог поднят выше любого файла. Это ОДНА точка, по
  /// которой отправщик (`app_controller`) решает, будет ли фаза сжатия: иначе
  /// он честно зарезервировал бы под неё первую половину кольца, а она так и
  /// простояла бы на нуле — сжимать нечем.
  static const int skipBelowBytes = kVideoToolsAvailable
      ? 3 * 1024 * 1024 // 3 MB
      : 0x7fffffffffffffff;

  /// Video duration in ms (via ffprobe), or 0 if unknown. Used to turn ffmpeg's
  /// per-frame statistics into a 0..1 compression fraction for the UI ring.
  static Future<int> _probeDurationMs(String sourcePath) async {
    try {
      final session = await FFprobeKit.getMediaInformation(sourcePath);
      final secs = double.tryParse(
        session.getMediaInformation()?.getDuration() ?? '',
      );
      if (secs != null && secs > 0) return (secs * 1000).round();
    } catch (_) {}
    return 0;
  }

  /// Compresses [sourcePath] for sending. Returns the compressed file path, or
  /// the ORIGINAL path if compression is skipped, fails, or doesn't shrink the
  /// file (never makes it larger). Never throws.
  ///
  /// [onProgress] reports the re-encode's completion fraction (0..1) as it runs
  /// — the caller drives the upload ring with it so a long compress of a big
  /// video no longer looks frozen at 0%. Fires only when the duration is known.
  /// [maxSide] — длинная сторона (SendFlow 24.11.2026: 480 → 854,
  /// 720 → 1280, 1080 → 1920); [mute] — без звуковой дорожки (`-an`).
  /// С выбранным качеством ниже 1080p или без звука файл пережимается и
  /// когда он меньше [skipBelowBytes] — иначе выбор человека не сработал бы.
  ///
  /// [isCanceled] (аудит 27.11.2026, п. 14): отмена человеком останавливает
  /// саму сессию FFmpeg — раньше сжатие шло до конца (процессор, батарея),
  /// и очередь чата ждала его. Отменённое возвращает [sourcePath]; вызывающий
  /// сам видит отмену по своему признаку.
  static Future<String> compressForSend(
    String sourcePath, {
    void Function(double fraction)? onProgress,
    int maxSide = 1920,
    bool mute = false,
    bool Function()? isCanceled,
  }) async {
    // Облегчённая сборка: FFmpeg нет — файл уходит как снят, без сжатия.
    if (!kVideoToolsAvailable) return sourcePath;
    try {
      final src = File(sourcePath);
      if (!await src.exists()) return sourcePath;
      final srcLen = await src.length();
      final forced = mute || maxSide < 1920;
      if (srcLen <= skipBelowBytes && !forced) return sourcePath;

      final tmpDir = await getTemporaryDirectory();
      final outDir = Directory(p.join(tmpDir.path, 'vsend'));
      await outDir.create(recursive: true);
      final outPath = outputPathIn(outDir.path);
      final outFile = File(outPath);
      if (await outFile.exists()) {
        try {
          await outFile.delete();
        } catch (_) {}
      }

      final durationMs = await _probeDurationMs(sourcePath);
      // Замер для Т3.1 (27.11.2026): сколько длится сжатие и что дало —
      // без путей и содержимого, только длительности и корзины размеров.
      final watch = Stopwatch()..start();
      void logDone(String result, {int? outBytes}) {
        DiagLog.event(
          'media',
          'video_compress_done',
          compressDoneFields(
            result: result,
            elapsedMs: watch.elapsedMilliseconds,
            videoMs: durationMs,
            srcBytes: srcLen,
            outBytes: outBytes,
            side: maxSide,
          ),
        );
      }

      // scale: fit inside 1920x1920 keeping aspect, downscale only (never
      // upscale), and force even dimensions (H.264 encoders require them).
      final side = maxSide.clamp(320, 1920);
      final audio = mute ? '-an' : '-c:a aac -b:a 128k';
      final cmd =
          '-y -i {SRC} '
          "-vf \"scale='min($side,iw)':'min($side,ih)':force_original_aspect_ratio=decrease,scale=trunc(iw/2)*2:trunc(ih/2)*2\" "
          '{VIDEO} '
          '$audio -movflags +faststart {OUT}';

      // Кодер — по лицензии сборки FFmpeg (04.10.2026): на телефоне
      // системный H.264, на компьютере libx264. Запасной MPEG-4 на Android
      // здесь не нужен: картинку до 1920 iPhone в нём не покажет, а при
      // сбое и так уходит оригинал.
      final variants = H264Encoder.variants(
        crf: side <= 854 ? 28 : (side <= 1280 ? 26 : 25),
        kbps: side <= 854 ? 1000 : (side <= 1280 ? 2200 : 4000),
        fallback: H264Encoder.platform != H264Platform.android,
      );
      ReturnCode? rc;
      for (final videoArgs in variants) {
        final full = cmd
            .replaceAll('{VIDEO}', videoArgs)
            .replaceAll('{SRC}', "'$sourcePath'")
            .replaceAll('{OUT}', "'$outPath'");

        if (isCanceled?.call() == true) break;
        // Async execution so the statistics callback can stream progress; the
        // complete callback resolves the completer with the return code.
        final completer = Completer<ReturnCode?>();
        var lastActivity = DateTime.now();
        final session = await FFmpegKit.executeAsync(
          full,
          (session) async {
            try {
              if (!completer.isCompleted) {
                completer.complete(await session.getReturnCode());
              }
            } catch (_) {
              if (!completer.isCompleted) completer.complete(null);
            }
          },
          null,
          (stats) {
            lastActivity = DateTime.now();
            if (onProgress != null && durationMs > 0) {
              final t = stats.getTime();
              if (t > 0) onProgress((t / durationMs).clamp(0.0, 1.0));
            }
          },
        );
        final outcome = await awaitSession(
          done: completer.future,
          isCanceled: isCanceled,
          lastActivity: () => lastActivity,
          cancelSession: () async {
            final id = session.getSessionId();
            if (id != null) await FFmpegKit.cancel(id);
          },
        );
        if (outcome.stopped) {
          DiagLog.event('media', 'video_compress_stopped', {
            'reason': outcome.canceled ? 'canceled' : 'stalled',
            'ms': watch.elapsedMilliseconds,
          });
          try {
            if (await outFile.exists()) await outFile.delete();
          } catch (_) {}
          return sourcePath;
        }
        rc = outcome.returnCode;
        if (ReturnCode.isSuccess(rc) &&
            await outFile.exists() &&
            await outFile.length() > 0) {
          break;
        }
      }
      if (!ReturnCode.isSuccess(rc) ||
          !await outFile.exists() ||
          await outFile.length() <= 0) {
        logDone(isCanceled?.call() == true ? 'canceled' : 'failed');
        return sourcePath;
      }
      // Only use the re-encode if it actually shrank the file (без звука —
      // всегда: дорожку надо убрать, даже если файл не стал меньше).
      final outLen = await outFile.length();
      if (!mute && outLen >= srcLen) {
        logDone('not_smaller', outBytes: outLen);
        try {
          await outFile.delete();
        } catch (_) {}
        return sourcePath;
      }
      logDone('ok', outBytes: outLen);
      onProgress?.call(1.0);
      return outPath;
    } catch (_) {
      return sourcePath;
    }
  }

  /// Поля строки `media.video_compress_done`: длительности в мс, размеры —
  /// корзинами, доля результата от исходника в процентах.
  @visibleForTesting
  static Map<String, Object?> compressDoneFields({
    required String result,
    required int elapsedMs,
    required int videoMs,
    required int srcBytes,
    int? outBytes,
    required int side,
  }) => <String, Object?>{
    'result': result,
    'ms': elapsedMs,
    'video_ms': videoMs,
    'src': sizeBucket(srcBytes),
    if (outBytes != null && srcBytes > 0)
      'out_pct': (outBytes * 100 / srcBytes).round(),
    'side': side,
  };

  @visibleForTesting
  static String sizeBucket(int bytes) => switch (bytes) {
    < 1024 * 1024 => '<1M',
    < 8 * 1024 * 1024 => '1-8M',
    < 24 * 1024 * 1024 => '8-24M',
    < 100 * 1024 * 1024 => '24-100M',
    _ => '>100M',
  };

  /// Без статистики от FFmpeg столько — сессия считается зависшей (кодер
  /// устройства перестал отвечать): её отменяем, уходит исходный файл. Раньше
  /// ожидание было бесконечным, и очередь чата стояла до перезапуска.
  static const Duration stallTimeout = Duration(seconds: 90);

  /// Ждёт конца сессии FFmpeg, следя за отменой и зависанием (п. 14).
  /// Остановленная сессия отменяется через [cancelSession]; её поздний
  /// ответ уже ничего не решает.
  @visibleForTesting
  static Future<
    ({ReturnCode? returnCode, bool canceled, bool stalled, bool stopped})
  >
  awaitSession({
    required Future<ReturnCode?> done,
    required DateTime Function() lastActivity,
    required Future<void> Function() cancelSession,
    bool Function()? isCanceled,
    Duration stall = stallTimeout,
    Duration poll = const Duration(milliseconds: 300),
  }) async {
    final stop = Completer<String>();
    final timer = Timer.periodic(poll, (_) {
      if (stop.isCompleted) return;
      if (isCanceled?.call() == true) {
        stop.complete('canceled');
      } else if (DateTime.now().difference(lastActivity()) > stall) {
        stop.complete('stalled');
      }
    });
    try {
      final first = await Future.any<Object?>([done, stop.future]);
      if (first is String) {
        unawaited(cancelSession().catchError((_) {}));
        return (
          returnCode: null,
          canceled: first == 'canceled',
          stalled: first == 'stalled',
          stopped: true,
        );
      }
      return (
        returnCode: first as ReturnCode?,
        canceled: false,
        stalled: false,
        stopped: false,
      );
    } finally {
      timer.cancel();
    }
  }

  /// Путь сжатого ролика — свой у каждого вызова.
  ///
  /// 🔴 27.11.2026 (аудит, п. 15): имя было `<имя исходника>_c.mp4`, а
  /// очереди разных чатов работают одновременно. Один ролик в два чата
  /// сразу (или два разных `VID_001.mp4`): второй вызов удалял и
  /// перезаписывал файл, который первый ещё писал или читал, — в один чат
  /// уходил недописанный ролик (а то и чужой) без всякой ошибки.
  /// Уникальное имя это исключает; уборка `vsend/` при запуске та же.
  @visibleForTesting
  static String outputPathIn(String dirPath) =>
      p.join(dirPath, '${const Uuid().v4()}_c.mp4');

  /// Длинная сторона для качества «480/720/1080p» (SendFlow).
  static int maxSideForQuality(int quality) => switch (quality) {
    <= 480 => 854,
    <= 720 => 1280,
    _ => 1920,
  };

  static bool isVideoMime(String mime) => mime.toLowerCase().startsWith('video/');
}
