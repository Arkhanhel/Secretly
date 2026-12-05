// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// «Желейный» Android (04.12.2026): предпросмотр системного «назад», острова,
// отклик. Жест «назад» — через тот же канал, что шлёт Android 14+.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/animations/page_transitions.dart';
import 'package:secretly_app/ui/motion/android_jelly.dart';

final _nav = GlobalKey<NavigatorState>();

Future<void> _back(WidgetTester t, String method, [double? progress]) async {
  final msg = const StandardMethodCodec().encodeMethodCall(
    MethodCall(
      method,
      progress == null
          ? null
          : <String, Object?>{
              'touchOffset': <double>[5, 300],
              'progress': progress,
              'swipeEdge': 0,
            },
    ),
  );
  await t.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/backgesture',
    msg,
    (_) {},
  );
}

Future<SecretlyPageRoute<void>> _open(WidgetTester t) async {
  await t.pumpWidget(
    MaterialApp(
      navigatorKey: _nav,
      home: const Scaffold(body: Center(child: Text('home'))),
    ),
  );
  final route = SecretlyPageRoute<void>(
    builder: (_) => const Scaffold(body: Center(child: Text('page'))),
  );
  _nav.currentState!.push(route);
  await t.pumpAndSettle();
  return route;
}

void main() {
  testWidgets(
    'Android: «назад» пальцем — страница идёт за ним и закрывается с того '
    'места, где отпустили (без прыжка назад)',
    (t) async {
      expect(androidJellyActive, isTrue);
      final route = await _open(t);
      await _back(t, 'startBackGesture', 0);
      await _back(t, 'updateBackGestureProgress', 0.5);
      await t.pump();
      expect(route.animation!.value, closeTo(0.5, 0.01));
      expect(_nav.currentState!.userGestureInProgress, isTrue);
      await _back(t, 'commitBackGesture');
      var last = route.animation!.value;
      for (var i = 0; i < 40 && find.text('page').evaluate().isNotEmpty; i++) {
        await t.pump(const Duration(milliseconds: 16));
        if (find.text('page').evaluate().isEmpty) break;
        final v = route.animation!.value;
        expect(v, lessThanOrEqualTo(last + 1e-6), reason: 'кадр $i');
        last = v;
      }
      await t.pumpAndSettle();
      expect(find.text('page'), findsNothing);
      expect(_nav.currentState!.userGestureInProgress, isFalse);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('Android: короткий ход без броска — страница возвращается', (
    t,
  ) async {
    final route = await _open(t);
    await _back(t, 'startBackGesture', 0);
    await _back(t, 'updateBackGestureProgress', 0.2);
    // Порог броска — по настоящим часам.
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await _back(t, 'commitBackGesture');
    await t.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);
    expect(route.animation!.value, 1.0);
    expect(_nav.currentState!.userGestureInProgress, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Android: короткий бросок — закрывает', (t) async {
    await _open(t);
    await _back(t, 'startBackGesture', 0);
    await _back(t, 'updateBackGestureProgress', 0.15);
    await t.pump(const Duration(milliseconds: 50));
    await _back(t, 'commitBackGesture');
    await t.pumpAndSettle();
    expect(find.text('page'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Android: отмена жеста — пружиной на место', (t) async {
    final route = await _open(t);
    await _back(t, 'startBackGesture', 0);
    await _back(t, 'updateBackGestureProgress', 0.6);
    await t.pump();
    await _back(t, 'cancelBackGesture');
    await t.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);
    expect(route.animation!.value, 1.0);
    expect(_nav.currentState!.userGestureInProgress, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('iPhone: системного предпросмотра нет — свой свайп', (t) async {
    final route = await _open(t);
    await _back(t, 'startBackGesture', 0);
    await _back(t, 'updateBackGestureProgress', 0.5);
    await t.pump();
    expect(route.animation!.value, closeTo(1.0, 0.001));
    expect(_nav.currentState!.userGestureInProgress, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  test('🔴 сторож: выключатели и дешёвые пути на месте', () {
    final pt = File('lib/ui/animations/page_transitions.dart').readAsStringSync();
    expect(pt, contains('afterFingerOnly: true,'));
    expect(pt, contains('static const double _kBackCommit = 0.35;'));
    // Страница во время жеста — снимок; сдвиг — FractionalTranslation.
    expect(pt, contains('mode: SnapshotMode.permissive,'));
    expect(pt, contains('translation: Offset(dx / width, 0),'));
    final hero = File('lib/ui/motion/island_hero.dart').readAsStringSync();
    expect(hero, contains('(androidJellyActive && kAndroidIslandMorph)'));
    // Профили (раскрытие кругом) тоже перетекают.
    expect(hero, isNot(contains('r is! AvatarBridgeRoute')));
    expect(hero, contains('parent is RenderTransitionTransform'));
    for (final f in [
      'lib/ui/contact_details_screen.dart',
      'lib/ui/room_details_screen.dart',
    ]) {
      expect(
        File(f).readAsStringSync(),
        contains('frosted: settled || islandHeroActive ? null : false'),
        reason: f,
      );
    }
    final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
    expect(chats, contains('(androidJellyActive && kAndroidJellyPersonal)'));
    final app = File('lib/app/app_controller.dart').readAsStringSync();
    expect(app, contains('androidJellyActive && kAndroidHapticTick'));
    final press = File('lib/ui/motion/press_feedback.dart').readAsStringSync();
    expect(press, contains('androidJellyActive && kAndroidPressSpring'));
    expect(press, contains('if (seq == _seq && mounted) c.value = 1.0;'));
  });
}
