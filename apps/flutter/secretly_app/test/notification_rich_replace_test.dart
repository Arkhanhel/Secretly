// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026, владелец: «уведомления тонкие — без фото, имени и текста».
// Android: «тонкое» уведомление, которое система показала сама из пуша relay,
// приложение после расшифровки заменяет полным — без второго звука. iPhone в
// открытом приложении: пуш о сообщении без системного баннера (внутренний уже
// всплыл), но в списке остаётся.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/push/push_wake_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('какие пуши система показала сама', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('с блоком notification — запомнен, только с данными — нет', () async {
      await PushWakeService.markWakeHint({'msg_id': 'm-shown'}, true);
      await PushWakeService.markWakeHint({'msg_id': 'm-data'});
      expect(await PushWakeService.recentMessageWakeOsAlerted('m-shown'), isTrue);
      expect(await PushWakeService.recentMessageWakeOsAlerted('m-data'), isFalse);
      expect(await PushWakeService.recentMessageWakeOsAlerted(''), isFalse);
      // Сам пуш по-прежнему записан как пробуждение (на этом стоит запрет
      // дубля на iPhone и тихие пуши Android).
      expect(
        await PushWakeService.recentMessageWakeReceivedAtMs('m-data'),
        isNotNull,
      );
    });
  });

  group('контракты', () {
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    final wake = File('lib/push/push_wake_service.dart').readAsStringSync();
    final notifier = File(
      'android/app/src/main/kotlin/com/secretly/secretly_app/MessageNotifier.kt',
    ).readAsStringSync();
    final ios = File('ios/Runner/AppDelegate.swift').readAsStringSync();

    test('фоновый обработчик передаёт, показала ли система пуш', () {
      expect(wake.contains('message.notification != null'), isTrue);
    });

    test('фоновый разбор Android — не «открытое приложение», только для показа', () {
      expect(
        ctl.contains(
          '_appInForeground && !(_backgroundInboundMode && Platform.isAndroid)',
        ),
        isTrue,
      );
      // Замена тонкого — без второго звука и вибрации.
      expect(ctl.contains('playSound: replaceOsAlert ? false : playSound'), isTrue);
      expect(ctl.contains('vibrate: replaceOsAlert ? false : vibrate'), isTrue);
    });

    test('полное уведомление — в том же месте, что у MessageNotifier', () {
      expect(ctl.contains("tag: android ? 'secretly_msg:\$convoId' : null"), isTrue);
      expect(notifier.contains('NOTIF_TAG_PREFIX = "secretly_msg:"'), isTrue);
      expect(notifier.contains('NOTIF_ID = 1'), isTrue);
      expect(ctl.contains('MessagingStyleInformation('), isTrue);
      // Тонкое убирается после показа полного — и из фона, и из приложения.
      expect(ctl.contains('_localNotifications.cancel(0, tag: convoId)'), isTrue);
      final show = notifier.substring(notifier.indexOf('fun show('));
      final body = show.substring(0, show.indexOf('fun cancel('));
      expect(
        body.indexOf('manager.cancel(convoId, 0)') >
            body.indexOf('manager.notify(tag, NOTIF_ID'),
        isTrue,
        reason: 'сначала полное, потом убрать тонкое — без пустого мгновения',
      );
    });

    test('iPhone: в открытом приложении пуш сообщения — без баннера, в списке', () {
      final i = ios.indexOf('"chat_message_v1", Thread.isMainThread');
      expect(i, greaterThan(0));
      final rest = ios.substring(i);
      final block = rest.substring(0, rest.indexOf('      return\n    }'));
      expect(block.contains('completionHandler([.list, .badge])'), isTrue);
      expect(block.contains('.banner'), isFalse);
      expect(block.contains('.sound'), isFalse);
    });
  });
}
