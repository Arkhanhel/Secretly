// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ЭТАП 3 ПАРИТЕТА С 1.9.2 (01.12.2026).
//
//   · N1 «Сеть»: на ПК раздела не было; теперь он есть и открывает экран
//     телефона целиком (прокси, SOCKS, Tor, запасные пути, «Без интернета»);
//     ссылка `secretly://proxy#…` включает прокси только после согласия;
//   · N2 поиск людей по нику в контактах — тот же общий `lookupUsers`, та же
//     пауза и тот же порог, что у телефона.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations_ru.dart';
import 'package:secretly_app/transport/transport_paths.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  group('N1 «Сеть»', () {
    test('🔴 раздел есть и открывает экран телефона, а не вторую копию', () {
      final s = _read('lib/ui/desktop/workspace/settings_workspace.dart');
      expect(s, contains("id: 'network'"));
      expect(s, contains('glyph: SettingsGlyph.network'));
      expect(s, contains('NetworkSettingsScreen(controller: ctrl)'));
      expect(s, contains('showDesktopScreenWindow<void>('));
    });

    test('🔴 прокси из ссылки — только после явного согласия', () {
      final app = _read('lib/ui/desktop/app/desktop_production_app.dart');
      final i = app.indexOf('void _handleDeepLink(Uri uri)');
      final body = app.substring(i, i + 2600);
      // Ссылки обрабатываются уже ПОСЛЕ проверки замка.
      expect(
        body.indexOf('_anyLockEngaged'),
        lessThan(body.indexOf('tryParseTransportProxyUri(uri)')),
      );
      expect(body, contains('_confirmTransportProxy(proxy.\$1, proxy.\$2)'));
      final c = app.indexOf('Future<void> _confirmTransportProxy(');
      final confirm = app.substring(c, c + 1400);
      expect(confirm, contains('if (ok == true) {'));
      expect(confirm, contains('setTransportProxy('));
    });

    test('ссылка прокси разбирается общим разбором', () {
      final parsed = tryParseTransportProxyUri(
        Uri.parse('secretly://proxy#proxy.example.org:8443'),
      );
      expect(parsed, isNotNull);
      expect(parsed!.$1, 'proxy.example.org');
      expect(parsed.$2, 8443);
    });

    test('подпись согласия называет адрес', () {
      final l10n = AppLocalizationsRu();
      expect(
        l10n.desktopProxyLinkBody('proxy.example.org'),
        contains('proxy.example.org'),
      );
    });
  });

  group('N2 поиск по нику', () {
    test('🔴 контакты ищут людей на сервере тем же lookupUsers', () {
      final s = _read('lib/ui/desktop/app/desktop_contacts_section.dart');
      expect(s, contains('widget.controller.lookupUsers(q)'));
      // Порог и пауза — как у телефона.
      expect(s, contains("q.contains('-') || q.runes.length >= 2"));
      expect(s, contains('Duration(milliseconds: 350)'));
      // Устаревший ответ не затирает свежий.
      expect(s, contains('token != _globalToken'));
      // Второе нажатие «Добавить» не шлёт запрос повторно.
      expect(s, contains('if (!_adding.add(r.profileId)) return;'));
    });
  });
}
