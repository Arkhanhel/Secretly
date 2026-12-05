// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Виброотклик записи голосового и кружка (29.11.2026, разбор Telegram).
///
/// Telegram Android (`ChatActivityEnterView`, `MediaController`): запись
/// начинается через 150 мс удержания, и отклик `KEYBOARD_TAP` звучит СРАЗУ,
/// в момент начала — до того, как микрофон реально включится (он стартует в
/// фоне через 50 мс). Тот же одиночный щелчок — на замок и на остановку
/// (отправка или отмена). На пороге «свайп влево» отдельного отклика нет.
/// Telegram iOS: начало через 190 мс.
///
/// У нас было: отклик только ПОСЛЕ запуска рекордера (на Xiaomi — через сотни
/// миллисекунд), `lightImpact`, который на Android идёт через настройку
/// «Виброотклик при касании» и на MIUI часто не ощущается вовсе, а отмена —
/// `heavyImpact`, сильнее, чем у всех.
///
/// Здесь — смысловые события, а не силы. Android: предопределённые эффекты
/// вибромотора (`EFFECT_CLICK`/`EFFECT_TICK`), они ощущаются одинаково на
/// разных телефонах и не зависят от настройки касаний; iOS — генераторы
/// отклика системы.
enum RecordHaptic {
  /// Запись началась (палец держали достаточно).
  start,

  /// Замок, отправка, отмена — завершённое действие.
  commit,

  /// Порог отмены пройден, мелкие переключатели (пауза, камера, свет).
  tick,

  /// Предел длины — запись остановилась сама.
  limit,
}

abstract final class RecordHaptics {
  static const MethodChannel _channel = MethodChannel('secretly/haptics');

  /// Проигрывание для проверок: что и в каком порядке.
  @visibleForTesting
  static List<RecordHaptic>? debugLog;

  static void play(RecordHaptic kind) {
    debugLog?.add(kind);
    if (kIsWeb) return;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        _android(kind);
      case TargetPlatform.iOS:
        _ios(kind);
      default:
        return;
    }
  }

  static void _android(RecordHaptic kind) {
    final effect = switch (kind) {
      RecordHaptic.start || RecordHaptic.commit => 'click',
      RecordHaptic.tick => 'tick',
      RecordHaptic.limit => 'heavy',
    };
    _channel
        .invokeMethod<bool>('effect', <String, Object?>{'name': effect})
        .then((ok) {
          if (ok != true) _fallback(kind);
        }, onError: (Object _) {
          _fallback(kind);
        });
  }

  static void _ios(RecordHaptic kind) {
    final f = switch (kind) {
      RecordHaptic.start || RecordHaptic.commit => HapticFeedback.mediumImpact,
      RecordHaptic.tick => HapticFeedback.selectionClick,
      RecordHaptic.limit => HapticFeedback.heavyImpact,
    };
    f().catchError((Object _) {});
  }

  static void _fallback(RecordHaptic kind) {
    final f = switch (kind) {
      RecordHaptic.start || RecordHaptic.commit => HapticFeedback.mediumImpact,
      RecordHaptic.tick => HapticFeedback.selectionClick,
      RecordHaptic.limit => HapticFeedback.heavyImpact,
    };
    f().catchError((Object _) {});
  }
}
