// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';

/// Н-13 (28.11.2026): «отправлено» записывалось в базу, но экран не узнавал —
/// последнее сообщение крутило часики до чужого повода перерисоваться (~30 с).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('смена состояния будит экран, пачка — одной перерисовкой', () {
    fakeAsync((async) {
      final c = AppController();
      var ticks = 0;
      final sub = c.changed.listen((_) => ticks++);
      final v0 = c.changeVersion;

      c.bumpConvoPreviewEpochForState('P');
      c.bumpConvoPreviewEpochForState('P');
      c.bumpConvoPreviewEpochForState('Q');
      async.elapse(const Duration(milliseconds: 100));
      expect(ticks, 0, reason: 'ещё в окне склейки');

      async.elapse(const Duration(milliseconds: 100));
      expect(ticks, 1, reason: 'три смены — одна перерисовка');
      expect(c.changeVersion, greaterThan(v0),
          reason: 'экран чата перечитывает сообщения по changeVersion');

      c.bumpConvoPreviewEpochForState('P');
      async.elapse(AppController.messageStateRepaintDelay);
      expect(ticks, 2, reason: 'следующая смена — снова будит');

      unawaited(sub.cancel());
    });
  });

  test('пустой чат не будит; задержка короткая; фон не трогает экран', () {
    fakeAsync((async) {
      final c = AppController();
      var ticks = 0;
      c.changed.listen((_) => ticks++);
      c.bumpConvoPreviewEpochForState('  ');
      async.elapse(const Duration(seconds: 1));
      expect(ticks, 0);
    });
    expect(AppController.messageStateRepaintDelay.inMilliseconds, lessThanOrEqualTo(300));
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    final i = src.indexOf('void _emitMessageStateChangedSoon() {');
    expect(src.substring(i, i + 200).contains('if (_backgroundInboundMode) return;'), isTrue);
    expect(src.contains('_messageStateChangedTimer?.cancel();'), isTrue,
        reason: 'таймер гасится в dispose');
  });
}
