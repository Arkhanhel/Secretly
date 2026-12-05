// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/app/desktop_selector.dart';
import 'package:secretly_app/ui/desktop/app/desktop_sync_status.dart';
import 'package:secretly_app/ui/desktop/chat/chat_list_footer.dart';
import 'package:secretly_app/ui/desktop/design/tokens.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:secretly_app/transport/relay_client.dart';

/// Догрузка ящика на ПК (01.12.2026, `RelayClient.desktopCatchUp`).
///
/// Прод 30.11, Mac владельца: ~370 писем за ~80 с. Подтверждения шли дважды
/// (сокет + повтор по HTTP), а без сокета разбор ждал HTTP-подтверждения
/// каждого письма. Тесты держат три вещи: лишнее не повторяется, ничего не
/// теряется (каждое письмо подтверждено), телефон ведёт себя как раньше.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var tagN = 0;

  Future<({RelayClient relay, AppDb db, List<String> delivered, List<int> acked})>
      makeRelay({
    required bool catchUp,
    required List<int> pendingSeqs,
    int cursor = 5,
  }) async {
    final tag = 't${tagN++}';
    final db = await AppDb.openForTesting();
    final kp = await Ed25519().newKeyPair();
    final delivered = <String>[];
    final acked = <int>[];
    final client = MockClient((req) async {
      if (req.method == 'GET' && req.url.path.contains('/v1/pending')) {
        return http.Response(
          jsonEncode({
            'items': [
              for (final s in pendingSeqs)
                {'seq': s, 'msg_id': '$tag-m$s', 'ciphertext_b64': 'AA=='},
            ],
          }),
          200,
        );
      }
      if (req.method == 'POST' && req.url.path == '/v1/ack') {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        acked.add((body['seq'] as num).toInt());
        return http.Response('{"ok":true}', 200);
      }
      return http.Response('{}', 200);
    });
    final relay = RelayClient(
      db: db,
      deviceId: 'self-device',
      selfProfileId: 'self-profile',
      deviceKeys: DeviceKeys.create(),
      wsUrl: Uri.parse('ws://example.test/ws'),
      httpBaseUrl: Uri.parse('https://example.test'),
      httpClient: client,
      identityKeyPairOverride: kp,
      onDelivered: ({required msgId, required ciphertextB64}) async {
        delivered.add(msgId);
        return true;
      },
      loadNextSeq: () async => cursor,
      saveNextSeq: (_) async {},
      webSocketConnector: (uri, {pingInterval, connectTimeout}) =>
          throw StateError('no websocket in this test'),
    );
    relay.fastGapSkipEnabled = () => catchUp;
    relay.desktopCatchUp = catchUp;
    try {
      await relay.connect();
    } catch (_) {}
    return (relay: relay, db: db, delivered: delivered, acked: acked);
  }

  Future<void> park(AppDb db, List<int> seqs) async {
    for (final s in seqs) {
      await db.pendingAckUpsert(msgId: 'old-$s', seq: s, nowMs: 1);
    }
  }

  test('ПК: отложенные подтверждения ниже ответа relay снимаются без сети',
      () async {
    final r = await makeRelay(catchUp: true, pendingSeqs: const [5, 6]);
    await park(r.db, const [1, 2, 3, 4]);
    r.acked.clear();

    await r.relay.pumpInbox(force: true);
    await Future<void>.delayed(const Duration(milliseconds: 700));

    // 1–4 relay уже не держит: по HTTP не ушли, из очереди сняты.
    expect(r.acked.where((s) => s < 5), isEmpty);
    expect(await r.db.pendingAckCount(), 0);
    // Новые письма разобраны по порядку и подтверждены — каждое один раз.
    expect(r.delivered.where((m) => m.endsWith('-m5') || m.endsWith('-m6')),
        hasLength(2));
    expect(r.acked..sort(), const [5, 6]);
  });

  test('телефон (признак выключен): всё отложенное уходит по HTTP, как раньше',
      () async {
    final r = await makeRelay(catchUp: false, pendingSeqs: const [5, 6]);
    await park(r.db, const [1, 2, 3, 4]);
    r.acked.clear();

    await r.relay.pumpInbox(force: true);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(r.acked.toSet(), containsAll(const [1, 2, 3, 4, 5, 6]));
  });

  test('ПК без сокета: разбор не ждёт подтверждений, ни одно не потеряно',
      () async {
    final seqs = [for (var s = 5; s < 45; s++) s];
    final r = await makeRelay(catchUp: true, pendingSeqs: seqs);
    r.acked.clear();

    await r.relay.pumpInbox(force: true);
    // Разбор закончен, подтверждения ещё отложены…
    expect(r.delivered, hasLength(seqs.length));
    expect(r.relay.debugNextSeqForTest, 45);
    // …и уходят пачкой чуть позже.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    expect(r.acked.toSet(), seqs.toSet());
    expect(await r.db.pendingAckCount(), 0);
  });

  test('ПК: дыры внутри ответа перешагиваются сразу, по порядку', () async {
    final r = await makeRelay(
      catchUp: true,
      pendingSeqs: const [5, 6, 9, 10, 14],
    );
    await r.relay.pumpInbox(force: true);
    expect(
      r.delivered.map((m) => m.split('-').last),
      const ['m5', 'm6', 'm9', 'm10', 'm14'],
    );
    expect(r.relay.debugNextSeqForTest, 15);
  });

  test('ПК: дыра в письмах из сокета — сразу полный ответ HTTP, без ожидания',
      () async {
    // Сокет принёс 7, а 5 и 6 на relay истекли (как «печатает» за ночь).
    final r = await makeRelay(catchUp: true, pendingSeqs: const [7, 8]);
    r.relay.debugSeedReorderEntryForTest(
      seq: 7,
      msgId: 'ws-m7',
      ciphertextB64: 'AA==',
    );
    final sw = Stopwatch()..start();
    await r.relay.debugDrainForTest();
    // Догрузка по HTTP запускается из разбора без ожидания — дать ей пройти.
    for (var i = 0; i < 50 && r.relay.debugNextSeqForTest < 9; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(r.relay.debugNextSeqForTest, 9);
    expect(sw.elapsedMilliseconds, lessThan(700)); // не «800 мс + WS + HTTP»
    expect(r.delivered.map((m) => m.split('-').last), containsAllInOrder(['m7', 'm8']));
  });

  test('ПК: остаток разбора сообщается и доходит до нуля', () async {
    final seqs = [for (var s = 5; s < 65; s++) s];
    final r = await makeRelay(catchUp: true, pendingSeqs: seqs);
    final reports = <int>[];
    r.relay.onCatchUpProgress = reports.add;
    await r.relay.pumpInbox(force: true);
    expect(reports, isNotEmpty);
    expect(reports.last, 0);
    // Не на каждое письмо: не чаще раза в 250 мс (+ ноль в конце).
    expect(reports.length, lessThan(seqs.length ~/ 2));
  });

  group('перерисовка ПК во время догрузки', () {
    test('поток тиков: не чаще раза в секунду, но и не замирает', () async {
      final changed = StreamController<void>.broadcast();
      final hub = DesktopSelectorHub(
        changed: changed.stream,
        debounce: const Duration(milliseconds: 150),
      )..start();
      hub.burstThrottle = const Duration(seconds: 1);
      // 2,2 с тиков каждые 50 мс — как при разборе сотен писем.
      for (var i = 0; i < 44; i++) {
        changed.add(null);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(hub.refreshesRun, inInclusiveRange(2, 3));
      // Догрузка кончилась — один догоняющий проход сразу.
      final before = hub.refreshesRun;
      hub.burstThrottle = null;
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(hub.refreshesRun, before + 1);
      hub.dispose();
      await changed.close();
    });
  });

  group('плашка в подвале списка', () {
    Widget host(Widget child) => MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DColors(
        colors: kDColorsDark,
        child: Scaffold(body: SizedBox(width: 320, child: child)),
      ),
    );

    testWidgets('идёт догрузка — «Загрузка сообщений · N», потом снова «Синхронизировано»',
        (t) async {
      final sync = DesktopSyncStatusController.fromRelay(
        changes: const Stream<bool>.empty(),
        online: true,
      );
      final backlog = ValueNotifier<int>(312);
      await t.pumpWidget(
        host(ChatListFooter(sync: sync, catchUp: backlog)),
      );
      expect(find.text('Загрузка сообщений · 312'), findsOneWidget);
      backlog.value = 0;
      await t.pump();
      expect(find.textContaining('Загрузка сообщений'), findsNothing);
      sync.dispose();
      backlog.dispose();
      await t.pumpWidget(const SizedBox());
    });
  });

  group('контроллер включает догрузку только на компьютере', () {
    Future<RelayClient> seeded(TargetPlatform platform) async {
      debugDefaultTargetPlatformOverride = platform;
      final r = await makeRelay(catchUp: false, pendingSeqs: const []);
      AppController().seedRelayRuntimeForTesting(relay: r.relay);
      return r.relay;
    }

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final p in const [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test('$p — включена', () async {
        final relay = await seeded(p);
        expect(relay.desktopCatchUp, isTrue);
        expect(relay.fastGapSkipEnabled?.call(), isTrue);
      });
    }

    for (final p in const [TargetPlatform.android, TargetPlatform.iOS]) {
      test('$p — как раньше (под долей сервера)', () async {
        final relay = await seeded(p);
        expect(relay.desktopCatchUp, isFalse);
        // Доли с сервера нет — быстрый перешаг выключен, как до правки.
        expect(relay.fastGapSkipEnabled?.call(), isFalse);
      });
    }
  });
}
