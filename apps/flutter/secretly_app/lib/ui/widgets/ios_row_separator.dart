// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Тонкие разделители строк списков, как в iOS (04.12.2026, владелец: «в
/// списки чатов, комнат и личных — разделители в айфоновском стиле»).
///
/// Как у `UITableView` в «Сообщениях»: линия в один физический пиксель
/// системного цвета разделителя (`UIColor.separator`), начинается от текста
/// строки (под именем, не под фото) и доходит до правого края экрана.
/// Оборачивает колонку текста строки — поэтому в режиме выбора, когда слева
/// появляется галочка, линия сама сдвигается вместе с текстом.
///
/// Только iPhone: Android-строки остаются как были. Выключатель —
/// [kIosRowSeparators].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Выключатель разделителей строк на iPhone.
const bool kIosRowSeparators = true;

/// Разделители рисуются здесь и сейчас.
bool get iosRowSeparatorsActive =>
    kIosRowSeparators && defaultTargetPlatform == TargetPlatform.iOS;

/// `UIColor.separator`: светлая — #3C3C43 29 %, тёмная — #545458 60 %.
Color iosSeparatorColor(Brightness brightness) =>
    brightness == Brightness.dark
    ? const Color(0x99545458)
    : const Color(0x4A3C3C43);

/// Колонка текста строки списка с разделителем под строкой.
///
/// Линия рисуется ниже колонки на [bottomOverhang] (нижнее поле строки) и
/// правее на [trailingOverhang] (правое поле) — то есть по низу строки до
/// края экрана. Место в раскладке не занимает.
class IosRowSeparator extends StatelessWidget {
  const IosRowSeparator({
    super.key,
    required this.child,
    this.show = true,
    this.trailingOverhang = 16,
    this.bottomOverhang = 12,
  });

  final Widget child;

  /// Нет линии под последней строкой и перед зазором после закреплённых.
  final bool show;
  final double trailingOverhang;
  final double bottomOverhang;

  @override
  Widget build(BuildContext context) {
    if (!show || !iosRowSeparatorsActive) return child;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 3;
    return CustomPaint(
      foregroundPainter: IosRowSeparatorPainter(
        // Тема приложения (её выбирают в настройках), а не системы.
        color: iosSeparatorColor(Theme.of(context).brightness),
        thickness: 1 / dpr,
        trailingOverhang: trailingOverhang,
        bottomOverhang: bottomOverhang,
        rtl: Directionality.maybeOf(context) == TextDirection.rtl,
      ),
      child: child,
    );
  }
}

/// Сам рисунок линии (отдельно — для проверок).
@visibleForTesting
class IosRowSeparatorPainter extends CustomPainter {
  const IosRowSeparatorPainter({
    required this.color,
    required this.thickness,
    required this.trailingOverhang,
    required this.bottomOverhang,
    required this.rtl,
  });

  final Color color;
  final double thickness;
  final double trailingOverhang;
  final double bottomOverhang;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height + bottomOverhang - thickness;
    final left = rtl ? -trailingOverhang : 0.0;
    final right = rtl ? size.width : size.width + trailingOverhang;
    canvas.drawRect(
      Rect.fromLTRB(left, y, right, y + thickness),
      Paint()
        ..color = color
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(IosRowSeparatorPainter old) =>
      old.color != color ||
      old.thickness != thickness ||
      old.trailingOverhang != trailingOverhang ||
      old.bottomOverhang != bottomOverhang ||
      old.rtl != rtl;
}
