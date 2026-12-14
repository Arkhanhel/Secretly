// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Автопилот замеров (ТЗ PERF Э0, 05.12.2026). Только проверочные сборки с
/// `SECRETLY_FRAME_STATS=true`; в остальных — ни строки кода.
///
/// Замер на телефоне без рук: сценарий кладётся файлом
/// `perf_autopilot.json` в папку документов приложения (iPhone:
/// `devicectl device copy to … Documents/`; Android: `adb push` в
/// `/sdcard/Android/data/<пакет>/files/`). Автопилот раз в 2 с смотрит
/// файл, удаляет его и выполняет шаги. Касания — настоящие события
/// указателя через `GestureBinding`, то есть ровно путь пальца: прокрутка,
/// инерция, нажатия.
///
/// Шаги (координаты — доли экрана 0…1):
/// * `{"mark": "имя"}` — метка в `frame_stats.log`;
/// * `{"wait": 5}` — пауза в секундах;
/// * `{"drag": [x0, y0, x1, y1], "ms": 250}` — один жест;
/// * `{"scroll": 10}` — листать N секунд: жесты вверх-вниз по очереди;
/// * `{"tap": [x, y]}`;
/// * `{"tap_text": "Имя"}` — нажать на видимый текст;
/// * `{"back": true}` — закрыть верхний экран;
/// * `{"slow": 10}` — замедлить анимации в N раз (1 — как обычно), чтобы
///   системный снимок экрана поймал середину перехода;
/// * `{"dump": true}` — видимые тексты с координатами в журнал;
/// * `{"content_fps": false}` — выключить Э3а на лету (A/B);
/// * `{"no_backdrop": true}` — опыт: острова без размытия.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../perf/perf_switches.dart';
import '../ui/liquid_glass_flags.dart';
import '../ui/motion/frame_stats.dart';

abstract final class PerfAutopilot {
  static bool _started = false;
  static bool _busy = false;
  static int _pointer = 9000;

  static void start() {
    if (!kFrameStats || _started) return;
    _started = true;
    Timer.periodic(const Duration(seconds: 2), (_) => _poll());
  }

  static Future<List<Directory>> _dirs() async {
    final out = <Directory>[];
    try {
      out.add(await getApplicationDocumentsDirectory());
    } catch (_) {}
    if (Platform.isAndroid) {
      try {
        final ext = await getExternalStorageDirectory();
        if (ext != null) out.add(ext);
      } catch (_) {}
    }
    return out;
  }

  static Future<void> _poll() async {
    if (_busy) return;
    _busy = true;
    try {
      for (final d in await _dirs()) {
        final f = File('${d.path}/perf_autopilot.json');
        if (!await f.exists()) continue;
        final text = await f.readAsString();
        await f.delete();
        final steps = (jsonDecode(text) as List).cast<Map<String, dynamic>>();
        FrameStats.mark('autopilot start ${steps.length}');
        for (final s in steps) {
          await _run(s);
        }
        FrameStats.mark('autopilot end');
      }
    } catch (e) {
      FrameStats.mark('autopilot error $e');
    } finally {
      _busy = false;
    }
  }

  static Size get _screen {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    return v.physicalSize / v.devicePixelRatio;
  }

  static Offset _at(List<dynamic> xy, int i) {
    final s = _screen;
    return Offset(
      (xy[i] as num).toDouble() * s.width,
      (xy[i + 1] as num).toDouble() * s.height,
    );
  }

