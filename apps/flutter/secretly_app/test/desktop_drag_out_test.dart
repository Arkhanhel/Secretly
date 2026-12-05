// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ПЕРЕТАСКИВАНИЕ ФАЙЛА ИЗ ПЕРЕПИСКИ НАРУЖУ (02.12.2026).
//
// Протяг левой кнопкой мыши по вложению отдаёт файл системе, но щелчок по
// нему по-прежнему открывает снимок, правая кнопка — меню, палец — листает.

import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/desktop/chat/desktop_drag_out.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({List<String> events})> pumpTile(WidgetTester tester) async {
    final events = <String>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: DesktopDragOutSource(
            onDragOut: () => events.add('drag'),
            child: GestureDetector(
              onTap: () => events.add('tap'),
              child: const SizedBox(
                width: 200,
                height: 200,
                child: ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ),
        ),
      ),
    );
    return (events: events);
  }

  Future<void> mouseDrag(
    WidgetTester tester,
    Offset by, {
    int buttons = kPrimaryButton,
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final center = tester.getCenter(find.byType(SizedBox).last);
    final g = await tester.startGesture(center, kind: kind, buttons: buttons);
    await g.moveBy(by);
    await tester.pump();
    await g.up();
    await tester.pump();
  }

  testWidgets('протяг мышью — перетаскивание, и снимок не открывается', (
    tester,
  ) async {
    final t = await pumpTile(tester);
    await mouseDrag(tester, const Offset(12, 0));
    expect(t.events, ['drag']);
  });

  testWidgets('дрожь руки при щелчке — всё ещё щелчок', (tester) async {
    final t = await pumpTile(tester);
    await mouseDrag(tester, const Offset(3, 0));
    expect(t.events, ['tap']);
  });

  testWidgets('правая кнопка не тащит', (tester) async {
    final t = await pumpTile(tester);
    await mouseDrag(tester, const Offset(20, 0), buttons: kSecondaryButton);
    expect(t.events, isNot(contains('drag')));
  });

  testWidgets('палец на сенсорном экране не тащит', (tester) async {
    final t = await pumpTile(tester);
    await mouseDrag(tester, const Offset(20, 0), kind: PointerDeviceKind.touch);
    expect(t.events, isNot(contains('drag')));
  });

  testWidgets('без обработчика обёртка прозрачна', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: DesktopDragOutSource(
            onDragOut: null,
            child: GestureDetector(
              onTap: () => taps++,
              child: const SizedBox(
                width: 200,
                height: 200,
                child: ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SizedBox).last);
    expect(taps, 1);
  });

  testWidgets('в просмотре снимок утаскивается раньше, чем его сдвинет масштаб', (
    tester,
  ) async {
    var drags = 0;
    final transform = TransformationController();
    addTearDown(transform.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: InteractiveViewer(
          transformationController: transform,
          minScale: 1,
          maxScale: 6,
          child: Center(
            child: DesktopDragOutSource(
              slop: 2,
              onDragOut: () => drags++,
              child: const SizedBox(
                width: 200,
                height: 200,
                child: ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ),
        ),
      ),
    );
    final g = await tester.startGesture(
      tester.getCenter(find.byType(ColoredBox)),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryButton,
    );
    await g.moveBy(const Offset(15, 0));
    await tester.pump();
    await g.up();
    await tester.pump();
    expect(drags, 1);
    expect(transform.value, Matrix4.identity(), reason: 'снимок не сдвинулся');
  });

  group('канал secretly/drag_out', () {
    const channel = MethodChannel('secretly/drag_out');
    final calls = <MethodCall>[];
    var activeDuringCall = false;

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            activeDuringCall = DesktopDragOut.active.value;
            return 'dropped';
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test(
      'пути уходят системе; пока тащат, лента не принимает брошенное',
      () async {
        final result = await DesktopDragOut.start(['/tmp/a.jpg', '/tmp/b.pdf']);
        expect(result, DesktopDragOutResult.dropped);
        expect(calls.single.method, 'startDrag');
        expect(calls.single.arguments, {
          'paths': ['/tmp/a.jpg', '/tmp/b.pdf'],
        });
        expect(activeDuringCall, isTrue);
        expect(DesktopDragOut.active.value, isFalse);
      },
      skip: !(Platform.isMacOS || Platform.isWindows),
    );

    test('нечего тащить — система не зовётся', () async {
      expect(await DesktopDragOut.start(const []), DesktopDragOutResult.cancelled);
      expect(calls, isEmpty);
    });
  });
}
