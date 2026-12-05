// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026 (владелец): чат из уведомления открывается «поверх», в нём
// приходят внутренние уведомления от того же собеседника, сигнал прерывает
// музыку, системные уведомления висят после прочтения.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('secretly/msg_notif'),
          (call) async => null,
        );
  });

  test('старый экран того же чата не снимает отметку нового', () {
    final c = AppController();
    final oldToken = c.setActiveConversation('P1');
    // Из уведомления открыт тот же чат — новая отметка.
    final newToken = c.setActiveConversation('P1');
    expect(newToken, isNot(oldToken));
    // Старый экран уничтожается ПОСЛЕ — своей отметки уже нет.
    c.clearActiveConversation('P1', token: oldToken);
    expect(c.isConversationActiveForTesting('P1'), isTrue);
    // Новый экран закрывается — снимает.
    c.clearActiveConversation('P1', token: newToken);
    expect(c.isConversationActiveForTesting('P1'), isFalse);
  });

  test('без номера — как раньше (совместимость)', () {
    final c = AppController();
    c.setActiveConversation('P2');
    c.clearActiveConversation('P2');
    expect(c.isConversationActiveForTesting('P2'), isFalse);
  });

  test('просьба встать на вкладку бесед', () {
    final c = AppController();
    final before = c.homeTabRequest.value.seq;
    c.requestHomeConversationsTab(room: true);
    expect(c.homeTabRequest.value.seq, before + 1);
    expect(c.homeTabRequest.value.room, isTrue);
  });

  group('контракты', () {
    final main = File('lib/main.dart').readAsStringSync();
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    final ios = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final android = File(
      'android/app/src/main/kotlin/com/secretly/secretly_app/MessageNotifier.kt',
    ).readAsStringSync();

    test('из уведомления: вкладка бесед и переход как из списка', () {
      final open = main.substring(
        main.indexOf('    nav.popUntil((route) => route.isFirst);'),
        main.indexOf('    if (isPersonalChat) {\n      await _controller.security.lockNow'),
      );
      expect(open.contains('requestHomeConversationsTab(room: isGroup)'), isTrue);
      expect(open.contains('SecretlyPageRoute<void>('), isTrue);
      expect(open.contains('MaterialPageRoute'), isFalse);
    });

    test('экран чата снимает только свою отметку', () {
      expect(
        chat.contains('clearActiveConversation(\n      widget.convoId,\n      token: _activeConvoToken,'),
        isTrue,
      );
    });

    test('сигнал не берёт аудиосессию и молчит при музыке', () {
      expect(ctl.contains('handleAudioSessionActivation: false,'), isTrue);
      expect(ctl.contains('handleInterruptions: false,'), isTrue);
      expect(ctl.contains('if (playSound && await _musicPlayingNow()) {'), isTrue);
    });

    test('отмена убирает и пуш-уведомления беседы', () {
      expect(ios.contains('center.getDeliveredNotifications'), isTrue);
      expect(ios.contains('thread == convoId'), isTrue);
      expect(android.contains('manager.cancel(convoId, 0)'), isTrue);
      expect(android.contains('manager.activeNotifications'), isTrue);
      // Прочитано на другом своём устройстве: оба пути зовут тот же
      // нативный `cancel`, который теперь убирает и пуши.
      final mirror = ctl.substring(ctl.indexOf('read_mirror_applied') - 600);
      expect(mirror.contains("invokeMethod('cancel'"), isTrue);
    });
  });

  group('сигнал внутри приложения — как в Telegram (27.11.2026)', () {
    String delegate() => File('ios/Runner/AppDelegate.swift').readAsStringSync();
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    test('iPhone: системный звук, «Бесшумно» и Настройки iOS', () {
      expect(delegate().contains('AudioServicesPlaySystemSound(id)'), isTrue);
      expect(delegate().contains('settings.soundSetting != .disabled'), isTrue);
      expect(delegate().contains('settings.authorizationStatus == .denied'), isTrue);
      final cue = ctl.substring(ctl.indexOf('Future<void> _playInAppNotificationCue('));
      final body = cue.substring(0, cue.indexOf('\n  }\n'));
      expect(body.contains("'playCue'"), isTrue);
      // На iPhone just_audio сигнал больше не играет: он шёл через общую
      // аудиосессию (после музыки — «воспроизведение», мимо «Бесшумно»).
      final iosPart = body.substring(body.indexOf('if (Platform.isIOS)'));
      expect(
        iosPart.indexOf('playSound = false;') < iosPart.indexOf('if (playSound)'),
        isTrue,
      );
      expect(body.contains('.timeout('), isTrue, reason: 'доставка не ждёт звук');
    });

    test('у каждого звука сигнала есть тихая .caf для iPhone', () {
      for (final dir in ['noti', 'inchat']) {
        for (final f in Directory('assets/app_ui/sounds/$dir').listSync()) {
          if (!f.path.endsWith('.mp3')) continue;
          final caf = File(f.path.replaceFirst(RegExp(r'\.mp3$'), '.caf'));
          expect(caf.existsSync(), isTrue, reason: caf.path);
        }
      }
    });

    test('Android: выключенные в системе уведомления глушат сигнал', () {
      final main = File(
        'android/app/src/main/kotlin/com/secretly/secretly_app/MainActivity.kt',
      ).readAsStringSync();
      expect(main.contains('"cuePolicy"'), isTrue);
      expect(main.contains('areNotificationsEnabled()'), isTrue);
    });

    test('iPhone: баннер открытой беседы не показывается', () {
      expect(delegate().contains('NativeMessageNotificationBridge.activeConvoId'), isTrue);
      expect(ctl.contains("'setActive'"), isTrue);
    });
  });
}
