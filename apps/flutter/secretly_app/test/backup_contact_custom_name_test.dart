// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// 27.11.2026 (поле: собеседник видел старый ник «John»): копия несёт признак
// «имя задано вручную», восстановление его соблюдает — ник снова обновляется.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/security/safe_backup.dart';

void main() {
  test('признак едет в копии туда и обратно', () {
    const nick = SafeBackupContactV1(
      profileId: 'P1',
      displayName: 'John',
      displayNameIsCustom: false,
    );
    final j = jsonDecode(jsonEncode(nick.toJson())) as Map<String, Object?>;
    expect(j['display_name_is_custom'], false);
    final back = SafeBackupContactV1.fromJson(j);
    expect(back.displayNameIsCustom, false);
    expect(safeBackupContactNameIsCustom(j), isFalse);

    const mine = SafeBackupContactV1(
      profileId: 'P2',
      displayName: 'Мама',
      displayNameIsCustom: true,
    );
    expect(safeBackupContactNameIsCustom(mine.toJson()), isTrue);
  });

  test('копия старой сборки без признака — как раньше (ручное)', () {
    final old = <String, Object?>{'profile_id': 'P1', 'display_name': 'John'};
    expect(SafeBackupContactV1.fromJson(old).displayNameIsCustom, isNull);
    expect(safeBackupContactNameIsCustom(old), isTrue);
    // Число 0/1 из базы тоже понимается.
    expect(safeBackupContactNameIsCustom({'display_name_is_custom': 0}), isFalse);
    expect(safeBackupContactNameIsCustom({'display_name_is_custom': 1}), isTrue);
  });

  test('без имени признак не пишется', () {
    const c = SafeBackupContactV1(profileId: 'P', displayNameIsCustom: false);
    expect(c.toJson().containsKey('display_name_is_custom'), isFalse);
  });

  test('восстановление и сохранение копии используют признак', () {
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    expect(
      src.contains('displayNameIsCustom: hasName && safeBackupContactNameIsCustom(it),'),
      isTrue,
    );
    expect(src.contains('displayNameIsCustom: c.displayNameIsCustom,'), isTrue);
    expect(
      src.contains('displayNameIsCustom: _contactDisplayNameIsCustom(r),'),
      isTrue,
    );
    // Прежняя строка «любое имя — ручное» не должна вернуться.
    expect(src.contains('displayNameIsCustom: dn != null && dn.isNotEmpty,'), isFalse);
  });
}
