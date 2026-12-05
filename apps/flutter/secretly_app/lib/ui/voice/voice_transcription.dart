// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:path_provider/path_provider.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';

import '../../build_variant.dart';
import '../motion/frame_stats.dart' show kFrameStats;
import 'voice_transcript_polish.dart';
import 'voice_transcription_prefs.dart';

/// On-device voice-message transcription (premium feature #5, Phase 2).
///
/// Uses the Whisper "base" model (multilingual, ~140 MB) running fully on the
/// device via whisper.cpp — audio never leaves the phone, consistent with the
/// app's E2EE/privacy stance. The model is downloaded once (lazily, on first
/// use) and cached; transcripts are cached on disk per message so re-opening a
/// chat never re-transcribes.
///
/// Everything fails soft (returns null) — transcription is a convenience layer
/// and must never throw into the chat UI.
/// Распознавание Apple на iPhone (29.11.2026). `false` — только Whisper.
const bool kAppleSpeechTranscription = true;

class VoiceTranscriptionService {
  VoiceTranscriptionService._();
  static final VoiceTranscriptionService instance =
      VoiceTranscriptionService._();

  /// Имя модели — часть имени файла `ggml-<model>.bin`. Раньше это был enum
  /// плагина; теперь плагин (`whisper_cpp_flutter_plus`, MIT, 05.09.2026) о
  /// моделях ничего не знает и получает готовый путь — файл лежит там же, где
  /// и прежде, поэтому уже скачанные и проверенные модели остаются в силе.
  /// 🔴 РЕВИЗИЯ ПРИБИТА, А НЕ `main` (02.09.2026, SEC-15).
  ///
  /// Раньше здесь стояло `resolve/main/…`. `main` — ПОДВИЖНАЯ ссылка: что по
  /// ней лежит, решает владелец чужого репозитория, и содержимое может стать
  /// другим в любой момент без нашего участия. Файл при этом весит 141 МБ и
  /// уходит прямиком в нативный разборщик whisper.cpp — то есть подменённая
  /// модель это не «неправильный текст расшифровки», а чужой код, разбираемый
  /// на телефоне человека.
  static const String _modelRevision =
      '5359861c739e955e79d9a303bcbc70fb988958b1';
  static String _modelUrlFor(WhisperModelSpec m) =>
      'https://huggingface.co/ggerganov/whisper.cpp/resolve/$_modelRevision/ggml-${m.name}.bin';

  /// Эталон содержимого модели.
  ///
  /// Получен из метаданных хранилища и ПЕРЕПРОВЕРЕН скачиванием: файл с
  /// прибитой ревизии скачан целиком и его сумма посчитана заново. Ошибка в
  /// этой строке ломает расшифровку голосовых у всех сразу, поэтому значение
  /// не переносится «на глаз».
  ///
  /// Оговорка, которую честно держать в уме: сумма взята с того же сервера,
  /// что и файл. Это фиксация известного хорошего состояния, а не независимое
  /// подтверждение, — от подмены В МОМЕНТ фиксации она не защищает, зато
  /// закрывает всё, что случится после.
  //
  // Суммы и размеры обеих моделей сняты 29.11.2026 с той же прибитой
  // ревизии (API хранилища, поле lfs.oid) — см. [WhisperModelSpec].

  /// Модель, которой расшифровывать сейчас: «точно» — small (сжатая,
  /// 190 МБ), «быстро» — base (148 МБ, прежняя). Выбор — в настройках
  /// расшифровки; по умолчанию «точно».
  WhisperModelSpec get _spec => VoiceTranscriptionPrefs.instance.accurate
      ? WhisperModelSpec.small
      : WhisperModelSpec.base;
  String get _modelSha256Hex => _spec.sha256Hex;
  int get _modelSizeBytes => _spec.sizeBytes;
  String get _modelUrl => _modelUrlFor(_spec);

  /// Сколько ждать тишины в потоке скачивания.
  ///
  /// Предела не было вовсе: зависшее соединение держало «загружается» вечно.
  /// Считается пауза МЕЖДУ кусками, а не общее время, — иначе честные 141 МБ
  /// на медленной связи рвались бы на середине, а докачки здесь нет.
  static const Duration _downloadStallTimeout = Duration(seconds: 60);

