// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/push/push_wake_service.dart';

/// Э2, шаг 2 (28.11.2026, замер 783): обработчик пуша iOS идёт в основном
/// изоляте и отпускал приложение за 12 мс — ящик запрашивался, но не
/// разбирался. Теперь он ждёт разбор основным изолятом.
void main() {
  final svc = File('lib/push/push_wake_service.dart').readAsStringSync();
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  test('обработчик ждёт основной изолят только на iOS и в пределах бюджета', () {
    expect(PushWakeService.iosMainDrainBudget, const Duration(seconds: 20),
        reason: 'плагин отпускает приложение через 25 с');
    final i = svc.indexOf('final mainDrain = PushWakeService.mainIsolateBackgroundDrain;');
    final fetch = svc.indexOf('await BackgroundInboxFetcher.runFromPushWake();');
    expect(i, greaterThan(0));
    expect(fetch, greaterThan(i), reason: 'без основного изолята — прежний путь');
    expect(svc.substring(i, fetch).contains('defaultTargetPlatform == TargetPlatform.iOS'), isTrue);
  });

  test('разбор — за долей bg_receipts, порядок: ящик → отчёты → отправка', () {
    final i = ctl.indexOf('Future<void> _iosBackgroundWakeDrain(Duration budget) async {');
    expect(i, greaterThan(0));
    final body = ctl.substring(i, i + 3200);
    final gate = body.indexOf('if (!_client3On(Client3Feature.bgReceipts)) {');
    final inbox = body.indexOf('relay.pumpInbox(force: true)');
    final receipts = body.indexOf('_flushPendingReceiptsBestEffort()');
    final outbox = body.indexOf('relay.pumpOutbox()');
    expect(gate, greaterThan(0));
    expect(inbox, greaterThan(gate));
    expect(receipts, greaterThan(inbox));
    expect(outbox, greaterThan(receipts));
    expect(body.contains('await _db!.pendingReceiptCount();'), isTrue,
        reason: 'ждём отложенную постановку отчётов (замер 784)');
    expect(body.contains('flushes < 3'), isTrue);
  });

  test('ставит только основной изолят iOS, снимает dispose', () {
    expect(ctl.contains('if (Platform.isIOS && !_backgroundInboundMode) {\n'
        '      PushWakeService.mainIsolateBackgroundDrain = _iosBackgroundWakeDrain;'), isTrue);
    expect(ctl.contains('PushWakeService.mainIsolateBackgroundDrain = null;'), isTrue);
  });
}
