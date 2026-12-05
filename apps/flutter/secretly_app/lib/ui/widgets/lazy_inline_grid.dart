// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// Сетка-блок внутри прокрутки страницы, которая строит только плитки рядом с
// экраном (05.12.2026, ТЗ PERF, мини-галерея профилей собеседника и комнаты).
//
// Прежде сетка была `GridView(shrinkWrap: true)` внутри списка страницы: такой
// сетке не с чем сверять видимость, и она строила СРАЗУ все плитки — до 120,
// каждая тут же качала свой файл и раскодировала картинку. На заполненной
// беседе профиль лагал. Telegram строит только видимое и догружает при
// листании — так и здесь.
//
// Вид тот же до точки: высота блока и место каждой плитки считаются по той же
// формуле, что у `SliverGridDelegateWithFixedCrossAxisCount` (квадратные
// плитки, отступы и зазоры те же). Меняется только то, ЧТО построено: плитки
// дальше экрана (с запасом в экран сверху и снизу) не строятся и не грузятся.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

class LazyInlineGrid extends StatefulWidget {
  const LazyInlineGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 3,
    this.spacing = 2,
    this.padding = EdgeInsets.zero,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final int crossAxisCount;

  /// Зазор между плитками (по обеим осям, как в прежней сетке).
  final double spacing;
  final EdgeInsets padding;

  @override
  State<LazyInlineGrid> createState() => _LazyInlineGridState();
}

class _LazyInlineGridState extends State<LazyInlineGrid> {
  ScrollPosition? _position;

  /// Построенные ряды: [_first, _last]. До первой раскладки — первые ряды.
  int _first = 0;
  int _last = 5;
  double _extent = 0;
  bool _scheduled = false;

  int get _rows => (widget.itemCount / widget.crossAxisCount).ceil();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Scrollable.maybeOf(context);
    final next = (s != null && s.axisDirection == AxisDirection.down)
        ? s.position
        : null;
    if (!identical(next, _position)) {
      _position?.removeListener(_onScroll);
      _position = next;
      _position?.addListener(_onScroll);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(LazyInlineGrid old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() => _update();

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _update();
    });
  }

  /// Какие ряды рядом с экраном: экран прокрутки плюс запас в экран сверху и
  /// снизу (пока палец листает, следующие плитки уже грузятся).
  void _update() {
    final pos = _position;
    final box = context.findRenderObject();
    if (pos == null || box is! RenderBox || !box.attached || !box.hasSize) {
      return;
    }
    if (!pos.hasContentDimensions || !pos.hasPixels) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null || _extent <= 0) return;
    // Где верх сетки в координатах прокрутки.
    final top = viewport.getOffsetToReveal(box, 0).offset;
    final view = pos.viewportDimension;
    final from = pos.pixels - top - view - widget.padding.top;
    final to = pos.pixels - top + 2 * view - widget.padding.top;
    final step = _extent + widget.spacing;
    final first = math.max(0, (from / step).floor());
    final last = math.min(_rows - 1, (to / step).floor());
    if (first == _first && last == _last) return;
    setState(() {
      _first = first;
      _last = last;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final n = widget.crossAxisCount;
        final pad = widget.padding;
        final extent = math.max(
          0.0,
          (width - pad.horizontal - widget.spacing * (n - 1)) / n,
        );
        if (extent != _extent) {
          _extent = extent;
          _schedule();
        }
        final rows = _rows;
        final height = rows == 0
            ? pad.vertical
            : pad.vertical + rows * extent + (rows - 1) * widget.spacing;
        // Нет вертикальной прокрутки вокруг — строим всё, как прежде.
        final lazy = _position != null;
        final firstRow = lazy ? _first : 0;
        final lastRow = lazy ? math.min(_last, rows - 1) : rows - 1;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final children = <Widget>[];
        for (var r = firstRow; r <= lastRow; r++) {
          for (var c = 0; c < n; c++) {
            final i = r * n + c;
            if (i >= widget.itemCount) break;
            final x = pad.left + c * (extent + widget.spacing);
            children.add(
              Positioned(
                left: rtl ? null : x,
                right: rtl ? x - pad.left + pad.right : null,
                top: pad.top + r * (extent + widget.spacing),
                width: extent,
                height: extent,
                child: widget.itemBuilder(context, i),
              ),
            );
          }
        }
        return SizedBox(
          width: width,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: children),
        );
      },
    );
  }
}
