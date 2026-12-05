// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/push/background_inbox_fetcher.dart';

/// Н-12 (28.11.2026, журнал 780): фоновый проход уступал основному изоляту по
/// отметке живости (25 с), а аренда храповика у основного держалась 30 с —
/// повтор попадал в щель, получал `bg_decrypt_lease_busy` и складывал
/// конверты до открытия приложения.
void main() {
  final fetcher = File('lib/push/background_inbox_fetcher.dart').readAsStringSync();
  final ctl = File('lib/app/app_controller.dart').readAsStringSync();

  test('срок аренды фона совпадает со сроком аренды основного изолята', () {
    expect(ctl.contains('static const int _decryptLeaseTtlMs = 30 * 1000;'), isTrue,
        reason: 'поменяли срок у AppController — поменяйте mainLeaseTtlMs');
    expect(BackgroundInboxFetcher.mainLeaseTtlMs, 30 * 1000);
    expect(
      BackgroundInboxFetcher.mainLeaseTtlMs >= BackgroundInboxFetcher.mainIsolateFreshMs,
      isTrue,
    );
  });

  test('уступка ждёт конца аренды, а не только отметки', () {
    final i = fetcher.indexOf('static Future<bool> _awaitMainIsolateStandDown(');
    final body = fetcher.substring(i, i + 1200);
    expect(body.contains('if (ageMs >= mainLeaseTtlMs) return true;'), isTrue);
    expect(body.contains('final remainingMs = mainLeaseTtlMs - ageMs + 500;'), isTrue);
    expect(body.contains('if (ageMs >= mainIsolateFreshMs) return true;'), isFalse);
  });

  test('сложили при спящем приложении — заказан повторный проход', () {
    final i = fetcher.indexOf("DiagLog.event('push', 'bg_fetch_staged', {");
    final tail = fetcher.substring(i, i + 900);
    expect(tail.contains('if (staged > 0 && !await mainIsolateIsAlive(prefs)) {'), isTrue);
    expect(tail.contains('BackgroundWorker.scheduleStandDownRetry('), isTrue);
  });
}
