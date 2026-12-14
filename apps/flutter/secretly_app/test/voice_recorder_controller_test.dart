// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Автомат записи голосового: каждая ветка жеста и каждая прежняя поломка
// (отмена до отпускания, потерянное раннее отпускание, потеря записи при
// системном прерывании) — отдельным сторожем.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/record_haptics.dart';
import 'package:secretly_app/ui/chat/voice_recorder_controller.dart';

class _FakeBackend implements VoiceRecorderBackend {
  _FakeBackend({this.startDelay = Duration.zero});

  final Duration startDelay;
  final StreamController<double> levelsCtl = StreamController<double>.broadcast();
  String? started;
  bool stopped = false;
  bool cancelled = false;
  bool permission = true;

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<void> start(String path) async {
    if (startDelay > Duration.zero) await Future<void>.delayed(startDelay);
    started = path;
  }

  @override
  Future<String?> stop() async {
    stopped = true;
    return started;
  }

  @override
  Future<void> cancel() async => cancelled = true;

  @override
  Stream<double> levels() => levelsCtl.stream;
}

class _FakePlayer implements VoicePreviewPlayer {
  String? loaded;
  bool playing = false;
  final StreamController<Duration> pos = StreamController<Duration>.broadcast();
  final StreamController<bool> done = StreamController<bool>.broadcast();

  @override
  Future<void> load(String path) async => loaded = path;
  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> seek(Duration position) async {}
  @override
  Stream<Duration> get position => pos.stream;
  @override
  Stream<bool> get completed => done.stream;
  @override
  Future<void> dispose() async {}
}

class _Harness {
  _Harness({Duration startDelay = Duration.zero, bool haptics = false})
    : backend = _FakeBackend(startDelay: startDelay) {
    controller = VoiceRecorderController(
      backend: backend,
      newTempPath: () async => '/tmp/voice_test.m4a',
      canStart: () async => true,
      onSend: (t) async => sent.add(t),
      onHint: hints.add,
      previewPlayer: () => player,
      deleteFile: (path) async => deleted.add(path),
      haptics: haptics,
    );
  }

  final _FakeBackend backend;
  final _FakePlayer player = _FakePlayer();
  late final VoiceRecorderController controller;
  final List<VoiceTake> sent = <VoiceTake>[];
  final List<VoiceHint> hints = <VoiceHint>[];
  final List<String> deleted = <String>[];
}

const _o = Offset(350, 790);

Future<void> _hold(WidgetTester t, _Harness h, {Duration speak = const Duration(seconds: 2)}) async {
  h.controller.pointerDown(_o);
  await t.pump(const Duration(milliseconds: 160));
  await t.pump();
  expect(h.controller.phase.value, VoicePhase.holding);
  for (var i = 0; i < 10; i++) {
    h.backend.levelsCtl.add(0.2 + i * 0.07);
  }
  await t.pump(speak);
}

