// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ДВЕ ЗОНЫ БРОСКА НАД ПЕРЕПИСКОЙ, КАК В TELEGRAM DESKTOP (02.12.2026).
//
// Сверху — «Отправить без сжатия» (окно отправки открывается файлами),
// снизу — «Отправить быстро» (снимки и ролики сжатые, альбомом).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/chat/attachments_drop_zone.dart';
import 'package:secretly_app/ui/desktop/chat/chat_thread_panel.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

Widget _app(Widget home) => DColors(
  colors: kDColorsDark,
  child: MaterialApp(
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

/// Событие `desktop_drop` — так же, как его шлёт система.
Future<void> _dropEvent(WidgetTester t, String method, Object? args) =>
    t.binding.defaultBinaryMessenger.handlePlatformMessage(
      'desktop_drop',
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
      (_) {},
    );

String _title(WidgetTester t) =>
    t.widget<Text>(find.byKey(const ValueKey('send-media-title'))).data!;

void main() {
  final l10n = lookupAppLocalizations(const Locale('ru'));

  test('верхняя половина — без сжатия, нижняя — быстро', () {
    const size = Size(800, 600);
    expect(
      desktopDropChoiceAt(const Offset(400, 10), size),
      DesktopDropChoice.files,
    );
    expect(
      desktopDropChoiceAt(const Offset(400, 299), size),
      DesktopDropChoice.files,
    );
    expect(
      desktopDropChoiceAt(const Offset(400, 300), size),
      DesktopDropChoice.quick,
    );
    expect(
      desktopDropChoiceAt(const Offset(400, 590), size),
      DesktopDropChoice.quick,
    );
  });

  group('лента', () {
    late Directory dir;
    late File png;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('secretly-zones');
      png = File('${dir.path}/снимок.png')
        ..writeAsBytesSync(
          Uint8List.fromList(img.encodePng(img.Image(width: 40, height: 30))),
        );
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Future<void> pumpPanel(WidgetTester t) async {
      t.view.physicalSize = const Size(1400, 1000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        _app(
          Scaffold(
            body: ChatThreadPanel(
              header: const ChatHeader(name: 'Пётр'),
              isDirect: true,
              messages: const [],
              attachmentMaxBytes: 1024 * 1024,
              onSendMedia: (r, {replyToPayloadEventId}) async {},
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 400));
    }

    Future<void> dropOn(WidgetTester t, Key zone) async {
      // Слой появляется по первому событию — до него зон не найти.
      await _dropEvent(t, 'entered', <double>[700, 500]);
      await t.pump();
      final at = t.getCenter(find.byKey(zone));
      await _dropEvent(t, 'updated', <double>[at.dx, at.dy]);
      await t.pump();
      await _dropEvent(t, 'performOperation', [png.path]);
      await t.pump();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pumpAndSettle();
    }

    testWidgets('над лентой видны обе зоны', (t) async {
      await pumpPanel(t);
      await _dropEvent(t, 'entered', <double>[700, 300]);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text(l10n.desktopDropFilesTitle), findsOneWidget);
      expect(find.text(l10n.desktopDropQuickTitle), findsOneWidget);
      await _dropEvent(t, 'exited', <double>[700, 300]);
      await t.pumpAndSettle();
    });

    testWidgets('🔴 «без сжатия» — окно открывается файлами', (t) async {
      await pumpPanel(t);
      await dropOn(t, const ValueKey('drop-zone-files'));
      expect(_title(t), 'Файл');
    });

    testWidgets('«быстро» — снимок уходит снимком', (t) async {
      await pumpPanel(t);
      await dropOn(t, const ValueKey('drop-zone-quick'));
      expect(_title(t), 'Фото');
    });
  });
}
