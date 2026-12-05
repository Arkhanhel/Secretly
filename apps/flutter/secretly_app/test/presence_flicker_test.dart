// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Владелец 04.12.2026: «зашёл в чат с тем, кто онлайн, — первые 2–3 секунды
// моргает "онлайн" и "заходил"». Шапка чата, строка комнаты и профиль
// собеседника не должны начинать с «был(а) недавно», пока база не ответила.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('🔴 сторож: шапка 1:1 начинает с присутствия из списка чатов', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    // Онлайн: первый кадр — из cachedConversation, дальше — последний ответ.
    expect(chat, contains('_headerStatusLast ??'));
    expect(chat, contains('.isConversationPeerOnlineCached('));
    expect(chat, contains('next.then((v) => _headerStatusLast = v'));
    // «Был(а)»: запрос не на каждую перерисовку, первый кадр — из списка.
    expect(
      chat,
      isNot(contains('future: controller.peerLastSeenMsForConversation(')),
    );
    expect(chat, contains('future: lastSeenFuture(),'));
    expect(chat, contains('initialData: lastSeenInitial,'));
    expect(chat, contains('.peerLastSeenMsCached('));
    // Память видимого «был(а)» — только из ответа с учётом приватности.
    final ctl = File('lib/app/app_controller.dart').readAsStringSync();
    expect(ctl, contains('_peerLastSeenMemo[id] = v;'));
    expect(ctl, contains('final v = await _peerLastSeenMsForConversation(convoId);'));
  });

  test('🔴 сторож: строка «в сети» комнаты не мигает пустотой', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains('initialData: _lastOnline[convoId],'));
    expect(chat, contains('initialData: cached,'));
    expect(chat, contains('fallback: fallback,'));
  });

  test('🔴 сторож: профиль собеседника — присутствие с первого кадра', () {
    final s = File('lib/ui/contact_details_screen.dart').readAsStringSync();
    expect(s, contains('isOnline: known?.isOnline ?? false,'));
    expect(s, contains('lastSeenAtMs: known?.peerLastSeenAtMs,'));
  });

  test('🔴 сторож: закреплённые и профиль комнаты — с первого кадра', () {
    final chat = File('lib/ui/chat_screen.dart').readAsStringSync();
    expect(chat, contains("cachedPrefs?.getString(_pinnedMessagesPrefKey()),"));
    final room = File('lib/ui/room_details_screen.dart').readAsStringSync();
    expect(room, contains('final remembered = _vmByRoom[widget.groupId];'));
    expect(room, contains('muted: known?.muted ?? false,'));
    expect(room, contains('if (!vm.isSeed) _vmByRoom[widget.groupId] = vm;'));
    final contact = File('lib/ui/contact_details_screen.dart').readAsStringSync();
    expect(contact, contains('autoDeleteSeconds: known?.autoDeleteSeconds,'));
  });

  test('🔴 сторож: остальные «моргания» из разбора 04.12.2026', () {
    String src(String f) => File(f).readAsStringSync();
    final chat = src('lib/ui/chat_screen.dart');
    // Права комнаты (поле ввода) и созвон в шапке — последние известные.
    expect(chat, contains('final policy = _roomPolicyMemo[widget.convoId];'));
    expect(chat, contains('_roomPolicyMemo[convoId] = policy;'));
    expect(chat, contains('.cachedRoomCallSync('));
    // «Имя Пишет» — в шапке и в списке.
    expect(chat, contains('controller.conversationTypingDisplayNameCached(convoId)'));
    expect(
      src('lib/ui/chats_screen.dart'),
      contains('controller.conversationTypingDisplayNameCached(convoId)'),
    );
    // Пропущенные звонки в списке, созвоны в комнатах, плашки звонка.
    expect(src('lib/ui/chats_screen.dart'), contains('_missedMemo = _lastMissedByConvo;'));
    final groups = src('lib/ui/groups_screen.dart');
    expect(groups, contains('initialData: _bannerMemo,'));
    expect(groups, contains('_activeCallsMemo = _lastActiveRoomCallsById;'));
    final shell = src('lib/ui/app_shell.dart');
    expect(shell, contains('initialData: _lastReturnCall,'));
    expect(shell, contains('initialData: _liveRoomsMemo,'));
    // Звонки контакта, приватность, Face ID, песни профиля, описание.
    expect(src('lib/ui/contact_details_screen.dart'), contains('.isContactCallsAllowedSync('));
    expect(src('lib/ui/contact_details_screen.dart'), contains('cachedProfileBioSync(pid)'));
    final privacy = src('lib/ui/privacy_screen.dart');
    expect(privacy, contains('initialData: _privacyListsMemo,'));
    expect(privacy, contains('isContactCallsAllowedSync(c.profileId)'));
    expect('initialData: _lastBiometricStatus,'.allMatches(src('lib/ui/security_settings_screen.dart')).length, 2);
    expect(src('lib/ui/profile_screen.dart'), contains('initialData: _profileMusicMetadataResolved[path.trim()],'));
    // «Проверен» — только после свежей проверки, не из памяти.
    expect(src('lib/app/app_controller.dart'), isNot(contains('_contactVerifiedMemo')));
  });
}
