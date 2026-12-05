// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ФАЙЛЫ ИЗ ПЕРЕПИСКИ — В БУФЕР ОБМЕНА (02.12.2026).
//
// «Копировать изображение» кладёт снимок картинкой, «Копировать файл» —
// файлом под настоящим именем. Наружу уходит копия во временной папке, а не
// файл из кэша, и копии не живут дольше часа.

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/chat/attachment_save.dart';
import 'package:secretly_app/ui/desktop/chat/desktop_media_handoff.dart';
import 'package:secretly_app/ui/desktop/chat/message_context_menu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late File cached;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('handoff');
    cached = File(p.join(root.path, 'blob-1.bin'))
      ..writeAsStringSync('содержимое');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group('копия для буфера и перетаскивания', () {
    test('🔴 настоящее имя, папка выдачи, а не кэш', () async {
      final out = await exportAttachmentsForHandOff([
        (file: cached, name: 'Договор.docx'),
      ], root: root);
      expect(out, hasLength(1));
      expect(p.basename(out.single.path), 'Договор.docx');
      expect(out.single.readAsStringSync(), 'содержимое');
      expect(
        out.single.path.startsWith(attachmentExportDir(root: root).path),
        isTrue,
      );
      expect(cached.existsSync(), isTrue, reason: 'кэш не трогаем');
    });

    test('🔴 имя от собеседника не уводит путь наружу', () async {
      final out = await exportAttachmentsForHandOff([
        (file: cached, name: '../../.ssh/authorized_keys'),
      ], root: root);
      expect(p.basename(out.single.path), 'authorized_keys');
      expect(
        p.dirname(p.dirname(out.single.path)),
        attachmentExportDir(root: root).path,
      );
    });

    test('одинаковые имена в одной выдаче получают «(1)»', () async {
      final out = await exportAttachmentsForHandOff([
        (file: cached, name: 'image.jpg'),
        (file: cached, name: 'IMAGE.jpg'),
        (file: cached, name: 'image.jpg'),
      ], root: root);
      expect([for (final f in out) p.basename(f.path)], [
        'image.jpg',
        'IMAGE (1).jpg',
        'image (2).jpg',
      ]);
    });

    test('разные выдачи — разные папки', () async {
      final a = await exportAttachmentsForHandOff([
        (file: cached, name: 'a.txt'),
      ], root: root, random: Random(1));
      final b = await exportAttachmentsForHandOff([
        (file: cached, name: 'a.txt'),
      ], root: root, random: Random(2));
      expect(p.dirname(a.single.path), isNot(p.dirname(b.single.path)));
      expect(a.single.existsSync() && b.single.existsSync(), isTrue);
    });

    test('🔴 выдачи старше часа стираются, свежие остаются', () async {
      final old = await exportAttachmentsForHandOff([
        (file: cached, name: 'old.txt'),
      ], root: root);
      await pruneAttachmentExports(
        root: root,
        now: DateTime.now().add(const Duration(minutes: 30)),
      );
      expect(old.single.existsSync(), isTrue);
      await pruneAttachmentExports(
        root: root,
        now: DateTime.now().add(const Duration(hours: 2)),
      );
      expect(old.single.existsSync(), isFalse);
      expect(old.single.parent.existsSync(), isFalse);
    });

    test('🔴 уборка при запуске и выходе стирает и выдачи', () async {
      final out = await exportAttachmentsForHandOff([
        (file: cached, name: 'x.txt'),
      ], root: root);
      await clearAttachmentOpenCopies(root: root);
      expect(out.single.existsSync(), isFalse);
      final again = await exportAttachmentsForHandOff([
        (file: cached, name: 'y.txt'),
      ], root: root);
      clearAttachmentOpenCopiesSync(root: root);
      expect(again.single.existsSync(), isFalse);
      expect(attachmentExportDir(root: root).existsSync(), isFalse);
    });

    test('пустая выдача — без папки', () async {
      expect(await exportAttachmentsForHandOff(const [], root: root), isEmpty);
    });
  });

  group('буфер обмена', () {
    final calls = <MethodCall>[];

    setUp(() {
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
    });

    test('«Копировать файл» кладёт пути копий', () async {
      final ok = await DesktopMediaClipboard.copyFiles([cached]);
      expect(ok, isTrue);
      expect(calls.single.method, 'writeFiles');
      expect(calls.single.arguments, [cached.path]);
    });

    test('нечего копировать — буфер не трогаем', () async {
      expect(await DesktopMediaClipboard.copyFiles(const []), isFalse);
      expect(calls, isEmpty);
    });

    test(
      '«Копировать изображение» на Mac отдаёт байты снимка, а не путь',
      () async {
        final ok = await DesktopMediaClipboard.copyImage(
          cached,
          fileName: 'photo.jpg',
        );
        expect(ok, isTrue);
        expect(calls.single.method, 'writeImage');
        expect(calls.single.arguments, isA<Uint8List>());
      },
      skip: !Platform.isMacOS,
    );
  });

  group('меню сообщения', () {
    final l10n = lookupAppLocalizations(const Locale('ru'));

    List<String> labels({VoidCallback? image, VoidCallback? file}) =>
        MessageContextMenu.sections(
              l10n: l10n,
              isSelf: false,
              canEdit: false,
              canDelete: true,
              canPin: true,
              onCopyImage: image,
              onCopyFile: file,
            )
            .expand((s) => s)
            .map((i) => i.label)
            .toList();

    test('у снимка — оба пункта', () {
      final got = labels(image: () {}, file: () {});
      expect(got, contains(l10n.desktopMenuCopyImage));
      expect(got, contains(l10n.desktopMenuCopyFile));
    });

    test('без обработчика пункта нет', () {
      final got = labels(file: () {});
      expect(got, isNot(contains(l10n.desktopMenuCopyImage)));
      expect(got, contains(l10n.desktopMenuCopyFile));
      expect(labels(), isNot(contains(l10n.desktopMenuCopyFile)));
    });
  });

  group('сочетания просмотрщика', () {
    Future<List<DesktopViewerShortcut?>> press(
      WidgetTester tester, {
      required bool isMac,
      required LogicalKeyboardKey modifier,
      required LogicalKeyboardKey key,
    }) async {
      final got = <DesktopViewerShortcut?>[];
      await tester.pumpWidget(
        Focus(
          autofocus: true,
          onKeyEvent: (_, e) {
            if (e is KeyDownEvent && e.logicalKey == key) {
              got.add(desktopViewerShortcut(e, isMac: isMac));
            }
            return KeyEventResult.ignored;
          },
          child: const SizedBox(),
        ),
      );
      await tester.pump();
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(modifier);
      return got;
    }

    testWidgets('⌘C и ⌘S на Mac', (tester) async {
      expect(
        await press(
          tester,
          isMac: true,
          modifier: LogicalKeyboardKey.metaLeft,
          key: LogicalKeyboardKey.keyC,
        ),
        [DesktopViewerShortcut.copy],
      );
      expect(
        await press(
          tester,
          isMac: true,
          modifier: LogicalKeyboardKey.metaLeft,
          key: LogicalKeyboardKey.keyS,
        ),
        [DesktopViewerShortcut.save],
      );
    });

    testWidgets('Ctrl+C на Windows; на Mac Ctrl+C — не копирование', (
      tester,
    ) async {
      expect(
        await press(
          tester,
          isMac: false,
          modifier: LogicalKeyboardKey.controlLeft,
          key: LogicalKeyboardKey.keyC,
        ),
        [DesktopViewerShortcut.copy],
      );
      expect(
        await press(
          tester,
          isMac: true,
          modifier: LogicalKeyboardKey.controlLeft,
          key: LogicalKeyboardKey.keyC,
        ),
        [null],
      );
    });
  });
}
