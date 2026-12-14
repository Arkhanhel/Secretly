// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// «Обновить» без update_url с сервера: каждый — в свой магазин (06.12.2026).
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/billing/app_update_sheet.dart';

void main() {
  test('Android — Play, iPhone — App Store, компьютер — сайт', () {
    expect(
      updateStoreFallbackUrl(android: true, ios: false),
      'https://play.google.com/store/apps/details?id=com.secretly.secretly_app',
    );
    expect(
      updateStoreFallbackUrl(android: false, ios: true),
      'https://apps.apple.com/app/id6760417329',
    );
    expect(
      updateStoreFallbackUrl(android: false, ios: false),
      'https://www.secretlyapp.com',
    );
  });
}
