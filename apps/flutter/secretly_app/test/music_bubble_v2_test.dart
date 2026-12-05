// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Пузырь песни как у Telegram (04.12.2026): обложка из файла, ход отправки
// кольцом на обложке с «×», без текста хода внизу; размер пузыря прежний.
// Серые цвета индикаторов. `SECRETLY_SHOTS=папка` — настоящие снимки.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/entitlements/cosmetic_catalog.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/main.dart' show buildSecretlyThemeForTest;
import 'package:secretly_app/media/music_tags.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/ui/chat/music_bubble.dart';
import 'package:secretly_app/ui/chat_screen.dart' show attachmentBubbleForTest;
import 'package:secretly_app/ui/theme_presets.dart';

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

/// Обложка 8×8: градиент, настоящий PNG.
Future<Uint8List> _cover(WidgetTester t) async {
  late Uint8List out;
  await t.runAsync(() async {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, 64, 64),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(64, 64),
          const [Color(0xFFFF7A45), Color(0xFF7C3AED)],
        ),
    );
    final img = await rec.endRecording().toImage(64, 64);
    final b = await img.toByteData(format: ui.ImageByteFormat.png);
    out = b!.buffer.asUint8List();
  });
  return out;
}

AttachmentEventV1 _att(String id) => AttachmentEventV1(
  eventId: id,
  blobId: 'blob-$id',
  fileKeyB64: 'AAAA',
  sizeBytes: 9600000,
  mime: 'audio/mpeg',
);

Widget _app(List<Widget> bubbles) {
  final preset = resolveAppThemePreset(AppController.kDefaultAppThemePresetId);
  final theme = buildSecretlyThemeForTest(
    Brightness.dark,
    appPreset: preset,
    bubblePreset: resolveChatBubbleStylePreset(
      AppController.kDefaultBubbleStylePresetId,
    ),
    nicknamePreset: resolveNicknameStylePreset('accent'),
    indicatorPreset: resolveIndicatorColorPreset('theme'),
  );
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ru'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme.copyWith(
      textTheme: theme.textTheme.apply(fontFamily: 'Inter'),
    ),
    builder: (context, child) => RepaintBoundary(key: _shotKey, child: child),
    home: Scaffold(
      backgroundColor: preset.darkBgMid,
      body: SafeArea(
        child: Column(
          children: [
            for (final b in bubbles)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: b,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUp(MusicArtworkReader.resetForTest);
  tearDown(() => MusicArtworkReader.readOverride = null);

  test('обложка читается один раз и лежит в памяти', () async {
    var calls = 0;
    MusicArtworkReader.readOverride = (_) async {
      calls++;
      return Uint8List.fromList([1, 2, 3]);
    };
    expect(MusicArtworkReader.isKnown('/a.mp3'), isFalse);
    final r = await Future.wait([
      MusicArtworkReader.read('/a.mp3'),
      MusicArtworkReader.read('/a.mp3'),
    ]);
    expect(r[0], [1, 2, 3]);
    expect(identical(r[0], r[1]), isTrue);
    await MusicArtworkReader.read('/a.mp3');
    expect(calls, 1);
    expect(MusicArtworkReader.cached('/a.mp3'), [1, 2, 3]);
  });

  test('ушедшая песня берёт обложку заготовки по номеру сообщения', () async {
    MusicArtworkReader.readOverride = (_) async => Uint8List.fromList([9]);
    await MusicArtworkReader.read('/send.mp3');
    musicArtworkPathByEventId['ev1'] = '/send.mp3';
    expect(cachedMusicArtwork(blobId: 'nope', payloadEventId: 'ev1'), [9]);
    musicArtworkByBlobId['b1'] = Uint8List.fromList([7]);
    expect(cachedMusicArtwork(blobId: 'b1', payloadEventId: 'ev1'), [7]);
    musicArtworkByBlobId.remove('b1');
    musicArtworkPathByEventId.remove('ev1');
  });

  testWidgets('отправка: кольцо и «×» на обложке, внизу нет хода', (t) async {
    await t.runAsync(_loadFonts);
    final art = await _cover(t);
    await t.pumpWidget(
      _app([
        attachmentBubbleForTest(
          attachment: _att('m1'),
          isMe: true,
          duration: const Duration(minutes: 4, seconds: 52),
          musicTitle: 'In the Fire and After the Rain',
          musicArtist: 'pilot979797',
          localState: 'pending',
          uploadProgress: 0.42,
          musicArtwork: art,
        ),
        attachmentBubbleForTest(
          attachment: _att('m2'),
          isMe: true,
          duration: const Duration(minutes: 4, seconds: 52),
          musicTitle: 'In the Fire and After the Rain',
          musicArtist: 'pilot979797',
          musicArtwork: art,
        ),
        attachmentBubbleForTest(
          attachment: _att('m3'),
          isMe: true,
          duration: const Duration(minutes: 3, seconds: 8),
          musicTitle: 'Без обложки',
          musicArtist: 'Исполнитель',
          localState: 'pending',
          uploadProgress: 0.7,
        ),
      ]),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    expect(find.byType(MusicCoverButton), findsNWidgets(3));
    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
    expect(find.byKey(const ValueKey('music-cover-art')), findsNWidgets(2));
    // Ни процентов, ни скорости внизу пузыря.
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('/с'), findsNothing);
    // Размер пузыря прежний (владелец 04.12: «не меняй размер пузырю»).
    for (var i = 0; i < 3; i++) {
      expect(t.getSize(find.byType(MusicCoverButton).at(i)), const Size(42, 42));
    }
    final bubbles = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_AttachmentBubble',
    );
    // Высоты прежнего пузыря (замер 04.12 с kMusicBubbleV2 = false):
    // «уходит» 80, «ушло» 78 — новый вид их не меняет.
    expect(
      [for (var i = 0; i < 3; i++) t.getSize(bubbles.at(i)).height],
      [80.0, 78.0, 80.0],
    );
    // Название сверху, исполнитель ниже.
    final title = t.getTopLeft(find.text('In the Fire and After the Rain').first);
    final artist = t.getTopLeft(find.text('pilot979797').first);
    expect(artist.dy, greaterThan(title.dy));
    final dir = _shots;
    if (dir != null && dir.isNotEmpty) {
      await t.runAsync(() async {
        final b =
            _shotKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/music_bubble_v2.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });

  test('серые цвета индикаторов: есть, id не повторяются', () {
    final ids = kIndicatorColorPresets.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final id in ['silver', 'light_grey', 'grey', 'steel', 'dark_grey']) {
      expect(isValidIndicatorColorPresetId(id), isTrue, reason: id);
      // Новые цвета — как остальные не-базовые (за флагом монетизации).
      expect(kFreeIndicatorColorIds.contains(id), isFalse);
    }
    // Неизвестный id (старая сборка) — «По теме».
    expect(resolveIndicatorColorPreset('nope').id, 'theme');
  });

  test('🔴 сторож: пузырь песни нового вида включён', () {
    expect(kMusicBubbleV2, isTrue);
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, isNot(contains('maxLines: kMusicBubbleV2 ? 2 : 1')));
    expect(chat, contains('if (!musicUploading &&'));
    expect(chat, contains('if (!ringMusic) ...['));
  });
}
