// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ПК: доводка до телефона 1.9.2 (01.12.2026, P1–P3, P6).
//
//   · P2 знак «важного» (H2) — у имени в карточке, в своём профиле и в строке
//     личного чата (ebf7b1b0);
//   · P1 уведомления снимаются, когда переписка прочитана — здесь или на
//     телефоне (b7804184);
//   · P3 пропущенные звонки в строке списка; фильтры журнала звонков;
//   · P6 задержка повторной блокировки — выбором, как у телефона.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/l10n/app_localizations_en.dart';
import 'package:secretly_app/l10n/app_localizations_ru.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  test('P2: знак «важного» — там же, где у телефона', () {
    final head = _read('lib/ui/desktop/chat/details/details_headline.dart');
    expect(head, contains('EliteBadgeMark(profileId: eliteProfileId'));
    expect(
      _read('lib/ui/desktop/chat/details/contact_details_view.dart'),
      contains('eliteProfileId: _peerProfileId'),
    );
    expect(
      _read('lib/ui/desktop/chat/details/self_profile_view.dart'),
      contains('eliteProfileId: _c.profileId'),
    );
    expect(
      _read('lib/ui/desktop/chat/chat_list_panel.dart'),
      contains('profileId: item.seed,'),
    );
  });

  test('🔴 P1: уведомления снимаются после прочтения', () {
    final s = _read('lib/ui/desktop/services/desktop_notification_service.dart');
    expect(s, contains('_shownByConvo[evt.convoId] = id;'));
    expect(s, contains('Future<void> clearFor(String convoId)'));
    expect(s, contains('await _plugin.cancel(id);'));
    expect(s, contains('DesktopNotificationWindows.instance.dismissFor(convoId)'));
    // Прочитано на телефоне — тоже снимается: смотрим непрочитанное.
    expect(s, contains('if ((unread[convoId] ?? 0) == 0) await clearFor(convoId);'));
  });

  test('P3: пропущенные в строке — общим запросом; фильтры журнала', () {
    final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
    expect(chats, contains('widget.controller.missedCallCountsByConvoIds('));
    expect(chats, contains('missedCalls: _missedByConvo[c.convoId] ?? 0'));
    final calls = _read('lib/ui/desktop/app/desktop_calls_section.dart');
    expect(calls, contains('e.result == CallRecordResult.missed'));
    expect(calls, contains('l10n.desktopCallsFilterMissed'));
  });

  test('P3: подпись счётчика пропущенных склоняется', () {
    final ru = AppLocalizationsRu();
    expect(ru.desktopChatsMissedCalls(1), '1 пропущенный звонок');
    expect(ru.desktopChatsMissedCalls(3), '3 пропущенных звонка');
    expect(ru.desktopChatsMissedCalls(5), '5 пропущенных звонков');
    expect(AppLocalizationsEn().desktopChatsMissedCalls(2), '2 missed calls');
  });

  test('P6: задержка повторной блокировки — те же варианты, что у телефона', () {
    final s = _read('lib/ui/desktop/workspace/settings_workspace.dart');
    expect(s, contains('values: const <int>[0, 15, 30, 60, 300]'));
    expect(s, contains('cfg.copyWith(backgroundGraceSeconds: v)'));
    final phone = _read('lib/ui/security_settings_screen.dart');
    expect(phone, contains('<int>[0, 15, 30, 60, 300]'));
  });

  test('P4: «Поддержать Secretly» — страница телефона окном, кроме iPhone', () {
    final s = _read('lib/ui/desktop/workspace/settings_workspace.dart');
    expect(s, contains('if (donateEntryAvailable)'));
    expect(s, contains('builder: (_) => donateSupportLandingScreen()'));
    // Сердце на ПК бьётся пару раз и затихает — без вечной анимации.
    expect(s, contains('class _HeartPulse'));
    final phone = _read('lib/ui/settings_screen.dart');
    expect(phone, contains('bool get donateEntryAvailable => !Platform.isIOS;'));
  });

  test('P5: полная диагностика телефона — из «Поддержки» окном', () {
    final s = _read('lib/ui/desktop/workspace/settings_workspace.dart');
    expect(s, contains('DiagnosticsScreen(controller: widget.controller)'));
    expect('_fullDiagnosticsCard(),'.allMatches(s).length, 2);
  });
}
