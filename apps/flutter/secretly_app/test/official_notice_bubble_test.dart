// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Пузырь официального чата: кнопка — пока не исправлено, отметка — после;
// без переполнений в обеих темах и крупным шрифтом.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/official_chat.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/official/official_chat_view.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    OfficialNotice n, {
    VoidCallback? onAction,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('ru'),
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: OfficialNoticeBubble(
                notice: n,
                onAction: onAction ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  const delivery = OfficialNotice(
    id: 'd',
    kind: OfficialNoticeKind.delivery,
    createdAtMs: 1795788000000,
    issues: [
      OfficialDeliveryIssue.notificationsDisabled,
      OfficialDeliveryIssue.batteryRestricted,
    ],
  );

  testWidgets('доставка: пункты, кнопка «Исправить» работает', (tester) async {
    var taps = 0;
    await pump(tester, delivery, onAction: () => taps++);
    expect(find.text('Сообщения и звонки могут приходить с опозданием'),
        findsOneWidget);
    expect(find.textContaining('уведомления выключены'), findsOneWidget);
    await tester.tap(find.text('Исправить'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('исправлено: отметка вместо кнопки', (tester) async {
    await pump(tester, delivery.copyWith(resolvedAtMs: 1795789000000));
    expect(find.text('Исправлено'), findsOneWidget);
    expect(find.text('Исправить'), findsNothing);
  });

  testWidgets('приветствие без кнопки; английский', (tester) async {
    await pump(
      tester,
      const OfficialNotice(
        id: 'welcome',
        kind: OfficialNoticeKind.welcome,
        createdAtMs: 1795788000000,
      ),
      locale: const Locale('en'),
    );
    expect(find.text('This is the official Secretly chat'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('тёмная тема, крупный шрифт, узкий экран — без переполнений',
      (tester) async {
    for (final b in Brightness.values) {
      await pump(
        tester,
        const OfficialNotice(
          id: 'b',
          kind: OfficialNoticeKind.backup,
          createdAtMs: 1795788000000,
        ),
        brightness: b,
        textScale: 1.6,
        size: const Size(320, 640),
        locale: const Locale('de'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Sichern'), findsOneWidget);
    }
  });
}
