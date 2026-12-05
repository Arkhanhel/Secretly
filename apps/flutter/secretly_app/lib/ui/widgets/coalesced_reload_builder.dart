// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';

import 'package:flutter/widgets.dart';

/// Перечитывает данные по событиям [changes] — не чаще раза в [window] и не
/// на каждой перестройке родителя.
///
/// 🔴 ТЗ остатка аудита, Т3.2 (п. 22). Экраны контактов, запросов и журнала
/// звонков создавали `Future` прямо в `build` внутри `StreamBuilder` на
/// `controller.changed`. Он срабатывает из сотен мест — «печатает», «в сети»,
/// квитанции, — и каждый такой раз заново читал базу (а у запросов ещё и
/// превью на каждую строку). Здесь первое событие перечитывает сразу (новое
/// видно без задержки), события внутри окна сливаются в одно перечитывание в
/// конце окна (последнее состояние всегда доходит), а прежние данные видны,
/// пока готовятся новые (`FutureBuilder` их держит).
///
/// [reloadKey] сменился — перечитать сразу (например, другой фильтр).
class CoalescedReloadBuilder<T> extends StatefulWidget {
  const CoalescedReloadBuilder({
    super.key,
    required this.changes,
    required this.load,
    required this.builder,
    this.window = const Duration(milliseconds: 250),
    this.reloadKey,
  });

  final Stream<void> changes;
  final Future<T> Function() load;
  final AsyncWidgetBuilder<T> builder;
  final Duration window;
  final Object? reloadKey;

  @override
  State<CoalescedReloadBuilder<T>> createState() =>
      _CoalescedReloadBuilderState<T>();
}

class _CoalescedReloadBuilderState<T> extends State<CoalescedReloadBuilder<T>> {
  late Future<T> _future = widget.load();
  StreamSubscription<void>? _sub;
  Timer? _gate;
  bool _pendingTrailing = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.changes.listen((_) => _onChange());
  }

  @override
  void didUpdateWidget(covariant CoalescedReloadBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.changes, widget.changes)) {
      unawaited(_sub?.cancel());
      _sub = widget.changes.listen((_) => _onChange());
    }
    // build идёт следом сам — setState здесь не нужен.
    if (oldWidget.reloadKey != widget.reloadKey) _future = widget.load();
  }

  void _onChange() {
    if (_gate == null) {
      _reload();
      _gate = Timer(widget.window, () {
        _gate = null;
        if (_pendingTrailing && mounted) {
          _pendingTrailing = false;
          _reload();
        }
      });
    } else {
      _pendingTrailing = true;
    }
  }

  void _reload() {
    if (!mounted) return;
    final next = widget.load();
    setState(() {
      _future = next;
    });
  }

  @override
  void dispose() {
    _gate?.cancel();
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<T>(future: _future, builder: widget.builder);
}
