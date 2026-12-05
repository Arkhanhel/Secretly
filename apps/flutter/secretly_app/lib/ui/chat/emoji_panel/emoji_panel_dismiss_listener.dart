// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Закрытие панели эмодзи / стикеров / GIF касанием ленты.
///
/// 🔴 27.11.2026 (владелец: «не закрывается нажатием на пустое место в чате
/// или свайпом вниз»). Нажатие ловил общий [GestureDetector] над экраном:
/// в споре жестов его перехватывали строки ленты (долгое нажатие, двойное —
/// реакция), а прокрутка закрывала только клавиатуру
/// (`keyboardDismissBehavior.onDrag`) — панель не фокус, она оставалась.
///
/// Здесь — сырые касания ([Listener]): в спор жестов не вступают, нажатие
/// по сообщению работает как раньше. Закрывают:
///  * короткое нажатие без сдвига ([tapSlop], [tapMaxDuration]) — долгое
///    нажатие (меню сообщения) панель не трогает;
///  * палец вниз больше чем на [dragDownDistance] и вертикально — «смахнуть
///    вниз», как у клавиатуры в Telegram.
/// Палец вверх (листать к новым) панель не закрывает.
library;

import 'dart:async';

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/widgets.dart';

class EmojiPanelDismissListener extends StatefulWidget {
  const EmojiPanelDismissListener({
    super.key,
    required this.isPanelShown,
    required this.onDismiss,
    required this.child,
  });

  /// Панель сейчас на экране (открыта или ещё доезжает).
  final bool Function() isPanelShown;
  final VoidCallback onDismiss;
  final Widget child;

  static const double tapSlop = kTouchSlop;
  static const Duration tapMaxDuration = Duration(milliseconds: 400);
  static const double dragDownDistance = 24;

  @override
  State<EmojiPanelDismissListener> createState() =>
      _EmojiPanelDismissListenerState();
}

class _EmojiPanelDismissListenerState extends State<EmojiPanelDismissListener> {
  int? _pointer;
  Offset _start = Offset.zero;
  bool _moved = false;
  bool _done = false;
  // Таймер, а не метки времени событий: они не везде надёжны.
  bool _held = false;
  Timer? _holdTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  void _onDown(PointerDownEvent e) {
    // Второй палец (щипок) — не нажатие и не смахивание.
    if (_pointer != null) {
      _done = true;
      return;
    }
    _pointer = e.pointer;
    _start = e.position;
    _moved = false;
    _held = false;
    _done = !widget.isPanelShown();
    _holdTimer?.cancel();
    _holdTimer = Timer(EmojiPanelDismissListener.tapMaxDuration, () {
      _held = true;
    });
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer != _pointer || _done) return;
    final d = e.position - _start;
    if (d.distance > EmojiPanelDismissListener.tapSlop) _moved = true;
    if (d.dy > EmojiPanelDismissListener.dragDownDistance &&
        d.dy.abs() > d.dx.abs()) {
      _dismiss();
    }
  }

  void _onUp(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    _holdTimer?.cancel();
    if (!_done && !_moved && !_held) _dismiss();
    _pointer = null;
  }

  void _onCancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _holdTimer?.cancel();
    _pointer = null;
  }

  void _dismiss() {
    _done = true;
    if (widget.isPanelShown()) widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: _onDown,
    onPointerMove: _onMove,
    onPointerUp: _onUp,
    onPointerCancel: _onCancel,
    child: widget.child,
  );
}
