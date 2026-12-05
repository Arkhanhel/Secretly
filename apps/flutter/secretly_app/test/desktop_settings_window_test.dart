// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/design/tokens.dart';
import 'package:secretly_app/ui/desktop/workspace/settings_workspace.dart';
import 'package:secretly_app/ui/desktop/workspace/workspace_layout.dart';

/// Настройки и профиль — окном по макету «островков» (02.12.2026).
void main() {
  Widget host(Widget child) => MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: DColors(
          colors: kDColorsDark,
          child: Scaffold(body: child),
        ),
      );

  setUp(() {});

  testWidgets('окно по центру, не во всё окно приложения; щелчок мимо закрывает',
      (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var closed = 0;
    await t.pumpWidget(host(SettingsWorkspace(
      onClose: () => closed++,
      windowed: true,
      initialSectionId: 'notifications',
    )));
    await t.pump(const Duration(milliseconds: 300));
    final win = find.byKey(const ValueKey<String>('workspace-window'));
    expect(win, findsOneWidget);
    final size = t.getSize(win);
    expect(size.width, lessThanOrEqualTo(1040));
    expect(size.height, lessThanOrEqualTo(740));
    expect(size.width, greaterThan(860), reason: 'чуть больше макета');
    // Щелчок по затемнению вне окна.
    await t.tapAt(const Offset(20, 20));
    expect(closed, 1);
    // Щелчок внутри окна не закрывает.
    await t.tapAt(t.getCenter(win));
    expect(closed, 1);
  });

  testWidgets('переход к разделу изнутри панели', (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(SettingsWorkspace(onClose: () {}, windowed: true)));
    await t.pump(const Duration(milliseconds: 300));
    final ctx = t.element(find.byKey(const ValueKey<String>('workspace-window')));
    expect(WorkspaceLayout.selectSection(ctx, 'shortcuts'), isTrue);
    await t.pump(const Duration(milliseconds: 400));
    expect(WorkspaceLayout.selectSection(ctx, 'нет-такого'), isFalse);
  });

  testWidgets('без windowed — прежний вид во всё окно', (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(host(SettingsWorkspace(onClose: () {})));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey<String>('workspace-window')), findsNothing);
  });
}