  static Future<void> _run(Map<String, dynamic> s) async {
    if (s['mark'] != null) FrameStats.mark('ap ${s['mark']}');
    if (s['wait'] != null) {
      await Future<void>.delayed(
        Duration(milliseconds: ((s['wait'] as num) * 1000).round()),
      );
    }
    if (s['drag'] != null) {
      final xy = s['drag'] as List<dynamic>;
      await _drag(_at(xy, 0), _at(xy, 2), (s['ms'] as num?)?.toInt() ?? 250);
    }
    if (s['scroll'] != null) {
      final end = DateTime.now().add(
        Duration(milliseconds: ((s['scroll'] as num) * 1000).round()),
      );
      var up = true;
      while (DateTime.now().isBefore(end)) {
        final a = up ? [0.5, 0.75] : [0.5, 0.3];
        final b = up ? [0.5, 0.3] : [0.5, 0.75];
        await _drag(_at([...a, ...b], 0), _at([...a, ...b], 2), 220);
        await Future<void>.delayed(const Duration(milliseconds: 700));
        up = !up;
      }
    }
    if (s['tap'] != null) {
      final xy = s['tap'] as List<dynamic>;
      await _tap(_at(xy, 0));
    }
    if (s['tap_text'] != null) {
      final hit = _findText(s['tap_text'] as String);
      FrameStats.mark('ap tap_text ${s['tap_text']} -> ${hit ?? 'нет'}');
      if (hit != null) await _tap(hit);
    }
    if (s['slow'] != null) {
      timeDilation = (s['slow'] as num).toDouble();
      FrameStats.mark('ap slow $timeDilation');
    }
    if (s['back'] == true) {
      final nav = _topNavigator();
      FrameStats.mark('ap back ${nav != null}');
      await nav?.maybePop();
    }
    if (s['dump'] == true) _dump();
    // A/B на одной сборке: выключить пункт ТЗ PERF на лету.
    if (s['no_frames'] != null) {
      PerfOverrides.noFrames = s['no_frames'] == true;
      FrameStats.mark('ap no_frames ${PerfOverrides.noFrames}');
    }
    if (s['no_wallpaper'] != null) {
      PerfOverrides.noWallpaper = s['no_wallpaper'] == true;
      FrameStats.mark('ap no_wallpaper ${PerfOverrides.noWallpaper}');
    }
    if (s['no_edge_fade'] != null) {
      PerfOverrides.noEdgeFade = s['no_edge_fade'] == true;
      FrameStats.mark('ap no_edge_fade ${PerfOverrides.noEdgeFade}');
    }
    if (s['no_top_blur'] != null) {
      PerfOverrides.noTopBlur = s['no_top_blur'] == true;
      FrameStats.mark('ap no_top_blur ${PerfOverrides.noTopBlur}');
      WidgetsBinding.instance.reassembleApplication();
    }
    if (s['no_nav_blur'] != null) {
      PerfOverrides.noNavBlur = s['no_nav_blur'] == true;
      FrameStats.mark('ap no_nav_blur ${PerfOverrides.noNavBlur}');
      WidgetsBinding.instance.reassembleApplication();
    }
    if (s['layers'] == true) _dumpLayers();
    if (s['owners'] == true) _dumpOwners();
    if (s['shot'] != null) await _shot('${s['shot']}');

    if (s['island_groups'] != null) {
      PerfOverrides.islandGroupsOff = s['island_groups'] != true;
      FrameStats.mark('ap island_groups ${!PerfOverrides.islandGroupsOff}');
      WidgetsBinding.instance.reassembleApplication();
    }
    if (s['cheap_fades'] != null) {
      PerfOverrides.cheapFadesOff = s['cheap_fades'] != true;
      FrameStats.mark('ap cheap_fades ${!PerfOverrides.cheapFadesOff}');
      WidgetsBinding.instance.reassembleApplication();
    }
    // Опыт: «жидкое стекло» на лету, без сохранения в настройки.
    if (s['glass'] != null) {
      GlassPrefs.enabled.value = s['glass'] == true;
      FrameStats.mark('ap glass ${GlassPrefs.enabled.value}');
    }
    if (s['no_backdrop'] != null) {
      PerfOverrides.noBackdrop = s['no_backdrop'] == true;
      FrameStats.mark('ap no_backdrop ${PerfOverrides.noBackdrop}');
      WidgetsBinding.instance.reassembleApplication();
    }
    if (s['content_fps'] != null) {
      PerfOverrides.contentFpsOff = s['content_fps'] != true;
      FrameStats.mark('ap content_fps ${!PerfOverrides.contentFpsOff}');
    }
  }

