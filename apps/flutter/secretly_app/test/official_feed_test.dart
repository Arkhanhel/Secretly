// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Официальный чат, этап 2: посты из админ-панели, подпись, отбор на
// устройстве, хранилище.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/official_chat.dart';
import 'package:secretly_app/app/official_chat_store.dart';
import 'package:secretly_app/app/official_feed.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/official_feed_client.dart';
import 'package:secretly_app/ui/official/official_post_bubble.dart';
import 'package:shared_preferences/shared_preferences.dart';

String post(
  String id, {
  String kind = 'news',
  int at = 1000,
  bool pin = false,
  Map<String, Object?>? audience,
  List<Object?>? buttons,
  String priority = 'normal',
  int expires = 0,
}) => jsonEncode({
  'v': 1,
  'id': id,
  'kind': kind,
  'priority': priority,
  'published_at_ms': at,
  'expires_at_ms': expires,
  'pin': pin,
  'content': {
    'ru': {'title': 'Заголовок $id', 'body': 'Текст'},
    'uk': {'title': 'Заголовок uk $id'},
    'en': {'title': 'Title $id'},
  },
  'audience': ?audience,
  'buttons': ?buttons,
});

void main() {
  late SimpleKeyPair keyPair;
  late String pubB64;
  final ed = Ed25519();

  Future<String> sign(String raw) async {
    final sig = await ed.sign(utf8.encode(raw), keyPair: keyPair);
    return base64Encode(sig.bytes);
  }

  setUpAll(() async {
    keyPair = await ed.newKeyPairFromSeed(List<int>.filled(32, 5));
    pubB64 = base64Encode((await keyPair.extractPublicKey()).bytes);
  });

  group('разбор и подпись', () {
    test('верная подпись проходит, чужая и изменённая — нет', () async {
      final raw = post('a');
      final sig = await sign(raw);
      expect(await verifyOfficialRaw(raw: raw, sigB64: sig, keys: [pubB64]), isTrue);
      expect(
        await verifyOfficialRaw(raw: '$raw ', sigB64: sig, keys: [pubB64]),
        isFalse,
      );
      final other = await ed.newKeyPairFromSeed(List<int>.filled(32, 6));
      final otherSig = base64Encode(
        (await ed.sign(utf8.encode(raw), keyPair: other)).bytes,
      );
      expect(
        await verifyOfficialRaw(raw: raw, sigB64: otherSig, keys: [pubB64]),
        isFalse,
      );
      expect(await verifyOfficialRaw(raw: raw, sigB64: sig, keys: []), isFalse);
    });

    test('язык: точный, без региона, английский', () {
      final p = parseOfficialRaw(post('x')) as OfficialPost;
      expect(p.text('ru').title, 'Заголовок x');
      expect(p.text('uk_UA').title, 'Заголовок uk x');
      expect(p.text('de').title, 'Title x');
    });

    test('кнопки: только наш сайт, магазины и известные экраны', () {
      final p = parseOfficialRaw(
        post(
          'b',
          buttons: [
            {'labels': {'ru': 'Сайт'}, 'action': 'url', 'target': 'https://secretlyapp.com/x'},
            {'labels': {'ru': 'Фишинг'}, 'action': 'url', 'target': 'https://evil.com'},
            {'labels': {'ru': 'Ещё'}, 'action': 'deeplink', 'target': 'backup'},
          ],
        ),
      ) as OfficialPost;
      // Из первых двух осталась одна безопасная; третья — за пределом двух.
      expect(p.buttons.map((b) => b.target), ['https://secretlyapp.com/x']);
      expect(
        const OfficialButton(labels: {'ru': 'x'}, action: 'url', target: 'http://secretlyapp.com').isSafe,
        isFalse,
        reason: 'только https',
      );
      expect(
        const OfficialButton(labels: {'ru': 'x'}, action: 'deeplink', target: 'wipe').isSafe,
        isFalse,
      );
    });

    test('надгробие и неизвестная версия', () {
      expect(parseOfficialRaw('{"v":1,"retract":"a"}'), isA<OfficialRetract>());
      expect(parseOfficialRaw(post('a').replaceFirst('"v":1', '"v":2')), isNull);
      expect(parseOfficialRaw('мусор'), isNull);
    });

    test('аудитория: платформа, сборка, язык, срок, доля', () {
      const dev = OfficialDevice(
        platform: 'ios',
        build: 772,
        localeTag: 'ru',
        profileId: 'P1',
      );
      OfficialPost p(Map<String, Object?> a, {int expires = 0}) =>
          parseOfficialRaw(post('a', audience: a, expires: expires)) as OfficialPost;
      expect(officialPostVisible(p({'platforms': ['android']}), dev, nowMs: 1), isFalse);
      expect(officialPostVisible(p({'platforms': ['ios']}), dev, nowMs: 1), isTrue);
      expect(officialPostVisible(p({'min_build': 800}), dev, nowMs: 1), isFalse);
      expect(officialPostVisible(p({'max_build': 700}), dev, nowMs: 1), isFalse);
      expect(officialPostVisible(p({'locales': ['en']}), dev, nowMs: 1), isFalse);
      expect(officialPostVisible(p({}, expires: 5), dev, nowMs: 6), isFalse);
      expect(officialPostVisible(p({'rollout_pct': 0}), dev, nowMs: 1), isFalse);
      expect(officialPostVisible(p({'rollout_pct': 100}), dev, nowMs: 1), isTrue);
      // Доля стабильна и расширяется без выключения попавших.
      final b = officialRolloutBucket('a', 'P1');
      expect(officialRolloutBucket('a', 'P1'), b);
      expect(officialPostVisible(p({'rollout_pct': b + 1}), dev, nowMs: 1), isTrue);
    });
  });

  test('пост из админ-панели (образец) проходит проверку и разбор', () async {
    // Собран и подписан `apps/admin/lib/official_compose.dart` (27.11.2026).
    const raw = '{"v":1,"id":"2026-12-01-news-ab12","kind":"news","priority":"normal","published_at_ms":1000,"expires_at_ms":0,"pin":false,"key_id":"ed1","audience":{"platforms":[],"min_build":0,"max_build":0,"locales":[],"rollout_pct":100},"content":{"ru":{"title":"Новое","body":"Текст\\n\\nВторой абзац"},"uk":{"title":"Нове","body":""},"en":{"title":"New","body":""}},"buttons":[{"labels":{"ru":"Подробнее","uk":"Детальніше","en":"More"},"action":"url","target":"https://secretlyapp.com/x"}]}';
    const sig = 'jUAxRwCmzWz7Kht2rHIWrbau/6/pkJjlVec02mI+dPovhlARyzuyXbG85ZMX2yTtHCLjTu8/s3hnGlDxfCG2BA==';
    const pub = 'T391fx4riqyVMlT4e9LLpxDwx0XMWvh2b7WWWLSZSws=';
    expect(await verifyOfficialRaw(raw: raw, sigB64: sig, keys: [pub]), isTrue);
    final p = parseOfficialRaw(raw) as OfficialPost;
    expect(p.text('ru').body, 'Текст\n\nВторой абзац');
    expect(p.buttons.single.target, 'https://secretlyapp.com/x');
  });

  group('хранилище', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('ключа в сборке нет — лента не запрашивается', () async {
      final db = await AppDb.openForTesting();
      addTearDown(db.close);
      var calls = 0;
      final s = OfficialChatStore(
        db: () => db,
        profileKey: () => 'P1',
        conditions: () async => const OfficialConditions(),
        feedKeys: const [],
        fetchFeed: (_) async {
          calls++;
          return (posts: <OfficialFeedRow>[], lastSeq: 0);
        },
      );
      await s.refresh(forceFeed: true);
      expect(s.feedEnabled, isFalse);
      expect(calls, 0);
    });

    test('только подписанное, снятое исчезает, старое прочитано, скрытое не считается',
        () async {
      final dir = await Directory.systemTemp.createTemp('official_feed');
      addTearDown(() => dir.delete(recursive: true));
      final db = await AppDb.openForTesting(path: '${dir.path}/f.db');
      addTearDown(db.close);
      var now = 10000;
      final rows = <OfficialFeedRow>[
        (seq: 1, raw: post('old', at: 100), sig: await sign(post('old', at: 100))),
        (seq: 2, raw: post('fresh', at: 20000, kind: 'promo'), sig: await sign(post('fresh', at: 20000, kind: 'promo'))),
        (seq: 3, raw: post('forged', at: 20000), sig: await sign(post('другое'))),
        (seq: 4, raw: post('gone', at: 20000), sig: await sign(post('gone', at: 20000))),
        (seq: 5, raw: '{"v":1,"retract":"gone"}', sig: await sign('{"v":1,"retract":"gone"}')),
        (seq: 6, raw: post('alarm', at: 20001, kind: 'security'), sig: await sign(post('alarm', at: 20001, kind: 'security'))),
      ];
      final s = OfficialChatStore(
        db: () => db,
        profileKey: () => 'P1',
        conditions: () async => const OfficialConditions(),
        feedKeys: [pubB64],
        nowMs: () => now,
        device: () => const OfficialDevice(
          platform: 'ios',
          build: 772,
          localeTag: 'ru',
          profileId: 'P1',
        ),
        fetchFeed: (after) async => (
          posts: [for (final r in rows) if (r.seq > after) r],
          lastSeq: 6,
        ),
      );
      await s.refresh(forceFeed: true);
      final ids = s.posts.value.map((p) => p.id).toList();
      expect(ids, ['old', 'fresh', 'alarm']);
      expect(s.posts.value.first.isRead, isTrue, reason: 'до появления чата');
      // welcome + fresh + alarm непрочитаны; alarm — безопасность.
      expect(s.summary.unread, 3);
      expect(s.summary.importantUnread, isTrue);
      expect(s.summary.lastPost?.id, 'alarm');

      await s.setCategoryHidden(OfficialCategory.promo, true);
      expect(s.summary.unread, 2);
      await s.setCategoryHidden(OfficialCategory.security, true);
      expect(s.hidden.value.contains(OfficialCategory.security), isFalse);

      await s.markAllRead();
      expect(s.summary.unread, 0);

      // Повторная сверка не дублирует и не воскрешает непрочитанное.
      now += 20 * 60 * 1000;
      await s.refresh();
      expect(s.posts.value.length, 3);
      expect(s.summary.unread, 0);
      expect((await db.officialFeedAll()).length, 5, reason: 'подделка не записана');
    });
  });

  testWidgets('пузырь поста: метка, заголовок, кнопка', (tester) async {
    final p = parseOfficialRaw(
      post(
        'g',
        kind: 'giveaway',
        pin: true,
        buttons: [
          {'labels': {'ru': 'Правила', 'en': 'Rules'}, 'action': 'url', 'target': 'https://secretlyapp.com/r'},
        ],
      ),
    ) as OfficialPost;
    OfficialButton? pressed;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: OfficialPostBubble(
              post: p,
              loadImage: (_) async => null,
              onButton: (b) => pressed = b,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('РОЗЫГРЫШ'), findsOneWidget);
    expect(find.text('Заголовок g'), findsOneWidget);
    await tester.tap(find.text('Правила'));
    expect(pressed?.target, 'https://secretlyapp.com/r');
    expect(tester.takeException(), isNull);
  });
}