  /// Файл-отметка: рядом с моделью лежит сумма, которую мы у неё проверили.
  ///
  /// Нужен для моделей, скачанных СТАРЫМ кодом — без всякой проверки. Такой
  /// файл может быть каким угодно, и молча ему доверять нельзя. Отметка
  /// избавляет от пересчёта суммы на каждом запуске: 141 МБ считаются один раз.
  static const String _verifiedStampSuffix = '.verified';

  /// Holds a value in 0..1 while the model is downloading, null otherwise.
  /// The transcription sheet listens to this to show a progress bar.
  final ValueNotifier<double?> downloadProgress = ValueNotifier<double?>(null);

  bool _downloading = false;

  Future<Directory> _supportDir(String sub) async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/$sub');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<String> _modelDirPath() async => (await _supportDir('whisper')).path;

  Future<File> _modelFile() async =>
      File('${await _modelDirPath()}/ggml-${_spec.name}.bin');

  /// True when the Whisper model is present (so transcription won't need a
  /// 140 MB download). Used to decide whether to show a "download" prompt.
  /// Считает сумму файла потоком, не поднимая 141 МБ в память.
  Future<String?> _fileSha256Hex(File file) async {
    try {
      final digest = await sha256.bind(file.openRead()).first;
      return digest.toString();
    } catch (_) {
      return null;
    }
  }

