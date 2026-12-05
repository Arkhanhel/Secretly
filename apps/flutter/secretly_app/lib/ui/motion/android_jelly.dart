// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Желейный» Android (04.12.2026, владелец: «чтобы ощущалось как на айфоне,
/// но не так дорого»).
///
/// Правило дешевизны: движение — только сдвиг, масштаб и прозрачность
/// готовых слоёв (страница на время жеста — снимок), без размытия в полёте,
/// без перерисовки всего экрана на каждый кадр жеста.
///
/// Каждый пункт — свой выключатель (откат одной строкой или сборкой с
/// `--dart-define=SECRETLY_ANDROID_JELLY=false` — всё сразу). Только клиент,
/// без сервера; iPhone и компьютер не затрагиваются.
library;

import 'package:flutter/foundation.dart';

import 'motion.dart';

/// Общий выключатель «желейного» Android.
const bool kAndroidJelly = bool.fromEnvironment(
  'SECRETLY_ANDROID_JELLY',
  defaultValue: true,
);

/// «Личные»: пружина, бросок, резина и короткий ход, как на iPhone.
const bool kAndroidJellyPersonal = true;

/// Предпросмотр системного «назад» (Android 14+): страница уходит за
/// пальцем, под ней видна предыдущая.
const bool kAndroidPredictiveBack = true;

/// Острова шапки перетекают между страницами, в том числе в профиль
/// (раскрытие кругом) и обратно; в полёте — тот же матовый остров, что на
/// страницах (сплошная пластина «моргала» в мат в конце перехода).
const bool kAndroidIslandMorph = true;

/// Отпускание кнопки — пружина с перелётом и скоростью, как на iPhone.
const bool kAndroidPressSpring = true;

/// Списки у краёв растягиваются и мягко возвращаются (Android 12+).
const bool kAndroidStretch = true;

/// Отклик — чёткий «тик» мотора (не глушится MIUI, в отличие от
/// «виброотклика при касании»).
const bool kAndroidHapticTick = true;

/// «Желейный» Android действует здесь и сейчас.
bool get androidJellyActive =>
    kAndroidJelly &&
    motionV2Active &&
    defaultTargetPlatform == TargetPlatform.android;
