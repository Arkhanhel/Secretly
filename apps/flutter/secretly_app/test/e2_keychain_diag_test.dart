// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/security/secure_secrets.dart';

/// Э2, шаг 1 (28.11.2026): причина, по которой фон на заблокированном iPhone
/// не читает пароль базы, попадает в журнал — без значения.
void main() {
  test('код ОС из текста ошибки Связки ключей', () {
    expect(
      SecureSecrets.keychainErrorReason(PlatformException(
        code: 'Unexpected security result code',
        message: 'Code: -25308, Message: User interaction is not allowed.',
      )),
      'os_-25308',
    );
    expect(
      SecureSecrets.keychainErrorReason(PlatformException(code: 'x y/z')),
      'pe_x_y_z',
    );
    final long = SecureSecrets.keychainErrorReason(
      PlatformException(code: 'a' * 80),
    );
    expect(long.length, lessThanOrEqualTo(35));
  });

  test('фон пишет причину; основной запуск — класс доступа', () {
    final fetcher = File('lib/push/background_inbox_fetcher.dart').readAsStringSync();
    final i = fetcher.indexOf("'bg_fetch_skip_no_passphrase', {");
    expect(i, greaterThan(0));
    expect(fetcher.substring(i, i + 120).contains("'reason': passRead.reason"), isTrue);
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    expect(ctl.contains("DiagLog.event('keychain', 'db_pass_class', {'class': c})"), isTrue);
    final secrets = File('lib/security/secure_secrets.dart').readAsStringSync();
    final j = secrets.indexOf('readDbPassphraseWithReason() async {');
    final body = secrets.substring(j, j + 900);
    expect(body.contains('reason: existing'), isFalse, reason: 'значение — не причина');
  });
}
