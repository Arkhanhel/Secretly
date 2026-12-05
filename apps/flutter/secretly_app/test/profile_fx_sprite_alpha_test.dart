// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/premium/profile_fx.dart';

/// 🔴 29.11.2026, сборки 802–803: спрайт свечения рамок ушёл с прямой альфой,
/// а `decodeImageFromPixels` ждёт предумноженную — прозрачные края несли
/// полный цвет, и при сложении света каждое свечение было квадратом.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('пиксели спрайта — предумноженная альфа, края прозрачны', () {
    final px = debugGlowSpritePixels(0xFFFFFFFF);
    expect(px.length, 64 * 64 * 4);
    for (var i = 0; i < px.length; i += 4) {
      final a = px[i + 3];
      expect(px[i] <= a && px[i + 1] <= a && px[i + 2] <= a, isTrue,
          reason: 'пиксель ${i ~/ 4}: цвет больше прозрачности');
    }
    // Угол — пусто, центр — почти непрозрачно.
    expect(px.sublist(0, 4), [0, 0, 0, 0]);
    final c = (32 * 64 + 32) * 4;
    expect(px[c + 3], greaterThan(200));
  });

  test('свечение на чёрном со сложением света — угол клетки остаётся чёрным',
      () async {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(debugGlowSpritePixels(0xFFFFFFFF), 64, 64,
        ui.PixelFormat.rgba8888, done.complete);
    final sprite = await done.future;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 64, 64),
        Paint()..color = const Color(0xFF000000));
    canvas.drawRawAtlas(
      sprite,
      Float32List.fromList(<double>[1, 0, 0, 0]),
      Float32List.fromList(<double>[0, 0, 64, 64]),
      Int32List.fromList(<int>[0xFFFFD27A]),
      BlendMode.modulate,
      null,
      Paint()..blendMode = BlendMode.plus,
    );
    final img = await rec.endRecording().toImage(64, 64);
    final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    int lum(int x, int y) {
      final o = (y * 64 + x) * 4;
      return data.getUint8(o) + data.getUint8(o + 1) + data.getUint8(o + 2);
    }

    expect(lum(1, 1), lessThan(12), reason: 'квадрат вокруг свечения');
    expect(lum(62, 62), lessThan(12));
    expect(lum(32, 32), greaterThan(300), reason: 'центр светится');
  });
}
