// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/chat/text_studio/studio_text_controller.dart';
import 'package:secretly_app/ui/chat/text_studio/text_studio_tools.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// «Студия текста»: панель ввода разворачивается сама (29.11.2026,
/// владелец: «клавиатура не скрывается и не открывается сама; нижняя панель
/// выдвигается на весь экран; иконки — прямо в ней, без островков»).
void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
  String body(String name) {
    final i = chat.indexOf(name);
    expect(i, greaterThan(0), reason: name);
    final next = chat.indexOf('\n  }\n', i);
    return chat.substring(i, next);
  }

  test('разворачивание и сворачивание не трогают фокус и клавиатуру', () {
    for (final m in ['void _expandComposer()', 'void _collapseComposer()']) {
      final b = body(m);
      expect(b.contains('requestFocus'), isFalse, reason: m);
      expect(b.contains('unfocus'), isFalse, reason: m);
      expect(b.contains('Navigator'), isFalse, reason: '$m: без отдельного экрана');
    }
    // Тот же TextField: в развёрнутом виде только растёт.
    expect(chat.contains('expands: _studioExpanded,'), isTrue);
    expect(chat.contains('maxLines: _studioExpanded ? null : 6,'), isTrue);
    // Отдельного экрана редактора больше нет.
    expect(File('lib/ui/chat/text_studio/text_studio_screen.dart').existsSync(), isFalse);
    expect(chat.contains('openTextStudio('), isFalse);
  });

  test('панель: «+» и «Отправить» уходят в стороны, иконки — внизу самой капли', () {
    expect(chat.contains('_studioAside('), isTrue);
    expect(chat.contains('expandedBottom: _studioExpanded'), isTrue);
    expect(chat.contains('expandedTop: _studioExpanded'), isTrue);
    expect(chat.contains('onTap: _expandComposer,'), isTrue);
    // «Назад» сначала сворачивает панель.
    expect(body('void _expandComposer()').contains('addLocalHistoryEntry'), isTrue);
  });

  test('цвет развёрнутой капли — как у свёрнутой; шапка гаснет; тесно — без верхней строки', () {
    expect(chat.contains('fillOverride: _studioT'), isFalse,
        reason: 'на Android подмена фона делала каплю прозрачной');
    expect(chat.contains('appBar: _StudioFadingAppBar(animation: _studioCurve, child: chatAppBar)'), isTrue);
    final space = body('({double available, double text, bool compact}) _studioSpace(');
    // 29.11.2026: подъём — тот же кадр, что у якоря панели (раньше канал
    // градиента отставал на кадр: «прыжок наверх и назад» при клавиатуре).
    expect(space.contains('_composerLift.value'), isTrue);
    expect(space.contains('_keyboardInsetForGradient.value'), isFalse);
    expect(space.contains('MediaQuery.viewInsetsOf'), isFalse,
        reason: 'тело чата не подписывается на кадры клавиатуры');
    expect(space.contains('_studioSpace(BuildContext _)'), isTrue,
        reason: 'отступы — только из контекста экрана, не панели ввода');
    expect(chat.contains('publishInsetSync: _composerLift,'), isTrue);
    // Тесно — «свернуть» переезжает в нижнюю строку.
    expect(body('Widget _studioBottomStrip(').contains('_studioSpace(context).compact'), isTrue);
  });

  test('развёрнутая панель не уходит под строку состояния (30.11.2026)', () {
    // Высота — по замерам после кадра (низ места под поле, обвязка капли),
    // а не по догадкам об отступах: раньше на Android без клавиатуры и на
    // iPhone верх капли залезал под часы и вырез.
    final space = body('({double available, double text, bool compact}) _studioSpace(');
    expect(space.contains('pad.top + 2'), isTrue, reason: 'верх капли — на 8 ниже безопасной зоны');
    expect(space.contains('_studioBodyGap'), isTrue, reason: 'от низа экрана — переживает поворот');
    expect(space.contains('_studioSafeBottom(lift, pad)'), isTrue);
    final box = body('Widget _studioTextBox(');
    expect(box.contains('addPostFrameCallback'), isTrue);
    expect(box.contains('_studioMeasure()'), isTrue);
    final measure = body('void _studioMeasure(');
    expect(measure.contains('_composerAnchorKey'), isTrue);
    expect(measure.contains('setState'), isFalse, reason: 'без перестройки всего чата');
    expect(chat.contains('_studioGeom,'), isTrue, reason: 'ряд поля слушает замеры');
    expect(chat.contains('_studioChrome0'), isFalse);
  });

  testWidgets('строка иконок: «Стили» → «Жирный» работает с первого нажатия', (tester) async {
    final c = StudioTextController(text: 'привет мир');
    c.selection = const TextSelection(baseOffset: 0, extentOffset: 6);
    final undo = UndoHistoryController();
    late TextStudioTools tools;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            tools = TextStudioTools(
              controller: c,
              undo: undo,
              vsync: const TestVSync(),
              context: () => context,
              convoId: 'c1',
              recipientName: () => 'Маша',
            );
            return Column(
              children: [
                StudioTopRow(tools: tools, iconColor: Colors.black, onCollapse: () {}),
                StudioToolStrip(tools: tools, iconColor: Colors.black, appear: 1, height: 52),
              ],
            );
          },
        ),
      ),
    ));
    await tester.tap(find.bySemanticsLabel('Styles'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Bold'));
    await tester.pumpAndSettle();
    expect(c.text, '**привет** мир');
    expect(find.bySemanticsLabel('Collapse'), findsOneWidget);
    tools.dispose();
  });
}
