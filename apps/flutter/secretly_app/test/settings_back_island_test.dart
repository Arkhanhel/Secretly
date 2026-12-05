// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/home/home_islands.dart';
import 'package:secretly_app/ui/home/home_shell_scope.dart';
import 'package:secretly_app/ui/settings_apple_root.dart';

/// 29.11.2026, владелец: «на странице настроек — кнопка "Назад" отдельным
/// островком вверху слева от поиска, иначе сложно выйти».
void main() {
  Widget host({required HomeTab tab, required ValueChanged<HomeTab> select}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeShellScope(
          tab: tab,
          select: select,
          islands: HomeIslandsController(),
          child: AppleSettingsRoot(
            title: 'Settings',
            groups: const [],
            profileName: 'Me',
            avatarPath: null,
            onOpenProfile: () {},
            onOpenQr: () {},
            footer: const SizedBox.shrink(),
          ),
        ),
      );

  testWidgets('«Назад» из раздела настроек — в Чаты', (tester) async {
    HomeTab? selected;
    await tester.pumpWidget(host(tab: HomeTab.profile, select: (t) => selected = t));
    await tester.pumpAndSettle();
    final back = find.bySemanticsLabel('Back');
    expect(back, findsOneWidget);
    // Слева от поиска, в одной строке.
    final searchY = tester.getCenter(find.byType(AppleSearchField)).dy;
    expect(tester.getCenter(back).dy, closeTo(searchY, 1));
    expect(tester.getCenter(back).dx, lessThan(tester.getTopLeft(find.byType(AppleSearchField)).dx));
    await tester.tap(back);
    await tester.pump();
    expect(selected, HomeTab.chats);
  });

  testWidgets('в самих Чатах кнопки нет', (tester) async {
    await tester.pumpWidget(host(tab: HomeTab.chats, select: (_) {}));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Back'), findsNothing);
  });
}
