// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// kPerfCheapFades: затухание без слоя должно давать ту же картинку, что маска
// (цветной диагональный фон, список сдвинут относительно фона).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/perf/perf_switches.dart';
import 'package:secretly_app/ui/widgets/app_background.dart';
import 'package:secretly_app/ui/widgets/content_edge_fade.dart';

const _gradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1A3D8F), Color(0xFF7A1F5C), Color(0xFFE0B040)],
);

Widget _page(GlobalKey key) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      key: key,
      child: SizedBox(
        width: 200,
        height: 400,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: _gradient),
          child: AppBackground(
            gradient: _gradient,
            child: Padding(
              padding: const EdgeInsets.only(left: 13, top: 21),
              child: ContentEdgeFade(
                topFadeEndPx: 90,
                bottomFadeFraction: 0.07,
                child: Column(
                  children: [
                    for (var i = 0; i < 9; i++)
                      Container(
                        height: 38,
                        color: Color.fromARGB(
                          i.isEven ? 255 : 160,
                          40 + i * 20,
                          220 - i * 15,
                          90,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _capture(WidgetTester tester, GlobalKey key) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final img = await boundary.toImage();
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.buffer.asUint8List();
  }))!;
}

void main() {
  tearDown(() => PerfOverrides.cheapFadesOff = false);

  testWidgets('дешёвое затухание = маска', (tester) async {
    final key = GlobalKey();
    PerfOverrides.cheapFadesOff = true;
    await tester.pumpWidget(_page(key));
    final mask = await _capture(tester, key);

    PerfOverrides.cheapFadesOff = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_page(key));
    // Шейдер грузится асинхронно — дождаться и перерисовать.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    final cheap = await _capture(tester, key);
    // Дешёвый путь действительно сработал: маски-слоя нет.
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    var masks = 0;
    void walk(Layer? l) {
      while (l != null) {
        if (l is ShaderMaskLayer) masks++;
        if (l is ContainerLayer) walk(l.firstChild);
        l = l.nextSibling;
      }
    }
    walk(boundary.debugLayer);
    expect(masks, 0, reason: 'шейдер не загрузился — осталась маска');

    expect(cheap.length, mask.length);
    var maxDiff = 0;
    var differing = 0;
    for (var i = 0; i < mask.length; i++) {
      final d = (mask[i] - cheap[i]).abs();
      if (d > maxDiff) maxDiff = d;
      if (d > 2) differing++;
    }
    // ignore: avoid_print
    print('max diff $maxDiff, bytes >2: $differing of ${mask.length}');
    expect(maxDiff, lessThanOrEqualTo(3));
  });

  testWidgets('затухание имени краской = маска', (tester) async {
    const text = 'Очень длинное имя собеседника Arkhangelska';
    const color = Color(0xE6F2F4FF);
    const style = TextStyle(fontSize: 16, color: color);
    Widget page(GlobalKey key, bool cheap) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: Container(
            width: 160,
            height: 24,
            color: const Color(0xFF203050),
            child: cheap
                ? Text(
                    text,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: style.copyWith(
                      foreground: Paint()
                        ..shader = LinearGradient(
                          colors: [color, color, color.withValues(alpha: 0)],
                          stops: const [0.0, 0.86, 1.0],
                        ).createShader(const Rect.fromLTWH(0, 0, 160, 1)),
                    ),
                  )
                : ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => const LinearGradient(
                      colors: [Colors.white, Colors.white, Colors.transparent],
                      stops: [0.0, 0.86, 1.0],
                    ).createShader(rect),
                    child: const Text(
                      text,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: style,
                    ),
                  ),
          ),
        ),
      ),
    );
    final key = GlobalKey();
    await tester.pumpWidget(page(key, false));
    final mask = await _capture(tester, key);
    await tester.pumpWidget(page(key, true));
    final cheap = await _capture(tester, key);
    var maxDiff = 0;
    for (var i = 0; i < mask.length; i++) {
      final d = (mask[i] - cheap[i]).abs();
      if (d > maxDiff) maxDiff = d;
    }
    // ignore: avoid_print
    print('name: max diff $maxDiff');
    expect(maxDiff, lessThanOrEqualTo(3));
  });
}
