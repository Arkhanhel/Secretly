// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// · Закреплённое — ОСТРОВОК синей плёнки, а не полоса во всю ширину.
//
// ЧТО БЫЛО. Сперва полоса красилась `elevated` — тем же тоном, что баннер
// поиска и всплывающие карточки, — и под шапкой читалась как «ещё одна
// полоска интерфейса». Синяя плёнка это поправила, но форма осталась полосой:
// закреплённое по-прежнему выглядело частью оконной обвязки, а не сообщением,
// которое кто-то поднял НАД разговором.
//
// Островок ставит его в один ряд с плашкой созвона сверху: обе одной формы и
// разного цвета по смыслу — синий «закреплено», зелёный «говорят». Полосы во
// всю ширину остались только у настоящей обвязки: шапки, полосы тем, поиска.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

void main() {
  final panel = File(
    'lib/ui/desktop/chat/chat_thread_panel.dart',
  ).readAsStringSync();

  // 01.12.2026: плашка — остров стекла по макету «Desktop Islands», как
  // шапка переписки; закреплённых — список, общий с телефоном.
  test('· остров стекла: скругление 22, тень островов, без полосы', () {
    final i = panel.indexOf('class _PinnedBar');
    final body = panel.substring(i, (i + 2600).clamp(0, panel.length));
    expect(body.contains('DesktopGlass('), isTrue);
    expect(body.contains('radius: 22'), isTrue);
    expect(body.contains('boxShadow: listIslandShadow(c)'), isTrue);
    expect(body.contains('border: Border(\n          bottom:'), isFalse);
  });

  test('🔴 закреплённых несколько — «N из M» и деления; открепить — по праву', () {
    expect(panel.contains('l10n.desktopThreadPinnedOf('), isTrue);
    expect(panel.contains('class _PinTicks'), isTrue);
    // Открепить — только тому, кому это позволено.
    expect(panel.contains('tooltip: l10n.unpin'), isTrue);
    expect(panel.contains('if (onUnpin != null)'), isTrue);
  });

  test('островок созвона той же формы, что закреплённое', () {
    // Переход у одного островка и ровный тон у соседнего читались бы как два
    // разных вида плашек.
    final banner = File(
      'lib/ui/desktop/chat/room_call_banner.dart',
    ).readAsStringSync();
    expect(banner.contains('BorderRadius.circular(DRadii.lg)'), isTrue);
    expect(banner.contains('color: c.success.withValues(alpha: 0.12)'), isTrue);
    expect(banner.contains('gradient: LinearGradient'), isFalse);
    expect(
      banner.contains('EdgeInsets.fromLTRB(12, 6, 12, 0)'),
      isTrue,
    );
  });

  test('подпись — акцентом по стеклу, жирная и мелкая', () {
    // Своей заливки у плашки больше нет: акцент читается на стекле.
    final i = panel.indexOf('l10n.desktopThreadPinned,');
    final body = panel.substring(i, i + 420);
    expect(body.contains('color: c.accentPrimary'), isTrue);
    expect(body.contains('fontSize: 11.5'), isTrue);
    expect(body.contains('fontWeight: FontWeight.w700'), isTrue);
  });

  test('светлый акцент — токен, а не хекс на месте', () {
    expect(kDColorsDark.accentSoft.toARGB32(), 0xFF9AC5FA);
    // И в светлой теме он свой: там светлее фона не бывает.
    expect(kDColorsLight.accentSoft == kDColorsDark.accentSoft, isFalse);
  });
}
