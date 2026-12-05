// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста»: умные правки (ИИ на устройстве) для редактора —
/// подписи и значки действий поверх [SmartEditService]. 29.11.2026.
library;

import 'package:flutter/material.dart';

import '../../../billing/show_paywall.dart';
import '../../chat_screen_l10n.dart';
import '../../icons/adaptive_icons.dart';
import '../../paywall_screen.dart' show PaywallTrigger;
import 'smart_edit_service.dart';
import 'text_studio_tools.dart';

/// Подключение для редактора. Действия, которых нет на устройстве, не
/// показываются; модели нет вовсе — кнопки ✨ нет.
StudioSmartEdits textStudioSmartEdits({required bool Function() unlocked}) {
  return StudioSmartEdits(
    unlocked: unlocked,
    openPaywall: (context) => showPaywall(context, PaywallTrigger.general),
    actions: (context, lang) async {
      final a = await SmartEditService.instance.availability(languageCode: lang);
      if (!a.available || a.actions.isEmpty || !context.mounted) return null;
      return <StudioAiAction>[
        for (final act in SmartEditAction.values)
          if (a.actions.contains(act)) _actionFor(act, context),
      ];
    },
    run: (text, id, instruction, lang) => SmartEditService.instance.run(
      text: text,
      action: SmartEditAction.values.firstWhere(
        (a) => a.name == id,
        orElse: () => SmartEditAction.fixErrors,
      ),
      customInstruction: instruction,
      languageCode: lang,
    ),
  );
}

StudioAiAction _actionFor(SmartEditAction a, BuildContext context) {
  String t(String ru, String en, String uk) =>
      chatText(context, ru: ru, en: en, uk: uk);
  switch (a) {
    case SmartEditAction.fixErrors:
      return StudioAiAction(a.name, t('Исправить ошибки', 'Fix mistakes', 'Виправити помилки'), AdaptiveIcons.spellcheck_rounded);
    case SmartEditAction.shorter:
      return StudioAiAction(a.name, t('Короче', 'Shorter', 'Коротше'), AdaptiveIcons.format_clear_rounded);
    case SmartEditAction.clearer:
      return StudioAiAction(a.name, t('Понятнее', 'Clearer', 'Зрозуміліше'), AdaptiveIcons.auto_fix_high_rounded);
    case SmartEditAction.formal:
      return StudioAiAction(a.name, t('Деловой тон', 'Formal tone', 'Діловий тон'), AdaptiveIcons.text_fields_rounded);
    case SmartEditAction.friendly:
      return StudioAiAction(a.name, t('Дружеский тон', 'Friendly tone', 'Дружній тон'), AdaptiveIcons.auto_awesome_rounded);
    case SmartEditAction.asList:
      return StudioAiAction(a.name, t('Списком', 'As a list', 'Списком'), AdaptiveIcons.format_list_bulleted_rounded);
    case SmartEditAction.summary:
      return StudioAiAction(a.name, t('Суть в двух предложениях', 'Summary in two sentences', 'Суть у двох реченнях'), AdaptiveIcons.format_quote_rounded);
    case SmartEditAction.custom:
      return StudioAiAction(a.name, t('Свой запрос…', 'Custom request…', 'Свій запит…'), AdaptiveIcons.edit_rounded);
  }
}
