// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ПК: СПОЙЛЕР И ОДНОРАЗОВОЕ — КАК НА ТЕЛЕФОНЕ (01.12.2026, C5).
//
// До этого ПК рисовал одноразовое и спойлер ОТКРЫТО, с миниатюрой, — так
// приходили даже свои одноразовые с телефона (зеркало на свои устройства).
//
//   · одноразовое — плашка вместо снимка; отправитель открыть не может;
//   · в альбом одноразовое не склеивается;
//   · спойлер — снимок под размытием до нажатия;
//   · ПК не качает одноразовое заранее, не рисует миниатюру, не даёт
//     сохранить, переслать и листать его среди соседних снимков.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ui/chat/media_spoiler_once.dart';
import 'dart:ui' as ui;

import 'package:secretly_app/app/pending_attachment_upload.dart';
import 'package:secretly_app/ui/desktop/app/desktop_media_send.dart';
import 'package:secretly_app/ui/desktop/chat/media_albums.dart';
import 'package:secretly_app/ui/desktop/chat/outgoing_media.dart';
import 'package:secretly_app/ui/desktop/chat/send_media_dialog.dart';
import 'package:secretly_app/ui/desktop/chat/message_bubble.dart';
import 'package:secretly_app/ui/desktop/chat/message_media.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('ru'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: DColors(
    colors: kDColorsDark,
    child: Scaffold(body: SizedBox(width: 760, child: child)),
  ),
);

final _once = AttachmentEventV1(
  eventId: 'p1',
  blobId: 'b1',
  fileKeyB64: 'k',
  sizeBytes: 10,
  mime: 'image/jpeg',
  viewOnce: true,
);

MessageData _photo({
  bool isSelf = false,
  bool viewOnce = false,
  bool spoiler = false,
}) => MessageData(
  id: 'e1',
  payloadId: 'p1',
  authorName: 'Анна',
  text: '',
  time: '12:00',
  isSelf: isSelf,
  attachment: MessageAttachment(
    kind: MessageAttachmentKind.image,
    blobId: 'b1',
    payloadEventId: 'p1',
    width: 800,
    height: 600,
    viewOnce: viewOnce,
    spoiler: spoiler,
    source: viewOnce ? _once : null,
  ),
);

String _read(String p) => File(p).readAsStringSync();

