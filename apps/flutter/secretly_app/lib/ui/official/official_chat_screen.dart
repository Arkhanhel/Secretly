// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Экран официального чата «Secretly» на телефоне. Отдельный от
/// `chat_screen.dart`: у него нет поля ввода, нижней панели, вложений,
/// пересылки и меню сообщений — и общий экран чата не меняется.
library;

import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../haptics.dart';
import '../icons/app_icons.dart';
import '../../app/official_feed.dart';
import 'official_post_bubble.dart';
import 'official_chat_texts.dart';
import 'official_chat_view.dart';

class OfficialChatScreen extends StatelessWidget {
  const OfficialChatScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final store = controller.officialChat;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const OfficialChatAvatar(radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  OfficialChatName(
                    animateBadge: true,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    OfficialChatTexts.subtitle(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Что показывать — только когда в сборке есть лента.
          if (store.feedEnabled)
            IconButton(
              key: const ValueKey('official-categories'),
              tooltip: OfficialChatTexts.categories(context),
              icon: const Icon(AppIcons.settings),
              onPressed: () {
                Haptics.tap();
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => OfficialCategoriesSheet(controller: controller),
                );
              },
            ),
          ValueListenableBuilder<bool>(
            valueListenable: store.muted,
            builder: (context, muted, _) => IconButton(
              key: const ValueKey('official-mute'),
              tooltip: muted
                  ? OfficialChatTexts.unmute(context)
                  : OfficialChatTexts.mute(context),
              icon: Icon(
                muted ? AppIcons.bellOff : AppIcons.bell,
              ),
              onPressed: () {
                Haptics.tap();
                store.setMuted(!muted);
              },
            ),
          ),
        ],
      ),
      // Нижней панели нет: написать в официальный чат нельзя.
      body: OfficialChatFeed(
        controller: controller,
        bottomPadding: MediaQuery.paddingOf(context).bottom + 16,
      ),
    );
  }
}

/// «Что показывать»: переключатели категорий. Безопасность — всегда.
class OfficialCategoriesSheet extends StatelessWidget {
  const OfficialCategoriesSheet({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final store = controller.officialChat;
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: ValueListenableBuilder<Set<OfficialCategory>>(
        valueListenable: store.hidden,
        builder: (context, hidden, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                OfficialChatTexts.categories(context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final c in OfficialCategory.values)
              if (c != OfficialCategory.personal)
                SwitchListTile.adaptive(
                  title: Text(officialCategoryLabel(context, c)),
                  value: c == OfficialCategory.security || !hidden.contains(c),
                  onChanged: c == OfficialCategory.security
                      ? null
                      : (v) => store.setCategoryHidden(c, !v),
                ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text(
                OfficialChatTexts.securityAlways(context),
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
