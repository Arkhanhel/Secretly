// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:animations/animations.dart' as material_motion;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/physics.dart' show SpringSimulation, Tolerance;
import 'package:secretly_app/ui/apple_style.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_controller.dart';
import '../rooms/room_call_state.dart';
import '../perf/perf_switches.dart';
import '../security/app_security_manager.dart';
import '../storage/file_exists_cache.dart';
import 'animations/animations.dart';
import 'animations/avatar_bridge_route.dart';
import 'chat_wallpapers.dart' show precacheChatWallpaper;
import 'app_asset_paths.dart';
import 'app_brand_logo.dart';
import 'call_history_screen.dart';
import 'chat/chat_list_row_parts.dart';
import 'chat_screen.dart';
import 'motion/android_jelly.dart';
import 'motion/app_dialogs.dart';
import 'motion/capsule_pulse.dart';
import 'motion/entrance.dart';
import 'motion/glass_match.dart';
import 'motion/glyph_swap.dart';
import 'motion/frame_stats.dart';
import 'motion/island_hero.dart';
import 'motion/list_motion.dart';
import 'motion/marmalade_icons.dart';
import 'motion/motion.dart';
import 'motion/press_feedback.dart';
import 'motion/rolling_text.dart';
import 'motion/spring_page_enter.dart';
import 'motion/spring_value.dart';
import 'own_device_removed_banner.dart';
import 'server_auth_alert_banner.dart';
import 'contact_details_screen.dart';
import 'desktop_chats_workspace.dart';
import 'desktop_surface_policy.dart';
import 'emoji/noto_status_emoji.dart';
import 'premium/cosmetic_animation_scope.dart';
import 'premium/cosmetic_motion_gate.dart';
import 'favorites_title.dart';
import 'icons/app_icons.dart';
import 'l10n.dart';
import 'my_secretly_id_screen.dart';
import 'new_chat_picker_screen.dart';
import 'new_group_screen.dart';
import 'personal_chats_screen.dart';
import 'room_call_screen.dart';
import 'room_details_screen.dart';
import 'security_lock_flow.dart';
import 'security_settings_screen.dart';
import 'settings_screen.dart' show donateEntryAvailable, openDonateSection;
import 'shared_audio_controls.dart';
import 'theme_transition.dart';
import 'wave1_l10n.dart';
import 'widgets/heart_beat_icon.dart';
import 'widgets/app_background.dart' show AppBackground;
import 'app_backdrop.dart' show SilverChrome, isSilverBackdrop;
import 'widgets/apple_menu.dart';
import 'home/home_islands.dart';
import 'home/home_shell_scope.dart';
import 'home/home_top_islands.dart';
import 'widgets/covered_route_media_freeze.dart' show mediaQueryNow;
import 'widgets/avatar_initials.dart';
import 'widgets/framed_avatar.dart';
import 'widgets/chat_list_subtitle_preview.dart';
import 'widgets/content_edge_fade.dart';
import 'widgets/dismiss_keyboard_on_tap.dart';
import 'widgets/secretly_glass_fab.dart';
// Prefixed: `glass_kit` (already used on this screen) exports its own
// GlassContainer, so the two collide unqualified.
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'liquid_glass_flags.dart';
import 'scroll_feel.dart';
import 'widgets/frosted_header_island.dart';
import 'glass/glass_category_strip.dart';
import 'widgets/liquid_glass_segment.dart';
import 'widgets/frosted_top_bar.dart';
import 'widgets/typing_dots.dart';
import 'widgets/room_call_return_banner.dart';
import 'widgets/broken_media_box.dart';
import 'haptics.dart';
import 'package:secretly_app/ui/apple_controls.dart';
import 'package:secretly_app/ui/icons/adaptive_icons.dart';
import 'package:secretly_app/ui/apple_glass.dart';
import 'home/home_back_guard.dart';
import '../app/official_chat.dart';
import 'official/official_chat_screen.dart';
import 'official/official_chat_texts.dart';
import 'official/official_chat_view.dart';
import 'widgets/ios_row_separator.dart';

/// Smart-sorting modes for the Chats tab list (PART 2). Persisted by name to
/// SharedPreferences so an unknown/legacy value fails safe back to [byTime].
enum _ChatsSortMode { byTime, unreadFirst, pinnedFirst }

/// «Личные» на iPhone: шаг пальца [delta] → новый ход. До открытой ([max])
/// — как есть, дальше — резина iOS: чем дальше, тем туже, не больше
/// [stretchMax] сверх открытой.
@visibleForTesting
double personalRubberPull(
  double current,
  double delta, {
  required double max,
  required double stretchMax,
}) {
  var e = current;
  var d = delta;
  if (d > 0 && e < max) {
    final take = math.min(max - e, d);
    e += take;
    d -= take;
  }
  if (d > 0) {
    final over = ((e - max) / stretchMax).clamp(0.0, 1.0);
    e += d * 0.55 * (1 - over) * (1 - over);
  } else {
    e += d;
  }
  return e.clamp(0.0, max + stretchMax).toDouble();
}

/// «Личные» на iPhone: скорость плашки, когда палец отпустил на ходе
/// [extent] (04.12.2026, владелец: «тяну открытые вниз для антистресса —
/// застревание и скачок»). В резине плашка идёт медленнее пальца в наклон
/// резины; полная скорость пальца выстреливала плашку в предел растяжения —
/// она стояла там (застревание) и падала назад (скачок). Наружу — только
/// наклон, к открытой — как есть.
@visibleForTesting
double personalReleaseVelocity(
  double extent,
  double fingerVelocity, {
  required double max,
  required double stretchMax,
  double damping = 1,
}) {
  var v = fingerVelocity * damping;
  if (extent > max && v > 0) {
    final over = ((extent - max) / stretchMax).clamp(0.0, 1.0);
    v *= 0.55 * (1 - over) * (1 - over);
  }
  return v;
}

/// «Личные» на iPhone: открыть ли плашку, когда палец отпустил на доле хода
/// [r] со скоростью [fingerVelocity] (пикселей в секунду, вниз — плюс).
/// Бросок решает раньше положения.
@visibleForTesting
bool personalReleaseOpens(double r, double fingerVelocity) {
  if (kPersonalRow4b) {
    // Как у Telegram: лёгким касанием не открыть — бросок только после
    // четверти хода, положение — после 60 %.
    if (fingerVelocity > 700 && r > 0.25) return true;
    if (fingerVelocity < -350) return false;
    return r >= 0.6;
  }
  if (fingerVelocity > 450 && r > 0.04) return true;
  if (fingerVelocity < -350) return false;
  return r >= 0.5;
}

/// «Личные» строкой (05.12.2026, макет «Личные — открытие», вариант 4b
/// «Строка»): обычная строка чата 68 pt, серый системный аватар с белым
/// замком; справа вместо шеврона — настройки с меню у самого значка. Строка
/// лежит под списком: список отъезжает, она выходит с половинной скоростью,
/// аватар подрастает, замок опускается на место. Ход пальца 130 pt на 68 pt
/// строки — тянуть труднее, как у Telegram. Откат: `false` — прежняя плашка.
const bool kPersonalRow4b = true;

/// Высота строки «Личных» (как строка чата).
/// Строка «как в Telegram» (06.12.2026, владелец: «увеличь и подровняй
/// кружок, чтобы было как в чатах»): той же высоты, что строки чатов (76),
/// кружок — размера портрета (60).
const double kPersonalRowHeight = kChatListTelegramRows ? 76 : 68;

