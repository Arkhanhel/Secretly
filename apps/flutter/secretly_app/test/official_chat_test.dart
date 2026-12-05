// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Официальный чат «Secretly», этап 1 (27.11.2026): сообщения собирает
// устройство; нельзя удалить и написать; красная рамка ушла в чат.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/official_chat.dart';
import 'package:secretly_app/app/official_chat_store.dart';
import 'package:secretly_app/reliability/delivery_reliability_service.dart';
import 'package:secretly_app/storage/app_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const hour = 3600 * 1000;
  var seq = 0;
  String id(OfficialNoticeKind k) => '${k.key}-${seq++}';

  List<OfficialNotice> run(
    List<OfficialNotice> existing,
    OfficialConditions c,
    int now,
  ) => reconcileOfficialNotices(
    existing: existing,
    conditions: c,
    nowMs: now,
    newId: id,
  );

  // Чат давно есть: первые минуты (о доставке не пишем) позади.
  const old = <OfficialNotice>[
    OfficialNotice(
      id: 'welcome',
      kind: OfficialNoticeKind.welcome,
      createdAtMs: -100 * hour,
      readAtMs: -99 * hour,
    ),
  ];

  group('сверка', () {
    test('приветствие — один раз', () {
      final a = run(const [], const OfficialConditions(), 1000);
      expect(a.map((n) => n.kind), [OfficialNoticeKind.welcome]);
      final b = run(a, const OfficialConditions(), 5000);
      expect(b, a);
    });

    test('доставка: появляется, обновляет список, закрывается', () {
      var n = run(
        old,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        1000,
      );
      final d = n.singleWhere((x) => x.kind == OfficialNoticeKind.delivery);
      expect(d.isResolved, isFalse);
      expect(d.isRead, isFalse);

      // Ещё одна помеха — то же сообщение, новое содержание.
      n = run(
        n,
        const OfficialConditions(
          deliveryIssues: [
            OfficialDeliveryIssue.notificationsDisabled,
            OfficialDeliveryIssue.batteryRestricted,
          ],
        ),
        2000,
      );
      final d2 = n.singleWhere((x) => x.kind == OfficialNoticeKind.delivery);
      expect(d2.id, d.id);
      expect(d2.issues.length, 2);

      // Всё исправлено — отметка, сообщение остаётся.
      n = run(n, const OfficialConditions(deliveryIssues: []), 3000);
      final d3 = n.singleWhere((x) => x.kind == OfficialNoticeKind.delivery);
      expect(d3.resolvedAtMs, 3000);
    });

    test('повтор в течение суток открывает прежнее, позже — новое', () {
      var n = run(
        old,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.batteryRestricted],
        ),
        1000,
      );
      n = run(n, const OfficialConditions(deliveryIssues: []), 2000);
      n = run(
        n,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.batteryRestricted],
        ),
        2000 + 2 * hour,
      );
      expect(
        n.where((x) => x.kind == OfficialNoticeKind.delivery).length,
        1,
      );
      expect(
        n.singleWhere((x) => x.kind == OfficialNoticeKind.delivery).isResolved,
        isFalse,
      );
      n = run(n, const OfficialConditions(deliveryIssues: []), 3 * hour);
      n = run(
        n,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.batteryRestricted],
        ),
        3 * hour + 25 * hour,
      );
      expect(
        n.where((x) => x.kind == OfficialNoticeKind.delivery).length,
        2,
      );
    });

    test('неизвестное состояние ничего не создаёт и не закрывает', () {
      var n = run(
        old,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        1000,
      );
      n = run(n, const OfficialConditions(), 2000);
      expect(
        n.singleWhere((x) => x.kind == OfficialNoticeKind.delivery).isResolved,
        isFalse,
      );
    });

    test('копия — не в первый день, закрывается, когда появилась', () {
      var n = run(const [], const OfficialConditions(hasAnyBackup: false), 0);
      expect(n.any((x) => x.kind == OfficialNoticeKind.backup), isFalse);
      n = run(n, const OfficialConditions(hasAnyBackup: false), 23 * hour);
      expect(n.any((x) => x.kind == OfficialNoticeKind.backup), isFalse);
      n = run(n, const OfficialConditions(hasAnyBackup: false), 25 * hour);
      expect(n.where((x) => x.kind == OfficialNoticeKind.backup).length, 1);
      n = run(n, const OfficialConditions(hasAnyBackup: true), 26 * hour);
      expect(
        n.singleWhere((x) => x.kind == OfficialNoticeKind.backup).isResolved,
        isTrue,
      );
      // Копия есть с самого начала — напоминания нет вовсе.
      final fresh = run(
        const [],
        const OfficialConditions(hasAnyBackup: true),
        30 * hour,
      );
      expect(fresh.any((x) => x.kind == OfficialNoticeKind.backup), isFalse);
    });

    test('первые 10 минут о доставке не пишем, исправление — сразу', () {
      var n = run(
        const [],
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        0,
      );
      expect(n.any((x) => x.kind == OfficialNoticeKind.delivery), isFalse);
      n = run(
        n,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        9 * 60 * 1000,
      );
      expect(n.any((x) => x.kind == OfficialNoticeKind.delivery), isFalse);
      n = run(
        n,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        11 * 60 * 1000,
      );
      expect(n.where((x) => x.kind == OfficialNoticeKind.delivery).length, 1);
    });

    test('энергосбережение iPhone — не повод писать', () {
      const status = DeliveryReliabilityStatus(
        isAndroid: false,
        lowPowerMode: true,
        backgroundRefresh: 'available',
        notificationsEnabled: true,
      );
      expect(status.hasIssues, isTrue, reason: 'рамка горела от него');
      expect(officialIssuesFromStatus(status), isEmpty);
      const off = DeliveryReliabilityStatus(
        isAndroid: true,
        batteryUnrestricted: false,
        notificationsEnabled: false,
      );
      expect(officialIssuesFromStatus(off), [
        OfficialDeliveryIssue.notificationsDisabled,
        OfficialDeliveryIssue.batteryRestricted,
      ]);
    });

    test('сводка: непрочитанное и важное', () {
      final n = run(
        old,
        const OfficialConditions(
          deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
        ),
        1000,
      );
      final s = OfficialChatSummary.of(n);
      expect(s.unread, 1);
      expect(s.importantUnread, isTrue);
      final read = [for (final x in n) x.copyWith(readAtMs: 2000)];
      expect(OfficialChatSummary.of(read).importantUnread, isFalse);
      expect(OfficialChatSummary.of(read).unread, 0);
    });
  });

  group('хранилище', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('пишет в базу, переживает перезапуск, «прочитано» и «без звука»',
        () async {
      final db = await AppDb.openForTesting();
      addTearDown(db.close);
      var now = 1000;
      var cond = const OfficialConditions(
        deliveryIssues: [OfficialDeliveryIssue.notificationsDisabled],
      );
      var profile = 'P1';
      OfficialChatStore make() => OfficialChatStore(
        db: () => db,
        profileKey: () => profile,
        conditions: () async => cond,
        nowMs: () => now,
      );
      final a = make();
      await Future.wait([a.refresh(), a.refresh()]); // одна сверка
      expect(a.notices.value.length, 1, reason: 'первые минуты — только привет');
      now += 11 * 60 * 1000;
      await a.refresh();
      expect(a.notices.value.length, 2);
      expect(a.summary.importantUnread, isTrue);

      await a.markAllRead();
      expect(a.summary.unread, 0);
      await a.setMuted(true);

      // «Перезапуск»: новое хранилище на той же базе.
      now += 20 * 60 * 1000;
      cond = const OfficialConditions(deliveryIssues: []);
      final b = make();
      await b.refresh();
      expect(b.muted.value, isTrue);
      expect(b.summary.unread, 0, reason: 'прочитанное не воскресает');
      final d = b.notices.value.singleWhere(
        (x) => x.kind == OfficialNoticeKind.delivery,
      );
      expect(d.resolvedAtMs, now);
      expect(
        (await db.officialNoticesAll()).length,
        2,
        reason: 'без дублей при повторной сверке',
      );
      expect(b.isFor('P1'), isTrue);

      // Другой профиль (например, пустой — код под принуждением): его
      // «без звука» своё, а сообщения прежнего сбрасываются сразу.
      // У профиля своя база (здесь — свой файл, а не общая память).
      final dir = await Directory.systemTemp.createTemp('official_p2');
      addTearDown(() => dir.delete(recursive: true));
      final other = await AppDb.openForTesting(path: '${dir.path}/p2.db');
      addTearDown(other.close);
      profile = 'P2';
      final c = OfficialChatStore(
        db: () => other,
        profileKey: () => profile,
        conditions: () async => const OfficialConditions(),
        nowMs: () => now,
      );
      c.notices.value = b.notices.value; // как если бы жил в памяти
      await c.refresh();
      expect(c.isFor('P2'), isTrue);
      expect(c.isFor('P1'), isFalse);
      expect(c.muted.value, isFalse);
      expect(c.notices.value.single.kind, OfficialNoticeKind.welcome);

      // Профиль закрыт — пусто.
      profile = '';
      await c.refresh();
      expect(c.notices.value, isEmpty);
    });

    test('сбой проверки условий не роняет и не закрывает', () async {
      final db = await AppDb.openForTesting();
      addTearDown(db.close);
      final s = OfficialChatStore(
        db: () => db,
        profileKey: () => 'P1',
        conditions: () async => throw StateError('нет канала'),
        nowMs: () => 1,
      );
      await s.refresh();
      expect(s.notices.value.single.kind, OfficialNoticeKind.welcome);
    });
  });

  group('контракт', () {
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    final list = File('lib/ui/chats_screen.dart').readAsStringSync();

    test('чат нельзя удалить, архивировать, закрепить, заглушить через чаты',
        () {
      for (final m in [
        'Future<void> deleteChat({required String convoId}) async {',
        'Future<void> setChatArchived({',
        'Future<void> setChatPinned({',
        'Future<void> setChatMuted({',
        'Future<void> clearChatHistory({required String convoId}) async {',
      ]) {
        final at = ctl.indexOf(m);
        expect(at, greaterThan(0), reason: m);
        final head = ctl.substring(at, at + 400);
        expect(
          head.contains('if (isOfficialConvoId(convoId)) return;'),
          isTrue,
          reason: m,
        );
      }
    });

    test('строка без выбора и удаления, красной рамки нет', () {
      final tile = list.substring(
        list.indexOf('  Widget _buildOfficialTile('),
        list.indexOf('  Future<void> _showOfficialActions('),
      );
      expect(tile.contains('_toggleSelected'), isFalse);
      expect(tile.contains('deleteChat'), isFalse);
      expect(tile.contains('setChatArchived'), isFalse);
      expect(list.contains('DeliveryHealthBanner()'), isFalse);
    });

    test('экран без поля ввода и нижней панели', () {
      final screen = File(
        'lib/ui/official/official_chat_screen.dart',
      ).readAsStringSync();
      expect(screen.contains('TextField'), isFalse);
      expect(screen.contains('bottomNavigationBar'), isFalse);
      expect(screen.contains('bottomSheet'), isFalse);
    });
  });
}
