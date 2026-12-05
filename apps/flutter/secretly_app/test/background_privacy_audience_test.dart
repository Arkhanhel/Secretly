// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/ratchet/session_manager_v3.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/keys_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Н-8 (28.11.2026, docs/TZ_DELIVERED_WHEN_CLOSED_2026-11-28.md): фоновый
/// разбор обязан знать «Кто может мне писать» — иначе принимает от чужого то,
/// что открытое приложение отбрасывает.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> bootBackground(AppDb db, SharedPreferences prefs) async {
    final keys = KeysClient(baseUrl: Uri.parse('http://127.0.0.1:1'));
    final c = AppController();
    await c.bootstrapForBackgroundInbound(
      db: db,
      crypto: DartCryptoProvider(Uint8List(32)),
      ratchetV3: RatchetSessionManagerV3(
        db: db,
        deviceKeys: DeviceKeys.create(),
        keysClient: keys,
      ),
      keys: keys,
      prefs: prefs,
      profileId: 'ME',
      deviceId: 'dev-me',
      initNotifications: false,
    );
    return c;
  }

  test('выбор, сохранённый приложением, виден фону', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    // Записываем так же, как экран настроек — тем же кодом.
    final fg = AppController();
    await fg.setPrivacyAudience('messages', 'contacts');
    await fg.setPrivacyAudience('voice_messages', 'nobody');

    final db = await AppDb.openForTesting();
    try {
      final bg = await bootBackground(db, prefs);
      expect(bg.privacyAudience['messages'], 'contacts');
      expect(bg.privacyAudience['voice_messages'], 'nobody');
    } finally {
      await db.close();
    }
  });

  test('без сохранённого выбора — прежние умолчания', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = await AppDb.openForTesting();
    try {
      final bg = await bootBackground(db, prefs);
      expect(bg.privacyAudience['messages'], 'everyone');
      expect(bg.privacyAudience['voice_messages'], 'everyone');
    } finally {
      await db.close();
    }
  });
}
