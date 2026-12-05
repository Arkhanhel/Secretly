// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ЛЕВАЯ ПАНЕЛЬ ОСТРОВАМИ ВМЕСТО РЕЙКИ (01.12.2026, макет владельца
// «Secretly Desktop Islands»).
//
// Что закреплено здесь:
//   · рейки нет — разделы переключаются нижними островами «Чаты · Комнаты»;
//   · «Профиль» и «Настройки» — левый нижний остров;
//   · звонки — кнопкой в верхнем острове рядом с поиском;
//   · свёрнутая панель — столбик значков: острова встают вертикально, подписи
//     уходят в подсказки;
//   · темы открытой комнаты — деревом под ней, с «Новой темой» в конце;
//   · склад выбора не отдаёт под новой комнатой темы прежней.
//
// Снимки: SECRETLY_SHOTS=<папка> flutter test test/desktop_nav_islands_test.dart

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/message_command_utils.dart' show RoomTopicRef;
import 'package:secretly_app/calls/call_state.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/desktop/calls/active_call_bar.dart';
import 'package:secretly_app/app/app_controller.dart' show Conversation;
import 'package:secretly_app/ui/desktop/chat/chat_list_panel.dart';
import 'package:secretly_app/ui/desktop/chat/chat_thread_panel.dart';
import 'package:secretly_app/ui/desktop/chat/message_bubble.dart' show MessageData;
import 'package:secretly_app/ui/desktop/chat/details/desktop_selection_store.dart';
import 'package:secretly_app/ui/desktop/chat/list_top_islands.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';
import 'package:secretly_app/ui/desktop/shell/desktop_shell.dart';
import 'package:secretly_app/ui/desktop/shell/list_thread_split.dart';
import 'package:secretly_app/ui/desktop/shell/nav_islands.dart';
import 'package:secretly_app/ui/desktop/shell/pane_widths.dart';
import 'package:secretly_app/ui/desktop/shell/sidebar.dart';
import 'package:shared_preferences/shared_preferences.dart';

final String? _shots = Platform.environment['SECRETLY_SHOTS'];
final GlobalKey _shotKey = GlobalKey();

