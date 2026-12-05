// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ПРАВАЯ ПАНЕЛЬ В СТИЛЕ ОСТРОВОВ (01.12.2026, владелец: «кнопки в стиле
// мака, как внутри приложения, иконки как в мобильной»).
//
//   · значки — из того же набора iOS, что у телефона (CupertinoIcons), без
//     Fluent;
//   · плитки действий — стекло 62 с пружиной и заливкой у включённого;
//   · вкладки — капсула с переезжающей подсветкой.
//
// Снимок: SECRETLY_SHOTS=<папка> flutter test test/desktop_details_islands_test.dart

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/chat/details/details_action_row.dart';
import 'package:secretly_app/ui/desktop/chat/details/details_headline.dart';
import 'package:secretly_app/ui/desktop/chat/details/details_info_section.dart';
import 'package:secretly_app/ui/desktop/chat/details/details_tabs.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';
import 'package:secretly_app/ui/desktop/primitives/avatar.dart';

final String? _shots = Platform.environment['SECRETLY_SHOTS'];
final GlobalKey _shotKey = GlobalKey();

Future<void> _loadFonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>;
  for (final entry in manifest) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List<dynamic>)) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _shoot(WidgetTester t, String name) async {
  final dir = _shots;
  if (dir == null || dir.isEmpty) return;
  await t.runAsync(() async {
    final b =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Widget _panel(DColorSet colors, {required int tab, ValueChanged<int>? onTab}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RepaintBoundary(
        key: _shotKey,
        child: DColors(
          colors: colors,
          child: Scaffold(
            backgroundColor: colors.detailsPanel,
            body: SizedBox(
              width: 360,
              height: 700,
              child: ListView(
                children: [
                  DetailsHeadline(
                    name: 'Анна Ковальчук',
                    presence: 'в сети',
                    presenceIsOnline: true,
                    avatar: const Avatar(name: 'Анна Ковальчук', size: 88),
                    onClose: () {},
                  ),
                  DetailsActionRow(
                    items: [
                      DetailsActionItem(
                        icon: CupertinoIcons.phone_fill,
                        label: 'Звонок',
                        onPressed: () {},
                      ),
                      DetailsActionItem(
                        icon: CupertinoIcons.videocam_fill,
                        label: 'Видео',
                        onPressed: () {},
                      ),
                      DetailsActionItem(
                        icon: CupertinoIcons.bell_slash_fill,
                        label: 'Без звука',
                        active: true,
                        onPressed: () {},
                      ),
                      DetailsActionItem(
                        icon: CupertinoIcons.search,
                        label: 'Поиск',
                        onPressed: () {},
                      ),
                    ],
                  ),
                  DetailsTabs(
                    tabs: const ['Инфо', 'Медиа', 'Файлы', 'Ссылки'],
                    index: tab,
                    onChanged: onTab ?? (_) {},
                  ),
                  const DetailsInfoSection(
                    children: [
                      DetailsInfoRow(
                        icon: CupertinoIcons.person,
                        label: 'Ник',
                        value: '@anna',
                        copyValue: '@anna',
                      ),
                      DetailsInfoRow(
                        icon: CupertinoIcons.link,
                        label: 'Ссылка',
                        value: 'secretly.app/anna',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  setUpAll(() async {
    if (_shots != null) await _loadFonts();
  });

  testWidgets('плитки и вкладки — в стиле островов, обе темы', (t) async {
    var tab = 0;
    await t.pumpWidget(
      StatefulBuilder(
        builder: (ctx, set) =>
            _panel(kDColorsDark, tab: tab, onTab: (i) => set(() => tab = i)),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await _shoot(t, 'details_dark');
    await t.tap(find.text('Файлы'));
    await t.pumpAndSettle();
    expect(tab, 2);

    await t.pumpWidget(_panel(kDColorsLight, tab: 1));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await _shoot(t, 'details_light');
  });

  test('🔴 в правой панели не осталось значков Fluent', () {
    for (final f in Directory('lib/ui/desktop/chat/details')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      expect(
        f.readAsStringSync().contains('FluentIcons.'),
        isFalse,
        reason: f.path,
      );
    }
  });
}