  static void _emit(PointerEvent e) =>
      GestureBinding.instance.handlePointerEvent(e);

  /// Время события — в шкале кадров движка, как у настоящих касаний. В
  /// шкале «эпохи» сглаживание касаний (`resamplingEnabled`) ждало события
  /// «из будущего» вечно и гнало 60 к/с без остановки (замер 903).
  static Duration Function() _clock() {
    final base = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final sw = Stopwatch()..start();
    return () => base + sw.elapsed;
  }

  static Future<void> _drag(Offset a, Offset b, int ms) async {
    final id = ++_pointer;
    final t0 = DateTime.now();
    final ts = _clock();
    _emit(PointerDownEvent(pointer: id, position: a, timeStamp: ts()));
    var last = a;
    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 8));
      final k = (DateTime.now().difference(t0).inMilliseconds / ms).clamp(0.0, 1.0);
      final p = Offset.lerp(a, b, k)!;
      _emit(PointerMoveEvent(pointer: id, position: p, delta: p - last, timeStamp: ts()));
      last = p;
      if (k >= 1) break;
    }
    _emit(PointerUpEvent(pointer: id, position: last, timeStamp: ts()));
  }

  static Future<void> _tap(Offset p) async {
    final id = ++_pointer;
    final ts = _clock();
    _emit(PointerDownEvent(pointer: id, position: p, timeStamp: ts()));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    _emit(PointerUpEvent(pointer: id, position: p, timeStamp: ts()));
  }

  static Iterable<(String, Rect)> _visibleTexts() sync* {
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return;
    final screen = Offset.zero & _screen;
    final found = <(String, Rect)>[];
    void visit(Element e) {
      final r = e.renderObject;
      if (e is RenderObjectElement && r is RenderParagraph && r.attached && r.hasSize) {
        final t = r.text.toPlainText().trim();
        if (t.isNotEmpty) {
          final rect = MatrixUtils.transformRect(r.getTransformTo(null), Offset.zero & r.size);
          if (rect.overlaps(screen)) found.add((t, rect));
        }
      }
      e.visitChildren(visit);
    }

    root.visitChildren(visit);
    yield* found;
  }

  static Offset? _findText(String needle) {
    for (final (t, r) in _visibleTexts()) {
      if (t.contains(needle)) return r.center;
    }
    return null;
  }

  static void _dump() {
    final s = _screen;
    for (final (t, r) in _visibleTexts()) {
      final short = t.length > 40 ? t.substring(0, 40) : t;
      FrameStats.mark(
        'ap dump ${(r.center.dx / s.width).toStringAsFixed(2)},'
        '${(r.center.dy / s.height).toStringAsFixed(2)} ${short.replaceAll('\n', ' ')}',
      );
    }
  }

  /// Слои, которые станут отдельными проходами видеочипа: размытия, маски,
  /// прозрачность, фильтры — с местом на экране (логические точки) и
  /// признаком общей группы размытия.
  static void _dumpLayers() {
    for (final view in RendererBinding.instance.renderViews) {
      // ignore: invalid_use_of_protected_member
      final root = view.layer;
      var n = 0;
      String r(Rect x) =>
          '${x.left.round()},${x.top.round()} ${x.width.round()}x${x.height.round()}';
      void walk(Layer? l, Matrix4 m, Rect? clip, int depth) {
        while (l != null) {
          var mm = m;
          var cc = clip;
          if (l is OffsetLayer && l.offset != Offset.zero) {
            mm = m.clone()..translateByDouble(l.offset.dx, l.offset.dy, 0, 1);
          }
          if (l is TransformLayer && l.transform != null) {
            mm = m.multiplied(l.transform!);
          }
          Rect? local;
          if (l is ClipRectLayer) local = l.clipRect;
          if (l is ClipRRectLayer) local = l.clipRRect?.outerRect;
          if (l is ClipRSuperellipseLayer) local = l.clipRSuperellipse?.outerRect;
          if (l is ClipPathLayer) local = l.clipPath?.getBounds();
          if (local != null) {
            final g = MatrixUtils.transformRect(mm, local);
            cc = clip == null ? g : clip.intersect(g);
          }
          String? what;
          if (l is BackdropFilterLayer) {
            what = 'BACKDROP ${l.backdropKey != null ? 'grp${l.backdropKey.hashCode % 1000}' : 'solo'} ${l.filter}';
          } else if (l is ShaderMaskLayer) {
            what = 'MASK ${r(MatrixUtils.transformRect(mm, l.maskRect ?? Rect.zero))}';
          } else if (l is OpacityLayer && (l.alpha ?? 255) < 255) {
            what = 'OPACITY ${l.alpha}';
          } else if (l is ColorFilterLayer) {
            what = 'COLORFILTER';
          } else if (l is ImageFilterLayer) {
            what = 'IMAGEFILTER ${l.imageFilter}';
          }
          if (what != null) {
            n++;
            FrameStats.mark('ap layer d$depth ${cc == null ? 'noclip' : r(cc)} $what');
          }
          if (l is ContainerLayer) walk(l.firstChild, mm, cc, depth + 1);
          l = l.nextSibling;
        }
      }

      walk(root, Matrix4.identity(), null, 0);
      FrameStats.mark('ap layers total $n');
    }
  }

  /// Чьи слои прозрачности: цепочка типов элементов над каждым
  /// RenderOpacity/RenderAnimatedOpacity с прозрачностью между 0 и 1.
  static void _dumpOwners() {
    void visit(Element e) {
      final r = e.renderObject;
      if (e is RenderObjectElement && r is RenderBox && r.attached && r.hasSize) {
        double? op;
        if (r is RenderOpacity) op = r.opacity;
        if (r is RenderAnimatedOpacity) op = r.opacity.value;
        if (e.widget is ColorFiltered) op = 0.5;
        if (op != null && op > 0.01 && op < 0.99) {
          final chain = <String>[];
          e.visitAncestorElements((a) {
            final t = a.widget.runtimeType.toString();
            if (!t.startsWith('_') || chain.length < 3) chain.add(t);
            return chain.length < 9;
          });
          final g = MatrixUtils.transformRect(
            r.getTransformTo(null),
            Offset.zero & r.size,
          );
          FrameStats.mark(
            'ap owner ${op.toStringAsFixed(2)} '
            '${g.left.round()},${g.top.round()} ${g.width.round()}x${g.height.round()} '
            '${chain.join(' < ')}',
          );
        }
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
  }

  /// Снимок экрана из дерева слоёв (с размытиями и стеклом) в документы
  /// приложения: shot_<имя>.png.
  static Future<void> _shot(String name) async {
    final view = RendererBinding.instance.renderViews.first;
    // ignore: invalid_use_of_protected_member
    final layer = view.layer;
    if (layer is! OffsetLayer) return;
    final dpr = view.flutterView.devicePixelRatio;
    final img = await layer.toImage(Offset.zero & (view.size * dpr));
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    if (bytes == null) return;
    final dir = await getApplicationDocumentsDirectory();
    await File('${dir.path}/shot_$name.png').writeAsBytes(bytes.buffer.asUint8List());
    FrameStats.mark('ap shot $name');
  }

  static NavigatorState? _topNavigator() {
    NavigatorState? best;
    void visit(Element e) {
      if (e is StatefulElement && e.state is NavigatorState) {
        final n = e.state as NavigatorState;
        if (n.canPop()) best = n;
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return best;
  }
}
