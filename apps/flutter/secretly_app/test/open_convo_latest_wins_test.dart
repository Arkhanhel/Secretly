// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т2.3 (п. 26): из двух быстрых нажатий на уведомления
// открывается последнее — устаревшее намерение снимается после каждого
// ожидания (разблокировка, имя, проверка запроса) и при повторах на холодном
// старте сохраняет свой номер.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final main = File('lib/main.dart').readAsStringSync();

  test('последнее нажатие побеждает', () {
    final i = main.indexOf('Future<void> _openConvoById(');
    final body = main.substring(i, i + 3600);
    expect(body, contains('final gen = generation ?? ++_openConvoGeneration;'));
    expect(body, contains('generation: gen,'), reason: 'повтор держит номер');
    // Проверка после каждого ожидания перед переходом.
    final push = body.indexOf('nav.popUntil');
    for (final after in [
      'resolveConvoTitle(normalizedConvoId);\n    if (superseded()) return;',
      'isContactRequest(normalizedConvoId);\n    if (superseded()) return;',
    ]) {
      final at = body.indexOf(after);
      expect(at, greaterThan(0), reason: after);
      expect(at, lessThan(push));
    }
  });
}