void main() {
  setUp(ViewOnceStore.debugReset);

  testWidgets('🔴 одноразовое — плашка, а не снимок; открывает получатель', (
    t,
  ) async {
    MessageData? opened;
    await t.pumpWidget(
      _host(
        MessageBubble(
          message: _photo(viewOnce: true),
          onOpenViewOnce: (m) => opened = m,
        ),
      ),
    );
    await t.pump();
    expect(find.byType(ViewOnceTile), findsOneWidget);
    expect(find.byType(DesktopMediaTile), findsNothing);
    expect(find.text('Одноразовое фото'), findsOneWidget);
    await t.tap(find.byType(ViewOnceTile));
    expect(opened?.id, 'e1');
  });

  testWidgets('🔴 своё одноразовое отправитель открыть не может', (t) async {
    var opened = 0;
    await t.pumpWidget(
      _host(
        MessageBubble(
          message: _photo(viewOnce: true, isSelf: true),
          onOpenViewOnce: (_) => opened++,
        ),
      ),
    );
    await t.pump();
    expect(find.text('Откроется один раз'), findsOneWidget);
    await t.tap(find.byType(ViewOnceTile));
    expect(opened, 0);
  });

  testWidgets('спойлер — снимок под обложкой', (t) async {
    await t.pumpWidget(_host(MessageBubble(message: _photo(spoiler: true))));
    await t.pump();
    expect(find.byType(MediaSpoilerCover), findsOneWidget);
    expect(find.byType(DesktopMediaTile), findsOneWidget);
  });

  test('одноразовое в альбом не склеивается', () {
    expect(albumShelfOf(_photo(viewOnce: true)), isNull);
    expect(albumShelfOf(_photo()), AlbumShelf.visual);
  });

  test('🔴 одноразовое не качается заранее, без миниатюры и подписи', () {
    final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
    expect(chats, contains('!viewOnce && desktopAutoDownloads('));
    expect(chats, contains('thumbnail: viewOnce ? null :'));
    expect(chats, contains("text: viewOnce ? '' :"));
    // Не листается среди соседних снимков.
    expect(chats, contains('if (a.viewOnce) continue;'));
    // Просмотр — общий с телефоном, окно закрыто от записи экрана.
    expect(chats, contains('openViewOnceMedia('));
    expect(chats, contains('ScreenPrivacy.apply(enabled: true)'));
  });

  test('🔴 одноразовое не сохраняется и не пересылается из меню', () {
    final panel = _read('lib/ui/desktop/chat/chat_thread_panel.dart');
    expect(panel, contains('!m.attachment!.viewOnce &&'));
    expect(panel, contains('(m.attachment?.viewOnce ?? false))'));
  });

  group('отправка с ПК', () {
    OutgoingFile photo(String n) =>
        OutgoingFile(path: '/nonexistent/$n', name: n, sizeBytes: 1000)
          ..size = const ui.Size(1600, 900)
          ..previewPath = '/nonexistent/$n'
          ..prepared = true;

    Future<(List<PendingAttachmentBatchUpload>, List<String>)> send(
      SendMediaResult r,
    ) async {
      final batches = <PendingAttachmentBatchUpload>[];
      final texts = <String>[];
      await enqueueDesktopMediaSend(
        enqueue: batches.add,
        result: r,
        convoId: 'C',
        peerProfileId: 'PEER',
        sendText: (t, _) async => texts.add(t),
      );
      return (batches, texts);
    }

    test('спойлер, без звука, подпись над — признаки уходят с файлами', () async {
      final (batches, texts) = await send(
        SendMediaResult(
          files: [photo('a.jpg'), photo('b.jpg')],
          sendAsFiles: false,
          grouped: true,
          caption: 'море',
          spoiler: true,
          silent: true,
          captionAbove: true,
        ),
      );
      expect(texts, isEmpty);
      expect(batches, hasLength(1));
      final items = batches.single.items;
      expect(items.every((i) => i.flags.spoiler && i.flags.silent), isTrue);
      expect(items.first.flags.captionAbove, isTrue);
      expect(items.first.caption, 'море');
    });

    test('🔴 одноразовое — по одному, без подписи (она отдельно перед ним)',
        () async {
      final (batches, texts) = await send(
        SendMediaResult(
          files: [photo('a.jpg'), photo('b.jpg')],
          sendAsFiles: false,
          grouped: true,
          caption: 'только тебе',
          viewOnce: true,
        ),
      );
      expect(texts, ['только тебе']);
      expect(batches, hasLength(2));
      for (final b in batches) {
        expect(b.items.single.flags.viewOnce, isTrue);
        expect(b.items.single.caption, isEmpty);
        expect(b.items.single.mediaGroupId, isNull);
      }
    });

    test('«как файлы» — без спойлера и одноразового', () async {
      final (batches, _) = await send(
        SendMediaResult(
          files: [photo('a.jpg')],
          sendAsFiles: true,
          grouped: true,
          caption: '',
          spoiler: false,
          viewOnce: false,
        ),
      );
      expect(batches.single.items.single.flags.viewOnce, isFalse);
      expect(batches.single.items.single.flags.spoiler, isFalse);
    });

    test('очередь пачек передаёт признаки в отправку', () {
      final c = _read('lib/app/app_controller.dart');
      final i = c.indexOf('Future<void> _runPendingAttachmentBatchUpload(');
      expect(
        'flags: batch.items.first.flags,'
            .allMatches(c.substring(i, i + 9000))
            .length,
        2,
      );
    });
  });
}