Future<void> _loadFonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>;
  for (final entry in manifest) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List<dynamic>)) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _shoot(WidgetTester t, String name) async {
  final dir = _shots;
  if (dir == null || dir.isEmpty) return;
  await t.runAsync(() async {
    final b =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

const _items = <ChatListItem>[
  ChatListItem(
    id: 'team',
    name: 'Команда Secretly',
    preview: 'Сборка 1.9.3 готова к проверке',
    previewAuthor: 'Марк',
    time: '13:47',
    kind: ChatKind.group,
    unread: 12,
    mention: true,
  ),
  ChatListItem(
    id: 'family',
    name: 'Семья',
    preview: 'Заберёшь нас в шесть?',
    previewAuthor: 'Мама',
    time: '14:10',
    kind: ChatKind.group,
    unread: 3,
  ),
  ChatListItem(
    id: 'anna',
    name: 'Анна Ковальчук',
    preview: 'Выложила новую версию списка комнат',
    time: '13:20',
    online: true,
  ),
  ChatListItem(
    id: 'film',
    name: 'Клуб плёночной фотографии',
    preview: 'Кто едет на выходных в Карпаты?',
    previewAuthor: 'Вера',
    time: '13:50',
    kind: ChatKind.group,
    unread: 41,
    muted: true,
  ),
  ChatListItem(
    id: 'hike',
    name: 'Походы',
    preview: 'Маршрут на субботу готов, глянь',
    previewAuthor: 'Илья',
    time: 'Вчера',
    kind: ChatKind.group,
  ),
];

const _topics = <RoomTopicRef>[
  RoomTopicRef(id: 'design', title: 'дизайн', createdAtMs: 1),
  RoomTopicRef(id: 'release', title: 'релизы', createdAtMs: 2),
  RoomTopicRef(id: 'bugs', title: 'баги', createdAtMs: 3),
];

class _Harness {
  DesktopSection section = DesktopSection.rooms;
  DesktopShellApi? api;
  int composes = 0;
  int creates = 0;
  final List<DesktopSection> selected = <DesktopSection>[];
}

Future<_Harness> _pump(
  WidgetTester t, {
  bool compact = false,
  Brightness brightness = Brightness.dark,
  ValueNotifier<CallState>? call,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'desktop_pane_list_compact_v1': compact,
    'desktop_pane_list_w_v1': 360.0,
  });
  t.view.physicalSize = const Size(1280, 820);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  final h = _Harness();
  final colors = brightness == Brightness.dark ? kDColorsDark : kDColorsLight;
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RepaintBoundary(
        key: _shotKey,
        child: DColors(
          colors: colors,
          child: DesktopShell(
            initialSection: DesktopSection.rooms,
            activeCallIslandBuilder: call == null
                ? null
                : (isCompact) => DesktopActiveCallBar(
                    island: true,
                    compact: isCompact,
                    titleFor: (_) => '',
                    onReturn: (_, _) {},
                    onToggleMic: () async {},
                    direct: call,
                    onDirectReturn: () {},
                    onDirectToggleMic: () async {},
                    onDirectEnd: () {},
                  ),
            navIslandsBuilder: (ctx, active, onSelect, isCompact) =>
                DesktopNavIslands(
                  active: active,
                  onSelect: (s) {
                    h.selected.add(s);
                    onSelect(s);
                  },
                  compact: isCompact,
                  data: const NavIslandsData(
                    chatsUnread: 5,
                    roomsUnread: 15,
                    selfName: 'Юрий А',
                    // Рамка профиля должна быть видна поверх портрета.
                    selfFrameId: 'gold',
                  ),
                ),
            contentBuilder: (ctx, section, a) {
              h.api = a;
              h.section = section;
              return ListThreadSplit.fromApi(
                a,
                list: ChatListPanel(
                  width: a.listWidth,
                  compact: a.listCompact,
                  onExpand: a.onListExpand,
                  islandHeader: true,
                  items: _items,
                  selectedId: 'team',
                  onSelect: (_) {},
                  topics: _topics,
                  currentTopicId: 'design',
                  topicUnread: const <String, int>{'': 3, 'bugs': 2},
                  onSelectTopic: (_) {},
                  onCreateTopic: () => h.creates++,
                  onOpenCalls: () => a.selectSection(DesktopSection.calls),
                  onOpenSpotlight: () {},
                  onCompose: (_) async => h.composes++,
                ),
                thread: ChatThreadPanel(
                  header: const ChatHeader(
                    name: 'Команда Secretly',
                    status: '14 участников, 5 в сети',
                  ),
                  isDirect: false,
                  onCall: () {},
                  onVideoCall: () {},
                  onToggleSearch: () {},
                  onToggleDetails: () {},
                  messages: const [
                    MessageData(
                      id: 'm1',
                      authorName: 'Анна Ковальчук',
                      authorSeed: 'anna',
                      text: 'Выложила новую версию списка комнат. Темы '
                          'теперь раскрываются прямо под комнатой.',
                      time: '13:40',
                    ),
                    MessageData(
                      id: 'm2',
                      authorName: 'Марк Литвин',
                      authorSeed: 'mark',
                      text: 'Отлично. Нижние острова — как в мобильной.',
                      time: '13:44',
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  // Рамка профиля и кольцо звонка живые — до полного покоя не дожать.
  await _settle(t);
  return h;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 20; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (_shots != null) await _loadFonts();
  });

  testWidgets('🔴 рейки нет — разделы в нижних островах', (t) async {
    final h = await _pump(t);
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(find.byType(DesktopNavIslands), findsOneWidget);
    // 01.12.2026: в островах только значки, подписи — в подсказках.
    expect(find.text('Чаты'), findsNothing);
    expect(find.byTooltip(RegExp('^Чаты')), findsOneWidget);
    expect(find.byTooltip(RegExp('^Комнаты')), findsOneWidget);
    expect(find.byTooltip(RegExp('^Профиль')), findsOneWidget);
    expect(find.byTooltip(RegExp('^Настройки')), findsOneWidget);
    await _shoot(t, 'islands_dark');

    await t.tap(find.byTooltip(RegExp('^Чаты')));
    await _settle(t);
    expect(h.selected.last, DesktopSection.chats);
    expect(h.section, DesktopSection.chats);
  });

  testWidgets('звонки — кнопкой рядом с поиском', (t) async {
    final h = await _pump(t);
    expect(find.byType(ListSearchIsland), findsOneWidget);
    expect(find.byType(ListActionIsland), findsOneWidget);
    await t.tap(find.byTooltip(RegExp('^Звонки')).first);
    await _settle(t);
    expect(h.section, DesktopSection.calls);
  });

  testWidgets('темы — деревом под открытой комнатой, «Новая тема» последней', (
    t,
  ) async {
    final h = await _pump(t);
    for (final title in ['дизайн', 'релизы', 'баги']) {
      expect(find.text(title), findsOneWidget);
    }
    final newTopic = find.text('Новая тема…');
    expect(newTopic, findsOneWidget);
    // Ветки идут сразу под строкой комнаты, выше следующей комнаты.
    final roomY = t.getTopLeft(find.text('Команда Secretly').first).dy;
    final nextY = t.getTopLeft(find.text('Семья')).dy;
    final topicY = t.getTopLeft(find.text('дизайн')).dy;
    expect(topicY, greaterThan(roomY));
    expect(topicY, lessThan(nextY));
    expect(t.getTopLeft(newTopic).dy, lessThan(nextY));
    await t.tap(newTopic);
    await _settle(t);
    expect(h.creates, 1);
  });

  testWidgets('🔴 свёрнутая панель — столбик значков, острова вертикально', (
    t,
  ) async {
    final h = await _pump(t, compact: true);
    expect(h.api!.listCompact, isTrue);
    expect(h.api!.listWidth, kCompactListWidth);
    // Подписи уходят в подсказки.
    expect(find.text('Чаты'), findsNothing);
    expect(find.byTooltip(RegExp('^Чаты')), findsOneWidget);
    expect(find.byTooltip(RegExp('^Комнаты')), findsOneWidget);
    // Острова уместились в столбик и не вылезли за край панели.
    final islands = t.getRect(find.byType(DesktopNavIslands));
    expect(islands.right, lessThanOrEqualTo(kCompactListWidth));
    expect(t.takeException(), isNull);
    await _shoot(t, 'islands_compact');

    await t.tap(find.byTooltip(RegExp('^Чаты')));
    await _settle(t);
    expect(h.section, DesktopSection.chats);
  });

  testWidgets('светлая тема собирается без переполнений', (t) async {
    await _pump(t, brightness: Brightness.light);
    expect(t.takeException(), isNull);
    await _shoot(t, 'islands_light');
  });

  testWidgets('идущий звонок — островом над нижними, а не полосой', (t) async {
    final call = ValueNotifier<CallState>(
      CallState(phase: CallPhase.connected, peerName: 'Анна Ковальчук'),
    );
    addTearDown(call.dispose);
    await _pump(t, call: call);
    expect(find.text('Анна Ковальчук'), findsWidgets);
    expect(find.byTooltip('Вернуться'), findsOneWidget);
    // Остров звонка стоит над нижними островами.
    final callY = t.getCenter(find.byTooltip('Вернуться')).dy;
    final tabsY = t.getCenter(find.byTooltip(RegExp('^Комнаты'))).dy;
    expect(callY, lessThan(tabsY));
    expect(t.takeException(), isNull);
    await _shoot(t, 'islands_call');
  });

  group('склад выбора: темы своей комнаты', () {
    Conversation room(String id) => Conversation(
      convoId: id,
      peerProfileId: '',
      title: id,
      avatarPath: null,
      lastEventAtMs: 0,
      pinnedAtMs: null,
      muted: false,
      archivedAtMs: null,
      autoDeleteSeconds: 0,
      emoji: null,
    );

    test('🔴 под новой комнатой нет тем прежней', () {
      final store = DesktopChatSelectionStore()..select(room('a'));
      store.publishTopics(
        topics: _topics,
        currentTopicId: 'design',
        unread: const <String, int>{},
      );
      expect(store.topics, hasLength(3));
      store.select(room('b'));
      expect(store.topics, isEmpty);
      expect(store.currentTopicId, isNull);
    });

    test('вернулся в комнату — её темы сразу, пока база дочитывается', () {
      final store = DesktopChatSelectionStore()..select(room('a'));
      store.publishTopics(
        topics: _topics,
        currentTopicId: null,
        unread: const <String, int>{},
      );
      store.select(room('b'));
      store.publishTopics(
        topics: const <RoomTopicRef>[],
        currentTopicId: null,
        unread: const <String, int>{},
      );
      store.select(room('a'));
      expect(store.topics, hasLength(3));
      // Пустой список до чтения базы — «пока не знаю»: показ не гаснет.
      store.publishTopics(
        topics: const <RoomTopicRef>[],
        currentTopicId: null,
        unread: const <String, int>{},
        settled: false,
      );
      expect(store.topics, hasLength(3));
      // База дочитана и тем действительно нет — тогда пусто.
      store.publishTopics(
        topics: const <RoomTopicRef>[],
        currentTopicId: null,
        unread: const <String, int>{},
      );
      expect(store.topics, isEmpty);
    });
  });
}
