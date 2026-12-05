// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ОФИЦИАЛЬНЫЙ ЧАТ «SECRETLY» НА ПК (01.12.2026, N3 паритета с 1.9.2).
//
// Хранилище общее с телефоном; на ПК не было ни строки, ни ленты. Строка —
// как у телефона: только во «Всех» личных чатах, важное непрочитанное
// поднимает её наверх; лента — экран телефона целиком, окном; меню чата
// (архив, удалить) к ней не относится.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  test('🔴 строка — из общего хранилища, только во «Всех» личных', () {
    final s = _read('lib/ui/desktop/app/desktop_chats_section.dart');
    final i = s.indexOf('List<ChatListItem> _withOfficialRow(');
    final body = s.substring(i, i + 1800);
    expect(body, contains('widget.filter == ConversationFilter.groups'));
    expect(body, contains('_category != ChatCategoryIds.all'));
    expect(body, contains('store.isFor(widget.controller.profileId)'));
    expect(body, contains('summary.importantUnread && !muted'));
  });

  test('нажатие открывает ленту телефона окном, а не переписку', () {
    final s = _read('lib/ui/desktop/app/desktop_chats_section.dart');
    expect(s, contains('if (id == kOfficialConvoId) {'));
    expect(s, contains('OfficialChatScreen(controller: widget.controller)'));
  });

  test('у строки нет меню переписки; пустое меню не показывается', () {
    final panel = _read('lib/ui/desktop/chat/chat_list_panel.dart');
    expect(
      panel,
      contains('if (item.id == kOfficialConvoId) return const <List<CtxMenuItem>>[];'),
    );
    final menu = _read('lib/ui/desktop/primitives/context_menu.dart');
    expect(menu, contains('sections.every((s) => s.isEmpty)'));
  });
}
