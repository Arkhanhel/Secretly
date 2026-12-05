// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

import 'package:flutter/widgets.dart';

/// Точка отсчёта ленты из двух кусков.
const Key kTimelineCenterKey = ValueKey<String>('timeline-center');

/// Лента: обычный перевёрнутый список или, у окна вокруг давнего
/// сообщения, два куска от общей точки (`_splitMs` экрана чата). Индексы строк — одни
/// и те же: 0 — самая нижняя строка, дальше вверх.
Widget buildTimelineScrollView({
  required Key key,
  required ScrollController controller,
  required bool reverse,
  required ScrollPhysics physics,
  required double cacheExtent,
  required ScrollViewKeyboardDismissBehavior keyboardDismissBehavior,
  required int? Function(Key) findChildIndexCallback,
  required EdgeInsets padding,
  required int itemCount,
  required IndexedWidgetBuilder itemBuilder,
  int? newerCount,
}) {
  if (newerCount == null) {
    return ListView.builder(
      key: key,
      controller: controller,
      reverse: reverse,
      physics: physics,
      cacheExtent: cacheExtent,
      keyboardDismissBehavior: keyboardDismissBehavior,
      findChildIndexCallback: findChildIndexCallback,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
  final newer = newerCount.clamp(0, itemCount);
  return CustomScrollView(
    key: key,
    controller: controller,
    reverse: reverse,
    physics: physics,
    cacheExtent: cacheExtent,
    keyboardDismissBehavior: keyboardDismissBehavior,
    center: kTimelineCenterKey,
    slivers: [
      // Нижний кусок растёт от точки отсчёта вниз: его строка 0 — у точки,
      // самая новая — внизу. Догрузка добавляет с нижнего края.
      SliverPadding(
        padding: EdgeInsets.only(
          left: padding.left,
          right: padding.right,
          bottom: padding.bottom,
        ),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, n) => itemBuilder(context, newer - 1 - n),
            childCount: newer,
            findChildIndexCallback: (key) {
              final i = findChildIndexCallback(key);
              return (i == null || i >= newer) ? null : newer - 1 - i;
            },
          ),
        ),
      ),
      // Верхний кусок — окно и всё старше, растёт вверх, как обычно.
      SliverPadding(
        key: kTimelineCenterKey,
        padding: EdgeInsets.only(
          left: padding.left,
          right: padding.right,
          top: padding.top,
        ),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, j) => itemBuilder(context, newer + j),
            childCount: itemCount - newer,
            findChildIndexCallback: (key) {
              final i = findChildIndexCallback(key);
              return (i == null || i < newer) ? null : i - newer;
            },
          ),
        ),
      ),
    ],
  );
}
