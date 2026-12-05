// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 20–21: поиск по всем чатам смотрел только последние
// 200 событий каждого чата, устаревший поиск шёл до конца, а очистка строки
// его не отменяла. Страницы — по составному курсору
// (`app_db_page_cursor_test.dart`).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _slice(String s, String from, [int len = 4000]) {
  final i = s.indexOf(from);
  expect(i, greaterThanOrEqualTo(0), reason: from);
  return s.substring(i, (i + len).clamp(0, s.length));
}

void main() {
  final app = File('lib/app/app_controller.dart').readAsStringSync();
  final chats = File('lib/ui/chats_screen.dart').readAsStringSync();
  final spot = File('lib/ui/desktop/app/desktop_spotlight.dart').readAsStringSync();

  test('первое совпадение ищется страницами, с отменой и без служебного', () {
    final s = _slice(app, 'Future<String?> searchChatFirstMatch({', 2600);
    expect(s, contains('int scanLimit = 200,'));
    expect(s, contains('isCancelled?.call()'));
    expect(s, contains('loadOlderEvents('));
    expect(s, contains('beforeEventId: last.eventId,'));
    expect(s, contains('isHiddenMessageControlText(raw)'));
    expect(s, contains('visibleMessageText(raw)'));
  });

  test('телефон: 2 000 строк чата, новый запрос и очистка обрывают поиск', () {
    final run = _slice(chats, 'Future<void> _runMessageSearch(String query) async {', 1600);
    expect(run, contains('scanLimit: 2000,'));
    expect(run, contains('isCancelled: stale,'));
    expect(run, contains('} catch (_) {'));
    expect(_slice(chats, 'void _scheduleMessageSearch() {', 400), contains('_searchVersion++;'));
    expect(_slice(chats, 'void _clearSearchState() {', 200), contains('_searchVersion++;'));
  });

  test('ПК: быстрый поиск — 1 000 строк и обрыв по новому запросу', () {
    final run = _slice(spot, 'Future<void> _runMessageSearch(String query, int seq) async {', 1400);
    expect(run, contains('scanLimit: 1000,'));
    expect(run, contains('isCancelled: () => !mounted || seq != _searchSeq,'));
  });
}
