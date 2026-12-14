// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// А0 (12.12.2026): следы прежнего профиля в системе при смене пространства.
///
/// Уведомления в шторке и в Центре уведомлений, ярлыки бесед Android и
/// счётчик на значке iPhone принадлежат системе, а не папке профиля: стирание
/// и вход в обманку их не трогали, и под принуждением в шторке оставались
/// имена и начала сообщений настоящего профиля, а на значке — его счётчик.
///
/// Вызывать, когда процесс уходит из пространства (код принуждения, стирание).
/// Не бросает никогда и ждёт не дольше пары секунд: уход важнее.
class SpaceSwitchTraces {
  SpaceSwitchTraces._();

  static const MethodChannel _channel = MethodChannel('secretly/msg_notif');

  /// Для тестов: подмена очистки.
  @visibleForTesting
  static Future<void> Function()? clearOverride;

  static Future<void> clear() async {
    try {
      await (clearOverride ?? _clearPlatform)().timeout(
        const Duration(seconds: 3),
      );
    } catch (_) {}
  }

  static Future<void> _clearPlatform() async {
    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('clearAll');
      return;
    }
    if (Platform.isIOS) {
      // Снимает и доставленные, и запланированные уведомления приложения —
      // в том числе показанные системой из push, не только свои.
      try {
        await FlutterLocalNotificationsPlugin().cancelAll();
      } catch (_) {}
      try {
        await _channel.invokeMethod<void>('setBadge', <String, Object>{
          'count': 0,
        });
      } catch (_) {}
    }
  }
}
