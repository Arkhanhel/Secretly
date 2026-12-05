// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 13: файл, который Android не дал скопировать при
// «Поделиться», выпадал из пачки молча. Теперь пачка несёт их число.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/platform_share_target.dart';

void main() {
  test('число несостоявшихся копий доходит до Dart', () {
    final p = PlatformShareTarget.decodeForTest({
      'files': [
        {'path': '/c/a.jpg', 'mime': 'image/jpeg', 'name': 'a.jpg'},
      ],
      'text': null,
      'failed': 2,
    });
    expect(p.files.length, 1);
    expect(p.failedCount, 2);
    expect(p.isEmpty, isFalse);
  });

  test('все копии сорвались — пачка пуста, но об этом известно', () {
    final p = PlatformShareTarget.decodeForTest({
      'files': <Object>[],
      'text': null,
      'failed': 1,
    });
    expect(p.isEmpty, isTrue);
    expect(p.failedCount, 1);
  });

  test('старая пачка без поля — как раньше', () {
    final p = PlatformShareTarget.decodeForTest({'files': <Object>[], 'text': 'hi'});
    expect(p.failedCount, 0);
    expect(p.meaningfulText, 'hi');
  });
}
