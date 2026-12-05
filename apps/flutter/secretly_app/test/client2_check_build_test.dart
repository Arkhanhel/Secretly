// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Проверочная сборка: все исправления client2 на своём телефоне без доли на
// сервере. В обычной сборке (и в магазинной) — выключено.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';

void main() {
  test('без флага сборки — выключено', () {
    expect(AppController.client2AllOnForCheckBuild, isFalse);
  });

  test('скрипты сборки не дают флаг с меткой store…', () {
    for (final f in [
      '../../../tools/macos_build_android_release.sh',
      '../../../tools/macos_build_ios_release.sh',
    ]) {
      final file = File(f);
      // Публичная выкладка может идти без скриптов сборки — тогда молчим.
      if (!file.existsSync()) continue;
      final s = file.readAsStringSync();
      expect(s, contains('SECRETLY_CLIENT2_ALL'), reason: f);
      expect(s, contains('store*)'), reason: f);
    }
    final app = File('lib/app/app_controller.dart').readAsStringSync();
    expect(app, contains("_client2AllEnv && !_buildMarkerEnv.startsWith('store')"));
  });
}
