// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т0.2: путь загрузки — в журнал, без номеров и точных
// размеров.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/attachments/attachment_service.dart';

void main() {
  test('поля журнала: путь, причина, ведро размера, время', () {
    final f = AttachmentService.uploadResultFields(
      mode: 'plain_file',
      why: 'relay_unsupported',
      ok: true,
      bytes: 30 * 1024 * 1024,
      encryptMs: 1200,
      uploadMs: 9000,
    );
    expect(f, {
      'mode': 'plain_file',
      'why': 'relay_unsupported',
      'ok': true,
      'size': '24-100M',
      'encrypt_ms': 1200,
      'upload_ms': 9000,
    });
    final s = AttachmentService.uploadResultFields(
      mode: 'session',
      why: null,
      ok: false,
      bytes: 10,
      encryptMs: 1,
      uploadMs: 2,
      error: StateError('x'),
    );
    expect(s.containsKey('why'), isFalse);
    expect(s['size'], '<1M');
    expect(s['err'], 'StateError');
  });
}
