// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ПРОСМОТР ФОТО И ВИДЕО НА КОМПЬЮТЕРЕ: КЛАВИШИ И КНОПКИ (02.12.2026).
//
// ⌘C / Ctrl+C копирует, ⌘S / Ctrl+S сохраняет; «Переслать» и «Открыть в
// программе» — прямо в просмотре, как в Telegram Desktop.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ui/desktop/chat/desktop_photo_viewer.dart';
import 'package:secretly_app/ui/desktop/chat/desktop_video_viewer.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

Widget _app(Widget child) => DColors(
  colors: kDColorsDark,
  child: MaterialApp(
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

Future<void> _primaryShortcut(WidgetTester t, LogicalKeyboardKey key) async {
  final modifier = Platform.isMacOS
      ? LogicalKeyboardKey.metaLeft
      : LogicalKeyboardKey.controlLeft;
  await t.sendKeyDownEvent(modifier);
  await t.sendKeyEvent(key);
  await t.sendKeyUpEvent(modifier);
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('ru'));

  group('видео', () {
    late Directory dir;
    late File video;
    final calls = <MethodCall>[];

    setUp(() {
      dir = Directory.systemTemp.createTempSync('viewer-video');
      video = File(p.join(dir.path, 'blob-7.bin'))..writeAsBytesSync([1, 2]);
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('pasteboard'), (
            call,
          ) async {
            calls.add(call);
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('pasteboard'), null);
      dir.deleteSync(recursive: true);
    });

    testWidgets('кнопки «Переслать» и «Открыть в программе»', (t) async {
      var forwarded = 0;
      await t.pumpWidget(
        _app(
          DesktopVideoViewer(
            file: video,
            filename: 'Отпуск.mp4',
            onForward: () => forwarded++,
          ),
        ),
      );
      await t.pump();
      expect(
        find.byKey(const ValueKey('video-viewer-open-external')),
        findsOneWidget,
      );
      await t.tap(find.byKey(const ValueKey('video-viewer-forward')));
      await t.pump();
      expect(forwarded, 1);
    });

    testWidgets('без пересылки — кнопки нет', (t) async {
      await t.pumpWidget(_app(DesktopVideoViewer(file: video)));
      await t.pump();
      expect(find.byKey(const ValueKey('video-viewer-forward')), findsNothing);
    });

    testWidgets('🔴 ⌘C / Ctrl+C — ролик в буфер файлом под настоящим именем', (
      t,
    ) async {
      await t.pumpWidget(
        _app(DesktopVideoViewer(file: video, filename: 'Отпуск.mp4')),
      );
      await t.pump();
      await _primaryShortcut(t, LogicalKeyboardKey.keyC);
      // Копия пишется настоящим вводом-выводом: дать ему пройти по шагам.
      // До 5 с, а не 0,4: под нагрузкой полного прогона запись не успевала
      // (05.12.2026); цикл выходит сразу, как только вызов пришёл.
      for (var i = 0; i < 250 && calls.isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump();
      }
      await t.pump();
      expect(calls.single.method, 'writeFiles');
      final paths = (calls.single.arguments as List).cast<String>();
      expect(p.basename(paths.single), 'Отпуск.mp4');
      expect(paths.single, isNot(video.path), reason: 'не путь к кэшу');
      addTearDown(() => File(paths.single).parent.deleteSync(recursive: true));
      expect(find.text(l10n.desktopFilesCopied(1)), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
    });
  });

  group('фото', () {
    DesktopPhotoItem item() => DesktopPhotoItem(
      messageId: 'm1',
      attachment: AttachmentEventV1(
        eventId: 'e1',
        blobId: 'blob-1',
        fileKeyB64: '',
        sizeBytes: 1,
        mime: 'image/jpeg',
        filename: 'снимок.jpg',
      ),
      authorName: 'Пётр',
      timeLabel: '12:00',
    );

    testWidgets('кнопки «Переслать» и «Открыть в программе»', (t) async {
      DesktopPhotoItem? forwarded;
      await t.pumpWidget(
        _app(
          DesktopPhotoViewer(
            controller: AppController(),
            items: [item()],
            initialIndex: 0,
            onForward: (i) => forwarded = i,
          ),
        ),
      );
      await t.pump();
      expect(
        find.byKey(const ValueKey('photo-viewer-open-external')),
        findsOneWidget,
      );
      await t.tap(find.byKey(const ValueKey('photo-viewer-forward')));
      await t.pump();
      expect(forwarded?.messageId, 'm1');
    });

    testWidgets('⌘C / Ctrl+C в просмотре — копирование снимка', (t) async {
      await t.pumpWidget(
        _app(
          DesktopPhotoViewer(
            controller: AppController(),
            items: [item()],
            initialIndex: 0,
          ),
        ),
      );
      await t.pump();
      await t.pump();
      await _primaryShortcut(t, LogicalKeyboardKey.keyC);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await t.pump();
      // Файла в тесте нет — сочетание дошло до копирования, и оно честно
      // сказало, что копировать нечего.
      expect(find.text(l10n.desktopChatsFileUnavailable), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
    });
  });
}