  /// Проверяет содержимое модели и оставляет отметку рядом с ней.
  ///
  /// Возвращает `true`, только если файл в точности тот, что ожидался. Иначе
  /// файл УДАЛЯЕТСЯ: держать на диске непонятный бинарник, который в следующий
  /// раз уйдёт в нативный разборщик, нельзя.
  Future<bool> _verifyModelFile(File file) async {
    try {
      if (!file.existsSync()) return false;
      if (file.lengthSync() != _modelSizeBytes) {
        // Дешёвая отсечка до пересчёта суммы: размер известен точно.
        try {
          file.deleteSync();
        } catch (_) {}
        return false;
      }
      final actual = await _fileSha256Hex(file);
      if (actual != _modelSha256Hex) {
        try {
          file.deleteSync();
        } catch (_) {}
        return false;
      }
      try {
        File('${file.path}$_verifiedStampSuffix')
            .writeAsStringSync(_modelSha256Hex);
      } catch (_) {
        // Отметка — лишь способ не считать сумму заново. Не записалась —
        // проверим в следующий раз, это дороже, но не опаснее.
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Готова ли модель к работе.
  ///
  /// 🔴 РАНЬШЕ ЗДЕСЬ ПРОВЕРЯЛСЯ ТОЛЬКО РАЗМЕР — «больше мегабайта». Любой файл
  /// крупнее мегабайта считался моделью и уходил в нативный разборщик. Теперь
  /// требуется совпадение суммы; для уже скачанных старым кодом файлов она
  /// считается ОДИН раз и запоминается отметкой рядом.
  Future<bool> isModelReady() async {
    if (!kVoiceTranscriptionAvailable) return false;
    final f = await _modelFile();
    if (!f.existsSync()) return false;
    final stamp = File('${f.path}$_verifiedStampSuffix');
    if (stamp.existsSync()) {
      try {
        if (stamp.readAsStringSync().trim() == _modelSha256Hex &&
            f.lengthSync() == _modelSizeBytes) {
          return true;
        }
      } catch (_) {
        // отметку не прочитать — проверим содержимое честно
      }
    }
    return _verifyModelFile(f);
  }

  /// Downloads the Whisper model if needed, reporting progress via
  /// [downloadProgress]. Returns true once the model is present. Concurrent
  /// callers coalesce onto the single in-flight download.
  Future<bool> ensureModel() async {
    // 🔴 В облегчённой сборке скачивание даже не предлагается: 141 МБ модели
    // без нативного разборщика — потраченный трафик и место впустую.
    if (!kVoiceTranscriptionAvailable) return false;
    if (await isModelReady()) return true;
    if (_downloading) {
      while (_downloading) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      return isModelReady();
    }
    _downloading = true;
    downloadProgress.value = 0;
    final target = await _modelFile();
    final part = File('${target.path}.part');
    HttpClient? client;
    try {
      client = HttpClient();
      final req = await client.getUrl(Uri.parse(_modelUrl));
      // 🔴 ПЕРЕХОДЫ РАЗРЕШЕНЫ ОСОЗНАННО. По всему остальному проекту они
      // запрещены: обычный запрос несёт подпись устройства и тело, а увести
      // его можно на любой домен с исправным сертификатом. Здесь запрос
      // АНОНИМЕН — ни подписи, ни данных, — а хранилище модели всегда уводит
      // на свою раздачу, без перехода скачать нельзя вовсе. Безопасным это
      // делает проверка суммы ниже: куда бы ни увели, чужой файл её не
      // пройдёт и будет удалён.
      req.followRedirects = true;
      req.maxRedirects = 5;
      final resp = await req.close();
      if (resp.statusCode != 200) return false;
      final total = resp.contentLength;
      // Размер известен заранее — не начинаем качать 141 МБ, если обещают иное.
      if (total > 0 && total != _modelSizeBytes) {
        return false;
      }
      final sink = part.openWrite();
      var received = 0;
      // Сторож ТИШИНЫ, а не общий предел: докачки с середины нет, и общий
      // предел рвал бы честную загрузку на медленной связи у самого конца.
      await for (final chunk in resp.timeout(
        _downloadStallTimeout,
        onTimeout: (sink) => sink.addError(
          TimeoutException('whisper model download stalled', _downloadStallTimeout),
        ),
      )) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) downloadProgress.value = received / total;
      }
      await sink.flush();
      await sink.close();
      // 🔴 ПРОВЕРКА ДО ПЕРЕИМЕНОВАНИЯ. Прежде здесь стояло «файл больше
      // мегабайта — значит модель», и этого хватало, чтобы принять что угодно
      // и отдать нативному разборщику. Теперь несовпадение суммы означает, что
      // временный файл удаляется и целевого не появляется вовсе.
      if (!await _verifyModelFile(part)) {
        return false;
      }
      if (target.existsSync()) target.deleteSync();
      part.renameSync(target.path);
      // Отметка переезжает вместе с файлом: она была записана на временное имя.
      try {
        final partStamp = File('${part.path}$_verifiedStampSuffix');
        if (partStamp.existsSync()) {
          partStamp.renameSync('${target.path}$_verifiedStampSuffix');
        }
      } catch (_) {}
      return true;
    } catch (_) {
      try {
        if (part.existsSync()) part.deleteSync();
      } catch (_) {}
      return false;
    } finally {
      client?.close();
      downloadProgress.value = null;
      _downloading = false;
    }
  }

  /// Deletes the cached Whisper model (`<support>/whisper/ggml-<model>.bin`),
  /// reclaiming ~140 MB. The model re-downloads lazily on the next
  /// [transcribe]/[ensureModel] call, so this is always safe to call. Also
  /// removes any leftover `.part` from an interrupted download. Best-effort —
  /// never throws.
  /// Удалить модели, кроме выбранной сейчас (после смены точности):
  /// держать на телефоне обе — лишние 150–190 МБ.
  Future<void> deleteOtherModels() async {
    try {
      final dir = await _modelDirPath();
      for (final m in WhisperModelSpec.all) {
        if (m.name == _spec.name) continue;
        for (final suffix in <String>['', '.part', _verifiedStampSuffix,
            '.part$_verifiedStampSuffix']) {
          final f = File('$dir/ggml-${m.name}.bin$suffix');
          if (f.existsSync()) f.deleteSync();
        }
      }
    } catch (_) {}
  }

  Future<void> deleteModel() async {
    try {
      // Обе модели: «быстрая» могла остаться от прежних версий или выбора.
      final dir = await _modelDirPath();
      for (final m in WhisperModelSpec.all) {
        if (m.name == _spec.name) continue;
        for (final suffix in <String>['', '.part', _verifiedStampSuffix,
            '.part$_verifiedStampSuffix']) {
          final f = File('$dir/ggml-${m.name}.bin$suffix');
          if (f.existsSync()) f.deleteSync();
        }
      }
    } catch (_) {}
    try {
      final target = await _modelFile();
      final part = File('${target.path}.part');
      if (part.existsSync()) part.deleteSync();
      if (target.existsSync()) target.deleteSync();
      // Отметка о проверке без файла бессмысленна и опасна: следующая модель
      // легла бы под чужую отметку и считалась бы проверенной.
      for (final stamp in <File>[
        File('${target.path}$_verifiedStampSuffix'),
        File('${part.path}$_verifiedStampSuffix'),
      ]) {
        if (stamp.existsSync()) stamp.deleteSync();
      }
    } catch (_) {
      // Best-effort — leave the model in place on any failure.
    }
  }

  /// Best-effort background warm-up: ensures the ~140 MB model is downloaded
  /// ahead of first use, so dictation/transcription isn't blocked by the
  /// download when the user taps the mic. Idempotent (a present model is a
  /// no-op; a concurrent download coalesces) and never throws — safe to call on
  /// every chat open. The native model load + inference already run off the main
  /// isolate (the plugin loads the model in a worker isolate and runs inference
  /// natively without blocking Dart), so this only moves the one-time download
  /// off the critical path.
  Future<void> warmUp() async {
    if (!kVoiceTranscriptionAvailable) return;
    try {
      if (await isModelReady()) return;
      await ensureModel();
    } catch (_) {
      // Best-effort — the first real use will download/retry as before.
    }
  }

  Future<Directory> _transcriptDir() => _supportDir('voice_transcripts');

  String _cacheKey(String eventId) =>
      eventId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  /// Returns a previously-cached transcript for [eventId], or null.
  Future<String?> cachedTranscript(String eventId) async {
    try {
      final f = File(
        '${(await _transcriptDir()).path}/${_cacheKey(eventId)}.txt',
      );
      if (f.existsSync()) {
        final t = await f.readAsString();
        if (t.trim().isNotEmpty) return t.trim();
      }
    } catch (_) {}
    return null;
  }

  /// Удаляет сохранённую расшифровку [eventId], если она есть. Зовётся при
  /// истечении исчезающего сообщения (ТЗ 22.10.2026): текст голосового не
  /// должен пережить само голосовое. Не создаёт каталог, если его нет.
  Future<void> deleteCachedTranscript(String eventId) async {
    try {
      final base = await getApplicationSupportDirectory();
      final f = File(
        '${base.path}/voice_transcripts/${_cacheKey(eventId)}.txt',
      );
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }

  Future<void> _cacheTranscript(String eventId, String text) async {
    try {
      final f = File(
        '${(await _transcriptDir()).path}/${_cacheKey(eventId)}.txt',
      );
      await f.writeAsString(text);
    } catch (_) {}
  }

  /// Языки телефона (системные настройки), коды вида «ru», «pt_BR».
  List<String> _deviceLanguages() {
    try {
      return WidgetsBinding.instance.platformDispatcher.locales
          .map((l) => l.languageCode)
          .toList(growable: false);
    } catch (_) {
      return const <String>[];
    }
  }

  /// Converts [audioPath] to a 16 kHz mono PCM WAV — the format whisper.cpp
  /// expects. Returns the WAV path or null on failure.
  Future<String?> _toWav(String audioPath) async {
    if (!kVideoToolsAvailable) return null; // перегон делает FFmpeg
    final out = '$audioPath.stt16k.wav';
    try {
      if (File(out).existsSync()) File(out).deleteSync();
    } catch (_) {}
    // 29.11.2026: тишина в начале и в конце срезается, длинные паузы
    // внутри сжимаются до 1,6 с — на долгой тишине Whisper «досочиняет»
    // текст. Пауза ≥ 1,5 с остаётся, по ней делятся абзацы. Фильтр не
    // сработал (старый FFmpeg) — как раньше, без него.
    const trim = 'silenceremove=start_periods=1:start_threshold=-50dB:'
        'start_silence=0.2:stop_periods=-1:stop_duration=2:'
        'stop_threshold=-50dB:stop_silence=1.6';
    for (final filter in <String?>[trim, null]) {
      final af = filter == null ? '' : '-af "$filter" ';
      final cmd =
          '-y -i "$audioPath" $af-ar 16000 -ac 1 -c:a pcm_s16le "$out"';
      final session = await FFmpegKit.execute(cmd);
      final rc = await session.getReturnCode();
      if (ReturnCode.isSuccess(rc) && File(out).existsSync()) return out;
    }
    return null;
  }

  /// Transcribes the voice file at [audioPath] for message [eventId], using the
  /// on-disk cache when present. Downloads the model on first use. Returns null
  /// on any failure (download/convert/empty result) — never throws.
  ///
  /// [language] forces the recognition language as an ISO-639-1 code
  /// ("ru"/"en"/"uk"/…). When null or blank, Whisper auto-detects the language
  /// ("auto") — the original behavior, so voice-note transcription callers that
  /// omit it are unaffected.
  Future<String?> transcribe({
    required String eventId,
    required String audioPath,
    String? language,
    String? appLanguage,
  }) async {
    // Кэш отдаём и в облегчённой сборке: расшифровки, сделанные до перехода на
    // неё, остаются на диске и читаются без плагина.
    final cached = await cachedTranscript(eventId);
    if (cached != null) return cached;
    if (!kVoiceTranscriptionAvailable) return null;
    if (!File(audioPath).existsSync()) return null;
    // По одной: две расшифровки сразу подняли бы модель в память дважды
    // (автоматическая расшифровка входящих идёт пачкой).
    final previous = _queueTail;
    final mine = Completer<void>();
    _queueTail = mine.future;
    try {
      await previous;
    } catch (_) {}
    try {
      final again = await cachedTranscript(eventId);
      if (again != null) return again;
      return await _transcribeNow(
        eventId: eventId,
        audioPath: audioPath,
        language: language,
        appLanguage: appLanguage,
      );
    } finally {
      mine.complete();
    }
  }

  Future<void> _queueTail = Future<void>.value();

  /// Распознавание Apple на iPhone (см. AppDelegate `SecretlySpeech`).
  static const MethodChannel _apple = MethodChannel('secretly/speech_transcribe');

  /// Куски от Apple или `null`: не iPhone, язык не поддержан, отказ.
  Future<List<TxSegment>?> _appleTranscribe(String wavPath, String language) async {
    // macOS — с 01.12.2026 (ПК): тот же канал, тот же ответ, только на
    // устройстве (`SpeechTranscribeBridge` в MainFlutterWindow.swift).
    if (!(Platform.isIOS || Platform.isMacOS) || !kAppleSpeechTranscription) {
      return null;
    }
    try {
      final reply = await _apple.invokeMethod<Object?>(
        'transcribe',
        <String, Object?>{'path': wavPath, 'language': language},
      ).timeout(const Duration(minutes: 3));
      if (reply is String) {
        _debugLog('apple $language: отказ — $reply');
        return null;
      }
      final raw = reply is List ? reply : null;
      if (raw == null || raw.isEmpty) {
        _debugLog('apple $language: пусто');
        return null;
      }
      _debugLog('apple $language: ${raw.length} кусков');
      Duration sec(Object? v) => Duration(
            milliseconds: ((v is num ? v.toDouble() : 0.0) * 1000).round(),
          );
      return <TxSegment>[
        for (final item in raw)
          if (item is Map)
            TxSegment(
              text: (item['text'] as String?) ?? '',
              start: sec(item['start']),
              end: sec(item['end']),
            ),
      ];
    } catch (e) {
      _debugLog('apple $language: ошибка $e');
      return null;
    }
  }

  /// Журнал пути расшифровки — только в проверочных сборках с замером кадров
  /// (`Documents/voice_tx.log`, забирается по кабелю). Ни текста, ни имён:
  /// какой путь, язык, сколько кусков, причина отказа.
  static Future<void> _debugTail = Future<void>.value();
  static void _debugLog(String line) {
    if (!kFrameStats) return;
    _debugTail = _debugTail.then((_) async {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final f = File('${dir.path}/voice_tx.log');
        await f.writeAsString(
          '${DateTime.now().toIso8601String()} $line\n',
          mode: FileMode.append,
          flush: true,
        );
      } catch (_) {}
    });
  }

  Future<String?> _transcribeNow({
    required String eventId,
    required String audioPath,
    String? language,
    String? appLanguage,
  }) async {
    final prefs = VoiceTranscriptionPrefs.instance;
    await prefs.load();
    final chosen = prefs.language == 'auto' ? '' : prefs.language;
    if ((language ?? '').trim().isEmpty && chosen.isNotEmpty) language = chosen;
    String? wav;
    WhisperEngine? engine;
    try {
      wav = await _toWav(audioPath);
      if (wav == null) return null;
      // iPhone: сначала распознавание Apple — без скачивания модели, сразу с
      // пунктуацией. Язык — выбранный в настройках, иначе язык приложения.
      if (Platform.isIOS || Platform.isMacOS) {
        final appleLang = (language ?? '').trim().isNotEmpty
            ? language!.trim()
            : (preferredWhisperLanguages(
                appLanguage: appLanguage,
                deviceLanguages: _deviceLanguages(),
              ).firstOrNull);
        if (appleLang != null) {
          final segs = await _appleTranscribe(wav, appleLang);
          final text = segs == null ? null : assembleTranscript(segs);
          if (text != null && text.isNotEmpty) {
            await _cacheTranscript(eventId, text);
            return text;
          }
        }
      }
      // Защита от вылета (29.11.2026): Whisper падает в нативном коде целиком
      // (iPhone 11, iOS 27: abort в планировщике ggml при загрузке small на
      // Metal). Отметку «загружается» ставим ДО загрузки и снимаем после: если
      // приложение упало, при следующем запуске модель считается сломанной на
      // этом телефоне и больше не грузится — вместо вылета на каждом нажатии.
      // На ПК движка Whisper нет (плагин собран только для Android и iOS):
      // Apple не справилась — расшифровки нет, модель не качаем.
      if (Platform.isMacOS) return null;
      if (prefs.whisperBroken(_spec.name)) {
        _debugLog('whisper ${_spec.name}: помечена сломанной');
        if (_spec.name != WhisperModelSpec.base.name &&
            !prefs.whisperBroken(WhisperModelSpec.base.name)) {
          await prefs.setAccurate(false);
          _debugLog('whisper: переходим на base');
        } else {
          return null;
        }
      }
      if (!await ensureModel()) return null;
      // 🔴 ПОСЛЕДНЯЯ ПРОВЕРКА ПЕРЕД ПЕРЕДАЧЕЙ РАЗБОРЩИКУ (SEC-15).
      //
      // Прежний плагин при отсутствии модели качал её сам — по подвижной
      // ссылке и без проверки содержимого, в обход всего нашего контроля.
      // Нынешний (`whisper_cpp_flutter_plus`) ничего не скачивает: получает
      // готовый путь и не берёт файл во владение. Проверка оставлена как
      // страховка от гонки: файл мог исчезнуть между `ensureModel` выше и
      // этой строкой — систему чистки места на телефоне никто не спрашивает.
      // Файла нет — расшифровки не будет; человек повторит, и `ensureModel`
      // скачает модель нашим путём, с проверкой суммы.
      final modelFile = await _modelFile();
      if (!modelFile.existsSync()) {
        return null;
      }
      // WAV уже 16 kHz mono PCM (см. `_toWav`); `readWav` лишь разбирает
      // заголовок и отдаёт Float32-сэмплы, которые ждёт whisper.cpp.
      final samples = await WhisperAudio.readWav(File(wav));
      if (samples.isEmpty) return null;
      _debugLog('whisper ${_spec.name}: загрузка');
      await prefs.markWhisperLoading(_spec.name);
      // Без видеоускорения и flash-внимания: именно там падал планировщик
      // ggml. На процессоре (Accelerate на iPhone) медленнее, но надёжно.
      engine = await WhisperEngine.load(
        modelFile.path,
        config: const WhisperConfig(useGpu: false, useFlashAttention: false),
      );
      // Этап 1 качества (29.11.2026), см. voice_transcript_polish.dart.
      final forced = (language ?? '').trim();
      final preferred = preferredWhisperLanguages(
        appLanguage: appLanguage,
        deviceLanguages: _deviceLanguages(),
      );
      Future<WhisperResult> run(String lang, {bool detectOnly = false}) =>
          engine!
          .transcribe(
            samples,
            options: TranscribeOptions(
              language: lang,
              detectLanguage: detectOnly,
              // Лучший из нескольких вариантов, а не первый попавшийся.
              strategy: WhisperSamplingStrategy.beamSearch,
              beamSize: 5,
              // Метки кусков (не слов) нужны для абзацев по паузам.
              noTimestamps: false,
              tokenTimestamps: false,
              // «[музыка]», «(смех)» и прочие неречевые метки — не текст.
              suppressNonSpeechTokens: true,
              initialPrompt: initialPromptFor(lang == 'auto' ? null : lang),
            ),
          )
          .result;
      // Сначала только определение языка (один проход кодировщика по
      // первым 30 с, без расшифровки), потом одна расшифровка на выбранном
      // языке и с образцом грамотной речи для него.
      var lang = forced;
      if (lang.isEmpty) {
        try {
          final probe = await run('auto', detectOnly: true);
          lang = shouldRetryWithPreferredLanguage(
                detected: probe.language,
                probability: probe.languageProbability,
                preferred: preferred,
              )
              // Короткое голосовое приняли за чужой язык — берём свой.
              ? preferredLanguageFor(probe.language, preferred)
              : probe.language.trim().toLowerCase();
        } catch (_) {
          lang = '';
        }
        if (lang.isEmpty) lang = 'auto';
      }
      final result = await run(lang);
      final text = assembleTranscript([
            for (final s in result.segments)
              TxSegment(
                text: s.text,
                start: s.start,
                end: s.end,
                noSpeechProbability: s.noSpeechProbability,
              ),
          ]) ??
          '';
      if (text.isEmpty) return null;
      await _cacheTranscript(eventId, text);
      return text;
    } catch (_) {
      return null;
    } finally {
      // Отметка снимается после ВСЕЙ работы модели (загрузка и расшифровка):
      // нативный вылет возможен на любом из шагов. Исключение Dart — не вылет.
      await VoiceTranscriptionPrefs.instance.markWhisperLoaded();
      // Модель ~140 МБ в памяти: освобождаем сразу, как и раньше — прежний
      // плагин тоже загружал её на каждый вызов и не держал между сообщениями.
      try {
        engine?.dispose();
      } catch (_) {}
      try {
        if (wav != null && File(wav).existsSync()) File(wav).deleteSync();
      } catch (_) {}
    }
  }
}

/// Модель Whisper: имя файла `ggml-<name>.bin`, размер и сумма с прибитой
/// ревизии хранилища (29.11.2026).
@immutable
class WhisperModelSpec {
  const WhisperModelSpec._(this.name, this.sizeBytes, this.sha256Hex);

  final String name;
  final int sizeBytes;
  final String sha256Hex;

  /// Прежняя: 148 МБ, быстрее, слабее в русском и украинском.
  static const WhisperModelSpec base = WhisperModelSpec._(
    'base',
    147951465,
    '60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe',
  );

  /// small в сжатом виде: 190 МБ, заметно точнее, в 2–3 раза медленнее.
  static const WhisperModelSpec small = WhisperModelSpec._(
    'small-q5_1',
    190085487,
    'ae85e4a935d7a567bd102fe55afc16bb595bdb618e11b2fc7591bc08120411bb',
  );

  static const List<WhisperModelSpec> all = <WhisperModelSpec>[base, small];
}
