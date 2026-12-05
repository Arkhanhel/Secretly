// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

import 'dart:math' show max;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Текст и «время + галочки» справа от его последней строки, как в
/// Telegram (28.11.2026). Конец последней строки берётся у самого абзаца
/// (`RenderParagraph`) — без прикидок по ширине. Не помещается — время
/// своей строкой справа (прежний вид). Абзаца не нашли — тоже прежний вид.
class InlineMetaLayout extends MultiChildRenderObjectWidget {
  InlineMetaLayout({
    super.key,
    required Widget text,
    required Widget meta,
    this.gap = 10,
  }) : super(children: <Widget>[text, meta]);

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderInlineMeta(gap: gap);

  @override
  void updateRenderObject(BuildContext context, RenderInlineMeta renderObject) {
    renderObject.gap = gap;
  }
}

class InlineMetaParentData extends ContainerBoxParentData<RenderBox> {}

class RenderInlineMeta extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, InlineMetaParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, InlineMetaParentData> {
  RenderInlineMeta({required double gap}) : _gap = gap;

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  /// Отступ строки времени, когда она ушла под текст (как у прежнего
  /// подвала).
  static const double belowSpacing = 4;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! InlineMetaParentData) {
      child.parentData = InlineMetaParentData();
    }
  }

  RenderBox get _text => firstChild!;
  RenderBox get _meta => lastChild!;

  static RenderParagraph? _findParagraph(RenderObject root) {
    if (root is RenderParagraph) return root;
    RenderParagraph? found;
    root.visitChildren((child) {
      found ??= _findParagraph(child);
    });
    return found;
  }

  @override
  double computeMinIntrinsicWidth(double height) => max(
        _text.getMinIntrinsicWidth(height),
        _meta.getMinIntrinsicWidth(height),
      );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _text.getMaxIntrinsicWidth(height) +
      _gap +
      _meta.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _text.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _text.getMaxIntrinsicHeight(width) +
      belowSpacing +
      _meta.getMaxIntrinsicHeight(double.infinity);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    // Худший случай (время своей строкой): размер не меньше настоящего.
    final t = _text.getDryLayout(constraints.loosen());
    final m = _meta.getDryLayout(const BoxConstraints());
    return constraints.constrain(
      Size(max(t.width, m.width), t.height + belowSpacing + m.height),
    );
  }

  @override
  void performLayout() {
    final c = constraints;
    _meta.layout(const BoxConstraints(), parentUsesSize: true);
    final m = _meta.size;
    _text.layout(c.loosen(), parentUsesSize: true);
    final t = _text.size;
    final textData = _text.parentData! as InlineMetaParentData;
    final metaData = _meta.parentData! as InlineMetaParentData;
    textData.offset = Offset.zero;

    double? lastRight;
    double? lastBottom;
    final p = _findParagraph(_text);
    if (p != null && p.textDirection == TextDirection.ltr) {
      final len = p.text.toPlainText().length;
      final pos = TextPosition(offset: len);
      final caret = p.getOffsetForCaret(pos, Rect.zero);
      final lineH = p.getFullHeightForCaret(pos);
      final shift = MatrixUtils.transformPoint(
        p.getTransformTo(_text),
        Offset.zero,
      );
      lastRight = shift.dx + caret.dx;
      lastBottom = shift.dy + caret.dy + lineH;
    }

    final maxW = c.maxWidth;
    if (lastRight != null &&
        lastBottom != null &&
        lastRight + _gap + m.width <= maxW) {
      // На последней строке: низ времени — по низу строки.
      final w = max(t.width, lastRight + _gap + m.width);
      final top = max(0.0, lastBottom - m.height);
      final h = max(t.height, top + m.height);
      size = c.constrain(Size(w, h));
      metaData.offset = Offset(size.width - m.width, top);
      return;
    }
    // Своей строкой справа.
    final w = max(t.width, m.width);
    size = c.constrain(Size(w, t.height + belowSpacing + m.height));
    metaData.offset = Offset(size.width - m.width, t.height + belowSpacing);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
