// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 10: сбой для одного устройства получателя при
// рассылке вложения пропускал его молча и навсегда. Повтор — только этим
// устройствам, через фильтр «только проверенные», и не дошедшим ранее.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _slice(String s, String from, [int len = 4000]) {
  final i = s.indexOf(from);
  expect(i, greaterThanOrEqualTo(0), reason: from);
  return s.substring(i, (i + len).clamp(0, s.length));
}

void main() {
  final app = File('lib/app/app_controller.dart').readAsStringSync();

  test('повтор: исходные адресаты, проверенные, без дошедших, со сменой профиля', () {
    final h = _slice(app, 'Future<void> _retrySkippedFanoutTargets({', 2400);
    expect(h, contains('if (!identical(_db, dbAtStart) || _deviceId != selfDeviceId) return 0;'));
    expect(h, contains('_verifiedTargetsOnly('));
    expect(h, contains('if (!targets.contains(toDeviceId)) continue;'));
    expect(h, contains('if (reached.contains(toDeviceId)) continue;'));
    expect(h, contains('await Future<void>.delayed(delay);'));
  });

  test('все три пути вложений зовут повтор при пропуске', () {
    for (final kind in ['sendAttachment', 'sendAttachmentFile', 'sendAttachmentFiles']) {
      expect(app, contains("kind: '$kind',"), reason: kind);
    }
    expect(
      RegExp(r'if \(fanoutSkipped > 0\) \{\s+retrying = true;').allMatches(app).length,
      3,
    );
  });
}