/// «Жидкость» в строке «Личных» (06.12.2026, владелец: «анимацию с цветом
/// для фото, как у нас была раньше»): цвет наливается по строке волной за
/// пальцем, при открытии собирается в каплю и падает в кружок — кружок
/// окрашивается и делает «плюх». Как у прежней плашки. `false` — без неё.
const bool kPersonalRowLiquid = true;

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({
    super.key,
    required this.controller,
    this.desktopShellTab = 0,
  });

  final AppController controller;
  final int desktopShellTab;

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    with TickerProviderStateMixin {
  static const String _noteIconAssetPath = AppAssetPaths.favoritesNotebookSvg;
  // The pull-down gesture now drives ONLY the "Personal" reveal (search is
  // tap-only). So the full pull extent is just the personal travel.
  static const double _personalPullMax = 252;
  static const double _pullExtentMax = _personalPullMax;

  // ── «Личные» на iPhone (04.12.2026, владелец: «мармеладный эффект,
  // правильный отклик на свайп, айфоновское оттягивание») ─────────────────
  // Плашка идёт за пальцем почти 1:1 (путь 120 вместо 252 — раньше палец
  // проходил ~330 pt, а плашка росла на 88), отпускание — пружина островов
  // со скоростью пальца, дальше открытой — резина iOS (плашка тянется и
  // пружинит назад), в момент открытия — пульс капсулы.
  static const double _kPersonalTravelIos = kPersonalRow4b ? 130 : 120;

  /// Сколько ещё тянется дальше открытой (резина), в единицах хода.
  static const double _kPersonalStretchMax = 90;

  /// Новая механика «Личных» действует здесь и сейчас. 04.12.2026: и на
  /// Android («желейный» Android, [kAndroidJellyPersonal]) — пружина, бросок,
  /// короткий ход и кадр только плашки вместо всего экрана.
  static bool get _personalSpring =>
      motionV2Active &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          (androidJellyActive && kAndroidJellyPersonal));

  /// Полный ход открытия.
  static double get _pullMax =>
      _personalSpring ? _kPersonalTravelIos : _pullExtentMax;

  /// Насколько плашка оттянута дальше открытой.
  double get _personalStretch =>
      math.max(0.0, _pullExtent - _pullMax);

  /// Шаг пальца → ход: до открытой — как есть, дальше — резина iOS (чем
  /// дальше, тем туже; дальше [_kPersonalStretchMax] не идёт).
  double _rubberPull(double current, double delta) => personalRubberPull(
    current,
    delta,
    max: _pullMax,
    stretchMax: _kPersonalStretchMax,
  );
  static const double _pullOpenDamping = 0.76;
  static const double _pullCloseDamping = 0.48;
  static const double _collapsedTopListGap = 14;
  static const double _expandedTopListGap = 6;
  // Top-bar matte islands (chat-header style).
  // v2: 44 и капсула 22 — как у Telegram (frosted_header_island.dart).
  static double get _kListIslandHeight => kTopIslandHeight;
  static double get _kListIslandRadius => kTopIslandRadius;
  // Под две кнопки (поиск / «ещё»): «Сортировка» убрана 20.11.2026, и
  // островок стал уже, чтобы кнопки стояли ровно, без пустоты справа.
  static const double _kListActionsIslandWidth = 92;

  // Chat folders + smart sorting (local to this screen, no DB; persisted to
  // SharedPreferences). Fail-safe defaults: folder = 'all', sort = by time.
  static const String _kFolderPrefsKey = 'secretly_chats_folder_v1';
  // Pinned folder strip height: 40 segment + fromLTRB(14,2,14,6) padding.
  // v2: 40 + 4 снизу — от шапки и до музыки/звонка по 4 pt (03.12.2026).
  static double get _kFolderStripHeight =>
      motionV2Active ? 40 + 4 : 40 + 2 + 6;
  static const String _kSortPrefsKey = 'secretly_chats_sort_v1';
  // _activeFolder is either 'all' or a custom folder id from
  // controller.customChatFolders. Anything else fails safe to 'all'.
  String _activeFolder = 'all';
  // Direction of the last folder switch (+1 = moved right, -1 = left). Drives
  // the AnimatedSwitcher slide so the chat list pages the way the finger went.
  int _folderNavDir = 1;
  _ChatsSortMode _sortMode = _ChatsSortMode.byTime;
  // М3: новый чат вырастает, поднявшийся наверх — переезжает (Telegram).
  final ListMotionController _listMotion = ListMotionController();

  // Cache of custom-folder membership (folderId -> set of convoIds), filled
  // lazily and refreshed whenever controller.changed fires (see _onChanged).
  // The filter is fail-safe: an unknown / not-yet-loaded folder shows all chats
  // until its membership resolves.
  final Map<String, Set<String>> _folderMembers = <String, Set<String>>{};
  String _lastKnownFolderIdsSig = '';

  final Set<String> _selected = <String>{};
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _listScrollController = ScrollController();
  bool _searchOpen = false;
  String _searchQuery = '';
  Timer? _searchDebounce;
  int _searchVersion = 0;
  bool _searchingMessages = false;
  Set<String> _messageMatchedConvoIds = const <String>{};
  double _pullExtent = 0;
  bool _isClosingPull = false;
  // True while the Personal reveal is fully open AT REST. In this state the
  // chats list is locked (NeverScrollable) and a dedicated vertical-drag handler
  // drives the close — otherwise, with a long (scrollable) list, the list
  // scrolls instead of closing the reveal (the swipe-up-to-close bug).
  bool _personalOpenLocked = false;
  bool _personalWasFullyOpen = false;
  bool _lockListScrollUntilDragEnd = false;
  bool _fabVisible = true;
  double _dragOpenCap = _pullExtentMax;

  /// Палец ведёт список (для пружины iPhone: у верха под пальцем край
  /// прижат ради «Личных»).
  bool _listUserDragging = false;
  late final AnimationController _pullSnapController;

  /// Пружина «Личных» на iPhone (значение — сам ход, без границ).
  late final AnimationController _pullSpring;

  /// Пульс плашки в момент открытия (смена значения запускает его).
  int _personalPop = 0;

  /// Пружина открытия ещё не дошла до открытой — ждёт пульса.
  bool _personalPopArmed = false;

  /// «Жидкость» (04.12.2026, выбор владельца): капля цвета стекает в значок
  /// пружиной (0 — разлито по плашке, 1 — в значке; без границ — перелёт =
  /// «плюх» значка).
  late final AnimationController _personalDrop;

  /// Капля уже упала в этом открытии. Сбрасывается ТОЛЬКО полным закрытием —
  /// оттягивание и отскок пружины не перекрашивают плашку заново.
  bool _personalDropLatched = false;

  static const MotionSpring _kPersonalDropSpring = MotionSpring(0.5, 0.32);

  /// iPhone: кадр плашки «Личных». Пока плашка едет, перестраивается только
  /// она (раньше каждый кадр пересобирался весь экран чатов — отсюда рывки и
  /// «застревания» на быстрых жестах). Экран — только когда плашка
  /// появляется/исчезает или меняется блокировка списка.
  final ValueNotifier<int> _pullFrame = ValueNotifier<int>(0);

  /// Пружина доезжает «до пикселя», а не до тысячных (хвост в секунду держал
  /// плашку в полусостоянии).
  static final Tolerance _kPullTolerance = Tolerance(
    distance: 0.35,
    velocity: 6,
  );

  /// Скорость пальца в жесте списка. Нужна своя: после быстрого броска у
  /// верха список запускает отскок, и конец прокрутки приходит уже без
  /// скорости — плашка решала «по положению» и закрывалась на броске вниз.
  VelocityTracker? _pullVelocity;

  /// Изменить ход плашки: на iPhone — только кадр плашки, иначе setState.
  void _pullChanged(VoidCallback change) {
    if (!_personalSpring) {
      setState(change);
      return;
    }
    final wasShown = _personalRevealRaw > 0.001;
    change();
    if (wasShown != _personalRevealRaw > 0.001) {
      setState(() {});
    } else {
      _pullFrame.value++;
    }
  }

  bool get _pullSnapping =>
      _pullSnapController.isAnimating || _pullSpring.isAnimating;
  late final AnimationController _personalCollapseController;
  // Where the in-flight pull snap is headed (null when idle). Lets the swipe
  // handler tell "snapping OPEN" from "snapping CLOSED" so a swipe-up during
  // the opening animation can reverse it instantly from its current position.
  double? _pullSnapTarget;
  // Tap-only search bubble expansion (0 = closed, 1 = open).
  late final AnimationController _searchRevealController;
  // Drives the bubble morph of the top islands between normal and selection
  // mode (0 = normal, 1 = selection). The same persistent island plates reshape
  // (width + content cross-fade) instead of two island sets being swapped.
  late final AnimationController _selectionRevealController;
  Animation<double>? _pullSnapAnimation;

  // PERF (tab-switch flash): the FutureBuilder below rebuilds a fresh future on
  // every build() (e.g. when `controller.changed` fires, or when this page is
  // re-shown after a tab switch), which momentarily resets the snapshot to
  // null and would paint an EMPTY list for ~1 s until the DB reload resolves.
  // Cache the last successful result and fall back to it while the next load is
  // in flight so the list stays visible (Telegram-style instant re-show). This
  // only affects what is shown DURING the reload window — data correctness is
  // unchanged because the resolved future always overwrites the cache.
  // С первого кадра — последний известный список (23.11.2026): новый экран
  // не стоит пустым, пока идёт запрос к базе.
  late List<Conversation> _lastConvos = widget.controller.lastKnownConversations;
  // Пропущенные звонки — тоже последние известные, а не пусто на первом
  // кадре нового экрана списка (04.12.2026: значки появлялись с задержкой).
  static Map<String, int> _missedMemo = const <String, int>{};
  Map<String, int> _lastMissedByConvo = _missedMemo;
  // Memoized conversations query — recomputed only when controller.changeVersion
  // changes (a real data change), NOT on every rebuild. Stops re-querying the DB
  // + re-entering the FutureBuilder loading state on every animation frame (e.g.
  // the "Личные" sheet reveal).
  Future<(List<Conversation>, Map<String, int>)>? _convosFuture;
  int _convosFutureVersion = -1;
  // Тот же приём, что и у `_convosFuture`, и по той же причине. Баннер
  // «вернуться в звонок» строился новым Future прямо в `build`, а внутри —
  // запрос снимка на КАЖДУЮ активную комнату. При анимации раскрытия «Личных»
  // это давало запросы в БД на каждом кадре: сама анимация оплачивала чтение
  // хранилища. Ключ — `changeVersion` плюс список чатов, потому что заголовок
  // баннера берётся из них.
  Future<(CachedRoomCall?, String)>? _roomCallBannerFuture;
  int _roomCallBannerVersion = -1;
  int _roomCallBannerConvosHash = 0;
  // COLD START (2026-07-28, field report "чаты пустые, после перезахода
  // появляются"): the list falls back to `_lastConvos` while the query is in
  // flight, and on a COLD start that cache is empty — so an unfinished first
  // load was indistinguishable from "this user has no chats" and we rendered the
  // "Чатов пока нет" placeholder. The first query can take seconds when the DB is
  // busy applying an inbound backlog (busy_timeout is 7 s), which is exactly when
  // a user opens the app after a while. This flag separates "never loaded yet"
  // from "loaded, genuinely empty": until the first result arrives we show a
  // spinner instead of the wrong empty state.
  bool _convosEverLoaded = false;

  // Search reveal is tap-only now — driven by its own controller, NOT the pull
  // gesture. The pull gesture maps straight into the Personal reveal.
  double get _searchRevealRaw => _searchRevealController.value.clamp(0.0, 1.0);
  double get _personalRevealRaw =>
      (_pullExtent / _pullMax).clamp(0.0, 1.0);
  // Кривая уже задана в _toggleSearch; вторая поверх «смазывала» движение
  // (поиск открывался вяло и закрывался рывком). С движением Telegram —
  // одна кривая.
  double get _searchReveal => kTelegramMotion
      ? _searchRevealRaw
      : Curves.easeOutCubic.transform(_searchRevealRaw);
  double get _selectionRevealRaw =>
      _selectionRevealController.value.clamp(0.0, 1.0);
  // easeOutBack overshoots slightly past 1.0 near the end → the "soap bubble"
  // pop on the island widths. Opacity callers clamp it to [0,1].
  // Движение v2 (телефон): сам контроллер идёт пружиной стекла
  // (`Springs.glassMorph`, перелёт ≈ 3 %) — значение уже «живое» и при
  // быстром снятии выделения разворачивается с той же скоростью.
  double get _selectionReveal => _selectionSpring
      ? _selectionRevealController.value
      : Curves.easeOutBack.transform(_selectionRevealRaw);

  bool get _selectionSpring => motionV2Active;
  double get _personalReveal {
    // iPhone: плашка растёт ровно за пальцем, без мёртвой зоны в конце.
    if (_personalSpring) return _personalRevealRaw;
    final visualProgress = (_personalRevealRaw / 0.88).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(visualProgress);
  }

  double get _personalCollapseProgress =>
      _personalCollapseController.value.clamp(0.0, 1.0);

  bool get _selectionMode => _selected.isNotEmpty;

  /// Движение v2: смена значка — `GlyphSwap`; иначе — значок как был.
  Widget _swapIcon(Widget icon) =>
      GlyphSwap.active ? GlyphSwap(child: icon) : icon;

  // Coalesced view of controller.changed — see _coalesceChanged().
  late final Stream<void> _coalescedChanged;
  StreamSubscription<void>? _coalescedChangedSub;

  @override
  void initState() {
    super.initState();
    // 29.11.2026: обои по умолчанию (картинку или маску живых) готовим, пока
    // человек смотрит на список, а не в первом кадре чата — там мелькало.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheChatWallpaper(context, widget.controller.defaultChatWallpaperId);
    });
    // Официальный чат «Secretly»: строка обновляется от его сообщений и
    // «без звука», а не от общего потока изменений.
    widget.controller.officialChat.notices.addListener(_onOfficialChanged);
    widget.controller.officialChat.posts.addListener(_onOfficialChanged);
    widget.controller.officialChat.hidden.addListener(_onOfficialChanged);
    widget.controller.officialChat.muted.addListener(_onOfficialChanged);
    // Черновики чатов для строк («Черновик: …», макет 3b).
    if (kChatListRowV2) unawaited(ChatListDrafts.ensureLoaded());
    _coalescedChanged = _coalesceChanged(widget.controller.changed);
    _pullSnapController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
        )..addListener(() {
          final animation = _pullSnapAnimation;
          if (animation == null || !mounted) return;
          setState(() {
            _pullExtent = animation.value.clamp(0.0, _pullMax);
          });
          _updatePersonalRevealEffects();
        });
    _personalCollapseController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 320),
        )..addListener(() {
          if (!mounted) return;
          setState(() {});
        });
    _personalDrop = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        if (!mounted) return;
        _pullFrame.value++;
      });
    _pullSpring = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        if (!mounted) return;
        _pullChanged(() {
          _pullExtent = _pullSpring.value.clamp(
            0.0,
            _pullMax + _kPersonalStretchMax,
          );
          if (_personalPopArmed && _pullExtent >= _pullMax - 0.5) {
            // Плашка дошла до открытой — «мармеладный» пульс, как у
            // островов при выделении.
            _personalPopArmed = false;
            _personalPop++;
          }
        });
        _updatePersonalRevealEffects();
      });
    _searchRevealController =
        AnimationController(
          vsync: this,
          duration: kTelegramMotion
              ? MotionDurations.list
              : const Duration(milliseconds: 260),
        )..addListener(() {
          if (!mounted) return;
          setState(() {});
        });
    _selectionRevealController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 340),
          // Место для перелёта пружины (движение v2); прежний путь ходит
          // только 0 → 1 и не замечает разницы.
          lowerBound: -0.1,
          upperBound: 1.1,
          value: 0,
        )..addListener(() {
          if (!mounted) return;
          setState(() {});
        });
    unawaited(_loadFolderAndSortPrefs());
  }

  /// PERF: coalesces the controller's `changed` firehose for this screen —
  /// typing / presence / read receipts can tick several times per second, and
  /// each tick used to rebuild the whole chats screen. Leading edge passes
  /// through instantly (a new message shows with zero added latency); ticks
  /// arriving within the window collapse into a single trailing emit, so the
  /// final state always lands.
  Stream<void> _coalesceChanged(Stream<void> source) {
    const window = Duration(milliseconds: 180);
    final out = StreamController<void>.broadcast();
    Timer? gate;
    var pendingTrailing = false;
    _coalescedChangedSub = source.listen((_) {
      if (gate == null) {
        out.add(null);
        gate = Timer(window, () {
          gate = null;
          if (pendingTrailing) {
            pendingTrailing = false;
            out.add(null);
          }
        });
      } else {
        pendingTrailing = true;
      }
    });
    out.onCancel = () {
      gate?.cancel();
      gate = null;
    };
    return out.stream;
  }

  // Restore the persisted folder + sort selection. Any error or unknown stored
  // value is swallowed and leaves the fail-safe defaults ('all' / by time).
  Future<void> _loadFolderAndSortPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final folder = prefs.getString(_kFolderPrefsKey);
      // Сортировки больше нет — прежний выбор просто убираем из настроек.
      if (prefs.containsKey(_kSortPrefsKey)) {
        unawaited(prefs.remove(_kSortPrefsKey));
      }
      if (!mounted) return;
      setState(() {
        // 'all' or a custom folder id. The custom id is validated against the
        // live folder list at render time (see _applyFolderAndSort), so a stale
        // id simply falls back to 'all'.
        if (folder != null && folder.isNotEmpty) {
          _activeFolder = folder;
        }
        // Кнопки сортировки больше нет (20.11.2026): сохранённый когда-то
        // «сначала непрочитанные» оставил бы человека в нём без выхода —
        // поэтому сохранённое значение не читаем, всегда «по времени».
        _sortMode = _ChatsSortMode.byTime;
      });
    } catch (_) {
      // Keep fail-safe defaults.
    }
  }

  /// Keeps [_folderMembers] in sync with the controller's current custom
  /// folders. Drops cache entries for folders that no longer exist, fetches
  /// membership for folders we haven't loaded yet, and (only when the set of
  /// folder ids actually changed) re-runs once per change to pick up edits.
  /// Fail-safe: any error leaves the previous cache untouched.
  void _syncFolderMembersCache() {
    final folders = widget.controller.customChatFolders;
    final ids = folders.map((f) => f.id).toList(growable: false);
    final sig = ids.join('|');
    final idSet = ids.toSet();
    // Prune cache entries for deleted folders.
    _folderMembers.keys
        .where((k) => !idSet.contains(k))
        .toList(growable: false)
        .forEach(_folderMembers.remove);
    final signatureChanged = sig != _lastKnownFolderIdsSig;
    _lastKnownFolderIdsSig = sig;
    // Load membership for any folder we don't have cached, OR refresh all when
    // the folder-id set changed (covers create + membership edits via
    // updateChatFolder, which also bumps controller.changed).
    for (final id in ids) {
      if (signatureChanged || !_folderMembers.containsKey(id)) {
        unawaited(_loadFolderMembers(id));
      }
    }
  }

  Future<void> _loadFolderMembers(String id) async {
    try {
      final members = await widget.controller.folderMemberConvoIds(id);
      if (!mounted) return;
      final next = members.toSet();
      final existing = _folderMembers[id];
      if (existing != null &&
          existing.length == next.length &&
          existing.containsAll(next)) {
        return; // No change — avoid a needless rebuild.
      }
      setState(() => _folderMembers[id] = next);
    } catch (_) {
      // Fail-safe: leave the folder unfiltered (shows all) until it resolves.
    }
  }

  /// The pinned island stack under the top bar: folder strip, then the music /
  /// call island. Extracted so it can be rendered either standalone or as
  /// shapes inside one shared glass layer (see [SecretlyGlassGroup]).
  Widget _pinnedIslandColumn(
    BuildContext context,
    AppController controller, {
    Widget? roomCall,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (controller.customChatFolders.isNotEmpty)
          _foldersStripSlot(
            context,
            _ChatsFolderTabStrip(
              activeFolder: _activeFolder,
              folders: controller.customChatFolders,
              allLabel: wave1Text(
                context,
                ru: 'Все',
                en: 'All',
                uk: 'Усі',
                es: 'Todos',
                pt: 'Todos',
                ptBr: 'Todos',
                fr: 'Tous',
                de: 'Alle',
              ),
              onSelect: _setActiveFolder,
              onFolderLongPress: _openFolderChipMenu,
            ),
          ),
        // Музыка, звонок и звонок в комнате — одна «жидкая» пластина
        // (23.11.2026).
        SharedAudioTopIslands(
          controller: controller,
          roomCall: roomCall,
          extraTopGap: controller.customChatFolders.isNotEmpty
              ? sharedTopIslandsUnderFoldersGap
              : 0,
        ),
      ],
    );
  }

  /// Полоса папок «булькает» при переходе на список чатов вместе с
  /// островами шапки (06.12.2026, владелец). Только у открытого раздела
  /// «Чаты» главной.
  Widget _foldersStripSlot(BuildContext context, Widget strip) {
    final home = HomeShellScope.maybeOf(context);
    if (home == null) return strip;
    return IslandSlot(
      id: kIslandStripSlotId,
      radius: 0,
      popIn: true,
      tab: HomeTab.chats,
      enabled: home.tab == HomeTab.chats,
      flight: strip,
      child: strip,
    );
  }

  /// Место папки в полосе ['all', ...папки] — для стороны въезда страницы.
  int _folderIndexOf(String folder) {
    if (folder == 'all') return 0;
    final i = widget.controller.customChatFolders.indexWhere(
      (f) => f.id == folder,
    );
    return i < 0 ? 0 : i + 1;
  }

  Future<void> _setActiveFolder(String folder) async {
    if (_activeFolder == folder) return;
    // Pick the page-slide direction from the tab order ['all', ...folders].
    final ids = <String>[
      'all',
      ...widget.controller.customChatFolders.map((f) => f.id),
    ];
    final oldIdx = ids.indexOf(_activeFolder);
    final newIdx = ids.indexOf(folder);
    if (kSpringPageEnter) _listMotion.reset();
    setState(() {
      if (oldIdx >= 0 && newIdx >= 0) {
        _folderNavDir = newIdx >= oldIdx ? 1 : -1;
      }
      _activeFolder = folder;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kFolderPrefsKey, folder);
    } catch (_) {
      // Non-fatal: selection still applies for this session.
    }
  }

  void _onOfficialChanged() {
    if (mounted) setState(() {});
  }

  /// Официальный чат «Secretly» — строкой среди чатов, только во вкладке
  /// «Все» и в поиске по его имени. В `conversations` его нет — удалить,
  /// заархивировать или перенести его некуда (решение владельца 27.11.2026).
  /// Место — по времени, как у обычного чата; непрочитанное важное
  /// (доставка, копия) — наверху, пока не прочитано и не «без звука».
  List<Conversation> _withOfficialRow(
    List<Conversation> list,
    String queryLower,
  ) {
    if (_activeFolder != 'all') return list;
    if (queryLower.isNotEmpty &&
        !'secretly'.contains(queryLower) &&
        !'секретли'.contains(queryLower)) {
      return list;
    }
    final store = widget.controller.officialChat;
    if (!store.isFor(widget.controller.profileId)) {
      // Профиль сменился, а сверки ещё не было — сначала она, чужого не
      // показываем ни кадра.
      unawaited(store.refresh().catchError((_) {}));
      return list;
    }
    final summary = store.summary;
    if (summary.isEmpty) return list;
    final muted = store.muted.value;
    final row = Conversation(
      convoId: kOfficialConvoId,
      peerProfileId: null,
      title: 'Secretly',
      avatarPath: null,
      lastEventAtMs: summary.lastAtMs,
      pinnedAtMs: null,
      muted: muted,
      archivedAtMs: null,
      autoDeleteSeconds: null,
      emoji: null,
      unreadCount: summary.unread,
    );
    bool before(Conversation other) {
      if (_sortMode == _ChatsSortMode.unreadFirst) {
        final ru = row.unreadCount > 0;
        final ou = other.unreadCount > 0;
        if (ru != ou) return ru;
        return row.lastEventAtMs >= other.lastEventAtMs;
      }
      if (other.pinnedAtMs != null) return false;
      return row.lastEventAtMs >= other.lastEventAtMs;
    }

    var at = list.length;
    if (summary.importantUnread && !muted) {
      at = 0;
    } else {
      for (var i = 0; i < list.length; i++) {
        if (before(list[i])) {
          at = i;
          break;
        }
      }
    }
    return [...list.sublist(0, at), row, ...list.sublist(at)];
  }

  /// Строка «Secretly ✓» — та же раскладка, что у обычной строки (портрет,
  /// имя, время, превью, счётчик). Ни выбора, ни удаления: долгое нажатие —
  /// только «Без звука» и «Прочитано»; смахивание на iPhone — «Без звука».
  Widget _buildOfficialTile(BuildContext context, Conversation c) {
    final controller = widget.controller;
    final store = controller.officialChat;
    final colors = chatListColors(context);
    final unreadHighlight = c.unreadCount > 0 && !c.muted;
    void open() {
      Navigator.of(context).push(
        SecretlyPageRoute(
          builder: (_) => OfficialChatScreen(controller: controller),
        ),
      );
    }

    final tile = InkWell(
      key: ValueKey<String>('chat-tile-${c.convoId}'),
      onLongPress: _selectionMode
          ? null
          : () {
              Haptics.confirm();
              unawaited(_showOfficialActions(context, c));
            },
      onTap: _selectionMode
          ? null
          : () {
              Haptics.tap();
              open();
            },
      child: ChatListRowFlash(
        stamp: c.lastEventAtMs,
        unread: c.unreadCount,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: chatListRowPadV,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: chatListAvatarSize,
                height: chatListAvatarSize,
                child: OfficialChatAvatar(radius: chatListAvatarSize / 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: MediaQuery.textScalerOf(
                    context,
                  ).scale(chatListAvatarSize).clamp(
                    chatListAvatarSize,
                    kChatListTelegramRows ? 120.0 : 96.0,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: kChatListTelegramRows ? 1 : 3,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: OfficialChatName(
                                  style: kChatListRowV2
                                      ? TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: colors.name,
                                        )
                                      : const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (kChatListRowV2)
                              ChatListTime(
                                ms: c.lastEventAtMs,
                                highlight: unreadHighlight,
                              )
                            else
                              _TimePill(ms: c.lastEventAtMs),
                          ],
                        ),
                      ),
                      chatListSubtitleSlot(
                        Row(
                          children: [
                            Expanded(
                              child: chatListPreviewAlign(Text(
                                officialChatPreview(context, store.summary),
                                maxLines: chatListPreviewLines,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: unreadHighlight
                                      ? colors.previewOn
                                      : colors.previewOff,
                                ),
                              )),
                            ),
                            if (ListMotionController.enabled)
                              _AnimatedUnreadBadge(
                                count: c.unreadCount,
                                muted: c.muted,
                              )
                            else if (c.unreadCount > 0) ...[
                              const SizedBox(width: 6),
                              kChatListRowV2
                                  ? ChatListUnreadBadge(
                                      count: c.unreadCount,
                                      muted: c.muted,
                                    )
                                  : _UnreadBadge(count: c.unreadCount),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // В режиме выбора строку не выбрать — она приглушена, как недоступная.
    final row = _selectionMode ? Opacity(opacity: 0.45, child: tile) : tile;
    if (!appleControlsEnabled || _selectionMode) return row;
    return AppleSwipeActions(
      key: ValueKey<String>('chat-swipe-${c.convoId}'),
      leading: const <AppleSwipeAction>[],
      trailing: [
        AppleSwipeAction(
          label: c.muted
              ? context.l10n.chatSwipeUnmute
              : context.l10n.chatSwipeMute,
          icon: c.muted
              ? CupertinoIcons.bell_fill
              : CupertinoIcons.bell_slash_fill,
          color: const Color(0xFF5856D6),
          onPressed: () => unawaited(store.setMuted(!c.muted)),
        ),
      ],
      child: row,
    );
  }

  Future<void> _showOfficialActions(BuildContext context, Conversation c) async {
    final store = widget.controller.officialChat;
    final box = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final media = MediaQuery.of(context);
    final position = (box != null && overlay != null && box.hasSize)
        ? RelativeRect.fromRect(
            box.localToGlobal(Offset.zero, ancestor: overlay) & box.size,
            Offset.zero & overlay.size,
          )
        : RelativeRect.fromLTRB(
            media.size.width / 2,
            media.size.height / 2,
            media.size.width / 2,
            media.size.height / 2,
          );
    PopupMenuItem<String> item(String value, IconData icon, String label) =>
        PopupMenuItem<String>(
          value: value,
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(label)),
            ],
          ),
        );
    final picked = await showAppMenu<String>(
      context: context,
      position: position,
      items: [
        item(
          'mute',
          c.muted ? AppIcons.bell : AppIcons.bellOff,
          c.muted
              ? OfficialChatTexts.unmute(context)
              : OfficialChatTexts.mute(context),
        ),
        if (c.unreadCount > 0)
          item('read', AppIcons.check, OfficialChatTexts.markRead(context)),
      ],
    );
    switch (picked) {
      case 'mute':
        await store.setMuted(!c.muted);
      case 'read':
        await store.markAllRead();
    }
  }

  /// Applies the active folder filter (PART 1) and smart-sort comparator
  /// (PART 2) to the already-computed visible list. Pure + additive: returns a
  /// new list and never mutates [base].
  List<Conversation> _applyFolderAndSort(List<Conversation> base) {
    Iterable<Conversation> result = base;
    // Custom-folder filter. 'all' (or an unknown id) leaves the list untouched.
    // A known folder keeps only its members; while membership is still loading
    // (no cache entry yet) we fail safe to showing everything.
    if (_activeFolder != 'all') {
      final members = _folderMembers[_activeFolder];
      if (members != null) {
        result = result.where((c) => members.contains(c.convoId));
      }
    }
    final list = result.toList(growable: false);
    switch (_sortMode) {
      case _ChatsSortMode.byTime:
        // Keep the DB order (already pinned-then-time). No re-sort.
        return list;
      case _ChatsSortMode.unreadFirst:
        final sorted = [...list];
        sorted.sort((a, b) {
          final au = a.unreadCount > 0 ? 1 : 0;
          final bu = b.unreadCount > 0 ? 1 : 0;
          if (au != bu) return bu - au; // unread first
          return b.lastEventAtMs.compareTo(a.lastEventAtMs);
        });
        return sorted;
      case _ChatsSortMode.pinnedFirst:
        final sorted = [...list];
        sorted.sort((a, b) {
          final ap = a.pinnedAtMs;
          final bp = b.pinnedAtMs;
          if (ap != null && bp != null) {
            final cmp = bp.compareTo(ap); // most-recently pinned first
            if (cmp != 0) return cmp;
          } else if (ap != null) {
            return -1; // pinned before unpinned (nulls last)
          } else if (bp != null) {
            return 1;
          }
          return b.lastEventAtMs.compareTo(a.lastEventAtMs);
        });
        return sorted;
    }
  }

  void _clearSearchState() {
    _searchVersion++;
    _searchController.clear();
    _searchQuery = '';
    _messageMatchedConvoIds = const <String>{};
    _searchingMessages = false;
  }

  void _stopPullSnap() {
    if (_pullSnapController.isAnimating) {
      _pullSnapController.stop();
    }
    if (_pullSpring.isAnimating) {
      _pullSpring.stop();
    }
    _personalPopArmed = false;
    _pullSnapTarget = null;
  }

  void _resetPersonalCollapse() {
    if (_personalCollapseController.isAnimating) {
      _personalCollapseController.stop();
    }
    if (_personalCollapseController.value != 0) {
      _personalCollapseController.value = 0;
    }
  }

  void _startPersonalCollapseIfNeeded() {
    if (_personalCollapseController.isAnimating ||
        _personalCollapseController.value > 0.001) {
      return;
    }
    _personalCollapseController.forward(from: 0);
  }

  void _updatePersonalRevealEffects() {
    final fullyOpen = _personalReveal >= 0.995;
    final fullyClosed = _personalRevealRaw <= 0.001;
    final leftOpenState = _personalReveal < 0.985;

    if (_personalSpring) {
      // iPhone, «Жидкость»: капля падает один раз за открытие.
      if (fullyOpen) {
        if (!_personalWasFullyOpen) {
          _personalWasFullyOpen = true;
          unawaited(widget.controller.triggerUiHaptic());
        }
        if (!_personalDropLatched) {
          FrameStats.mark('personal.open');
          _personalDropLatched = true;
          _personalDrop.value = 0;
          _personalDrop.animateWith(
            SpringSimulation(_kPersonalDropSpring.description, 0, 1, 0),
          );
        }
        return;
      }
      if (fullyClosed) {
        if (_personalWasFullyOpen) {
          FrameStats.mark('personal.closed');
          _personalWasFullyOpen = false;
          unawaited(widget.controller.triggerUiHaptic());
        }
        _resetPersonalDrop();
      }
      return;
    }

    if (fullyOpen) {
      if (!_personalWasFullyOpen) {
        _personalWasFullyOpen = true;
        unawaited(widget.controller.triggerUiHaptic());
      }
      if (!_isClosingPull) {
        _startPersonalCollapseIfNeeded();
      }
      return;
    }

    if (fullyClosed && _personalWasFullyOpen) {
      _personalWasFullyOpen = false;
      unawaited(widget.controller.triggerUiHaptic());
      _resetPersonalCollapse();
      return;
    }

    if (leftOpenState) {
      _resetPersonalCollapse();
    }
  }

  void _resetPersonalDrop() {
    _personalDropLatched = false;
    if (_personalDrop.isAnimating) _personalDrop.stop();
    _personalDrop.value = 0;
  }

  void _resetPersonalRevealFeedback() {
    _personalWasFullyOpen = false;
    _resetPersonalDrop();
    _resetPersonalCollapse();
  }

  void _animatePullToExtent(double target, {double velocity = 0}) {
    final clamped = target.clamp(0.0, _pullMax).toDouble();
    // Lock the list only when fully open AT REST (so the swipe-up close is
    // handled by the dedicated drag handler, not eaten by list scrolling).
    final willLock = clamped >= (_pullMax - 0.001);
    if (_personalSpring) {
      _springPullTo(clamped, velocity: velocity, willLock: willLock);
      return;
    }
    if ((_pullExtent - clamped).abs() < 0.001) {
      setState(() {
        _pullExtent = clamped;
        _personalOpenLocked = willLock;
      });
      _updatePersonalRevealEffects();
      return;
    }

    _stopPullSnap();
    final opensPersonalFully = clamped >= (_pullMax - 0.001);
    _pullSnapController.duration = Duration(
      milliseconds: clamped < _pullExtent
          ? 340
          : (opensPersonalFully ? 460 : 300),
    );
    _pullSnapAnimation = Tween<double>(begin: _pullExtent, end: clamped)
        .animate(
          CurvedAnimation(
            parent: _pullSnapController,
            curve: clamped < _pullExtent
                ? Motion.standardQuart
                : Motion.standard,
          ),
        );

    _pullSnapTarget = clamped;
    _pullSnapController
      ..reset()
      ..forward().whenComplete(() {
        if (!mounted) return;
        _pullSnapTarget = null;
        setState(() => _personalOpenLocked = willLock);
        _updatePersonalRevealEffects();
      });
  }

  /// iPhone: ход «Личных» доезжает пружиной со скоростью пальца
  /// ([velocity] — в единицах хода в секунду). Открытие — пружина островов
  /// (отскок 0,39: плашка перелетает в резину и оседает), закрытие — без
  /// отскока.
  void _springPullTo(
    double target, {
    required double velocity,
    required bool willLock,
  }) {
    _stopPullSnap();
    final opening = target > 0.5;
    // Из резины назад — без отскока: плашка не проваливается ниже открытой.
    final fromStretch = opening && _pullExtent > target;
    final spring = opening && !fromStretch
        ? Springs.island
        : Springs.glassMaterialize;
    _personalPopArmed = opening && _pullExtent < _pullMax - 0.5;
    _pullSnapTarget = target;
    // Открывается — список сразу отдаёт жесты плашке: палец ловит её посреди
    // пружины, а не попадает в прокрутку, пока пружина дотухает.
    final lock = opening ? willLock : false;
    if (lock != _personalOpenLocked) {
      setState(() => _personalOpenLocked = lock);
    }
    _pullSpring.value = _pullExtent;
    _pullSpring
        .animateWith(
          SpringSimulation(
            spring.description,
            _pullExtent,
            target,
            velocity,
            tolerance: _kPullTolerance,
          ),
        )
        .whenCompleteOrCancel(() {
          if (!mounted || _pullSpring.isAnimating) return;
          _pullSnapTarget = null;
          if (_personalOpenLocked != willLock) {
            setState(() => _personalOpenLocked = willLock);
          }
          _pullChanged(() => _pullExtent = target);
          _updatePersonalRevealEffects();
        });
  }

  /// iPhone: куда доехать «Личным», когда палец отпустил ([fingerVelocity]
  /// — пикселей в секунду, вниз — плюс). Бросок решает раньше положения.
  void _releasePersonal(double fingerVelocity, {required double damping}) {
    final open = personalReleaseOpens(_pullExtent / _pullMax, fingerVelocity);
    FrameStats.mark(
      'personal.release v=${fingerVelocity.round()} '
      'r=${(_pullExtent / _pullMax).toStringAsFixed(2)} open=$open',
    );
    _animatePullToExtent(
      open ? _pullMax : 0,
      velocity: personalReleaseVelocity(
        _pullExtent,
        fingerVelocity,
        max: _pullMax,
        stretchMax: _kPersonalStretchMax,
        damping: damping,
      ),
    );
  }

  void _toggleSelected(String convoId) {
    setState(() {
      if (_selected.contains(convoId)) {
        _selected.remove(convoId);
      } else {
        _selected.add(convoId);
        if (_searchOpen) {
          _searchOpen = false;
          _searchRevealController.value = 0;
          _clearSearchState();
          _searchFocusNode.unfocus();
        }
      }
    });
    _syncSelectionReveal();
  }

  /// Раздел спрятали (слой главного экрана выключил TickerMode) — выделение
  /// снимается сразу: иначе невидимое выделение держало «Назад» (первое
  /// нажатие уходило на него, а не в Чаты / не сворачивало приложение).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible && _selectionMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectionMode &&
            !TickerMode.getValuesNotifier(context).value.enabled) {
          _clearSelection();
        }
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _selected.clear();
      _fabVisible = true;
    });
    _syncSelectionReveal();
  }

  // Animate the island bubble morph to match the current selection state.
  // The controller stays linear; _selectionReveal applies the easeOutBack pop.
  void _syncSelectionReveal() {
    if (_selectionSpring) {
      final c = _selectionRevealController;
      final target = _selectionMode ? 1.0 : 0.0;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        c.value = target;
        return;
      }
      c.springTo(target, Springs.island);
      return;
    }
    _selectionRevealController.animateTo(
      _selectionMode ? 1.0 : 0.0,
      duration: Duration(milliseconds: _selectionMode ? 360 : 260),
      curve: Curves.linear,
    );
  }

  void _setFabVisible(bool visible) {
    if (_fabVisible == visible || !mounted) {
      return;
    }
    setState(() {
      _fabVisible = visible;
    });
  }

  void _updateFabVisibilityForScrollDirection(ScrollDirection direction) {
    switch (direction) {
      case ScrollDirection.reverse:
        _setFabVisible(false);
        return;
      case ScrollDirection.forward:
        _setFabVisible(true);
        return;
      case ScrollDirection.idle:
        return;
    }
  }

  void _toggleSearch({bool? open, bool focusKeyboard = true}) {
    final nextOpen = open ?? !_searchOpen;
    setState(() {
      _searchOpen = nextOpen;
    });
    // Tap-only: animate the search bubble open/closed (independent of pull).
    // Telegram: открытие 0,4 с фирменной кривой, закрытие — та же кривая
    // за 0,3 с (быстрый старт, мягкая остановка), а не «разгон» easeIn.
    _searchRevealController.animateTo(
      nextOpen ? 1.0 : 0.0,
      duration: kTelegramMotion && !nextOpen
          ? MotionDurations.standard
          : null,
      curve: nextOpen || kTelegramMotion ? Motion.standard : Curves.easeInCubic,
    );
    if (!nextOpen) {
      _searchDebounce?.cancel();
      setState(_clearSearchState);
    }
    if (_searchOpen && focusKeyboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _searchFocusNode.requestFocus();
      });
    } else {
      _searchFocusNode.unfocus();
    }
  }

  bool _handleSearchSwipe(ScrollNotification notification) {
    // PERF: freeze cosmetic frame animations while the list is flinging
    // (ballistic updates carry no dragDetails) — the whole frame budget goes
    // to the scroll; they auto-resume ~120 ms after the fling settles.
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails == null) {
      CosmeticMotionGate.noteBallisticScroll();
    }
    if (notification is UserScrollNotification) {
      _updateFabVisibilityForScrollDirection(notification.direction);
    }
    // Пружина iPhone: палец ли ведёт сам список (до всех ранних выходов).
    if (notification.depth == 0 &&
        notification.metrics.axis == Axis.vertical) {
      // Бросок после отпускания идёт без dragDetails — с первого же его кадра
      // верх снова пружинит.
      if (notification is ScrollStartNotification) {
        _listUserDragging = notification.dragDetails != null;
      } else if (notification is ScrollUpdateNotification) {
        _listUserDragging = notification.dragDetails != null;
      } else if (notification is OverscrollNotification) {
        _listUserDragging = notification.dragDetails != null;
      } else if (notification is ScrollEndNotification) {
        _listUserDragging = false;
      }
    }
    if (_selectionMode) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollStartNotification) {
      // Single-stage pull straight into the Personal reveal.
      _dragOpenCap = _pullMax;
      if (_personalSpring) {
        _pullVelocity = VelocityTracker.withKind(PointerDeviceKind.touch);
      }
    }
    if (_personalSpring) {
      final dd = notification is ScrollUpdateNotification
          ? notification.dragDetails
          : notification is OverscrollNotification
          ? notification.dragDetails
          : null;
      final ts = dd?.sourceTimeStamp;
      if (dd != null && ts != null) {
        _pullVelocity?.addPosition(ts, dd.globalPosition);
      }
    }

    if (notification is ScrollEndNotification) {
      _lockListScrollUntilDragEnd = false;
    }

    final isTopPullOverscroll =
        notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.metrics.pixels <= 0.5 &&
        notification.metrics.extentBefore <= 0.5 &&
        notification.overscroll < 0;
    final isTopPullUpdate =
        notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        notification.metrics.pixels <= 0.5 &&
        notification.metrics.extentBefore <= 0.5 &&
        (notification.scrollDelta ?? 0) < 0;

    if (isTopPullOverscroll || isTopPullUpdate) {
      _stopPullSnap();
      final pull = notification is OverscrollNotification
          ? -notification.overscroll
          : -((notification as ScrollUpdateNotification).scrollDelta ?? 0);
      _pullChanged(() {
        _isClosingPull = false;
        _pullExtent = _personalSpring
            ? _rubberPull(_pullExtent, pull * _pullOpenDamping)
            : (_pullExtent + (pull * _pullOpenDamping)).clamp(
                0.0,
                _dragOpenCap,
              );
      });
      _updatePersonalRevealEffects();
      return false;
    }

    // While the Personal reveal is open the chats list must NOT scroll away —
    // every upward movement (finger drag AND fling momentum) should drive the
    // reveal closed. Momentum frames have `dragDetails == null`, so we must NOT
    // require drag details here, otherwise a fling (common with many chats)
    // scrolls the list instead of closing Personal — the reported bug where it
    // only closed with a short list. (jumpTo(0) below pins the list; its own
    // notification carries a negative scrollDelta so it never matches here.)
    final isPushUpUpdate =
        notification is ScrollUpdateNotification &&
        (notification.scrollDelta ?? 0) > 0 &&
        (_pullExtent > 0.001);
    final isPushUpOverscroll =
        notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll > 0 &&
        (_pullExtent > 0.001);

    if (_lockListScrollUntilDragEnd && _pullExtent <= 0.001) {
      if (notification is ScrollUpdateNotification &&
          notification.dragDetails != null &&
          (notification.scrollDelta ?? 0) > 0) {
        if (_listScrollController.hasClients &&
            _listScrollController.offset > 0.001) {
          _listScrollController.jumpTo(0);
        }
        return true;
      }
      if (notification is OverscrollNotification &&
          notification.dragDetails != null &&
          notification.overscroll > 0) {
        return true;
      }
    }

    if (isPushUpUpdate || isPushUpOverscroll) {
      // Gesture beats animation: a swipe-up while the reveal is still
      // SNAPPING OPEN is an explicit "close it" — reverse immediately from
      // the current position instead of making the user wait out the opening
      // (the old damped finger-close barely moved the pull during a quick
      // flick, and the release band then snapped it back open — the reported
      // "нельзя закрыть, пока анимация не доиграет").
      if (_pullSnapping) {
        final target = _pullSnapTarget;
        if (target != null && target <= 0.001) {
          // Already reversing — let it play; swallow the scroll so the list
          // doesn't move underneath.
          return true;
        }
        _stopPullSnap();
        setState(() {
          _isClosingPull = true;
          _lockListScrollUntilDragEnd = true;
        });
        _animatePullToExtent(0);
        if (_listScrollController.hasClients &&
            _listScrollController.offset > 0.001) {
          _listScrollController.jumpTo(0);
        }
        return true;
      }
      _stopPullSnap();
      final delta = notification is OverscrollNotification
          ? notification.overscroll
          : (notification as ScrollUpdateNotification).scrollDelta ?? 0;
      _pullChanged(() {
        _isClosingPull = true;
        _lockListScrollUntilDragEnd = true;
        _pullExtent = (_pullExtent - (delta * _pullCloseDamping)).clamp(
          0.0,
          _pullMax,
        );
      });
      if (_listScrollController.hasClients &&
          _listScrollController.offset > 0.001) {
        _listScrollController.jumpTo(0);
      }
      _updatePersonalRevealEffects();
      return true;
    }

    if (notification is ScrollEndNotification && _pullExtent > 0.001) {
      // A snap started by an interrupt (or the release below) is already in
      // control — don't let the release band re-decide, it used to re-open a
      // reveal the user had explicitly dismissed mid-animation.
      if (_pullSnapping) return false;
      if (_personalSpring) {
        _releasePersonal(
          notification.dragDetails?.velocity.pixelsPerSecond.dy ??
              _pullVelocity?.getVelocity().pixelsPerSecond.dy ??
              0,
          damping: _isClosingPull ? _pullCloseDamping : _pullOpenDamping,
        );
        _pullVelocity = null;
        return false;
      }
      // Personal-only snap.
      if (_isClosingPull) {
        // Closing intent: any meaningful upward swipe should dismiss. With many
        // chats the close travels via the (damped) list scroll, so the pull
        // decreases slowly — keep the "stay open" band narrow (only if the user
        // barely moved) so closing works regardless of chat count.
        if (_pullExtent > (_pullMax * 0.82)) {
          _animatePullToExtent(_pullMax);
        } else {
          _animatePullToExtent(0);
        }
      } else if (_pullExtent < (_pullMax * 0.35)) {
        _animatePullToExtent(0);
      } else {
        _animatePullToExtent(_pullMax);
      }
      return false;
    }

    return false;
  }

  Future<void> _openPersonalChats() async {
    if (_personalReveal > 0 || _searchReveal > 0) {
      _resetPersonalRevealFeedback();
      setState(() {
        _pullExtent = 0;
        _personalOpenLocked = false;
        _searchOpen = false;
        _searchRevealController.value = 0;
      });
    }
    final unlocked = await ensureSecurityScopeUnlocked(
      context: context,
      controller: widget.controller,
      scope: SecurityLockScope.personal,
      forcePrompt: true,
    );
    if (!unlocked || !mounted) {
      return;
    }
    await Navigator.of(context).push(
      SecretlyPageRoute(
        builder: (_) => PersonalChatsScreen(controller: widget.controller),
      ),
    );
    if (mounted) {
      await widget.controller.security.lockNow(SecurityLockScope.personal);
    }
  }

  Future<void> _showPersonalQuickActions({Rect? anchor}) async {
    final protectionEnabled = widget.controller.security.isEnabled(
      SecurityLockScope.personal,
    );
    // Строка 4b: меню выпадает у самого значка настроек, а не сверху экрана.
    final String? choice;
    if (anchor != null) {
      final overlay =
          Overlay.of(context).context.findRenderObject() as RenderBox?;
      final size = overlay?.size ?? MediaQuery.sizeOf(context);
      choice = await showAppMenu<String>(
        context: context,
        position: RelativeRect.fromRect(anchor, Offset.zero & size),
        items: [
          PopupMenuItem<String>(
            value: 'security',
            child: Row(
              children: [
                const Icon(AdaptiveIcons.lock_outline_rounded),
                const SizedBox(width: 12),
                Text(
                  _menuLabel(
                    context,
                    ru: protectionEnabled
                        ? 'Настроить защиту Личных'
                        : 'Добавить пароль на Личные',
                    en: protectionEnabled
                        ? 'Manage Personal protection'
                        : 'Add protection to Personal',
                  ),
                ),
              ],
            ),
          ),
          if (protectionEnabled)
            PopupMenuItem<String>(
              value: 'lock_now',
              child: Row(
                children: [
                  const Icon(AdaptiveIcons.lock_clock_rounded),
                  const SizedBox(width: 12),
                  Text(
                    _menuLabel(
                      context,
                      ru: 'Заблокировать Личные сейчас',
                      en: 'Lock Personal now',
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    } else {
      choice = await _showPersonalQuickActionsPopup(protectionEnabled);
    }
    if (!mounted || choice == null) {
      return;
    }
    switch (choice) {
      case 'security':
        await openSecurityScopeSettings(
          context: context,
          controller: widget.controller,
          scope: SecurityLockScope.personal,
        );
        return;
      case 'lock_now':
        await widget.controller.security.lockNow(SecurityLockScope.personal);
        return;
    }
  }

  Future<String?> _showPersonalQuickActionsPopup(bool protectionEnabled) {
    return showFrostedPopup<String>(
      context: context,
      alignment: Alignment.topRight,
      builder: (context) {
        return SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                top: 8,
                right: 10,
                child: FrostedPopupContainer(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 220,
                      maxWidth: 260,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GlassMenuAction(
                          icon: AdaptiveIcons.lock_outline_rounded,
                          title: _menuLabel(
                            context,
                            ru: protectionEnabled
                                ? 'Настроить защиту Личных'
                                : 'Добавить пароль на Личные',
                            en: protectionEnabled
                                ? 'Manage Personal protection'
                                : 'Add protection to Personal',
                          ),
                          onTap: () => Navigator.of(context).pop('security'),
                        ),
                        if (protectionEnabled) ...[
                          const Divider(height: 1),
                          _GlassMenuAction(
                            icon: AdaptiveIcons.lock_clock_rounded,
                            title: _menuLabel(
                              context,
                              ru: 'Заблокировать Личные сейчас',
                              en: 'Lock Personal now',
                            ),
                            onTap: () => Navigator.of(context).pop('lock_now'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _pickArchiveDestination() async {
    return showFrostedPopup<String>(
      context: context,
      alignment: Alignment.topRight,
      builder: (context) {
        return SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                top: 8,
                right: 10,
                child: FrostedPopupContainer(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 220,
                      maxWidth: 260,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GlassMenuAction(
                          icon: AppIcons.personAdd,
                          title: _menuLabel(
                            context,
                            ru: 'В категорию Личные',
                            en: 'Move to Personal',
                          ),
                          onTap: () => Navigator.of(context).pop('personal'),
                        ),
                        _GlassMenuAction(
                          icon: AppIcons.archive,
                          title: _menuLabel(
                            context,
                            ru: 'В категорию Архив',
                            en: 'Move to Archive',
                          ),
                          onTap: () => Navigator.of(context).pop('archive'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Custom folders (UI only — all persistence goes through the controller API).
  // ---------------------------------------------------------------------------

  /// Island-style single-field name prompt. Returns the trimmed name on
  /// "Create"/"Save", or null on cancel / empty. Reused for create + rename.
  Future<String?> _promptFolderName({
    String? initial,
    String? confirmLabel,
  }) async {
    final textController = TextEditingController(text: initial ?? '');
    final cs = Theme.of(context).colorScheme;
    final result = await showAppDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: FrostedPopupContainer(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      wave1Text(
                        context,
                        ru: 'Новая папка',
                        en: 'New folder',
                        uk: 'Нова папка',
                        es: 'Nueva carpeta',
                        pt: 'Nova pasta',
                        ptBr: 'Nova pasta',
                        fr: 'Nouveau dossier',
                        de: 'Neuer Ordner',
                      ),
                      // Цвет текста — от темы: белый был невидим в светлой.
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: textController,
                      autofocus: true,
                      textInputAction: TextInputAction.done,
                      style: TextStyle(color: cs.onSurface),
                      onSubmitted: (v) =>
                          Navigator.of(dialogContext).pop(v.trim()),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: wave1Text(
                          context,
                          ru: 'Название папки',
                          en: 'Folder name',
                          uk: 'Назва папки',
                          es: 'Nombre de carpeta',
                          pt: 'Nome da pasta',
                          ptBr: 'Nome da pasta',
                          fr: 'Nom du dossier',
                          de: 'Ordnername',
                        ),
                        // iPhone — поле из темы (полупрозрачное iOS).
                        border: appleMenusEnabled(context)
                            ? null
                            : const OutlineInputBorder(),
                        focusedBorder: appleMenusEnabled(context)
                            ? null
                            : OutlineInputBorder(
                                borderSide: BorderSide(color: cs.primary),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(),
                          child: Text(
                            wave1Text(
                              context,
                              ru: 'Отмена',
                              en: 'Cancel',
                              uk: 'Скасувати',
                              es: 'Cancelar',
                              pt: 'Cancelar',
                              ptBr: 'Cancelar',
                              fr: 'Annuler',
                              de: 'Abbrechen',
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        PressFeedback(child: FilledButton(
                          onPressed: () => Navigator.of(
                            dialogContext,
                          ).pop(textController.text.trim()),
                          child: Text(
                            confirmLabel ??
                                wave1Text(
                                  context,
                                  ru: 'Создать',
                                  en: 'Create',
                                  uk: 'Створити',
                                  es: 'Crear',
                                  pt: 'Criar',
                                  ptBr: 'Criar',
                                  fr: 'Créer',
                                  de: 'Erstellen',
                                ),
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    textController.dispose();
    final trimmed = result?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Selection-mode "To folder" action: prompts for a name then creates a
  /// custom folder containing the currently-selected conversations. On success
  /// the selection clears and the folder strip appears with the new chip.
  Future<void> _createFolderFromSelection() async {
    final convoIds = _selected.toList(growable: false);
    if (convoIds.isEmpty) return;
    final name = await _promptFolderName();
    if (!mounted || name == null) return;
    try {
      await widget.controller.createChatFolder(
        name: name,
        convoIds: convoIds,
      );
    } catch (_) {
      // Fail-safe: folders are a convenience; never crash the chats screen.
    }
    if (!mounted) return;
    _clearSelection();
    setState(() {});
  }

  /// «В папку» при выделении (04.12.2026): есть папки — выбрать папку или
  /// новую; нет — сразу новая, как раньше.
  Future<void> _moveSelectionToFolder() async {
    final folders = widget.controller.customChatFolders;
    if (folders.isEmpty) {
      await _createFolderFromSelection();
      return;
    }
    final picked = await showFrostedPopup<String>(
      context: context,
      builder: (popupContext) => SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(popupContext).pop(),
              ),
            ),
            Center(
              child: FrostedPopupContainer(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 200, maxWidth: 260),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GlassMenuAction(
                          icon: AdaptiveIcons.create_new_folder_outlined,
                          title: wave1Text(
                            context,
                            ru: 'Новая папка',
                            en: 'New folder',
                            uk: 'Нова папка',
                            es: 'Nueva carpeta',
                            pt: 'Nova pasta',
                            ptBr: 'Nova pasta',
                            fr: 'Nouveau dossier',
                            de: 'Neuer Ordner',
                          ),
                          onTap: () => Navigator.of(popupContext).pop(''),
                        ),
                        for (final f in folders)
                          _GlassMenuAction(
                            icon: AdaptiveIcons.folder_rounded,
                            title: (f.emoji != null && f.emoji!.trim().isNotEmpty)
                                ? '${f.emoji!.trim()} ${f.name}'
                                : f.name,
                            onTap: () => Navigator.of(popupContext).pop(f.id),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    if (picked.isEmpty) {
      await _createFolderFromSelection();
      return;
    }
    final folder = folders.where((f) => f.id == picked).firstOrNull;
    if (folder == null) return;
    try {
      final members = await widget.controller.folderMemberConvoIds(folder.id);
      await widget.controller.updateChatFolder(
        id: folder.id,
        name: folder.name,
        emoji: folder.emoji,
        convoIds: {...members, ..._selected}.toList(growable: false),
      );
    } catch (_) {
      // Fail-safe.
    }
    if (!mounted) return;
    _clearSelection();
    setState(() {});
  }

  /// 04.12.2026 (владелец: «при зажатии на островок папок добавь функцию
  /// добавить новую папку»): пустая папка по имени; чаты в неё — выбором
  /// («В папку»). Новая папка сразу открывается.
  Future<void> _createEmptyFolder() async {
    final name = await _promptFolderName();
    if (!mounted || name == null) return;
    String id = '';
    try {
      id = await widget.controller.createChatFolder(name: name, convoIds: const []);
    } catch (_) {
      // Fail-safe: folders are a convenience; never crash the chats screen.
    }
    if (!mounted) return;
    setState(() {});
    if (id.isNotEmpty) unawaited(_setActiveFolder(id));
  }

  /// Long-press a folder chip → small frosted menu: new folder, and for a
  /// custom folder also rename / delete. [folder] is null for «Все».
  Future<void> _openFolderChipMenu(ChatFolder? folder) async {
    final action = await showFrostedPopup<String>(
      context: context,
      builder: (popupContext) {
        return SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(popupContext).pop(),
                ),
              ),
              Center(
                child: FrostedPopupContainer(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 200,
                      maxWidth: 260,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GlassMenuAction(
                          icon: AdaptiveIcons.create_new_folder_outlined,
                          title: wave1Text(
                            context,
                            ru: 'Новая папка',
                            en: 'New folder',
                            uk: 'Нова папка',
                            es: 'Nueva carpeta',
                            pt: 'Nova pasta',
                            ptBr: 'Nova pasta',
                            fr: 'Nouveau dossier',
                            de: 'Neuer Ordner',
                          ),
                          onTap: () => Navigator.of(popupContext).pop('new'),
                        ),
                        if (folder != null) ...[
                        _GlassMenuAction(
                          icon: AdaptiveIcons.edit_outlined,
                          title: wave1Text(
                            context,
                            ru: 'Переименовать',
                            en: 'Rename',
                            uk: 'Перейменувати',
                            es: 'Renombrar',
                            pt: 'Renomear',
                            ptBr: 'Renomear',
                            fr: 'Renommer',
                            de: 'Umbenennen',
                          ),
                          onTap: () =>
                              Navigator.of(popupContext).pop('rename'),
                        ),
                        _GlassMenuAction(
                          icon: AdaptiveIcons.delete_outline_rounded,
                          title: wave1Text(
                            context,
                            ru: 'Удалить',
                            en: 'Delete',
                            uk: 'Видалити',
                            es: 'Eliminar',
                            pt: 'Excluir',
                            ptBr: 'Excluir',
                            fr: 'Supprimer',
                            de: 'Löschen',
                          ),
                          onTap: () =>
                              Navigator.of(popupContext).pop('delete'),
                        ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    if (action == 'new') {
      await _createEmptyFolder();
      return;
    }
    if (folder == null) return;
    if (action == 'rename') {
      final name = await _promptFolderName(
        initial: folder.name,
        confirmLabel: wave1Text(
          context,
          ru: 'Сохранить',
          en: 'Save',
          uk: 'Зберегти',
          es: 'Guardar',
          pt: 'Salvar',
          ptBr: 'Salvar',
          fr: 'Enregistrer',
          de: 'Speichern',
        ),
      );
      if (!mounted || name == null) return;
      try {
        // Preserve membership + emoji; only the name changes.
        final members = await widget.controller.folderMemberConvoIds(folder.id);
        await widget.controller.updateChatFolder(
          id: folder.id,
          name: name,
          emoji: folder.emoji,
          convoIds: members,
        );
      } catch (_) {
        // Fail-safe.
      }
    } else if (action == 'delete') {
      try {
        await widget.controller.deleteChatFolder(folder.id);
      } catch (_) {
        // Fail-safe.
      }
      if (!mounted) return;
      if (_activeFolder == folder.id) {
        setState(() => _activeFolder = 'all');
      }
    }
  }

  bool _matchesConversation(Conversation convo, String queryLower) {
    if (queryLower.isEmpty) return true;
    // Telegram-style: match the visible title and the peer's handle/profile id
    // (so pasting a handle still finds the chat). Never match the internal
    // convoId (`group:<uuid>`, `dev:<uuid>`) — typing "group"/"dev"/a uuid
    // fragment must not surface unrelated chats.
    final title = convo.title.toLowerCase();
    final peer = (convo.peerProfileId ?? '').toLowerCase();
    return title.contains(queryLower) || peer.contains(queryLower);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _scheduleMessageSearch();
  }

  String _menuLabel(
    BuildContext context, {
    required String ru,
    required String en,
  }) {
    return wave1Text(context, ru: ru, en: en);
  }

  Future<void> _openMainMenu() =>
      showHomeMainMenu(context, widget.controller);

  /// Острова v3: меню по названию приложения, шеврон повёрнут, пока открыто.
  bool _titleMenuOpen = false;

  Future<void> _openTitleMenu() async {
    setState(() => _titleMenuOpen = true);
    try {
      await showHomeMainMenu(context, widget.controller, anchorLeft: true);
    } finally {
      if (mounted) setState(() => _titleMenuOpen = false);
    }
  }

  /// Верхний остров шапки (04.12.2026). На главной с островами острова
  /// перетекают в такие же острова чата и профиля собеседника
  /// ([IslandHero]: `top.leading` — название, `top.trailing` — «+»/Контакты).
  /// Метки — только у открытого раздела «Чаты»: Комнаты и слои вкладок живут
  /// рядом, и спрятанная шапка не должна взлетать.
  /// Э1 (kPerfIslandGroups): три острова шапки главной — фигуры одного
  /// слоя стекла, а не три своих слоя: одно чтение фона на размытие и одно на
  /// стекло вместо шести. Слой над лентой (шапка рисуется поверх списка), как
  /// у закреплённой колонки; слияние фигур выключено — острова не слипаются.
  ///
  /// Только в покое ([idle]: поиск закрыт, выбора нет). Средний остров при
  /// поиске гаснет через `Opacity`, а стекло общего слоя рисует сам слой и
  /// не погасло бы — поэтому на это время острова снова каждый своим слоем.
  /// Форма дерева не меняется (пустой общий слой рисует только детей).
  Widget _homeHeaderGlass(
    BuildContext context,
    Widget row, {
    required bool idle,
  }) {
    return secretlyGlassRow(context, grouped: idle, child: row);
  }

  Widget _homeHeaderIsland({
    required HomeShellScope? home,
    required String tag,
    required EdgeInsetsGeometry padding,
    required Widget flight,
    required Widget child,
  }) {
    Widget plate(Widget content) => CapsulePulse(
      trigger: _selectionMode,
      child: FrostedHeaderIsland(
        radius: _kListIslandRadius,
        height: _kListIslandHeight,
        padding: padding,
        child: content,
      ),
    );
    if (home == null) return plate(child);
    // Перетекают в острова чата, профиля собеседника и своего профиля
    // (свой профиль — слой вкладки). Только у открытого раздела «Чаты».
    return IslandHero(
      tag: tag,
      radius: _kListIslandRadius,
      padding: padding,
      plate: plate,
      flight: flight,
      tab: HomeTab.chats,
      enabled: home.tab == HomeTab.chats,
      child: child,
    );
  }

  List<HomePlusAction> _homePlusActions(HomeShellScope home) {
    final l10n = context.l10n;
    return [
      HomePlusAction(
        label: l10n.newChat,
        icon: AppIcons.edit,
        onTap: () => Navigator.of(context).push(
          SecretlyPageRoute(
            builder: (_) => NewChatPickerScreen(controller: widget.controller),
          ),
        ),
      ),
      HomePlusAction(
        label: l10n.addContact,
        icon: AppIcons.personAdd,
        onTap: () {
          homeContactsRequest.value = HomeContactsAction.add;
          home.select(HomeTab.contacts);
        },
      ),
      // 28.11.2026: свой QR и сканер чужого — экран «Мой Secretly ID».
      HomePlusAction(
        label: wave1Text(
          context,
          ru: 'Добавить по QR',
          en: 'Add via QR',
          uk: 'Додати за QR',
          es: 'Añadir por QR',
          pt: 'Adicionar por QR',
          fr: 'Ajouter par QR',
          de: 'Per QR hinzufügen',
        ),
        icon: AppIcons.qrCode,
        onTap: () => Navigator.of(context).push(
          SecretlyPageRoute(
            builder: (_) => MySecretlyIdScreen(controller: widget.controller),
          ),
        ),
      ),
    ];
  }

  void _scheduleMessageSearch() {
    _searchDebounce?.cancel();
    // Аудит 27.11.2026, п. 20–21: любое изменение строки отменяет идущий
    // поиск (раньше очистка не меняла номер, и старый поиск мог вернуть
    // совпадения уже стёртого запроса).
    _searchVersion++;
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      setState(() {
        _messageMatchedConvoIds = const <String>{};
        _searchingMessages = false;
      });
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      unawaited(_runMessageSearch(query));
    });
  }

  Future<void> _runMessageSearch(String query) async {
    final token = ++_searchVersion;
    if (mounted) {
      setState(() {
        _searchingMessages = true;
      });
    }

    bool stale() => !mounted || token != _searchVersion;
    final queryLower = query.toLowerCase();
    final ids = <String>{};
    try {
      final convos = await widget.controller.listConversations();
      for (final convo in convos) {
        if (stale()) return;
        if (_matchesConversation(convo, queryLower)) {
          ids.add(convo.convoId);
          continue;
        }
        // Аудит п. 20: до 2 000 строк чата (было 200), стоп на первом
        // совпадении и на новом запросе.
        final hit = await widget.controller.searchChatFirstMatch(
          convoId: convo.convoId,
          query: query,
          scanLimit: 2000,
          isCancelled: stale,
        );
        if (hit != null) {
          ids.add(convo.convoId);
        }
      }
    } catch (_) {
      // Ошибка базы — показываем найденное до неё, а не вечный индикатор.
    }

    if (stale()) return;
    setState(() {
      _messageMatchedConvoIds = ids;
      _searchingMessages = false;
    });
  }

  @override
  void dispose() {
    widget.controller.officialChat.notices.removeListener(_onOfficialChanged);
    widget.controller.officialChat.posts.removeListener(_onOfficialChanged);
    widget.controller.officialChat.hidden.removeListener(_onOfficialChanged);
    widget.controller.officialChat.muted.removeListener(_onOfficialChanged);
    unawaited(_coalescedChangedSub?.cancel());
    _stopPullSnap();
    _pullSnapController.dispose();
    _personalCollapseController.dispose();
    _pullSpring.dispose();
    _personalDrop.dispose();
    _pullFrame.dispose();
    _searchRevealController.dispose();
    _selectionRevealController.dispose();
    _listScrollController.dispose();
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  /// Смахивание «Удалить» на iPhone: то же подтверждение и то же удаление,
  /// что у кнопки «Удалить» в режиме выбора — только для одного чата.
  Future<void> _confirmDeleteOneChat(String convoId) async {
    final l10n = context.l10n;
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) => SecretlyAlertDialog(
        title: Text(l10n.deleteChatsConfirmTitle(1)),
        content: Text(l10n.deleteChatsConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    await widget.controller.deleteChat(convoId: convoId);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    // sizeOf (not MediaQuery.of): the full-aspect dependency used to rebuild
    // the whole chats screen on every keyboard-animation frame.
    // Policy (incl. the desktop-OS opt-out) lives in one place —
    // see [useLegacyWideLayout].
    final isDesktopLike = useLegacyWideLayout(
      MediaQuery.sizeOf(context).width,
    );
    if (isDesktopLike) {
      return DesktopChatsWorkspace(
        controller: controller,
        shellTab: widget.desktopShellTab,
      );
    }
    return StreamBuilder<void>(
      stream: _coalescedChanged,
      builder: (context, _) {
        // Keep folder membership in sync with create/edit/delete (each fires
        // controller.changed). Fail-safe: errors leave the prior cache.
        _syncFolderMembersCache();
        // Fall back to 'all' if the active custom folder no longer exists.
        if (_activeFolder != 'all' &&
            !controller.customChatFolders.any((f) => f.id == _activeFolder)) {
          _activeFolder = 'all';
        }
        final dataVersion = controller.changeVersion;
        if (_convosFuture == null || _convosFutureVersion != dataVersion) {
          _convosFutureVersion = dataVersion;
          _convosFuture = () async {
            final convos = await controller.listConversations();
            final missedByConvo = await controller.missedCallCountsByConvoIds(
              convos.map((c) => c.convoId),
            );
            return (convos, missedByConvo);
          }();
        }
        return FutureBuilder<(List<Conversation>, Map<String, int>)>(
          future: _convosFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              _lastConvos = snapshot.data!.$1;
              _lastMissedByConvo = snapshot.data!.$2;
              _missedMemo = _lastMissedByConvo;
              _convosEverLoaded = true;
            }
            final convos = snapshot.data?.$1 ?? _lastConvos;
            final missedByConvo = snapshot.data?.$2 ?? _lastMissedByConvo;
            final queryLower = _searchQuery.trim().toLowerCase();
            final filtered = convos
                .where(
                  (c) =>
                      queryLower.isEmpty ||
                      _messageMatchedConvoIds.contains(c.convoId) ||
                      _matchesConversation(c, queryLower),
                )
                .toList(growable: false);
            // Base Chats-tab list (search + un-archived + excludes groups and
            // personal chats). Folders + smart sort are applied ON TOP of this.
            final baseActive = filtered
                .where(
                  (c) =>
                      c.archivedAtMs == null &&
                      !c.convoId.startsWith('group:') &&
                      !controller.isPersonalChat(c.convoId),
                )
                .toList(growable: false);
            // PART 1 (custom-folder filter) + PART 2 (smart sort) — additive,
            // pure.
            final active = _withOfficialRow(
              _applyFolderAndSort(baseActive),
              queryLower,
            );
            // М3: порядок строк — для анимации вставки и перестановки.
            _listMotion.update([for (final c in active) c.convoId]);

            final byId = <String, Conversation>{
              for (final c in convos) c.convoId: c,
            };
            final selectedConvos = _selected
                .map((id) => byId[id])
                .whereType<Conversation>()
                .toList(growable: false);

            AppBar buildAppBar() {
              // BUBBLE MORPH (2026-06-19): build BOTH island layouts every frame
              // and cross-fade them with a spring AnimatedSwitcher (single
              // frostedAppBar return at the end), so the top islands pop softly
              // between normal and selection like bubbles instead of hard-cutting.
              final s = _searchReveal; // 0 = idle, 1 = search fully open
              // BUBBLE MORPH: the two top islands are PERSISTENT frosted frames
              // built once in the return below. These are the content LAYERS that
              // cross-fade INSIDE those frames as search / selection reveal — the
              // frame itself never disappears, so the islands reshape seamlessly.
              final home = HomeShellScope.maybeOf(context);
              final Widget logoContent = home == null
                  ? AppBrandLogo(controller: controller)
                  : HomeTitleIslandContent(
                      // Острова v3: без метки «Premium», надпись компактнее —
                      // место островку с названием раздела.
                      brand: AppBrandLogo(
                        controller: controller,
                        showPremiumBadge: false,
                        titleSize: 18,
                        tight: true,
                      ),
                      menuOpen: _titleMenuOpen,
                      onTap: _openTitleMenu,
                      semanticLabel: l10n.more,
                    );
              final double actionsIslandWidth = home == null
                  ? _kListActionsIslandWidth
                  : kHomeTopActionsWidth;
              final Widget compactRightContent = home != null
                  ? HomeTopActionsContent(
                      plus: _homePlusActions(home),
                      contactsActive: false,
                      onContacts: () => home.select(HomeTab.contacts),
                      plusLabel: l10n.newChat,
                      contactsLabel: l10n.tabContacts,
                    )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  PressFeedback(child: IconButton(
                    tooltip: l10n.search,
                    icon: Icon(AppIcons.search, color: appleLabelColorOr(context, cs.onSurface)),
                    onPressed: () => _toggleSearch(focusKeyboard: true),
                  )),
                  // «Сортировка» убрана (решение владельца 20.11.2026): список
                  // всегда по времени, закреплённые сверху.
                  PressFeedback(child: IconButton(
                    tooltip: l10n.more,
                    icon: Icon(AppIcons.moreVert, color: appleLabelColorOr(context, cs.onSurface)),
                    iconSize: 23,
                    onPressed: _openMainMenu,
                  )),
                ],
              );
              final Widget searchFieldContent = Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(AppIcons.search, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('chat-search-open'),
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      autofocus: false,
                      onTapOutside: (_) {
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: l10n.queryLabel,
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                  PressFeedback(child: IconButton(
                    tooltip: l10n.cancel,
                    icon: const Icon(AppIcons.close),
                    onPressed: () =>
                        _toggleSearch(open: false, focusKeyboard: false),
                  )),
                ],
              );

              final anyActive = selectedConvos.any(
                (c) => c.archivedAtMs == null,
              );
              final shouldArchive =
                  anyActive; // if mixed or any active -> archive all

              final anyUnmuted = selectedConvos.any((c) => !c.muted);
              final shouldMute =
                  anyUnmuted; // if mixed or any unmuted -> mute all

              final anyUnpinned = selectedConvos.any(
                (c) => c.pinnedAtMs == null,
              );
              final shouldPin = anyUnpinned;
              final selectedDirect = selectedConvos
                  .where((c) => !c.convoId.startsWith('group:'))
                  .toList(growable: false);
              final anyNotPersonal = selectedDirect.any(
                (c) => !controller.isPersonalChat(c.convoId),
              );
              final shouldPersonal = anyNotPersonal;

              // Selection mode: islands morph into a cancel+count island on the
              // left and an actions island on the right. All selection-mode
              // icons are bright white (via the wrapping IconTheme below).
              final Widget selCountContent = IconTheme(
                data: IconThemeData(
                  color: appleLabelColorOr(context, cs.onSurface),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 04.12.2026 (владелец: «поменяй иконки счётчика и
                    // крестика со всеми анимациями»): v2 — крестик рождается
                    // из «+» пружиной «Мармелада», число катится.
                    PressFeedback(child: IconButton(
                      tooltip: l10n.cancelSelection,
                      icon: motionV2Active
                          ? MarmaladeIcon(
                              MarmaladeKind.plus,
                              size: 26,
                              color: appleLabelColorOr(context, cs.onSurface),
                              open: true,
                              animateIn: true,
                              strokeScale: 1.1,
                            )
                          : const Icon(AdaptiveIcons.close),
                      onPressed: _clearSelection,
                    )),
                    Padding(
                      padding: const EdgeInsets.only(right: 10, left: 2),
                      child: motionV2Active
                          ? RollingText(
                              '${_selected.length}',
                              style: TextStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            )
                          : Text(
                              '${_selected.length}',
                              style: TextStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                    ),
                  ],
                ),
              );
              final Widget selActionsContent = IconTheme(
                data: IconThemeData(
                  color: appleLabelColorOr(context, cs.onSurface),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  PressFeedback(child: IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(AdaptiveIcons.delete_outline_rounded),
                    onPressed: selectedConvos.isEmpty
                        ? null
                        : () async {
                            final ok = await showAppDialog<bool>(
                              context: context,
                              builder: (context) {
                                return SecretlyAlertDialog(
                                  title: Text(
                                    l10n.deleteChatsConfirmTitle(
                                      _selected.length,
                                    ),
                                  ),
                                  content: Text(l10n.deleteChatsConfirmBody),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: Text(l10n.cancel),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: Text(l10n.delete),
                                    ),
                                  ],
                                );
                              },
                            );
                            if (!mounted) return;
                            if (ok != true) return;
                            for (final c in selectedConvos) {
                              await controller.deleteChat(convoId: c.convoId);
                            }
                            _clearSelection();
                          },
                  )),
                  PressFeedback(child: IconButton(
                    tooltip: shouldArchive ? l10n.archive : l10n.unarchive,
                    // v2: значок «перетекает» (сжатие, размытие, пружина).
                    icon: _swapIcon(
                      Icon(
                        shouldArchive
                            ? AdaptiveIcons.archive_outlined
                            : AdaptiveIcons.unarchive_outlined,
                        key: ValueKey<bool>(shouldArchive),
                      ),
                    ),
                    onPressed: selectedConvos.isEmpty
                        ? null
                        : () async {
                            if (shouldArchive) {
                              final destination =
                                  await _pickArchiveDestination();
                              if (!mounted || destination == null) return;
                              if (destination == 'personal') {
                                await controller.setManyChatsPersonal(
                                  convoIds: selectedConvos.map(
                                    (c) => c.convoId,
                                  ),
                                  personal: true,
                                );
                                for (final c in selectedConvos) {
                                  await controller.setChatArchived(
                                    convoId: c.convoId,
                                    archived: false,
                                  );
                                }
                              } else {
                                await controller.setManyChatsPersonal(
                                  convoIds: selectedConvos.map(
                                    (c) => c.convoId,
                                  ),
                                  personal: false,
                                );
                                for (final c in selectedConvos) {
                                  await controller.setChatArchived(
                                    convoId: c.convoId,
                                    archived: true,
                                  );
                                }
                              }
                            } else {
                              for (final c in selectedConvos) {
                                await controller.setChatArchived(
                                  convoId: c.convoId,
                                  archived: false,
                                );
                                await controller.setChatPersonal(
                                  convoId: c.convoId,
                                  personal: false,
                                );
                              }
                            }
                            _clearSelection();
                          },
                  )),
                  PressFeedback(child: IconButton(
                    tooltip: wave1Text(
                      context,
                      ru: 'В папку',
                      en: 'To folder',
                      uk: 'До папки',
                      es: 'A carpeta',
                      pt: 'Para pasta',
                      ptBr: 'Para pasta',
                      fr: 'Vers dossier',
                      de: 'In Ordner',
                    ),
                    icon: const Icon(AdaptiveIcons.create_new_folder_outlined),
                    onPressed: selectedConvos.isEmpty
                        ? null
                        : _moveSelectionToFolder,
                  )),
                  PressFeedback(child: IconButton(
                    tooltip: shouldMute
                        ? l10n.muteNotifications
                        : l10n.unmuteNotifications,
                    // v2: значок «перетекает» (сжатие, размытие, пружина).
                    icon: _swapIcon(
                      Icon(
                        shouldMute
                            ? AdaptiveIcons.notifications_off_outlined
                            : AdaptiveIcons.notifications_outlined,
                        key: ValueKey<bool>(shouldMute),
                      ),
                    ),
                    onPressed: selectedConvos.isEmpty
                        ? null
                        : () async {
                            for (final c in selectedConvos) {
                              await controller.setChatMuted(
                                convoId: c.convoId,
                                muted: shouldMute,
                              );
                            }
                            _clearSelection();
                          },
                  )),
                  PressFeedback(child: IconButton(
                    tooltip: shouldPersonal
                        ? _menuLabel(
                            context,
                            ru: 'В личные',
                            en: 'Add to personal',
                          )
                        : _menuLabel(
                            context,
                            ru: 'Убрать из личных',
                            en: 'Remove from personal',
                          ),
                    // v2: значок «перетекает» (сжатие, размытие, пружина).
                    icon: _swapIcon(
                      Icon(
                        shouldPersonal
                            ? AdaptiveIcons.person_add_outlined
                            : AdaptiveIcons.person_remove_outlined,
                        key: ValueKey<bool>(shouldPersonal),
                      ),
                    ),
                    onPressed: selectedDirect.isEmpty
                        ? null
                        : () async {
                            await controller.setManyChatsPersonal(
                              convoIds: selectedDirect.map((c) => c.convoId),
                              personal: shouldPersonal,
                            );
                            if (!mounted) return;
                            _clearSelection();
                          },
                  )),
                  AppPopupMenuButton<String>(
                    tooltip: l10n.more,
                    onSelected: (v) async {
                      if (v == 'pin') {
                        for (final c in selectedConvos) {
                          await controller.setChatPinned(
                            convoId: c.convoId,
                            pinned: shouldPin,
                          );
                        }
                        _clearSelection();
                      } else if (v == 'clear') {
                        final ok = await showAppDialog<bool>(
                          context: context,
                          builder: (context) {
                            return SecretlyAlertDialog(
                              title: Text(
                                l10n.clearHistoryConfirmTitle(_selected.length),
                              ),
                              content: Text(l10n.clearHistoryConfirmBody),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: Text(l10n.cancel),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: Text(l10n.clear),
                                ),
                              ],
                            );
                          },
                        );
                        if (!mounted) return;
                        if (ok != true) return;
                        for (final c in selectedConvos) {
                          await controller.clearChatHistory(convoId: c.convoId);
                        }
                        _clearSelection();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: Text(shouldPin ? l10n.pin : l10n.unpin),
                      ),
                      PopupMenuItem(
                        value: 'clear',
                        child: Text(l10n.clearHistory),
                      ),
                    ],
                  ),
                  ],
                ),
              );

              // BUBBLE MORPH (seamless): ONE persistent frosted frame per side.
              // The frames are the SAME widgets in every state, so the glass
              // never disappears — only the CONTENT layers inside cross-fade and
              // the right frame's WIDTH lerps, so the islands physically reshape
              // (logo ⇄ ✕count, search/menu ⇄ actions) instead of one set
              // popping in. Driven by _selectionRevealController (spring
              // easeOutBack via _selectionReveal) and the search reveal `s`.
              return frostedAppBar(
                automaticallyImplyLeading: false,
                flexibleSpace: SafeArea(
                  bottom: false,
                  child: Padding(
                    // v2: островок ниже на полразницы — центр на месте.
                    padding: EdgeInsets.fromLTRB(8, 4 + kTopIslandInset, 8, 0),
                    child: SizedBox(
                      height: _kListIslandHeight,
                      child: AnimatedBuilder(
                        animation: _selectionRevealController,
                        builder: (context, _) {
                          final selO = _selectionReveal.clamp(0.0, 1.0);
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final total = constraints.maxWidth;
                              final normalRightW = lerpDouble(
                                actionsIslandWidth,
                                total,
                                s,
                              )!;
                              // 300 comfortably fits the 6 full-size action
                              // icons (delete / to-folder / archive / mute /
                              // personal / more); clamped so it never overflows.
                              // 🔴 22.11.2026 (разбор): справа в выделении — не
                              // больше, чем оставляет место для «✕ + число»
                              // слева (≈92). При 300 на 393 pt число
                              // обрезалось, на SE и 360 dp — и сам ✕.
                              final selRightW = math.min(300.0, total - 92);
                              // Ширина берёт пружину без обрезки — капсула
                              // чуть «перелетает» и оседает (движение v2), но
                              // никогда не наезжает на «✕ + число».
                              final rightW = lerpDouble(
                                normalRightW,
                                selRightW,
                                _selectionSpring ? _selectionReveal : selO,
                              )!.clamp(
                                0.0,
                                math.min(
                                  total,
                                  math.max(normalRightW, total - 92),
                                ),
                              ).toDouble();
                              // Острова v3: левый островок — по размеру
                                              // названия, правый прижат вправо.
                              final compactLeft = home != null;
                              // 🔴 21.11.2026: левому — только оставшееся от
                              // правого (не больше половины), иначе в
                              // выделении (правый → 300) они не помещались и
                              // острова переставали перетекать друг в друга.
                              final leftMax = math.max(
                                0.0,
                                math.min(total * 0.5, total - rightW - 8),
                              );
                              // Сжимаемое содержимое — обрезается, а не
                              // «вылезает» за островок.
                              Widget fitLeft(Widget child) => UnconstrainedBox(
                                alignment: Alignment.centerLeft,
                                constrainedAxis: Axis.vertical,
                                clipBehavior: Clip.hardEdge,
                                child: child,
                              );
                              final leftIsland = _homeHeaderIsland(
                                      home: home,
                                      tag: 'top.leading',
                                      // v2: поля как у Комнат — шапки
                                      // ряда совпадают до точки.
                                      padding: EdgeInsets.only(
                                        left: compactLeft ? 10 : 14,
                                        right: compactLeft
                                            ? (motionV2Active ? 10 : 12)
                                            : 14,
                                      ),
                                      flight: Align(
                                        alignment: Alignment.centerLeft,
                                        child: selO > 0.5
                                            ? selCountContent
                                            : logoContent,
                                      ),
                                      child: Stack(
                                        alignment: Alignment.centerLeft,
                                        children: [
                                          // v2: уходит в 0,2 с размытием, как
                                          // пары в капсуле Telegram.
                                          GlassMatch(
                                            progress: 1 - _selectionReveal,
                                            opacity: 1 - s,
                                            alignment: Alignment.centerLeft,
                                            child: IgnorePointer(
                                              ignoring: selO > 0.5,
                                              // Обычное состояние: надпись
                                              // СЖИМАЕТСЯ (FittedBox внутри),
                                              // а не обрезается — обрезка
                                              // только у слоя выделения.
                                              child: compactLeft
                                                  ? Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      widthFactor: 1,
                                                      child: logoContent,
                                                    )
                                                  : Center(child: logoContent),
                                            ),
                                          ),
                                          GlassMatch(
                                            progress: _selectionReveal,
                                            alignment: Alignment.centerLeft,
                                            child: IgnorePointer(
                                              ignoring: selO < 0.5,
                                              child: compactLeft
                                                  ? fitLeft(selCountContent)
                                                  : selCountContent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                              final centerFade = ((1 - s) * (1 - selO))
                                  .clamp(0.0, 1.0);
                              return _homeHeaderGlass(context, idle: s <= 0.0001 && selO <= 0.0001, Row(
                                children: [
                                  if (compactLeft)
                                    // Левый островок — по содержимому, но не
                                    // больше половины ширины.
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: leftMax,
                                      ),
                                      child: leftIsland,
                                    )
                                  else
                                    Expanded(child: leftIsland),
                                  if (compactLeft)
                                    // Острова v3: название раздела посередине.
                                    Expanded(
                                      child: centerFade <= 0.01
                                          ? const SizedBox.shrink()
                                          : Opacity(
                                              opacity: centerFade,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                    ),
                                                child: HomeSectionIsland(
                                                  title: l10n.tabChats,
                                                  rowTitles: motionV2Active
                                                      ? home.rowTitles
                                                      : null,
                                                  // Перетекает в средний
                                                  // остров чата (имя и фото).
                                                  island: (child) => IslandHero(
                                                    tag: 'top.center',
                                                    radius: _kListIslandRadius,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    tab: HomeTab.chats,
                                                    enabled: home.tab ==
                                                        HomeTab.chats,
                                                    flight: Center(
                                                      child: Text(
                                                        l10n.tabChats,
                                                        maxLines: 1,
                                                        softWrap: false,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: -0.2,
                                                          color: cs.onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                    plate: (c) =>
                                                        FrostedHeaderIsland(
                                                          radius:
                                                              _kListIslandRadius,
                                                          height:
                                                              _kListIslandHeight,
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 12,
                                                              ),
                                                          child: c,
                                                        ),
                                                    child: child,
                                                  ),
                                                ),
                                              ),
                                            ),
                                    )
                                  else
                                    SizedBox(width: 8 * (1 - s)),
                                  SizedBox(
                                    width: rightW,
                                    height: _kListIslandHeight,
                                    child: _homeHeaderIsland(
                                      home: home,
                                      tag: 'top.trailing',
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      // Поле поиска и действия выделения в
                                      // полёт не берём: чат из них не
                                      // открывается, а поле нельзя рисовать
                                      // дважды (фокус).
                                      flight: s > 0.5 || selO > 0.5
                                          ? const SizedBox.shrink()
                                          : Align(
                                              alignment: Alignment.centerRight,
                                              child: compactRightContent,
                                            ),
                                      child: Stack(
                                        alignment: Alignment.centerRight,
                                        children: [
                                          GlassMatch(
                                            progress: 1 - _selectionReveal,
                                            opacity: 1 - s,
                                            alignment: Alignment.centerRight,
                                            child: IgnorePointer(
                                              ignoring: s > 0.5 || selO > 0.5,
                                              child: compactRightContent,
                                            ),
                                          ),
                                          Opacity(
                                            opacity: (s * (1 - selO)).clamp(
                                              0.0,
                                              1.0,
                                            ),
                                            child: IgnorePointer(
                                              ignoring: s < 0.5 || selO > 0.5,
                                              child: searchFieldContent,
                                            ),
                                          ),
                                          GlassMatch(
                                            progress: _selectionReveal,
                                            alignment: Alignment.centerRight,
                                            child: IgnorePointer(
                                              ignoring: selO < 0.5,
                                              // Пока остров растёт — действия
                                              // обрезаются, а не «вылезают».
                                              child: UnconstrainedBox(
                                                alignment:
                                                    Alignment.centerRight,
                                                constrainedAxis: Axis.vertical,
                                                clipBehavior: Clip.hardEdge,
                                                // Шесть действий — в ширину
                                                // острова выделения (на узких
                                                // экранах чуть мельче).
                                                child: SizedBox(
                                                  width: math.max(
                                                    0.0,
                                                    selRightW - 12,
                                                  ),
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: selActionsContent,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ));
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            }

            final media = MediaQuery.of(context);
            final bottomInset = media.padding.bottom;
            // Search now expands inside the toolbar island (no bottom field),
            // so the app-bar inset is constant.
            // v2: островок шапки ниже на 4 — строка папок, музыка и звонок
            // поднимаются на 2 (зазор под шапкой прежний, 4 pt).
            final appBarInset =
                media.padding.top + kToolbarHeight - kTopIslandInset;
            // «Серебристый» фон (05.12.2026): серебристая шапка и серые
            // закреплённые, как у Telegram. `null` — обычный вид.
            final silverDark = Theme.of(context).brightness == Brightness.dark;
            final Color? silver =
                isSilverBackdrop(AppBackground.scopeOf(context)?.backdrop)
                ? SilverChrome.band(silverDark)
                : null;
            final silverBandHeight =
                appBarInset +
                (controller.customChatFolders.isNotEmpty
                    ? _kFolderStripHeight
                    : 0);
            final listTopGap = lerpDouble(
              _collapsedTopListGap,
              _expandedTopListGap,
              _searchReveal,
            )!;

            // Пересоздаётся только при смене данных, а не на каждом кадре: см.
            // комментарий у `_roomCallBannerFuture`. Хеш списка нужен потому,
            // что заголовок баннера читается из `convos`, — без него баннер
            // застыл бы со старым названием комнаты.
            final roomCallConvosHash = Object.hashAll(
              convos.map((c) => c.convoId),
            );
            if (_roomCallBannerFuture == null ||
                _roomCallBannerVersion != dataVersion ||
                _roomCallBannerConvosHash != roomCallConvosHash) {
              _roomCallBannerVersion = dataVersion;
              _roomCallBannerConvosHash = roomCallConvosHash;
              _roomCallBannerFuture = () async {
                final call = await controller
                    .getPrimarySelfJoinedCachedRoomCall();
                if (call == null) return (null, '');
                final match = convos
                    .where((c) => c.convoId == call.roomId)
                    .firstOrNull;
                final title = (match?.title ?? call.roomId).trim().isEmpty
                    ? call.roomId
                    : (match?.title ?? call.roomId);
                return (call, title);
              }();
            }

            Widget buildRoomCallBanner(CachedRoomCall? call, String title) {
              if (call == null) return const SizedBox.shrink();
              return RuntimeAwareRoomCallReturnBanner(
                // Строка общей пластины островков (23.11.2026).
                merged: true,
                title: title,
                call: call,
                onTap: () {
                  Haptics.tap();
                  Navigator.of(context).push(
                    SecretlyPageRoute(
                      builder: (_) => RoomCallScreen(
                        controller: controller,
                        groupId: call.roomId,
                        initialTitle: title,
                      ),
                    ),
                  );
                },
              );
            }

            Widget buildList({
              required double appBarInset,
              required double topGap,
              required CachedRoomCall? roomCall,
              required String roomCallTitle,
            }) {
              final headerItems = <Widget>[
                SizedBox(height: appBarInset),
                // The music island is rendered as a fixed overlay (see the Stack
                // at the buildList call site) so it stays pinned under the top
                // bar instead of scrolling away with the chat list. Reserve its
                // height here so the first row isn't hidden behind it.
                // Звонок в комнате — строкой той же пластины (23.11.2026).
                SharedAudioTopIslandsReserve(
                  controller: controller,
                  roomCallVisible: roomCall != null,
                  extraTopGap: controller.customChatFolders.isNotEmpty
                      ? sharedTopIslandsUnderFoldersGap
                      : 0,
                ),
                // 27.11.2026 (владелец: «большая красная рамка ужасно
                // бесит»): системные ограничения доставки больше не рамкой над
                // чатами, а сообщением в официальном чате «Secretly» с кнопкой
                // «Исправить»; непрочитанное поднимает чат наверх. Оранжевый
                // значок у пункта в настройках остался.
                // У-1: устройство отключено от аккаунта — сказать прямо.
                PlateReveal(child: OwnDeviceRemovedBanner(controller: controller)),
                // Б3 Э2: ответ сервера не прошёл проверку подписи. Пусто, пока
                // отказа не было (доля 0 — у всех).
                PlateReveal(child: ServerAuthAlertBanner()),
                // PART 1 — custom-folder strip is now a PINNED overlay (below),
                // so it stays fixed under the top islands instead of scrolling
                // away. Reserve its height here so the first row isn't hidden.
                if (controller.customChatFolders.isNotEmpty)
                  SizedBox(height: _kFolderStripHeight),
                SizedBox(height: topGap),
              ];
              // «Серебристый»: всё над чатами — серое до «Личных» и
              // закреплённых, без чёрной щели под полосой шапки; уезжает
              // вниз вместе с ними, край серого — низ последнего серого ряда.
              if (silver != null) {
                for (var k = 0; k < headerItems.length; k++) {
                  headerItems[k] = ColoredBox(
                    color: SilverChrome.band(silverDark),
                    child: headerItems[k],
                  );
                }
              }
              final showPersonalEntry = _personalRevealRaw > 0.001;
              final showEmptyPlaceholder = active.isEmpty;
              // See _convosEverLoaded: the very first load renders a spinner in
              // this same slot, never the "no chats yet" text. Item count is
              // unchanged (one placeholder either way).
              final placeholderIsLoading = active.isEmpty && !_convosEverLoaded;
              final itemCount =
                  headerItems.length +
                  active.length +
                  (showPersonalEntry ? 1 : 0) +
                  (showEmptyPlaceholder ? 1 : 0);
              return NotificationListener<ScrollNotification>(
                onNotification: _handleSearchSwipe,
                child: ListView.builder(
                  controller: _listScrollController,
                  physics: _personalOpenLocked
                      ? const NeverScrollableScrollPhysics()
                      // Clamping is REQUIRED here — `_handleSearchSwipe` reads
                      // top-edge overscroll to drive the Personal reveal, and
                      // an iOS rubber-band would fight it. `secretlyPullListPhysics`
                      // keeps exactly that on iOS while giving Android the glide.
                      // iPhone: пружина внизу и при броске к верху; пока
                      // палец тянет у верха — край прижат, тянется «Личные».
                      : secretlyPullListPhysics(
                          // Плашка выдвинута — у верха без отскока: иначе
                          // после быстрого броска список сам пружинил, а
                          // плашка ждала конца отскока («застревала»).
                          topPullDragActive: () =>
                              _listUserDragging ||
                              (_personalSpring && _pullExtent > 0.5),
                        ),
                  padding: EdgeInsets.only(bottom: 108 + bottomInset),
                  itemCount: itemCount,
                  // М3: строка чата, сменившая место, сохраняет своё состояние
                  // (и анимирует переезд), а не создаётся заново.
                  findChildIndexCallback: (key) {
                    if (key is! ValueKey<String>) return null;
                    const prefix = 'chat-motion-';
                    if (!key.value.startsWith(prefix)) return null;
                    final idx = _listMotion.indexOf(
                      key.value.substring(prefix.length),
                    );
                    if (idx == null) return null;
                    return headerItems.length +
                        (showPersonalEntry ? 1 : 0) +
                        (showEmptyPlaceholder ? 1 : 0) +
                        idx;
                  },
                  itemBuilder: (context, i) {
                    if (i < headerItems.length) {
                      return headerItems[i];
                    }

                    final contentIndex = i - headerItems.length;
                    final normalizedIndex =
                        contentIndex - (showPersonalEntry ? 1 : 0);
                    if (showPersonalEntry && contentIndex == 0) {
                      return ValueListenableBuilder<int>(
                        valueListenable: _pullFrame,
                        builder: (context, _, __) => StreamBuilder<void>(
                        stream: controller.security.changed,
                        builder: (context, __) {
                          final protectionEnabled = controller.security
                              .isEnabled(SecurityLockScope.personal);
                          final personalLocked = controller.security.isLocked(
                            SecurityLockScope.personal,
                          );
                          // iPhone: оттянутая дальше открытой плашка
                          // тянется (резина) и толкает список вниз;
                          // в момент открытия — пульс капсулы.
                          final stretch =
                              _personalSpring ? _personalStretch : 0.0;
                          if (kPersonalRow4b && _personalSpring) {
                            return _PersonalRow4b(
                              reveal: _personalReveal,
                              push: stretch,
                              liquidDrop: _personalDropLatched
                                  ? _personalDrop.value
                                  : 0,
                              background: silver != null
                                  ? SilverChrome.pinned(silverDark)
                                  : null,
                              title: _menuLabel(
                                context,
                                ru: 'Личные',
                                en: 'Personal',
                              ),
                              protectionEnabled: protectionEnabled,
                              locked: personalLocked,
                              menuTooltip: _menuLabel(
                                context,
                                ru: 'Меню Личных',
                                en: 'Personal menu',
                              ),
                              onTap: _openPersonalChats,
                              onMenuTap: (anchor) =>
                                  _showPersonalQuickActions(anchor: anchor),
                            );
                          }
                          final sy = 1 + stretch / 88 * 0.42;
                          final sx = 1 - stretch / 88 * 0.035;
                          return Padding(
                            padding: EdgeInsets.fromLTRB(
                              18,
                              2,
                              18,
                              8 * _personalReveal + stretch,
                            ),
                            child: Transform(
                              alignment: Alignment.topCenter,
                              transform: Matrix4.diagonal3Values(sx, sy, 1),
                              child: CapsulePulse(
                                trigger: _personalPop,
                                alignment: Alignment.topCenter,
                                child: ClipRect(
                              child: Align(
                                alignment: Alignment.topCenter,
                                heightFactor: _personalReveal,
                                child: Opacity(
                                  opacity: _personalReveal,
                                  child: Transform.translate(
                                    offset: Offset(
                                      0,
                                      8 * (1 - _personalReveal),
                                    ),
                                    child: SizedBox(
                                      height: 88,
                                      child: _PersonalGlassEntryCard(
                                        title: _menuLabel(
                                          context,
                                          ru: 'Личные',
                                          en: 'Personal',
                                        ),
                                        subtitle: protectionEnabled
                                            ? _menuLabel(
                                                context,
                                                ru: personalLocked
                                                    ? 'Защищено и закрыто'
                                                    : 'Защищено и готово',
                                                en: personalLocked
                                                    ? 'Protected and locked'
                                                    : 'Protected and ready',
                                              )
                                            : _menuLabel(
                                                context,
                                                ru: 'Скрытая коллекция чатов',
                                                en: 'Hidden chat collection',
                                              ),
                                        menuTooltip: _menuLabel(
                                          context,
                                          ru: 'Меню Личных',
                                          en: 'Personal menu',
                                        ),
                                        protectionEnabled: protectionEnabled,
                                        locked: personalLocked,
                                        revealProgress: _personalReveal,
                                        postOpenCollapseProgress:
                                            _personalCollapseProgress,
                                        isClosing: _isClosingPull,
                                        liquid: _personalSpring,
                                        liquidDrop: _personalDropLatched
                                            ? _personalDrop.value
                                            : 0,
                                        liquidWobble:
                                            _personalStretch /
                                            _kPersonalStretchMax,
                                        onTap: _openPersonalChats,
                                        onMenuTap: _showPersonalQuickActions,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                              ),
                            ),
                          );
                        },
                      ),
                      );
                    }

                    if (showEmptyPlaceholder && normalizedIndex == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Идёт поиск по сообщениям — индикатор, а не
                            // голое слово «Поиск».
                            if (placeholderIsLoading ||
                                (_searchQuery.trim().isNotEmpty &&
                                    _searchingMessages))
                              const SizedBox(
                                width: 22,
                                height: 22,
                                child: SecretlySpinner(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              Text(
                                _searchQuery.trim().isEmpty
                                    ? l10n.noChatsYet
                                    : l10n.noMatches,
                              ),
                          ],
                        ),
                      );
                    }

                    final listIndex = showEmptyPlaceholder
                        ? normalizedIndex - 1
                        : normalizedIndex;

                    final c = active[listIndex];
                    if (isOfficialConvoId(c.convoId)) {
                      return ListMotionItem(
                        key: ValueKey<String>('chat-motion-${c.convoId}'),
                        controller: _listMotion,
                        id: c.convoId,
                        child: _buildOfficialTile(context, c),
                      );
                    }

                    final selected = _selected.contains(c.convoId);
                    final isRequest = c.convoId.startsWith('req:');
                    // Макет 3b: после закреплённых — зазор 6.
                    final gapAfterPinned =
                        kChatListRowV2 &&
                        c.pinnedAtMs != null &&
                        listIndex + 1 < active.length &&
                        active[listIndex + 1].pinnedAtMs == null;
                    final isRoomRow = c.convoId.startsWith('group:');
                    final unreadHighlight = c.unreadCount > 0 && !c.muted;
                    final subtitleFallback = c.peerProfileId ?? c.convoId;
                    final peerProfileId =
                        c.peerProfileId ??
                        (isRequest ? c.convoId.substring(4) : c.convoId);
                    final isFavoritesNotes = controller.isSavedMessagesConvo(
                      c.convoId,
                    );
                    final isTyping = controller.isConversationTyping(c.convoId);
                    final missedCallCount = missedByConvo[c.convoId] ?? 0;

                    // «Мост аватара» (22.11.2026): аватар строки летит в
                    // профиль; метка та же, что у Hero строки.
                    final avatarTag = avatarBridgeListTag(c.convoId);
                    // 29.11.2026: «Чат» в профиле, открытом с аватара строки, ведёт
                    // в этот чат (раньше — назад в список).
                    Widget chatFromProfile() => isRequest
                        ? ChatScreen(
                            controller: controller,
                            convoId: c.convoId,
                            title: c.title,
                            requestProfileId:
                                c.peerProfileId ?? c.convoId.substring(4),
                          )
                        : c.convoId.startsWith('group:')
                        ? ChatScreen(
                            controller: controller,
                            convoId: c.convoId,
                            title: c.title,
                            initialForwardDraft: controller.forwardDraft,
                          )
                        : ChatScreen(
                            controller: controller,
                            convoId: c.peerProfileId ?? c.convoId,
                            title: isFavoritesNotes
                                ? localizedFavoritesTitle(context)
                                : c.title,
                            peerProfileIdForSend: c.peerProfileId ?? c.convoId,
                            initialForwardDraft: controller.forwardDraft,
                          );
                    void openAvatarDetails() {
                      if (c.convoId.startsWith('group:')) {
                        pushAvatarBridge<void>(
                          context,
                          heroTag: avatarTag,
                          precachePath: c.avatarPath,
                          hapticsEnabled: () => controller.appHapticsEnabled,
                          builder: (_) => RoomDetailsScreen(
                            controller: controller,
                            groupId: c.convoId,
                            initialTitle: c.title,
                            initialAvatarPath: kAvatarBridgeTransition
                                ? c.avatarPath
                                : null,
                            heroTag: kAvatarBridgeTransition ? avatarTag : null,
                            chatRouteBuilder: chatFromProfile,
                          ),
                        );
                        return;
                      }
                      pushAvatarBridge<void>(
                        context,
                        heroTag: avatarTag,
                        precachePath: isFavoritesNotes ? null : c.avatarPath,
                        precacheDecodeSide: 112,
                        hapticsEnabled: () => controller.appHapticsEnabled,
                        builder: (_) => ContactDetailsScreen(
                          controller: controller,
                          peerProfileId: peerProfileId,
                          convoId: c.convoId,
                          initialTitle: isFavoritesNotes
                              ? localizedFavoritesTitle(context)
                              : c.title,
                          initialAvatarPath: isFavoritesNotes
                              ? null
                              : c.avatarPath,
                          heroTag: avatarTag,
                          chatRouteBuilder: chatFromProfile,
                        ),
                      );
                    }

                    final baseTitle = isFavoritesNotes
                        ? localizedFavoritesTitle(context)
                        : c.title;
                    // Peer's premium emoji status (synced from profile_meta) is
                    // shown next to the name so contacts can see it; falls back
                    // to the locally-set contact emoji when there is no status.
                    final statusEmoji =
                        (c.emojiStatus != null &&
                            c.emojiStatus!.trim().isNotEmpty)
                        ? c.emojiStatus!.trim()
                        : ((c.emoji != null && c.emoji!.trim().isNotEmpty)
                              ? c.emoji!.trim()
                              : '');
                    final titleText = statusEmoji.isNotEmpty
                        ? '$baseTitle $statusEmoji'
                        : baseTitle;

                    final draft = controller.forwardDraft;
                    final chatDestination = isRequest
                        ? ChatScreen(
                            controller: controller,
                            convoId: c.convoId,
                            title: titleText,
                            requestProfileId:
                                c.peerProfileId ?? c.convoId.substring(4),
                          )
                        : c.convoId.startsWith('group:')
                        ? ChatScreen(
                            controller: controller,
                            convoId: c.convoId,
                            title: titleText,
                            initialForwardDraft: draft,
                          )
                        : ChatScreen(
                            controller: controller,
                            convoId: c.peerProfileId ?? c.convoId,
                            title: titleText,
                            peerProfileIdForSend: c.peerProfileId ?? c.convoId,
                            initialForwardDraft: draft,
                          );

                    void openConversation() {
                      Navigator.of(context).push(
                        SecretlyPageRoute(builder: (_) => chatDestination),
                      );
                    }

                    final tile = InkWell(
                      key: ValueKey<String>('chat-tile-${c.convoId}'),
                      // Самое частое нажатие во всём приложении, и отклика в нём
                      // не было. Долгое нажатие — средний: вход в режим выбора
                      // это смена состояния экрана, а не просто переход.
                      onLongPress: () {
                        Haptics.confirm();
                        _toggleSelected(c.convoId);
                      },
                      onTap: () {
                        Haptics.tap();
                        if (_selectionMode) {
                          _toggleSelected(c.convoId);
                          return;
                        }
                        openConversation();
                      },
                      child: ColoredBox(
                        color: selected
                            ? Theme.of(context).colorScheme.secondaryContainer
                                  .withValues(alpha: 0.45)
                            : Colors.transparent,
                        child: ChatListRowFlash(
                          stamp: c.lastEventAtMs,
                          unread: c.unreadCount,
                          child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: chatListRowPadV,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                // Width is intrinsic: in selection mode the row
                                // grows to fit [checkmark + photo]; otherwise it
                                // is just the avatar.
                                height: chatListAvatarSize,
                                child: _ChatLeading(
                                  selectionMode: _selectionMode,
                                  selected: selected,
                                  avatarPath: c.avatarPath,
                                  title: c.title,
                                  fallbackId: subtitleFallback,
                                  muted: c.muted,
                                  isFavoritesNotes: isFavoritesNotes,
                                  isOnline: c.isOnline,
                                  heroTag: avatarTag,
                                  frameId: c.frameId,
                                  onTap: _selectionMode
                                      ? null
                                      : openAvatarDetails,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: IosRowSeparator(
                                  // Тонкая линия iOS под строкой (04.12.2026).
                                  bottomOverhang: chatListRowPadV,
                                  show: listIndex + 1 < active.length && !gapAfterPinned,
                                  child: SizedBox(
                                  // Крупный шрифт: строка растёт вместе с
                                  // текстом (при обычном — высота портрета).
                                  height: MediaQuery.textScalerOf(context)
                                      .scale(chatListAvatarSize)
                                      .clamp(
                                        chatListAvatarSize,
                                        kChatListTelegramRows ? 120.0 : 96.0,
                                      ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          top: kChatListTelegramRows ? 1 : 3,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            // Name + emoji status share one
                                            // Expanded so the time pill stays
                                            // right-aligned as before. The emoji
                                            // is rendered as a Noto asset beside
                                            // the name (not concatenated) so it
                                            // animates and never shows the
                                            // Android tofu box. List rows stay
                                            // cheap: static first frame only.
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Flexible(
                                                    child: _FadingText(
                                                      baseTitle,
                                                      style: kChatListRowV2
                                                          ? TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  chatListColors(
                                                                    context,
                                                                  ).name,
                                                            )
                                                          : const TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                    ),
                                                  ),
                                                  if (statusEmoji
                                                      .isNotEmpty) ...[
                                                    const SizedBox(width: 5),
                                                    NotoStatusEmoji(
                                                      emoji: statusEmoji,
                                                      size: 18,
                                                      animate: true,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (c.pinnedAtMs != null &&
                                                    kChatListRowV2)
                                                  const ChatListPinGlyph()
                                                else if (c.pinnedAtMs !=
                                                    null) ...[
                                                  Icon(
                                                    AppIcons.pin,
                                                    size: 12,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant
                                                        .withValues(
                                                          alpha: 0.55,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 3),
                                                ],
                                                if (kChatListRowV2)
                                                  ChatListTime(
                                                    ms: c.lastEventAtMs,
                                                    highlight: unreadHighlight,
                                                  )
                                                else
                                                  _TimePill(
                                                    ms: c.lastEventAtMs,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      chatListSubtitleSlot(
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: chatListPreviewAlign(
                                              isTyping
                                                  ? _ChatListTypingSubtitle(
                                                      controller: controller,
                                                      convoId: c.convoId,
                                                      isRoom: c.convoId
                                                          .startsWith('group:'),
                                                    )
                                                  : _rowSubtitle(
                                                      c: c,
                                                      isRequest: isRequest,
                                                      isRoom: isRoomRow,
                                                      peerProfileId:
                                                          peerProfileId,
                                                      preview: ChatListSubtitlePreview(
                                                      key: ValueKey<String>(
                                                        'chat-subtitle-${c.convoId}',
                                                      ),
                                                      controller: controller,
                                                      convoId: c.convoId,
                                                      rowV2: kChatListRowV2,
                                                      lines:
                                                          chatListPreviewLines,
                                                      unreadCount:
                                                          c.unreadCount,
                                                      // Version by last-event
                                                      // time (NOT the global
                                                      // changeVersion, which
                                                      // bumped every tick →
                                                      // flicker) PLUS the
                                                      // per-convo preview epoch
                                                      // so an edited last
                                                      // message (same
                                                      // createdAtMs) still
                                                      // refreshes the preview.
                                                      previewVersion:
                                                          c.lastEventAtMs +
                                                          controller
                                                              .convoPreviewEpoch(
                                                                c.convoId,
                                                              ),
                                                      subtitleFallback:
                                                          subtitleFallback,
                                                    ),
                                                    ),
                                              ),
                                            ),
                                            if (missedCallCount > 0) ...[
                                              const SizedBox(width: 6),
                                              if (kChatListRowV2)
                                                ChatListMissedCallBadge(
                                                  count: missedCallCount,
                                                )
                                              else
                                                _MissedCallBadge(
                                                  count: missedCallCount,
                                                ),
                                            ],
                                            if (ListMotionController.enabled)
                                              _AnimatedUnreadBadge(
                                                count: c.unreadCount,
                                                muted: c.muted,
                                              )
                                            else if (c.unreadCount > 0) ...[
                                              const SizedBox(width: 6),
                                              kChatListRowV2
                                                  ? ChatListUnreadBadge(
                                                      count: c.unreadCount,
                                                      muted: c.muted,
                                                    )
                                                  : _UnreadBadge(
                                                      count: c.unreadCount,
                                                    ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ),
                      ),
                    );
                    // iPhone (решение владельца 17.11.2026): смахивание строки, как
                    // в «Сообщениях» iOS. Влево — «Без звука» и «Удалить», вправо —
                    // «Закрепить». На строках чатов это смахивание забирает свайп
                    // между разделами; на остальном экране он остаётся.
                    // «Серебристый»: закреплённые — на сером, без зазора
                    // после них (край серого и есть граница, как у Telegram).
                    final silverPinned = silver != null && c.pinnedAtMs != null;
                    Widget motion(Widget row) => ListMotionItem(
                      key: ValueKey<String>('chat-motion-${c.convoId}'),
                      controller: _listMotion,
                      id: c.convoId,
                      child: silverPinned
                          ? ColoredBox(
                              color: SilverChrome.pinned(silverDark),
                              child: row,
                            )
                          : gapAfterPinned
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: row,
                            )
                          : row,
                    );
                    if (!appleControlsEnabled || isRequest || _selectionMode) {
                      return motion(tile);
                    }
                    final pinned = c.pinnedAtMs != null;
                    return motion(AppleSwipeActions(
                      key: ValueKey<String>('chat-swipe-${c.convoId}'),
                      leading: [
                        AppleSwipeAction(
                          label: pinned ? l10n.unpin : l10n.pin,
                          icon: pinned
                              ? CupertinoIcons.pin_slash_fill
                              : CupertinoIcons.pin_fill,
                          color: const Color(0xFFFF9500),
                          onPressed: () => unawaited(
                            controller.setChatPinned(
                              convoId: c.convoId,
                              pinned: !pinned,
                            ),
                          ),
                        ),
                      ],
                      trailing: [
                        AppleSwipeAction(
                          label: c.muted
                              ? l10n.chatSwipeUnmute
                              : l10n.chatSwipeMute,
                          icon: c.muted
                              ? CupertinoIcons.bell_fill
                              : CupertinoIcons.bell_slash_fill,
                          color: const Color(0xFF5856D6),
                          onPressed: () => unawaited(
                            controller.setChatMuted(
                              convoId: c.convoId,
                              muted: !c.muted,
                            ),
                          ),
                        ),
                        AppleSwipeAction(
                          label: l10n.delete,
                          icon: CupertinoIcons.trash_fill,
                          color: const Color(0xFFFF3B30),
                          onPressed: () => unawaited(_confirmDeleteOneChat(c.convoId)),
                        ),
                      ],
                      child: tile,
                    ));
                  },
                ),
              );
            }

            // One formula for both platforms: the bar's own footprint plus a
            // single shared gap, so the distance above the bar is identical
            // on iOS and Android instead of two hardcoded numbers.
            final fabBottomOffset = fabBottomOffsetFor(context);
            final fabShiftX = mobileBottomNavSettingsFabShiftX(context);
            // Peer cosmetics (avatar frames / status emoji) in LIST rows obey
            // the user's animation setting; profile pages stay animated.
            return CosmeticAnimationScope(
              enabled: controller.peerCosmeticAnimEnabled,
              child: Scaffold(
              extendBodyBehindAppBar: true,
              // v2: при листании Чаты ↔ Комнаты шапка стоит на месте.
              appBar: HomeRowHeader(page: 0, child: buildAppBar()),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              // Острова v3: «Новый чат» — в «+» верхнего островка.
              floatingActionButton:
                  !_selectionMode && HomeShellScope.maybeOf(context) == null
                  ? Padding(
                      padding: EdgeInsets.only(bottom: fabBottomOffset + 4),
                      child: AnimatedFab(
                        visible: _fabVisible,
                        child: Transform.translate(
                          offset: Offset(fabShiftX, 0),
                          child: material_motion.OpenContainer<void>(
                            transitionDuration: const Duration(
                              milliseconds: 320,
                            ),
                            transitionType: material_motion
                                .ContainerTransitionType
                                .fadeThrough,
                            closedElevation: 0,
                            openElevation: 0,
                            closedColor: Colors.transparent,
                            openColor: Theme.of(context).colorScheme.surface,
                            closedShape: const CircleBorder(),
                            openBuilder: (_, __) =>
                                NewChatPickerScreen(controller: controller),
                            closedBuilder: (context, openContainer) {
                              return SecretlyGlassFabButton(
                                tooltip: l10n.newChat,
                                icon: const _ChatBubbleFabIcon(),
                                onPressed: openContainer,
                              );
                            },
                          ),
                        ),
                      ),
                    )
                  : null,
              body: PopScope(
                canPop: !_selectionMode,
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) return;
                  if (_selectionMode) {
                    // 🔴 Нажатие «забирает» только ВИДИМЫЙ раздел (разбор 22.11.2026):
                    // спрятанный слой (TickerMode выкл) снимает своё выделение, но не
                    // мешает оболочке вернуться в Чаты — иначе первое «Назад» терялось.
                    if (TickerMode.valuesOf(context).enabled) {
                      HomeBackGuard.markConsumed();
                    }
                    _clearSelection();
                  }
                },
                child: DismissKeyboardOnTap(
                  child: FutureBuilder<(CachedRoomCall?, String)>(
                    future: _roomCallBannerFuture,
                    builder: (context, roomCallSnap) {
                      final roomCall = roomCallSnap.data?.$1;
                      final roomCallTitle = roomCallSnap.data?.$2 ?? '';
                      return GestureDetector(
                        // When the Personal reveal is fully open the list is
                        // locked; this handler drives the swipe-up close
                        // directly (1:1 with the finger) so it works regardless
                        // of how many chats are in the list.
                        onVerticalDragStart: _personalOpenLocked &&
                                _personalSpring
                            // Палец ловит плашку посреди пружины.
                            ? (_) => _stopPullSnap()
                            : null,
                        onVerticalDragUpdate: _personalOpenLocked
                            ? (d) {
                                _pullChanged(() {
                                  _isClosingPull = !_personalSpring ||
                                      d.delta.dy < 0 ||
                                      _pullExtent < _pullMax;
                                  _pullExtent = _personalSpring
                                      // Вниз дальше открытой — резина iOS.
                                      ? _rubberPull(_pullExtent, d.delta.dy)
                                      : (_pullExtent + d.delta.dy)
                                            .clamp(0.0, _pullExtentMax);
                                });
                                _updatePersonalRevealEffects();
                              }
                            : null,
                        // Жест отменён — плашка не остаётся на полпути.
                        onVerticalDragCancel:
                            _personalOpenLocked && _personalSpring
                            ? () => _releasePersonal(0, damping: 1)
                            : null,
                        onVerticalDragEnd: _personalOpenLocked
                            ? (d) {
                                if (_personalSpring) {
                                  _releasePersonal(
                                    d.velocity.pixelsPerSecond.dy,
                                    damping: 1,
                                  );
                                  return;
                                }
                                if (_pullExtent > (_personalPullMax * 0.82)) {
                                  _animatePullToExtent(_pullExtentMax);
                                } else {
                                  _animatePullToExtent(0);
                                }
                              }
                            : null,
                        child: Stack(
                          children: [
                            // Telegram-style content edge fade: the list's
                            // CONTENT dissolves to transparent at the top (under
                            // the header islands) and bottom (over the nav-pill
                            // gesture area). Paints no shading itself — it only
                            // masks the list's alpha, so the SystemTopFadeLayer
                            // below and the shell's SystemBottomFadeLayer compose
                            // on top of it.
                            // «Серебристый»: плотная серая основа под шапкой —
                            // чаты проходят над ней, а полупрозрачная полоса
                            // сверху их размывает. Тон шапки — как у «Личных»
                            // и закреплённых при любой прозрачности полосы.
                            if (silver != null)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: silverBandHeight,
                                child: ColoredBox(color: silver),
                              ),
                            ContentEdgeFade(
                              // «Серебристый»: чаты не гаснут — угадываются
                              // сквозь серую полосу (kSilverBandAlpha).
                              topFadeEndPx: silver != null ? 0.0 : appBarInset,
                              bottomFadeFraction: 0.07,
                              // Folder switch = a smooth page slide (in the
                              // direction the finger moved through the tabs),
                              // like the jelly indicator gliding under the tabs.
                              // 05.12.2026: одна страница въезжает на
                              // пружине стекла («бульканье») — без второй
                              // копии списка на том же контроллере.
                              child: kSpringPageEnter
                                  ? SpringPageEnter(
                                      index: _folderIndexOf(_activeFolder),
                                      child: buildList(
                                        appBarInset: appBarInset,
                                        topGap: listTopGap,
                                        roomCall: roomCall,
                                        roomCallTitle: roomCallTitle,
                                      ),
                                    )
                                  : AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                switchInCurve: Motion.standard,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, anim) {
                                  final incoming =
                                      (child.key as ValueKey?)?.value ==
                                          _activeFolder;
                                  final dx = incoming
                                      ? _folderNavDir * 0.10
                                      : -_folderNavDir * 0.05;
                                  return FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: Offset(dx, 0),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  );
                                },
                                layoutBuilder:
                                    (currentChild, previousChildren) => Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    if (currentChild != null) currentChild,
                                  ],
                                ),
                                child: KeyedSubtree(
                                  key: ValueKey<String>(_activeFolder),
                                  child: buildList(
                                    appBarInset: appBarInset,
                                    topGap: listTopGap,
                                    roomCall: roomCall,
                                    roomCallTitle: roomCallTitle,
                                  ),
                                ),
                              ),
                            ),
                            // Soft top scrim (like the chat screen) so the list
                            // dissolves under the floating header islands.
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: SystemTopFadeLayer(
                                // «Серебристый» фон: полоса во всю шапку,
                                // вместе с полосой папок.
                                height: silver != null
                                    ? silverBandHeight
                                    : appBarInset,
                                // «Серебристый»: БЕЗ размытия — прозрачная
                                // серая полоса, чаты под ней видны чётко
                                // (владелец 06.12: «слой серого матовый —
                                // убери»).
                                blurSigma: silver != null ? 0 : 20,
                                silverBand: silver,
                              ),
                            ),
                            // Pinned under the top islands: the folder strip
                            // (fixed, never scrolls away) then the music island.
                            Positioned(
                              top: appBarInset,
                              left: 0,
                              right: 0,
                              // ONE LAYER FOR THE STACK (2026-07-20). These
                              // islands each owned a glass layer, so the screen
                              // paid one backdrop capture and one shader pass
                              // PER island, every frame — the reason a 14 Pro
                              // Max heats up. They are shapes in a single layer
                              // now, which is how Apple's compositor draws many
                              // glass surfaces at once. Quality stays premium,
                              // so the depth is unchanged; only the pass count
                              // drops. The layer sits ABOVE the list (it is the
                              // pinned overlay), so it still refracts the live
                              // scroll rather than the screen backdrop — the
                              // mistake that flattened build 336.
                              // Звонок в комнате — строкой общей пластины
                              // островков (23.11.2026), а не своей капсулой.
                              child: Builder(
                                builder: (context) {
                                  final pinnedRoomCall = roomCall == null
                                      ? null
                                      : buildRoomCallBanner(
                                          roomCall,
                                          roomCallTitle,
                                        );
                                  return liquidGlassIslandsEnabled
                                      ? SecretlyGlassGroup(
                                          grouped: true,
                                          child: lg.AdaptiveLiquidGlassLayer(
                                            settings: secretlyIslandGlass(
                                              Theme.of(context).brightness,
                                            ),
                                            quality: lg.GlassQuality.premium,
                                            child: _pinnedIslandColumn(
                                              context,
                                              controller,
                                              roomCall: pinnedRoomCall,
                                            ),
                                          ),
                                        )
                                      : _pinnedIslandColumn(
                                          context,
                                          controller,
                                          roomCall: pinnedRoomCall,
                                        );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ));
          },
        );
      },
    );
  }
}

/// Вторая строка чата — общая для трёх списков ([ChatListRowSubtitle]).
Widget _rowSubtitle({
  required Conversation c,
  required bool isRequest,
  required bool isRoom,
  required String peerProfileId,
  required Widget preview,
}) {
  return ChatListRowSubtitle(
    draftKey: (isRoom || isRequest) ? c.convoId : (c.peerProfileId ?? c.convoId),
    peerProfileId: (isRoom || isRequest) ? null : peerProfileId,
    showDraft: !isRequest,
    preview: preview,
  );
}

/// «Личные» строкой — вариант 4b макета (05.12.2026), см. [kPersonalRow4b].
/// [reveal] — доля хода 0…1, [push] — оттяжка дальше открытой (резина,
/// толкает список вниз; строка стоит, аватар чуть подрастает).
class _PersonalRow4b extends StatelessWidget {
  const _PersonalRow4b({
    required this.reveal,
    required this.push,
    this.liquidDrop = 0,
    required this.background,
    required this.title,
    required this.protectionEnabled,
    required this.locked,
    required this.menuTooltip,
    required this.onTap,
    required this.onMenuTap,
  });

  final double reveal;
  final double push;

  /// Капля цвета: 0 — разлита по строке, 1 — в кружке; больше 1 — перелёт
  /// пружины, кружок раздувается («плюх»). См. [kPersonalRowLiquid].
  final double liquidDrop;

  /// «Серебристый» фон: строка на сером, как закреплённые. `null` — без
  /// подложки.
  final Color? background;
  final String title;
  final bool protectionEnabled;
  final bool locked;
  final String menuTooltip;
  final VoidCallback onTap;

  /// Нажали настройки — прямоугольник значка на экране (меню выпадает у него).
  final ValueChanged<Rect> onMenuTap;

  static double _seg(double v, double a, double b) =>
      ((v - a) / (b - a)).clamp(0.0, 1.0);
  static double _eo(double t) => 1 - math.pow(1 - t, 3).toDouble();

  @override
  Widget build(BuildContext context) {
    final c = reveal.clamp(0.0, 1.0);
    final dark = Theme.of(context).brightness == Brightness.dark;
    const h = kPersonalRowHeight;
    // Оттяжка в единицах макета (до 0,6): аватар подрастает на 12 % от неё.
    final over = (push / 90).clamp(0.0, 1.0) * 0.6;
    final avatarScale = 0.7 + 0.3 * _eo(_seg(c, 0.3, 1)) + over * 0.12;
    final lockDy = -3 * (1 - _seg(c, 0.85, 1));
    final ink = dark ? const Color(0xFFF2F3F5) : const Color(0xFF14161A);
    final separator = dark ? const Color(0xA6545458) : const Color(0x4A3C3C43);
    final gear = dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
    final avatarSide = kChatListTelegramRows ? chatListAvatarSize : 48.0;
    // Цвет капли — основной цвет темы всегда: `secondary` во многих темах
    // серо-голубой, и без защиты кружок оставался серым (проверка 942).
    final accent = Theme.of(context).colorScheme.primary;
    // Кружок окрашивается, когда в него падает капля.
    final fill = kPersonalRowLiquid
        ? Curves.easeOutCubic.transform(
            ((liquidDrop - 0.62) / 0.38).clamp(0.0, 1.0),
          )
        : 0.0;
    final greyTop = dark ? const Color(0xFF48484A) : const Color(0xFFC7C7CC);
    final greyBottom = dark ? const Color(0xFF2C2C2E) : const Color(0xFFAEAEB2);
    // «Плюх»: перелёт пружины капли раздувает кружок.
    final splash = kPersonalRowLiquid
        ? math.max(0.0, liquidDrop - 1) * 1.6
        : 0.0;
    final avatar = Container(
      width: avatarSide,
      height: avatarSide,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(greyTop, accent.withValues(alpha: 0.94), fill)!,
            Color.lerp(greyBottom, accent.withValues(alpha: 0.74), fill)!,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Transform.translate(
        offset: Offset(0, lockDy),
        child: Icon(
          AdaptiveIcons.lock_rounded,
          size: kChatListTelegramRows ? 24 : 20,
          color: Colors.white,
        ),
      ),
    );
    final row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: c >= 0.999 ? onTap : null,
        child: SizedBox(
          height: h,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Transform.scale(scale: avatarScale + splash, child: avatar),
              const SizedBox(width: 12),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: separator, width: 0.5),
                    ),
                  ),
                  child: SizedBox(
                    height: h,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.16,
                              color: ink,
                            ),
                          ),
                        ),
                        Builder(
                          builder: (btx) => Semantics(
                            button: true,
                            label: menuTooltip,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                final box =
                                    btx.findRenderObject() as RenderBox?;
                                if (box == null || !box.hasSize) return;
                                onMenuTap(
                                  box.localToGlobal(Offset.zero) & box.size,
                                );
                              },
                              child: SizedBox(
                                width: 52,
                                height: h,
                                child: Icon(
                                  AdaptiveIcons.settings_outlined,
                                  size: 22,
                                  color: gear,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    Widget body = SizedBox(
      height: h * c + push,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              // Выходит с половинной скоростью из-под списка.
              top: -h / 2 * (1 - c),
              height: h,
              child: Opacity(
                opacity: _seg(c, 0.05, 0.5),
                child: kPersonalRowLiquid
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          _PersonalRowLiquid(
                            reveal: c,
                            drop: liquidDrop,
                            // Кружок масштабируется вокруг своего центра.
                            circleCenterX: 16 + avatarSide / 2,
                            circleSide: avatarSide * (avatarScale + splash),
                            accent: accent,
                            dark: dark,
                          ),
                          row,
                        ],
                      )
                    : row,
              ),
            ),
          ],
        ),
      ),
    );
    final bg = background;
    if (bg != null) body = ColoredBox(color: bg, child: body);
    return body;
  }
}

/// Слой «Жидкости» строки «Личных»: до открытия — налив сверху с волной по
/// низу (волна катится за пальцем), после — капля стягивается в кружок и
/// растворяется в нём. В покое (капля упала или строка закрыта) — ничего.
class _PersonalRowLiquid extends StatelessWidget {
  const _PersonalRowLiquid({
    required this.reveal,
    required this.drop,
    required this.circleCenterX,
    required this.circleSide,
    required this.accent,
    required this.dark,
  });

  final double reveal;
  final double drop;
  final double circleCenterX;
  final double circleSide;
  final Color accent;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fade = 1 - ((drop - 0.8) / 0.2).clamp(0.0, 1.0);
    if (fade <= 0.001 || reveal <= 0.001) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final height = box.maxHeight;
        final pour = Curves.easeOutCubic.transform(reveal.clamp(0.0, 1.0));
        final gather = Curves.easeInOutCubic.transform(drop.clamp(0.0, 1.0));
        final side = circleSide;
        final circleTop = (height - side) / 2;
        final left = lerpDouble(0, circleCenterX - side / 2, gather)!;
        final top = lerpDouble(0, circleTop, gather)!;
        final w = lerpDouble(width, side, gather)!;
        final h = lerpDouble(height * pour, side, gather)!;
        final radius = lerpDouble(0, side / 2, gather)!;
        // Волна сильнее в начале налива, гаснет к открытой и в капле.
        final amplitude =
            7 * (1 - reveal) * (1 - gather) + 1.5 * (1 - gather);
        final alpha = dark ? 0.66 : 0.56;
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: w,
              height: h,
              child: IgnorePointer(
                child: ClipPath(
                  clipper: _LiquidPourClipper(
                    radius: radius,
                    amplitude: amplitude,
                    phase: reveal * math.pi * 3,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(alpha: alpha * fade),
                          accent.withValues(alpha: alpha * 0.86 * fade),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PersonalGlassEntryCard extends StatelessWidget {
  const _PersonalGlassEntryCard({
    required this.title,
    required this.subtitle,
    required this.menuTooltip,
    required this.protectionEnabled,
    required this.locked,
    required this.revealProgress,
    required this.postOpenCollapseProgress,
    required this.isClosing,
    this.liquid = false,
    this.liquidDrop = 0,
    this.liquidWobble = 0,
    required this.onTap,
    required this.onMenuTap,
  });

  /// iPhone, «Жидкость»: цвет наливается сверху волной за пальцем, при
  /// открытии собирается в каплю и падает в значок ([liquidDrop] 0 → 1 с
  /// перелётом), при оттягивании значок качается, как желе ([liquidWobble]).
  final bool liquid;
  final double liquidDrop;
  final double liquidWobble;

  final String title;
  final String subtitle;
  final String menuTooltip;
  final bool protectionEnabled;
  final bool locked;
  final double revealProgress;
  final double postOpenCollapseProgress;
  final bool isClosing;
  final VoidCallback onTap;
  final VoidCallback onMenuTap;

  /// Значок-желе: при оттягивании сплющивается поперёк растяжения плашки
  /// (плашка тянет его вниз — он компенсирует), при падении капли —
  /// «плюх» (перелёт пружины капли раздувает значок).
  Widget _jelly(Widget icon) {
    if (!liquid) return icon;
    final w = liquidWobble.clamp(0.0, 1.0);
    final splash = math.max(0.0, liquidDrop - 1) * 1.6;
    final sx = 1 + 0.10 * w + splash;
    final sy = 1 - 0.16 * w + splash;
    if ((sx - 1).abs() < 0.001 && (sy - 1).abs() < 0.001) return icon;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(sx, sy, 1),
      child: icon,
    );
  }

  /// Слой жидкости: до открытия — налив сверху с волной по низу (волна
  /// катится за пальцем), после — капля стягивается в значок.
  Widget _liquidLayer({
    required double width,
    required double cardHeight,
    required double iconSize,
    required double iconLeft,
    required double reveal,
    required Color accent,
    required bool isDark,
  }) {
    final drop = liquidDrop.clamp(0.0, 1.0);
    // Растворяется в значке в самом конце падения.
    final fade = 1 - ((liquidDrop - 0.8) / 0.2).clamp(0.0, 1.0);
    if (fade <= 0.001) return const SizedBox.shrink();
    final pour = Curves.easeOutCubic.transform(reveal);
    final gather = Curves.easeInOutCubic.transform(drop);
    final iconTop = (cardHeight - iconSize) / 2;
    final fullHeight = cardHeight * pour;
    final left = lerpDouble(0, iconLeft, gather)!;
    final top = lerpDouble(0, iconTop, gather)!;
    final w = lerpDouble(width, iconSize, gather)!;
    final h = lerpDouble(fullHeight, iconSize, gather)!;
    final radius = lerpDouble(26, iconSize / 2, gather)!;
    // Волна: сильнее в начале налива, гаснет к открытой и в капле.
    final amplitude = 7 * (1 - reveal) * (1 - gather) + 1.5 * (1 - gather);
    final alpha = isDark ? 0.66 : 0.56;
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: IgnorePointer(
        child: ClipPath(
          clipper: _LiquidPourClipper(
            radius: radius,
            amplitude: amplitude,
            phase: reveal * math.pi * 3,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: alpha * fade),
                  accent.withValues(alpha: alpha * 0.86 * fade),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dragProgress = revealProgress.clamp(0.0, 1.0);
    final fillProgress = liquid
        // Значок окрашивается, когда в него падает капля.
        ? Curves.easeOutCubic.transform(
            ((liquidDrop - 0.62) / 0.38).clamp(0.0, 1.0),
          )
        : Curves.easeOutCubic.transform(dragProgress);
    final postOpenProgress = Curves.easeOutCubic.transform(
      postOpenCollapseProgress.clamp(0.0, 1.0),
    );
    final closingCollapseProgress = Curves.easeOutCubic.transform(
      ((dragProgress - 0.24) / 0.76).clamp(0.0, 1.0),
    );
    final colorCollapseProgress = isClosing
        ? closingCollapseProgress
        : postOpenProgress;
    final borderRadius = BorderRadius.circular(26);
    final accentColor = protectionEnabled ? cs.primary : cs.secondary;
    final glassTint = accentColor.withValues(alpha: isDark ? 0.035 : 0.028);
    final iconSurfaceTop = Color.lerp(
      Colors.white.withValues(alpha: isDark ? 0.10 : 0.22),
      accentColor.withValues(alpha: isDark ? 0.94 : 0.84),
      fillProgress,
    )!;
    final iconSurfaceBottom = Color.lerp(
      accentColor.withValues(alpha: isDark ? 0.12 : 0.12),
      accentColor.withValues(alpha: isDark ? 0.74 : 0.66),
      fillProgress,
    )!;
    final cardGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(
          glassTint,
          // Светлая тема — почти белая карточка, как группы настроек
          // (0,14/0,07 белого над #F2F2F7 давали серую «плиту»).
          Colors.white.withValues(alpha: isDark ? 0.045 : 0.92),
        ),
        Color.alphaBlend(
          accentColor.withValues(alpha: isDark ? 0.015 : 0.018),
          Colors.white.withValues(alpha: isDark ? 0.018 : 0.86),
        ),
      ],
    );
    final borderGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: isDark ? 0.16 : 0.26),
        accentColor.withValues(alpha: isDark ? 0.05 : 0.08),
        Colors.white.withValues(alpha: isDark ? 0.07 : 0.11),
      ],
    );
    final menuSurface = isDark
        ? Colors.white.withValues(alpha: 0.045)
        : Colors.black.withValues(alpha: 0.05);
    final titleColor = isDark ? Colors.white : cs.onSurface;
    final subtitleColor = isDark
        ? Colors.white.withValues(alpha: 0.70)
        : cs.onSurfaceVariant.withValues(alpha: 0.86);
    final titleLockColor = accentColor.withValues(alpha: isDark ? 0.88 : 0.76);

    return GlassContainer(
      // Never pass width: double.infinity — glass_kit's frosted layer calls
      // width.toInt(), and double.infinity.toInt() throws ("Unsupported
      // operation: Infinity or NaN toInt"), which crashed the entire chats list
      // render. Omitting width lets glass_kit honor the bounded ListView
      // cross-axis constraint (still full width) without throwing.
      height: 88,
      blur: 22,
      borderWidth: 0.9,
      elevation: isDark ? 1.4 : 2.6,
      // iPhone: без текстуры «матового» шума glass_kit — растянутая
      // резиной плашка показывала крупное зерно.
      isFrostedGlass: !liquid,
      frostedOpacity: isDark ? 0.075 : 0.04,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.12 : 0.05),
      borderRadius: borderRadius,
      gradient: cardGradient,
      borderGradient: borderGradient,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const cardHeight = 88.0;
            const iconSize = 42.0;
            const iconLeft = 14.0;
            final overlayLeft = lerpDouble(0, iconLeft, colorCollapseProgress)!;
            final overlayTop = lerpDouble(
              0,
              (cardHeight - iconSize) / 2,
              colorCollapseProgress,
            )!;
            final overlayWidth = lerpDouble(
              constraints.maxWidth,
              iconSize,
              colorCollapseProgress,
            )!;
            final overlayHeight = lerpDouble(
              cardHeight,
              iconSize,
              colorCollapseProgress,
            )!;
            final overlayRadius = lerpDouble(
              28,
              iconSize / 2,
              colorCollapseProgress,
            )!;
            final overlayStrength = isClosing
                ? Curves.easeOutQuad.transform(dragProgress)
                : Curves.easeOutCubic.transform(
                    (dragProgress * 1.06).clamp(0.0, 1.0),
                  );
            final overlayTopColor = accentColor.withValues(
              alpha: isDark
                  ? lerpDouble(0.10, 0.68, overlayStrength)!
                  : lerpDouble(0.09, 0.58, overlayStrength)!,
            );
            final overlayBottomColor = accentColor.withValues(
              alpha: isDark
                  ? lerpDouble(0.08, 0.60, overlayStrength)!
                  : lerpDouble(0.07, 0.54, overlayStrength)!,
            );
            final iconBorderColor = Color.lerp(
              Colors.white.withValues(alpha: isDark ? 0.12 : 0.22),
              accentColor.withValues(alpha: isDark ? 0.34 : 0.24),
              fillProgress,
            )!;

            return Stack(
              fit: StackFit.expand,
              children: [
                if (liquid)
                  _liquidLayer(
                    width: constraints.maxWidth,
                    cardHeight: cardHeight,
                    iconSize: iconSize,
                    iconLeft: iconLeft,
                    reveal: dragProgress,
                    accent: accentColor,
                    isDark: isDark,
                  )
                else
                Positioned(
                  left: overlayLeft,
                  top: overlayTop,
                  width: overlayWidth,
                  height: overlayHeight,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(overlayRadius),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [overlayTopColor, overlayBottomColor],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: borderRadius,
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                        child: Row(
                          children: [
                            _jelly(
                              Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [iconSurfaceTop, iconSurfaceBottom],
                                ),
                                border: Border.all(color: iconBorderColor),
                              ),
                              child: Icon(
                                AppIcons.archive,
                                color: isDark ? Colors.white : cs.onPrimary,
                                size: 20,
                              ),
                            ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.1,
                                                color: titleColor,
                                              ),
                                        ),
                                      ),
                                      if (protectionEnabled) ...[
                                        const SizedBox(width: 6),
                                        Icon(
                                          AdaptiveIcons.lock_rounded,
                                          size: 16,
                                          color: titleLockColor,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: subtitleColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: menuSurface,
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: isDark ? 0.09 : 0.16,
                                  ),
                                ),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: onMenuTap,
                                  child: Tooltip(
                                    message: menuTooltip,
                                    child: Center(
                                      child: Icon(
                                        AppIcons.more,
                                        size: 16,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChatListSubtitlePreview extends StatefulWidget {
  const _ChatListSubtitlePreview({
    required this.controller,
    required this.convoId,
    required this.previewVersion,
    required this.subtitleFallback,
  });

  final AppController controller;
  final String convoId;
  final int previewVersion;
  final String subtitleFallback;

  @override
  State<_ChatListSubtitlePreview> createState() =>
      _ChatListSubtitlePreviewState();
}

class _ChatListSubtitlePreviewState extends State<_ChatListSubtitlePreview> {
  static const int _previewCacheMaxEntries = 160;
  static final Map<String, ChatListPreview> _previewCache =
      <String, ChatListPreview>{};
  ChatListPreview? _preview;
  Future<ChatListPreview>? _future;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _preview = _previewCache[widget.convoId];
    _future = _loadFor(widget.convoId);
  }

  @override
  void didUpdateWidget(covariant _ChatListSubtitlePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.convoId != widget.convoId ||
        oldWidget.previewVersion != widget.previewVersion) {
      _preview = _previewCache[widget.convoId];
      _future = _loadFor(widget.convoId);
      setState(() {});
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<ChatListPreview> _loadFor(String convoId) async {
    final requestSeq = ++_loadSeq;
    final preview = await widget.controller.lastMessagePreviewRich(convoId);
    if (!_previewCache.containsKey(convoId) &&
        _previewCache.length >= _previewCacheMaxEntries) {
      _previewCache.remove(_previewCache.keys.first);
    }
    _previewCache[convoId] = preview;
    if (!mounted) return preview;
    if (requestSeq != _loadSeq) return preview;
    if (convoId != widget.convoId) return preview;
    setState(() {
      _preview = preview;
    });
    return preview;
  }

  String _formatLabel(BuildContext context, ChatListPreview preview) {
    switch (preview.kind) {
      case ChatListPreviewKind.photo:
        return wave1Text(context, ru: 'Фотография', en: 'Photo');
      case ChatListPreviewKind.music:
        return wave1Text(context, ru: 'Музыка', en: 'Music');
      case ChatListPreviewKind.voice:
        return wave1Text(
          context,
          ru: 'Голосовое сообщение',
          en: 'Voice message',
          uk: 'Голосове повідомлення',
          es: 'Mensaje de voz',
          pt: 'Mensagem de voz',
          ptBr: 'Mensagem de voz',
          fr: 'Message vocal',
          de: 'Sprachnachricht',
        );
      case ChatListPreviewKind.file:
        return wave1Text(context, ru: 'Файл', en: 'File');
      case ChatListPreviewKind.link:
        return wave1Text(context, ru: 'Ссылка', en: 'Link');
      case ChatListPreviewKind.text:
        return (preview.text ?? '').trim();
      case ChatListPreviewKind.empty:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChatListPreview>(
      future: _future,
      initialData: _preview,
      builder: (context, snap) {
        final preview = snap.data;
        if (preview == null || preview.kind == ChatListPreviewKind.empty) {
          return Text(
            widget.subtitleFallback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          );
        }

        final label = _formatLabel(context, preview);

        // Build optional sender-name prefix for rooms.
        final sn = (preview.senderName ?? '').trim();
        final isRoom = widget.convoId.startsWith('group:');
        Widget? senderPrefix;
        if (isRoom && sn.isNotEmpty) {
          final nickColor = AvatarInitials.nicknameColor(
            seed: preview.senderDeviceId ?? sn,
          );
          senderPrefix = Text(
            '$sn: ',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: nickColor,
              fontWeight: FontWeight.w600,
            ),
          );
        }

        if (preview.kind == ChatListPreviewKind.text) {
          final s = label.isNotEmpty ? label : widget.subtitleFallback;
          final greyStyle = TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          );
          if (senderPrefix != null) {
            return Row(
              children: [
                senderPrefix,
                Expanded(
                  child: Text(
                    s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: greyStyle,
                  ),
                ),
              ],
            );
          }
          return Text(
            s,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: greyStyle,
          );
        }

        Widget leading;
        if (preview.kind == ChatListPreviewKind.photo &&
            preview.imageBlobIds.isNotEmpty) {
          leading = Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _PhotoFanMiniPreview(
              controller: widget.controller,
              blobIds: preview.imageBlobIds,
            ),
          );
        } else {
          final icon = switch (preview.kind) {
            ChatListPreviewKind.music => AppIcons.musicNote,
            ChatListPreviewKind.voice => AppIcons.mic,
            ChatListPreviewKind.file => AppIcons.fileOutline,
            ChatListPreviewKind.link => AppIcons.attach,
            _ => AppIcons.attach,
          };
          leading = Icon(icon, size: 16);
        }

        final s = label.isNotEmpty ? label : widget.subtitleFallback;
        final accentColor = Theme.of(context).colorScheme.primary;
        return Row(
          children: [
            if (senderPrefix != null) senderPrefix,
            IconTheme(
              data: IconThemeData(color: accentColor, size: 16),
              child: leading,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                s,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DefaultTextStyle.of(
                  context,
                ).style.copyWith(color: accentColor),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PhotoFanMiniPreview extends StatelessWidget {
  const _PhotoFanMiniPreview({required this.controller, required this.blobIds});

  final AppController controller;
  final List<String> blobIds;

  @override
  Widget build(BuildContext context) {
    final unique = blobIds
        .where((b) => b.trim().isNotEmpty)
        .toSet()
        .toList(growable: false);
    final ids = unique.take(3).toList(growable: false);
    if (ids.isEmpty) {
      return const Icon(AppIcons.photo, size: 16);
    }

    return SizedBox(
      width: 32,
      height: 22,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < ids.length; i++)
            Positioned(
              left: (ids.length - 1 - i) * 6.0,
              top: (ids.length - 1 - i) * 1.2,
              child: _PhotoMiniTile(
                controller: controller,
                blobId: ids[i],
                tiltRadians: (i - (ids.length - 1) / 2) * 0.12,
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoMiniTile extends StatefulWidget {
  const _PhotoMiniTile({
    required this.controller,
    required this.blobId,
    required this.tiltRadians,
  });

  final AppController controller;
  final String blobId;
  final double tiltRadians;

  @override
  State<_PhotoMiniTile> createState() => _PhotoMiniTileState();
}

class _PhotoMiniTileState extends State<_PhotoMiniTile> {
  static const int _fileCacheMaxEntries = 120;
  static final Map<String, File?> _fileCache = <String, File?>{};
  File? _file;
  Future<File?>? _future;

  @override
  void initState() {
    super.initState();
    _file = _fileCache[widget.blobId];
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant _PhotoMiniTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blobId != widget.blobId) {
      _file = _fileCache[widget.blobId];
      _future = _load();
    }
  }

  Future<File?> _load() async {
    final f = await widget.controller.cachedAttachmentFileByBlobId(
      widget.blobId,
    );
    if (!_fileCache.containsKey(widget.blobId) &&
        _fileCache.length >= _fileCacheMaxEntries) {
      _fileCache.remove(_fileCache.keys.first);
    }
    _fileCache[widget.blobId] = f;
    if (mounted) {
      setState(() {
        _file = f;
      });
    }
    return f;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Transform.rotate(
      angle: widget.tiltRadians,
      child: ClipOval(
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.65),
              width: 1,
            ),
          ),
          child: FutureBuilder<File?>(
            future: _future,
            initialData: _file,
            builder: (context, snap) {
              final file = snap.data;
              if (file == null || !file.existsSync()) {
                return Icon(
                  AppIcons.photo,
                  size: 12,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.82),
                );
              }
              // Decode to the 18×18 box (px = logical × DPR) — these tiny
              // avatars never need full-res source bytes in memory.
              final cacheDim = (18 * MediaQuery.devicePixelRatioOf(context))
                  .round();
              return Image.file(
                file,
                fit: BoxFit.cover,
                cacheWidth: cacheDim,
                cacheHeight: cacheDim,
                errorBuilder: (_, _, _) => const BrokenMediaBox(iconSize: 14),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChatLeading extends StatelessWidget {
  const _ChatLeading({
    required this.selectionMode,
    required this.selected,
    required this.avatarPath,
    required this.title,
    required this.fallbackId,
    required this.muted,
    this.isFavoritesNotes = false,
    this.isOnline = false,
    this.heroTag,
    this.onTap,
    this.frameId,
  });

  final bool selectionMode;
  final bool selected;
  final String? avatarPath;
  final String title;
  final String fallbackId;
  final bool muted;
  final bool isFavoritesNotes;
  final bool isOnline;
  final String? heroTag;
  final VoidCallback? onTap;

  /// Peer's premium animated frame id (cosmetic). Null → plain avatar.
  final String? frameId;

  @override
  Widget build(BuildContext context) {
    final p = avatarPath;
    final hasAvatar = p != null && p.isNotEmpty && FileExistsCache.exists(p);

    Widget base;
    if (isFavoritesNotes) {
      base = CircleAvatar(
        radius: chatListAvatarSize / 2,
        backgroundColor: const Color(0xFF0D5F38),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SvgPicture.asset(
            _ChatsScreenState._noteIconAssetPath,
            fit: BoxFit.contain,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      );
    } else {
      final seed = fallbackId.isNotEmpty ? fallbackId : title;
      // 🔴 СПИСОК — БЕЗ ДВИЖЕНИЯ, НО С ПЕРСОНАЖЕМ. Решение владельца
      // 23.09.2026. Живая рамка смотрит на `TickerMode`: выключенный здесь,
      // он оставляет неподвижную позу и не заводит тикера вовсе. Двадцать
      // рядов по 0.3 мс на кадр — это половина бюджета кадра на слабом
      // Android, и ровно ради этого в проекте живёт атлас испечённых рамок.
      base = TickerMode(
        enabled: false,
        child: FramedAvatar(
        size: chatListAvatarSize,
        frameId: frameId,
        avatarPath: hasAvatar ? p : null,
        fallbackSeed: seed,
        fallbackName: title,
        fallbackId: fallbackId,
      ),
      );
    }

    // Wrap with Hero for shared-element transition («мост аватара»: свой
    // полёт с той же картинкой, что в строке).
    if (heroTag != null) {
      base = AvatarBridgeHero(
        tag: heroTag!,
        side: AvatarBridgeSide.source,
        spec: AvatarBridgeSpec.framed(
          context,
          size: chatListAvatarSize,
          path: hasAvatar ? p : null,
          frameId: frameId,
          seed: fallbackId.isNotEmpty ? fallbackId : title,
          name: title,
          fallbackId: fallbackId,
          favoritesAsset: isFavoritesNotes
              ? _ChatsScreenState._noteIconAssetPath
              : null,
        ),
        child: base,
      );
    }

    // Bottom-right indicator: muted or online dot.
    Widget? bottomRight;
    if (muted) {
      bottomRight = DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
        ),
        child: const Padding(
          padding: EdgeInsets.all(2),
          child: Icon(AppIcons.bellOffSolid, size: 14),
        ),
      );
    } else if (isOnline && kChatListRowV2) {
      // Макет 3b: точка 13, кольцо фона 2,5.
      bottomRight = Container(
        width: 18,
        height: 18,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: chatListColors(context).online,
            shape: BoxShape.circle,
          ),
        ),
      );
    } else if (isOnline) {
      bottomRight = DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
        ),
        child: const Padding(padding: EdgeInsets.all(2), child: _OnlineDot()),
      );
    }

    // Typing is no longer an avatar badge — the chat-list row subtitle shows a
    // "Пишет" line instead. Only muted / online indicators decorate the avatar.
    final Widget avatar = bottomRight == null
        ? base
        : Stack(
            clipBehavior: Clip.none,
            children: [
              base,
              Positioned(right: -2, bottom: -2, child: bottomRight),
            ],
          );

    // Selection mode shows the checkmark BESIDE (to the left of) the photo —
    // the avatar is never hidden. AnimatedSize springs the row width as the
    // checkmark grows in / out so entering selection feels like a soft bubble
    // rather than a hard cut.
    return AnimatedSize(
      // 🔴 НЕ РЕЗАТЬ. По умолчанию `AnimatedSize` обрезает по своим границам,
      // и холст живой рамки — он почти вдвое шире портрета — терял уши, хвост
      // и ноутбук: работа делалась, а на экране оставалось одно кольцо.
      clipBehavior: Clip.none,
      duration: const Duration(milliseconds: 240),
      curve: Motion.pop,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: selectionMode
                ? Padding(
                    key: ValueKey<bool>(selected),
                    padding: const EdgeInsets.only(right: 10),
                    child: Icon(
                      selected
                          ? AdaptiveIcons.check_circle_rounded
                          : AdaptiveIcons.radio_button_unchecked,
                      size: 24,
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.6),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          GestureDetector(onTap: onTap, child: avatar),
        ],
      ),
    );
  }
}

/// Single-line text that fades out at the right edge on overflow instead of
/// showing an ellipsis. The shader only modulates alpha (`BlendMode.dstIn`) so
/// the child keeps its own (inherited) color. Mirrors the header name fade in
/// chat_screen.dart for visual consistency.
class _FadingText extends StatelessWidget {
  const _FadingText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
      style: style,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Only fade the trailing edge when the name genuinely doesn't fit the
        // available width. Previously the fade was applied unconditionally, so
        // the last characters of a SHORT name looked like they "disappeared"
        // right before the emoji status. Measure the natural text width and
        // fall back to a plain, fully-visible name when it fits.
        final maxWidth = constraints.maxWidth;
        if (maxWidth.isFinite) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            maxLines: 1,
            textDirection: Directionality.of(context),
          )..layout();
          // +0.5 guards against sub-pixel rounding falsely flagging overflow.
          if (painter.width <= maxWidth + 0.5) {
            return textWidget;
          }
        }
        // kPerfCheapFades: тот же спад прозрачности краской букв, без слоя
        // (маска — отдельный проход видеочипа на каждое длинное имя). Цветные
        // эмодзи краску не берут — с ними по-старому, маской.
        final color = DefaultTextStyle.of(context).style.merge(style).color;
        if (perfCheapFades &&
            maxWidth.isFinite &&
            color != null &&
            !text.runes.any((r) => r >= 0x2000)) {
          final shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [color, color, color.withValues(alpha: 0)],
            stops: const [0.0, 0.86, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, maxWidth, 1));
          return Text(
            text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: DefaultTextStyle.of(context).style
                .merge(style)
                .copyWith(foreground: Paint()..shader = shader),
          );
        }
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0.0, 0.86, 1.0],
          ).createShader(rect),
          child: textWidget,
        );
      },
    );
  }
}

/// Chat-list row subtitle shown while the peer (1:1) or a room member is
/// typing: animated [TypingDots] + an accent label ("Пишет", or "name + Пишет"
/// for rooms). Replaces the normal last-message preview for that row.
class _ChatListTypingSubtitle extends StatelessWidget {
  const _ChatListTypingSubtitle({
    required this.controller,
    required this.convoId,
    required this.isRoom,
  });

  final AppController controller;
  final String convoId;
  final bool isRoom;

  @override
  Widget build(BuildContext context) {
    final accent = kChatListRowV2
        ? chatListColors(context).accent
        : Theme.of(context).colorScheme.primary;
    final typingWord = wave1Text(
      context,
      ru: 'Пишет',
      en: 'typing',
      uk: 'Друкує',
      es: 'Escribiendo',
      pt: 'Digitando',
      fr: 'En train d’écrire',
      de: 'Schreibt',
    );
    return Row(
      children: [
        TypingDots(color: accent),
        const SizedBox(width: 6),
        Expanded(
          child: FutureBuilder<String?>(
            future: isRoom
                ? controller.conversationTypingDisplayName(convoId)
                : Future<String?>.value(null),
            // Имя — сразу, если уже известно (не «Пишет» → «Имя Пишет»).
            initialData: isRoom
                ? controller.conversationTypingDisplayNameCached(convoId)
                : null,
            builder: (context, snap) {
              final name = (snap.data ?? '').trim();
              final label = (isRoom && name.isNotEmpty)
                  ? '$name $typingWord'
                  : typingWord;
              return Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: kChatListRowV2 ? 14.5 : 14,
                  color: accent,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A small green circle indicating the peer is currently online.
class _OnlineDot extends StatelessWidget {
  const _OnlineDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: const Color(0xFF4CAF50),
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 1.5,
        ),
      ),
    );
  }
}

/// М3: бейдж непрочитанных как в Telegram — появляется масштабом от 0,1 за
/// 0,4 с (место под него раздвигается плавно), исчезает за 0,25 с, новое
/// число въезжает снизу. Первое появление строки (прокрутка, запуск) —
/// без анимации: бейдж просто есть.
class _AnimatedUnreadBadge extends StatefulWidget {
  const _AnimatedUnreadBadge({required this.count, this.muted = false});

  final int count;
  final bool muted;

  @override
  State<_AnimatedUnreadBadge> createState() => _AnimatedUnreadBadgeState();
}

class _AnimatedUnreadBadgeState extends State<_AnimatedUnreadBadge>
    with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: MotionDurations.list,
    reverseDuration: const Duration(milliseconds: 250),
    value: widget.count > 0 ? 1 : 0,
  );
  // Движение v2: число сменилось — бейдж «пульсирует» до 1,2 и обратно
  // (Telegram iOS: 0,12 с туда и 0,12 с обратно).
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );
  late int _shown = widget.count;

  @override
  void didUpdateWidget(_AnimatedUnreadBadge old) {
    super.didUpdateWidget(old);
    if (widget.count > 0) _shown = widget.count;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (old.count == 0 && widget.count > 0) {
      reduced ? _c.value = 1 : _c.forward(from: 0);
    } else if (old.count > 0 && widget.count == 0) {
      reduced ? _c.value = 0 : _c.reverse();
    } else if (old.count > 0 &&
        widget.count > old.count &&
        motionV2Active &&
        !reduced) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_c, _pulse]),
      builder: (context, _) {
        final t = _c.value;
        if (t == 0) return const SizedBox.shrink();
        final k = Motion.standard.transform(t);
        final pulse = _pulse.isAnimating
            ? 1 + 0.2 * math.sin(math.pi * _pulse.value)
            : 1.0;
        return ClipRect(
          // Бейдж на месте — не обрезать «пульс» по краям.
          clipBehavior: t >= 1 ? Clip.none : Clip.hardEdge,
          child: Align(
            alignment: Alignment.centerRight,
            widthFactor: k,
            child: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Opacity(
                opacity: (t / 0.625).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: (0.1 + 0.9 * k) * pulse,
                  child: AnimatedSwitcher(
                    duration: MotionDurations.quick,
                    switchInCurve: Motion.standard,
                    switchOutCurve: Curves.easeIn,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.center,
                      children: [...previous, ?current],
                    ),
                    transitionBuilder: (child, anim) {
                      final incoming = child.key == ValueKey<int>(_shown);
                      return ClipRect(
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(0, incoming ? 0.6 : -0.6),
                            end: Offset.zero,
                          ).animate(anim),
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                      );
                    },
                    child: kChatListRowV2
                        ? ChatListUnreadBadge(
                            key: ValueKey<int>(_shown),
                            count: _shown,
                            muted: widget.muted,
                          )
                        : _UnreadBadge(
                            key: ValueKey<int>(_shown),
                            count: _shown,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Rounded pill badge showing unread message count.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = count > 99 ? '99+' : count.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Gray pill placeholder showing message timestamp.
class _TimePill extends StatelessWidget {
  const _TimePill({required this.ms});

  final int ms;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // iPhone: время — просто текст цвета `secondaryLabel`, как в списках
    // iOS/Telegram. Серая «таблетка» с текстом 38 % (≈ 2,2 : 1) читалась
    // плохо в светлой теме.
    if (appleGlassPanelsEnabled) {
      return Text(
        _formatTime(ms),
        style: TextStyle(
          color: AppleGlass.secondaryLabel(isDark),
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.2,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.09)
            : Colors.black.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _formatTime(ms),
        style: TextStyle(
          color: isDark
              ? Colors.white.withValues(alpha: 0.6)
              : Colors.black.withValues(alpha: 0.6),
          fontSize: 11,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
    );
  }
}

class _MissedCallBadge extends StatelessWidget {
  const _MissedCallBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = count > 99 ? '99+' : count.toString();
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.error,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.surface, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: cs.onError,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

String _formatTime(int ms) {
  final dt = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
}

/// PART 1 — horizontal custom-folder strip above the Chats list. Minimalist:
/// neutral frosted pills matching the top header islands (no gold). Shows "All"
/// plus one chip per custom folder; the active chip is conveyed by weight, not
/// colour. The whole strip is only mounted when at least one custom folder
/// exists (see the build site).
class _ChatsFolderTabStrip extends StatelessWidget {
  const _ChatsFolderTabStrip({
    required this.activeFolder,
    required this.folders,
    required this.allLabel,
    required this.onSelect,
    required this.onFolderLongPress,
  });

  final String activeFolder;
  final List<ChatFolder> folders;
  final String allLabel;
  final ValueChanged<String> onSelect;
  /// `null` — долгое касание по «Все» (меню только с «Новая папка»).
  final ValueChanged<ChatFolder?> onFolderLongPress;

  @override
  Widget build(BuildContext context) {
    // Segments: "All" + each folder. Equal-width across the screen while few;
    // once there are MORE THAN 4 folders the strip becomes a horizontal scroll
    // (owner spec). Same glass + jelly as the Personal segment / nav bar.
    final ids = <String>['all', for (final f in folders) f.id];
    final segmentLabels = <String>[
      allLabel,
      for (final f in folders)
        (f.emoji != null && f.emoji!.trim().isNotEmpty)
            ? '${f.emoji!.trim()} ${f.name}'
            : f.name,
    ];
    var selectedIndex = ids.indexOf(activeFolder);
    if (selectedIndex < 0) selectedIndex = 0;

    // 23.11.2026 (план стекла): одна пластина во всю ширину при любом числе
    // папок — две папки делят её пополам; капля переливается между ними.
    if (kGlassCategoryStrip) {
      // v2: края как у музыки и звонка (10), зазоры по 4 pt — лента не
      // уже соседних островов (владелец, 03.12.2026).
      return Padding(
        padding: motionV2Active
            ? const EdgeInsets.only(bottom: 4)
            : const EdgeInsets.fromLTRB(0, 2, 0, 6),
        child: GlassCategoryStrip(
          margin: motionV2Active
              ? const EdgeInsets.symmetric(horizontal: 10)
              : const EdgeInsets.symmetric(horizontal: 14),
          items: [for (final l in segmentLabels) GlassStripItem(label: l)],
          selected: selectedIndex,
          onSelect: (i) => onSelect(ids[i]),
          onLongPress: (i) {
            if (i == 0) {
              onFolderLongPress(null);
            } else if (i - 1 < folders.length) {
              onFolderLongPress(folders[i - 1]);
            }
          },
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
      child: LiquidGlassSegment(
        labels: segmentLabels,
        selected: selectedIndex,
        onSelect: (i) => onSelect(ids[i]),
        // Long-press a folder (not "All", index 0) opens its chip menu.
        onLongPress: (i) {
          if (i == 0) {
            onFolderLongPress(null);
          } else if (i - 1 < folders.length) {
            onFolderLongPress(folders[i - 1]);
          }
        },
        scrollable: folders.length > 4,
      ),
    );
  }
}

class _GlassMenuAction extends StatelessWidget {
  const _GlassMenuAction({
    this.icon,
    this.leading,
    required this.title,
    required this.onTap,
  });

  final IconData? icon;
  final Widget? leading;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppMenuRow(
    title: title,
    icon: icon ?? AppIcons.more,
    leading: leading,
    onTap: onTap,
  );
}

class _ThemeMenuAnimatedIcon extends StatelessWidget {
  const _ThemeMenuAnimatedIcon({required this.darkMode});

  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    final path = darkMode ? AppAssetPaths.sunLottie : AppAssetPaths.moonLottie;
    return _MenuLottieIcon(
      assetPath: path,
      fallback: darkMode ? AppIcons.themeLight : AppIcons.themeDark,
    );
  }
}

class _GroupMenuAnimatedIcon extends StatelessWidget {
  const _GroupMenuAnimatedIcon();

  @override
  Widget build(BuildContext context) {
    return const _MenuLottieIcon(
      assetPath: AppAssetPaths.roomLottie,
      fallback: AppIcons.createGroup,
    );
  }
}

class _FavoritesMenuAnimatedIcon extends StatefulWidget {
  const _FavoritesMenuAnimatedIcon();

  @override
  State<_FavoritesMenuAnimatedIcon> createState() =>
      _FavoritesMenuAnimatedIconState();
}

class _FavoritesMenuAnimatedIconState extends State<_FavoritesMenuAnimatedIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MenuLottieIcon(
      assetPath: AppAssetPaths.starLottie,
      fallback: AppIcons.favorites,
      lottieSize: 19,
      controller: _ctrl,
      onLoaded: (composition) {
        _ctrl.duration = composition.duration * 2;
        _ctrl.repeat();
      },
    );
  }
}

class _CallHistoryMenuAnimatedIcon extends StatelessWidget {
  const _CallHistoryMenuAnimatedIcon({required this.missedCount});

  final int missedCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: _MenuLottieIcon(
              assetPath: AppAssetPaths.callLottie,
              fallback: AppIcons.call,
            ),
          ),
          if (missedCount > 0)
            Positioned(
              top: -2,
              right: -4,
              child: _MissedCallBadge(count: missedCount),
            ),
        ],
      ),
    );
  }
}

/// Красное бьющееся сердце в той же круглой подложке, что у соседей.
class _SupportMenuAnimatedIcon extends StatelessWidget {
  const _SupportMenuAnimatedIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
    ),
    child: const HeartBeatIcon(size: 20),
  );
}

class _MenuLottieIcon extends StatelessWidget {
  const _MenuLottieIcon({
    required this.assetPath,
    required this.fallback,
    this.lottieSize = 22,
    this.controller,
    this.onLoaded,
  });

  final String assetPath;
  final IconData fallback;
  final double lottieSize;
  final AnimationController? controller;
  final void Function(LottieComposition)? onLoaded;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : cs.onSurface;
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
      ),
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        child: SizedBox(
          width: lottieSize,
          height: lottieSize,
          child: Lottie.asset(
            assetPath,
            key: ValueKey(assetPath),
            repeat: controller == null,
            animate: controller == null,
            controller: controller,
            onLoaded: onLoaded,
            fit: BoxFit.contain,
            frameRate: FrameRate.max,
            errorBuilder: (_, __, ___) =>
                Icon(fallback, size: 22, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _ChatBubbleFabIcon extends StatefulWidget {
  const _ChatBubbleFabIcon();

  @override
  State<_ChatBubbleFabIcon> createState() => _ChatBubbleFabIconState();
}

class _ChatBubbleFabIconState extends State<_ChatBubbleFabIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.82,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.82,
          end: 1.08,
        ).chain(CurveTween(curve: Motion.fade)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.08,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 25,
      ),
    ]).animate(_ctrl);
    _ctrl.addStatusListener(_onStatus);
    Future<void>.delayed(const Duration(milliseconds: 1200), _play);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      Future<void>.delayed(const Duration(milliseconds: 2600), _play);
    }
  }

  void _play() {
    if (mounted) _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Chat bubbles — animated bounce, tinted white, fills upper-left area
          Positioned(
            top: 0,
            left: 0,
            right: 8,
            bottom: 8,
            child: ScaleTransition(
              scale: _scale,
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  AppAssetPaths.chatBubbleFabPng,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          // Badge: white filled circle + primary-colored "+" (same style as contacts add-badge)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              alignment: Alignment.center,
              child: Icon(AdaptiveIcons.add, size: 13, color: cs.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Меню приложения (бывший «⋯» списка чатов): тема, новая комната,
/// «Избранное», звонки. Острова v3 открывают его по названию приложения в
/// любом разделе — поэтому оно не привязано к экрану чатов.
/// [anchorLeft] — под левым островком (название), иначе в правом углу.
Future<void> showHomeMainMenu(
  BuildContext context,
  AppController controller, {
  bool anchorLeft = false,
}) async {
  final missedCallCount = await controller.missedCallCount();
  if (!context.mounted) return;
  final action = await showFrostedPopup<String>(
    context: context,
    alignment: Alignment.topRight,
    builder: (context) {
      return SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              top: anchorLeft ? 58 : 10,
              left: anchorLeft ? 10 : null,
              right: anchorLeft ? null : 10,
              child: FrostedPopupContainer(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 210,
                    maxWidth: 250,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _GlassMenuAction(
                        leading: _ThemeMenuAnimatedIcon(
                          darkMode: controller.darkMode,
                        ),
                        title: wave1Text(context,
                          ru: controller.darkMode
                              ? 'Светлая тема'
                              : 'Тёмная тема',
                          en: controller.darkMode
                              ? 'Light theme'
                              : 'Dark theme',
                        ),
                        onTap: () => Navigator.of(context).pop('theme'),
                      ),
                      _GlassMenuAction(
                        leading: const _GroupMenuAnimatedIcon(),
                        icon: AppIcons.createGroup,
                        title: wave1Text(context,
                          ru: 'Создать комнату',
                          en: 'Create room',
                        ),
                        onTap: () => Navigator.of(context).pop('group'),
                      ),
                      _GlassMenuAction(
                        leading: const _FavoritesMenuAnimatedIcon(),
                        title: localizedFavoritesTitle(context),
                        onTap: () => Navigator.of(context).pop('favorites'),
                      ),
                      _GlassMenuAction(
                        leading: _CallHistoryMenuAnimatedIcon(
                          missedCount: missedCallCount,
                        ),
                        title: wave1Text(context, ru: 'Звонки', en: 'Calls'),
                        onTap: () =>
                            Navigator.of(context).pop('call_history'),
                      ),
                      if (donateEntryAvailable)
                        _GlassMenuAction(
                          leading: const _SupportMenuAnimatedIcon(),
                          title: wave1Text(
                            context,
                            ru: 'Поддержать',
                            en: 'Support us',
                            uk: 'Підтримати',
                            es: 'Apoyar',
                            pt: 'Apoiar',
                            ptBr: 'Apoiar',
                            fr: 'Soutenir',
                            de: 'Unterstützen',
                          ),
                          onTap: () => Navigator.of(context).pop('support'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  if (!context.mounted || action == null) return;
  if (action == 'theme') {
    if (!context.mounted) return;
    final size = MediaQuery.sizeOf(context);
    final topPad = mediaQueryNow(context).padding.top;
    final center = Offset(
      anchorLeft ? 60 : size.width - 40,
      topPad + kToolbarHeight / 2,
    );
    final scope = ThemeTransitionScope.of(context);
    if (scope != null) {
      scope.triggerTransition(center, !controller.darkMode);
    } else {
      await controller.setDarkModeByUser(!controller.darkMode);
    }
    return;
  }
  if (action == 'group') {
    final fallbackTitle = context.l10n.tabGroups;
    final groupId = await Navigator.of(context).push<String>(
      SecretlyPageRoute(
        builder: (_) => NewGroupScreen(controller: controller),
      ),
    );
    if (!context.mounted || groupId == null || groupId.isEmpty) return;
    final updated = await controller.listConversations();
    Conversation? created;
    for (final convo in updated) {
      if (convo.convoId == groupId) {
        created = convo;
        break;
      }
    }
    final title = created?.title ?? fallbackTitle;
    if (!context.mounted) return;
    Navigator.of(context).push(
      SecretlyPageRoute(
        builder: (_) => ChatScreen(
          controller: controller,
          convoId: groupId,
          title: title,
        ),
      ),
    );
    return;
  }
  if (action == 'favorites') {
    final title = localizedFavoritesTitle(context);
    final convoId = await controller.ensureFavoritesChat(title: title);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      SecretlyPageRoute(
        builder: (_) => ChatScreen(
          controller: controller,
          convoId: convoId,
          title: title,
          peerProfileIdForSend: convoId,
          initialForwardDraft: controller.forwardDraft,
        ),
      ),
    );
    return;
  }
  if (action == 'call_history') {
    await Navigator.of(context).push(
      SecretlyPageRoute(
        builder: (_) => CallHistoryScreen(controller: controller),
      ),
    );
    return;
  }
  if (action == 'support') await openDonateSection(context);
}

/// Форма жидкости «Личных»: скруглённый верх, волнистый низ.
class _LiquidPourClipper extends CustomClipper<Path> {
  const _LiquidPourClipper({
    required this.radius,
    required this.amplitude,
    required this.phase,
  });

  final double radius;
  final double amplitude;
  final double phase;

  @override
  Path getClip(Size size) {
    final r = math.min(radius, math.min(size.width, size.height) / 2);
    final a = math.min(amplitude, size.height / 4);
    final base = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));
    if (a < 0.3 || size.height < 8) return Path()..addRRect(base);
    // Низ — синусоида (две волны на ширину), над ней — обычный скруглённый
    // прямоугольник.
    final wave = Path()..moveTo(0, 0);
    wave.lineTo(size.width, 0);
    final bottom = size.height - a;
    const steps = 24;
    for (var i = steps; i >= 0; i--) {
      final x = size.width * i / steps;
      final y = bottom + a * math.sin(phase + i / steps * math.pi * 4);
      wave.lineTo(x, y);
    }
    wave.close();
    return Path.combine(
      PathOperation.intersect,
      Path()..addRRect(base),
      wave,
    );
  }

  @override
  bool shouldReclip(_LiquidPourClipper old) =>
      old.radius != radius || old.amplitude != amplitude || old.phase != phase;
}
