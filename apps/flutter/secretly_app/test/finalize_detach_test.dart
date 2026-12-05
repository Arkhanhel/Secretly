// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т1.2 (п. 9): по таймауту финализации строка больше не
// красится «не отправлено», пока рассылка ещё идёт (под долей).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final app = File('lib/app/app_controller.dart').readAsStringSync();

  test('таймаут финализации под долей — ждать в фоне, копия своим после', () {
    final i = app.indexOf('final finalizing = finalizeSend();');
    expect(i, greaterThan(0));
    final s = app.substring(i, i + 4200);
    expect(s, contains('await finalizing.timeout('));
    expect(s, contains('e.code == AttachmentFailureCode.finalizeTimedOut &&'));
    expect(s, contains('_client2On(Client2Feature.finalizeDetach)'));
    // Успех в фоне — копия своим устройствам; поздний сбой — «не отправлено»
    // только при пустой очереди и сообщение человеку.
    expect(s, contains('finalizing.then('));
    expect(s, contains('mirrorToOwnDevices();'));
    expect(s, contains('outboxCountForEventRef(localEventId) == 0'));
    expect(s, contains('AttachmentUploadErrorEvent('));
    // Без доли — прежний путь: «не отправлено» и проброс ошибки.
    expect(s.indexOf('rethrow;'), greaterThan(s.indexOf('return eventId;\n      }')));
  });
}
