// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Выключатели ТЗ «Быстро как Telegram — без единой визуальной потери»
/// (docs/TZ_PERF_NO_VISUAL_LOSS_2026-12.md, 04.12.2026).
///
/// Каждый пункт — отдельный выключатель: `false` возвращает прежнее
/// поведение одной строкой. Видимое на экране ни один из них не меняет.
library;

/// Э4: сторож связи при здоровых keys и relay опрашивает `/health` не каждые
/// 3 с, а раз в [kPerfHealthyCheckInterval]. Сбой — снова каждые 3 с.
const bool kPerfHealthBackoff = true;

/// Э4: как часто проверять `/health`, пока связь здорова.
const Duration kPerfHealthyCheckInterval = Duration(seconds: 30);

/// Э2: «застывшее стекло» — острова шапки чата рисуют готовое размытие,
/// пока под ними (с запасом на радиус размытия) ничего не меняется.
/// Вдобавок доля `perf1.frozen_glass_share` в подписанном конфиге
/// (в проверочной сборке включено). `false` — прежнее живое размытие.
const bool kPerfFrozenGlass = true;

/// Э3а: живое содержимое (эмодзи-статусы Noto 30 к/с, стикеры «Pixel»
/// 12 к/с) просит кадр экрана с частотой своей анимации, а не 60 раз в
/// секунду. Кадров анимации ровно столько же — пропадают только пустые
/// кадры экрана. `false` — снова 60.
const bool kPerfContentFps = true;

/// Затухание списков у краёв (ContentEdgeFade) без отдельного слоя: вместо
/// маски по всему списку поверх полос рисуется фон страницы с обратной
/// прозрачностью — картинка та же (строка·α + фон·(1−α)), проход видеочипа
/// на весь экран пропадает. Свой «Фон» из «Оформления» — по-старому, маской.
/// `false` — снова маска везде.
const bool kPerfCheapFades = true;

/// Мини-галерея профилей (Фото/Видео/GIF): строить и грузить только плитки
/// рядом с экраном, как Telegram (05.12.2026). Вид тот же. `false` — как было
/// (все плитки сразу).
const bool kPerfLazyGallery = true;

/// Э1: стеклянные острова одного ряда (шапка главной, кнопки и верх профиля)
/// — фигуры одного слоя стекла, а не каждый свой слой. Одно чтение фона на
/// размытие и одно на стекло вместо двух на каждый остров. Слияние фигур
/// выключено (blend 0), поэтому острова не «слипаются». `false` — как было.
const bool kPerfIslandGroups = true;

/// Проверочные сборки: автопилот замеров (`diagnostics/perf_autopilot.dart`)
/// выключает пункты на лету, чтобы «было» и «стало» снимать на одной сборке.
/// В обычных сборках автопилота нет, и значения не меняются.
abstract final class PerfOverrides {
  static bool contentFpsOff = false;

  /// Опыт: острова без размытия (подложка та же) — сколько стоит размытие.
  static bool noBackdrop = false;

  /// Опыт: без рамок аватаров.
  static bool noFrames = false;

  /// Опыт: без обоев чата.
  static bool noWallpaper = false;

  /// Опыт: без затухания списков у краёв (ContentEdgeFade).
  static bool noEdgeFade = false;

  /// A/B: затухание списков снова маской (как до kPerfCheapFades).
  static bool cheapFadesOff = false;

  /// A/B: Э1 — острова снова каждый своим слоем.
  static bool islandGroupsOff = false;

  /// Опыт: размытие под верхней полосой затухания (SystemTopFadeLayer).
  static bool noTopBlur = false;

  /// Опыт: размытие нижней панели вкладок (AppShell).
  static bool noNavBlur = false;
}

/// Э1 с учётом A/B проверочной сборки.
bool get perfIslandGroups => kPerfIslandGroups && !PerfOverrides.islandGroupsOff;

/// Дешёвое затухание с учётом A/B проверочной сборки.
bool get perfCheapFades => kPerfCheapFades && !PerfOverrides.cheapFadesOff;

/// Э3а с учётом A/B проверочной сборки.
bool get perfContentFps => kPerfContentFps && !PerfOverrides.contentFpsOff;
