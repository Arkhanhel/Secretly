// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/material.dart';

import '../../design/tokens.dart';
import '../../primitives/hover_listener.dart';

/// Полоса вкладок правой панели: «Инфо · Участники · Медиа».
///
/// 🔴 ЗАЧЕМ ВКЛАДКИ, ЕСЛИ РАНЬШЕ ВСЁ БЫЛО ОДНИМ СВИТКОМ.
///
/// Панель подробностей комнаты была одной непрерывной лентой: обложка,
/// портрет, кнопки, темы, описание, сведения, переключатели чата, заявки,
/// список участников, забаненные — и в самом низу галерея, у которой СВОИ
/// четыре вкладки. Получалась прокрутка внутри прокрутки и экран на три
/// высоты окна: чтобы дойти до медиа, нужно было проехать мимо всех
/// участников, а чтобы вернуться к переключателю «в архив» — проехать обратно.
///
/// Вкладки режут это на три коротких экрана. Ни один из них не длиннее панели,
/// у каждого своя прокрутка, и переход между ними стоит одного нажатия вместо
/// десяти оборотов колеса.
///
/// Шапка (портрет, имя, кнопки действий) остаётся НАД полосой и не уезжает:
/// она отвечает на вопрос «с кем я», а он не зависит от выбранной вкладки.
class DetailsTabs extends StatelessWidget {
  const DetailsTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  /// Пружина «как у iPhone» — подсветка переезжает с лёгким перелётом.
  static const Cubic _spring = Cubic(0.34, 1.3, 0.64, 1);

  /// · ВКЛАДКИ КАПСУЛОЙ (01.12.2026, макет «Desktop Islands», владелец:
  /// «кнопки в стиле мака, как внутри приложения»): сегменты в общей капсуле,
  /// подсветка выбранного переезжает пружиной — как «Чаты · Комнаты» внизу
  /// левой панели и переключатели iOS.
  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    if (tabs.length < 2) return const SizedBox.shrink();
    final reduce = DMotion.reduced(context);
    final track = c.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.05);
    final thumb = c.isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Container(
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: track,
          borderRadius: BorderRadius.circular(18),
        ),
        child: LayoutBuilder(
          builder: (ctx, box) {
            final w = box.maxWidth / tabs.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 440),
                  curve: _spring,
                  left: w * index.clamp(0, tabs.length - 1),
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: thumb,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: c.isDark ? 0.25 : 0.10,
                          ),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == index,
                          child: HoverListener(
                            onTap: () => onChanged(i),
                            cursor: SystemMouseCursors.click,
                            builder: (ctx, hovered, pressed) {
                              final active = i == index;
                              return AnimatedScale(
                                scale: pressed ? 0.95 : 1,
                                duration: DMotion.of(
                                  context,
                                  pressed ? DMotion.press : DMotion.release,
                                ),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: AnimatedDefaultTextStyle(
                                      duration: DMotion.of(
                                        context,
                                        DMotion.medium,
                                      ),
                                      style: DType.label.copyWith(
                                        fontSize: 13,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: active || hovered
                                            ? c.textPrimary
                                            : c.textSecondary,
                                      ),
                                      child: Text(tabs[i]),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
