// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// 🔴 ПЕРЕТАСКИВАНИЕ ФАЙЛА ИЗ ПЕРЕПИСКИ НАРУЖУ, КАК В TELEGRAM DESKTOP
/// (02.12.2026).
///
/// Снимок, ролик, голосовое или файл утаскиваются мышью из ленты (и снимок —
/// из просмотра) в Finder, Проводник, на рабочий стол или в другую
/// программу — и там оказывается настоящий файл под своим именем. Что
/// именно уходит, решает `exportAttachmentsForHandOff`
/// (`attachment_save.dart`): копия во временной папке, а не файл из кэша.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Чем кончилось перетаскивание наружу.
enum DesktopDragOutResult {
  /// Файл бросили туда, где его приняли (Finder, рабочий стол, программа).
  dropped,

  /// Отпустили мимо или отменили Esc.
  cancelled,

  /// Кнопку мыши отпустили раньше, чем файл был готов, — тащить нечего.
  released,

  /// Своё окно ОС не умеет тащить файлы (Linux, старая сборка).
  unsupported,
}

/// Перетаскивание файлов из окна наружу — канал `secretly/drag_out`.
///
/// Mac: `MainFlutterWindow.swift` (`DragOutBridge`), Windows:
/// `windows/runner/drag_out.cpp`. Обе половины начинают перетаскивание
/// системы с ТЕКУЩЕГО положения мыши — поэтому звать сразу, пока кнопка
/// ещё нажата.
abstract final class DesktopDragOut {
  static const MethodChannel channel = MethodChannel('secretly/drag_out');

  /// Идёт перетаскивание из нашего окна. Пока оно идёт, лента не принимает
  /// брошенное в неё же: иначе файл, утащенный и отпущенный над той же
  /// перепиской, ушёл бы туда повторно.
  static final ValueNotifier<bool> active = ValueNotifier<bool>(false);

  static Future<DesktopDragOutResult> start(List<String> paths) async {
    if (paths.isEmpty) return DesktopDragOutResult.cancelled;
    if (kIsWeb || !(Platform.isMacOS || Platform.isWindows)) {
      return DesktopDragOutResult.unsupported;
    }
    active.value = true;
    try {
      final answer = await channel.invokeMethod<String>(
        'startDrag',
        <String, Object?>{'paths': paths},
      );
      return switch (answer) {
        'dropped' => DesktopDragOutResult.dropped,
        'released' => DesktopDragOutResult.released,
        _ => DesktopDragOutResult.cancelled,
      };
    } on MissingPluginException {
      return DesktopDragOutResult.unsupported;
    } on PlatformException {
      return DesktopDragOutResult.cancelled;
    } finally {
      active.value = false;
    }
  }
}

/// Сколько точек надо протащить, чтобы нажатие стало перетаскиванием.
const double kDesktopDragOutSlop = 6;

/// Обёртка вложения в ленте: протащил мышью — файл уходит наружу.
///
/// 🔴 НЕ ЛОМАЕТ НАЖАТИЯ. Своё распознавание вступает в спор жестов, но
/// побеждает только после [kDesktopDragOutSlop] точек с зажатой ЛЕВОЙ
/// кнопкой. До того щелчок открывает снимок, правая кнопка — меню, а
/// протягивание по ленте — выделение сообщений (с вложения оно и так не
/// начинается, см. `DesktopBubbleZone.media`). Победив, оно отменяет
/// щелчок: после броска снимок не открывается сам.
class DesktopDragOutSource extends StatelessWidget {
  const DesktopDragOutSource({
    super.key,
    required this.onDragOut,
    required this.child,
    this.slop = kDesktopDragOutSlop,
  });

  /// Сколько точек протащить. В просмотре снимка — меньше: там тот же
  /// протяг мышью ловит масштаб (`InteractiveViewer`, 2 точки), и
  /// перетаскивание обязано успеть первым.
  final double slop;

  /// `null` — тащить нечего (одноразовое, ещё не загружено), обёртка
  /// прозрачна.
  final VoidCallback? onDragOut;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = onDragOut;
    // Дерево одно и то же с распознаванием и без: снимок в просмотре не
    // пересоздаётся, когда приближение включает и выключает перетаскивание.
    return RawGestureDetector(
      behavior: HitTestBehavior.deferToChild,
      gestures: start == null
          ? const <Type, GestureRecognizerFactory>{}
          : <Type, GestureRecognizerFactory>{
              DragOutGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    DragOutGestureRecognizer
                  >(
                    () => DragOutGestureRecognizer(
                      debugOwner: this,
                      slop: slop,
                    ),
                    (r) => r
                      ..onStart = start
                      ..slop = slop,
                  ),
            },
      child: child,
    );
  }
}

/// Распознаёт «нажал левую кнопку мыши и протащил» — см.
/// [DesktopDragOutSource].
class DragOutGestureRecognizer extends OneSequenceGestureRecognizer {
  DragOutGestureRecognizer({super.debugOwner, this.slop = kDesktopDragOutSlop});

  double slop;
  VoidCallback? onStart;

  Offset? _down;
  bool _won = false;

  /// Щипок и прокрутка тачпада — не наше: ими масштабируют снимок.
  @override
  bool isPointerPanZoomAllowed(PointerPanZoomStartEvent event) => false;

  @override
  bool isPointerAllowed(PointerDownEvent event) {
    // Только мышь (и тачпад, который система отдаёт мышью) и только левая
    // кнопка: правая открывает меню, палец на сенсорном экране листает.
    if (event.kind != PointerDeviceKind.mouse) return false;
    if (event.buttons != kPrimaryButton) return false;
    return super.isPointerAllowed(event);
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _down = event.position;
    _won = false;
  }

  @override
  void handleEvent(PointerEvent event) {
    final down = _down;
    if (event is PointerMoveEvent && down != null && !_won) {
      if ((event.buttons & kPrimaryButton) == 0) {
        resolve(GestureDisposition.rejected);
        stopTrackingPointer(event.pointer);
        return;
      }
      if ((event.position - down).distance >= slop) {
        _won = true;
        resolve(GestureDisposition.accepted);
        onStart?.call();
      }
      return;
    }
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_won) resolve(GestureDisposition.rejected);
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void acceptGesture(int pointer) {}

  /// Спор выиграл другой жест (перемотка голосового) — отступаем.
  @override
  void rejectGesture(int pointer) {
    _won = false;
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _down = null;
    _won = false;
  }

  @override
  String get debugDescription => 'drag out';
}