void main() {
  // Разрешение кэшируется на запуск (29.11.2026) — каждая проверка с нуля.
  setUp(VoiceRecorderController.debugForgetMicGrant);
  testWidgets('🔴 виброотклик как у Telegram: в начало, без ожидания микрофона; '
      'порог отмены — щелчок; отмена — одиночный щелчок', (t) async {
    RecordHaptics.debugLog = <RecordHaptic>[];
    addTearDown(() => RecordHaptics.debugLog = null);
    final h = _Harness(
      startDelay: const Duration(milliseconds: 400),
      haptics: true,
    );
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 160));
    // Микрофон ещё запускается (400 мс), а отклик уже был.
    expect(h.controller.phase.value, VoicePhase.arming);
    expect(RecordHaptics.debugLog, [RecordHaptic.start]);
    await t.pump(const Duration(milliseconds: 500));
    expect(h.controller.phase.value, VoicePhase.holding);
    expect(RecordHaptics.debugLog, [RecordHaptic.start],
        reason: 'второго отклика на запуск микрофона нет');
    h.controller.pointerMove(_o + const Offset(-140, 5));
    h.controller.pointerMove(_o + const Offset(-10, 5));
    h.controller.pointerMove(_o + const Offset(-140, 5));
    expect(RecordHaptics.debugLog,
        [RecordHaptic.start, RecordHaptic.tick, RecordHaptic.tick],
        reason: 'щелчок — только при входе за порог');
    h.controller.pointerUp();
    await t.pump(const Duration(seconds: 1));
    expect(RecordHaptics.debugLog!.last, RecordHaptic.commit);
    expect(RecordHaptics.debugLog, isNot(contains(RecordHaptic.limit)));
  });

  testWidgets('🔴 порог 0,5 с — от вибрации, а не от включения микрофона '
      '(замер iPhone 04.12.2026: микрофон +200–300 мс)', (t) async {
    final h = _Harness(startDelay: const Duration(milliseconds: 300));
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 150)); // вибрация
    await t.pump(const Duration(milliseconds: 300)); // микрофон включился
    expect(h.controller.phase.value, VoicePhase.holding);
    await t.pump(const Duration(milliseconds: 250));
    // Держали 550 мс от вибрации, звука — 250 мс: запись уходит.
    expect(h.controller.elapsed.value.inMilliseconds, greaterThanOrEqualTo(500));
    h.controller.pointerUp();
    await t.pump(const Duration(milliseconds: 50));
    expect(h.sent, hasLength(1));
    expect(h.sent.single.duration.inMilliseconds, lessThan(400),
        reason: 'длительность в сообщении — по звуку, без ожидания микрофона');
  });

  testWidgets('отпустили до включения микрофона — записи нет', (t) async {
    final h = _Harness(startDelay: const Duration(milliseconds: 700));
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 300));
    expect(h.controller.phase.value, VoicePhase.arming);
    h.controller.pointerUp();
    await t.pump(const Duration(milliseconds: 500));
    expect(h.sent, isEmpty);
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('короткое касание — подсказка, записи нет', (t) async {
    final h = _Harness();
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 80));
    expect(h.controller.pointerUp(), isTrue);
    await t.pump(const Duration(milliseconds: 200));
    expect(h.hints, [VoiceHint.holdToRecord]);
    expect(h.backend.started, isNull);
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('удержание и отпускание — отправка с волной', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerUp();
    await t.pump();
    expect(h.sent, hasLength(1));
    expect(h.sent.single.path, '/tmp/voice_test.m4a');
    expect(h.sent.single.waveform, hasLength(64));
    expect(h.sent.single.duration, greaterThan(const Duration(seconds: 1)));
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('🔴 отпускание, пока рекордер запускается, не теряется', (t) async {
    final h = _Harness(startDelay: const Duration(milliseconds: 400));
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 160));
    expect(h.controller.phase.value, VoicePhase.arming);
    // Палец поднят раньше, чем микрофон ожил.
    h.controller.pointerUp();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump();
    // Запись не висит: слишком коротко — молча в покой (29.11.2026: надписи
    // «Слишком коротко — удерживайте дольше» больше нет, слово владельца).
    expect(h.controller.phase.value, VoicePhase.idle);
    expect(h.hints, isNot(contains(VoiceHint.tooShort)));
    expect(h.sent, isEmpty);
  });

  testWidgets('🔴 отмена — только по отпусканию; вернул палец — снята', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerMove(_o + const Offset(-140, 5));
    expect(h.controller.cancelArmed.value, isTrue);
    // Отмена ещё НЕ случилась — запись идёт.
    expect(h.controller.phase.value, VoicePhase.holding);
    expect(h.backend.cancelled, isFalse);
    h.controller.pointerMove(_o + const Offset(-40, 0));
    expect(h.controller.cancelArmed.value, isFalse);
    h.controller.pointerMove(_o + const Offset(-150, 0));
    h.controller.pointerUp();
    await t.pump();
    expect(h.controller.phase.value, VoicePhase.cancelling);
    expect(h.backend.cancelled, isTrue);
    expect(h.sent, isEmpty);
    await t.pump(const Duration(seconds: 1));
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('вверх — замок; отпускание не отправляет; «Отправить» — да', (
    t,
  ) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerMove(_o + const Offset(-10, -95));
    expect(h.controller.phase.value, VoicePhase.locked);
    h.controller.pointerUp();
    await t.pump();
    expect(h.sent, isEmpty);
    // Касание «Отправить» в закреплённой записи.
    h.controller.pointerDown(_o);
    h.controller.pointerUp();
    await t.pump();
    expect(h.sent, hasLength(1));
  });

  testWidgets('доминирующая ось: косое движение не запирает', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerMove(_o + const Offset(-100, -95));
    expect(h.controller.phase.value, VoicePhase.holding);
    expect(h.controller.cancelArmed.value, isFalse);
    await h.controller.dispose();
  });

  testWidgets('🔴 системное прерывание закрепляет запись, а не теряет', (
    t,
  ) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerCancel();
    expect(h.controller.phase.value, VoicePhase.locked);
    expect(h.backend.cancelled, isFalse);
    await h.controller.dispose();
    // Экран ушёл посреди записи — микрофон остановлен, файл удалён.
    expect(h.backend.cancelled, isTrue);
    expect(h.deleted, ['/tmp/voice_test.m4a']);
  });

  testWidgets('«Стоп» — прослушивание; отправка из прослушивания', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.lock();
    await h.controller.stopToPreview();
    expect(h.controller.phase.value, VoicePhase.preview);
    expect(h.player.loaded, '/tmp/voice_test.m4a');
    await h.controller.togglePreview();
    expect(h.player.playing, isTrue);
    expect(h.controller.previewPlaying.value, isTrue);
    await h.controller.send();
    expect(h.sent, hasLength(1));
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('корзина в закреплённой записи удаляет', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.lock();
    await h.controller.cancel();
    expect(h.backend.cancelled, isTrue);
    expect(h.deleted, ['/tmp/voice_test.m4a']);
    expect(h.sent, isEmpty);
    await t.pump(const Duration(seconds: 1));
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('нет доступа к микрофону — подсказка', (t) async {
    final h = _Harness()..backend.permission = false;
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 160));
    await t.pump();
    expect(h.hints, [VoiceHint.noPermission]);
    expect(h.controller.phase.value, VoicePhase.idle);
  });

  testWidgets('🔴 Н-7: чат закрыли, пока микрофон запускался — рекордер остановлен, файл стёрт', (t) async {
    final h = _Harness(startDelay: const Duration(milliseconds: 300));
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 160));
    expect(h.controller.phase.value, VoicePhase.arming);
    // Экран уходит посреди запуска.
    await h.controller.dispose();
    expect(h.backend.cancelled, isFalse);
    await t.pump(const Duration(milliseconds: 400));
    expect(h.backend.started, '/tmp/voice_test.m4a');
    expect(h.backend.cancelled, isTrue);
    expect(h.deleted, ['/tmp/voice_test.m4a']);
    expect(h.sent, isEmpty);
    expect(h.hints, isEmpty);
  });

  test('огибающая: число столбиков и нормировка', () {
    final w = voiceWaveformFrom([0.1, 0.2, 0.5, 0.25], 8);
    expect(w, hasLength(8));
    expect(w.reduce((a, b) => a > b ? a : b), 100);
    expect(voiceWaveformFrom(const [], 48), hasLength(48));
  });

  // 29.11.2026 (владелец: «полоски всегда примерно на одном уровне»).
  test('огибающая: тихое заметно ниже громкого', () {
    // Речь по dBFS лежит узко: 0,5 и 0,8 раньше давали 62 и 100.
    final w = voiceWaveformFrom([0.5, 0.8], 2);
    expect(w[1], 100);
    expect(w[0], lessThanOrEqualTo(40));
    expect(voiceLevelContrast(1.0), 1.0);
    expect(voiceLevelContrast(0.0), 0.0);
  });

  testWidgets('🔴 06.12.2026: новая запись сразу после удаления — не ждёт '
      'анимации корзины, и сброс по таймеру её не обрывает', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerMove(_o + const Offset(-150, 0));
    h.controller.pointerUp();
    await t.pump();
    expect(h.controller.phase.value, VoicePhase.cancelling);
    // Сразу же — новое касание, пока корзина ещё играет.
    await t.pump(const Duration(milliseconds: 100));
    h.backend.started = null;
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 160));
    await t.pump();
    expect(h.controller.phase.value, VoicePhase.holding);
    expect(h.backend.started, isNotNull, reason: 'микрофон включён заново');
    // Прежний таймер сброса (900 мс) прошёл бы здесь — запись идёт дальше.
    await t.pump(const Duration(seconds: 1));
    expect(h.controller.phase.value, VoicePhase.holding);
    h.controller.pointerUp();
    await t.pump(const Duration(milliseconds: 100));
    expect(h.sent, hasLength(1), reason: 'новая запись отправлена');
  });

  testWidgets('короткое касание во время удаления — строка возвращается к '
      'полю ввода, запись не залипает', (t) async {
    final h = _Harness();
    await _hold(t, h);
    h.controller.pointerMove(_o + const Offset(-150, 0));
    h.controller.pointerUp();
    await t.pump();
    h.controller.pointerDown(_o);
    await t.pump(const Duration(milliseconds: 60));
    expect(h.controller.pointerUp(), isTrue);
    expect(h.controller.phase.value, VoicePhase.cancelling);
    await t.pump(const Duration(milliseconds: 400));
    expect(h.controller.phase.value, VoicePhase.idle);
  });
}
