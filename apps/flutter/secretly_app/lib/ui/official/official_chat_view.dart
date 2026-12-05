// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Официальный чат «Secretly»: лента, шапка, аватар — общие для телефона и ПК.
///
/// Оформление — наше, не макета: входящий пузырь того же цвета, что в
/// обычном чате (поверхность темы на ступень светлее, тонкая рамка), обои —
/// те же, что выбраны для чатов, знак — синяя розетка из набора галочек
/// приложения. Поля ввода и нижней панели нет вовсе (решение владельца).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/app_controller.dart';
import '../../app/official_chat.dart';
import '../../app/official_feed.dart';
import '../animations/page_transitions.dart';
import '../chat_wallpapers.dart';
import '../delivery_reliability_screen.dart';
import '../haptics.dart';
import '../safe_backup_screen.dart';
import '../widgets/verified_badges.dart';
import 'official_chat_texts.dart';
import 'official_post_bubble.dart';

/// Белый знак Secretly на прозрачном фоне (из значка приложения: прозрачность
/// по яркости; 28.11.2026).
const String kOfficialAvatarAsset = 'assets/app_ui/icons/official_mark.png';

/// Фон аватара — как у значка «Поддержка», вариант E «глянец» (выбор
/// владельца 27.11.2026): сирень сверху, небесно-голубой снизу, блик на
/// верхней половине. Цвета — из `settings_glyphs.dart` (`_lilacSky`).
const Color kOfficialAvatarTop = Color(0xFF9F8BFF);
const Color kOfficialAvatarBottom = Color(0xFF3AA8F0);

/// Круглый знак Secretly — как аватар собеседника: белый знак без подложки
/// на глянцевом градиенте сирень → небо (28.11.2026, владелец: «квадратная
/// иконка внутри, фон не тот… фон значка поддержки: вариант E»).
class OfficialChatAvatar extends StatelessWidget {
  const OfficialChatAvatar({super.key, this.radius = 27});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final d = radius * 2;
    return SizedBox(
      width: d,
      height: d,
      child: CustomPaint(
        painter: const _OfficialGlossPainter(),
        child: Center(
          child: Image.asset(
            kOfficialAvatarAsset,
            width: radius * 1.24,
            height: radius * 1.24,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => Text(
              'S',
              style: TextStyle(
                color: Colors.white,
                fontSize: radius * 0.9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Глянец варианта E в круге: градиент сверху вниз, тень снизу, блик сверху,
/// светлый кант по верхнему краю.
class _OfficialGlossPainter extends CustomPainter {
  const _OfficialGlossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final s = size.shortestSide;
    final circle = Path()..addOval(rect);
    canvas.save();
    canvas.clipPath(circle);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kOfficialAvatarTop, kOfficialAvatarBottom],
        ).createShader(rect),
    );
    // Тень снизу.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: 0.16)],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
    // Блик на верхней половине.
    final hl = Rect.fromLTWH(s * 0.1, s * 0.03, s * 0.8, s * 0.48);
    canvas.drawOval(
      hl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.45), Colors.white.withValues(alpha: 0)],
        ).createShader(hl),
    );
    canvas.restore();
    // Светлый кант сверху, гаснущий к середине.
    canvas.drawOval(
      rect.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.5],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_OfficialGlossPainter oldDelegate) => false;
}

/// «Secretly» + синий знак проверки. Знак рисует интерфейс, а не имя:
/// эмодзи в имени чужого профиля его не повторит.
class OfficialChatName extends StatelessWidget {
  const OfficialChatName({
    super.key,
    this.style,
    this.badgeSize = 16,
    this.animateBadge = false,
  });

  final TextStyle? style;
  final double badgeSize;
  final bool animateBadge;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            OfficialChatTexts.name(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 4),
        VerifiedBadge(
          style: VerifiedBadgeStyle.b1,
          size: badgeSize,
          animate: animateBadge,
        ),
      ],
    );
  }
}

/// Строка-превью для списка чатов: последнее сообщение одной строкой.
String officialChatPreview(BuildContext context, OfficialChatSummary s) {
  final post = s.lastPost;
  if (post != null) {
    return post.text(Localizations.localeOf(context).toLanguageTag()).title;
  }
  final last = s.last;
  if (last == null) return OfficialChatTexts.subtitle(context);
  return OfficialChatTexts.title(context, last.kind);
}

/// Открыть то, что предлагает кнопка сообщения.
Future<void> openOfficialNoticeAction(
  BuildContext context,
  AppController controller,
  OfficialNotice notice,
) async {
  Haptics.tap();
  final nav = Navigator.of(context);
  switch (notice.kind) {
    case OfficialNoticeKind.delivery:
      await nav.push(
        SecretlyPageRoute(
          builder: (_) => DeliveryReliabilityScreen(
            healthLoader: controller.deliveryHealthCounters,
          ),
        ),
      );
    case OfficialNoticeKind.backup:
      await nav.push(
        SecretlyPageRoute(
          builder: (_) => SafeBackupScreen(controller: controller),
        ),
      );
    case OfficialNoticeKind.welcome:
      return;
  }
  // Вернулись — исправленное закрывается сразу, без ожидания фона.
  unawaited(controller.officialChat.refresh().catchError((_) {}));
}

/// Лента сообщений поверх обоев чатов. Открытая лента всё отмечает
/// прочитанным (только на устройстве).
class OfficialChatFeed extends StatefulWidget {
  const OfficialChatFeed({
    super.key,
    required this.controller,
    this.bottomPadding = 16,
  });

  final AppController controller;
  final double bottomPadding;

  @override
  State<OfficialChatFeed> createState() => _OfficialChatFeedState();
}

class _OfficialChatFeedState extends State<OfficialChatFeed> {
  ValueNotifier<List<OfficialNotice>> get _notices =>
      widget.controller.officialChat.notices;
  ValueNotifier<List<OfficialPost>> get _posts =>
      widget.controller.officialChat.posts;

  /// Фильтр сверху: `null` — всё.
  OfficialCategory? _filter;
  final Map<String, GlobalKey> _postKeys = {};

  @override
  void initState() {
    super.initState();
    _notices.addListener(_markRead);
    _posts.addListener(_markRead);
    unawaited(
      widget.controller.officialChat
          .refresh(forceFeed: true)
          .then((_) => _markRead()),
    );
  }

  @override
  void dispose() {
    _notices.removeListener(_markRead);
    _posts.removeListener(_markRead);
    super.dispose();
  }

  void _markRead() {
    if (!mounted) return;
    if (_notices.value.any((n) => !n.isRead) ||
        _posts.value.any((p) => !p.isRead)) {
      unawaited(widget.controller.officialChat.markAllRead());
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: buildChatWallpaperBackground(
                context,
                controller.defaultChatWallpaperId,
                animMode: controller.chatWallpaperAnimMode,
                conduct: controller.chatWallpaperConduct,
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: Listenable.merge([
            _notices,
            _posts,
            controller.officialChat.hidden,
          ]),
          builder: (context, _) {
            final store = controller.officialChat;
            final posts = store.shownPosts;
            final rows = _rows(_notices.value, posts);
            final pinned = posts.where((p) => p.pin).toList();
            final showChips = posts.isNotEmpty;
            return Column(
              children: [
                if (pinned.isNotEmpty) _pinStrip(context, pinned.last),
                if (showChips) _chips(context, posts),
                Expanded(
                  child: ListView.builder(
                    // Новые снизу, как в обычном чате; открывается внизу.
                    reverse: true,
                    padding: EdgeInsets.fromLTRB(
                      10,
                      12,
                      10,
                      widget.bottomPadding,
                    ),
                    itemCount: rows.length,
                    itemBuilder: (context, i) => rows[rows.length - 1 - i],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  bool _passes(OfficialCategory category) =>
      _filter == null || _filter == category;

  List<Widget> _rows(List<OfficialNotice> notices, List<OfficialPost> posts) {
    final items = <({int at, Widget widget})>[
      for (final n in notices)
        if (_passes(OfficialCategory.personal) ||
            (_filter == null && n.kind == OfficialNoticeKind.welcome))
          (
            at: n.createdAtMs,
            widget: OfficialNoticeBubble(
              key: ValueKey('notice-${n.id}'),
              notice: n,
              onAction: () =>
                  openOfficialNoticeAction(context, widget.controller, n),
            ),
          ),
      for (final p in posts)
        if (_passes(p.category))
          (
            at: p.publishedAtMs,
            widget: KeyedSubtree(
              key: _postKeys.putIfAbsent(p.id, GlobalKey.new),
              child: OfficialPostBubble(
                post: p,
                loadImage: widget.controller.officialChat.image,
                onButton: (b) =>
                    openOfficialButton(context, widget.controller, b),
              ),
            ),
          ),
    ]..sort((a, b) => a.at.compareTo(b.at));
    final out = <Widget>[];
    DateTime? lastDay;
    for (final item in items) {
      final at = DateTime.fromMillisecondsSinceEpoch(item.at);
      final day = DateTime(at.year, at.month, at.day);
      if (lastDay != day) {
        out.add(
          _DayChip(day: day, key: ValueKey('day-${day.millisecondsSinceEpoch}')),
        );
        lastDay = day;
      }
      out.add(item.widget);
    }
    return out;
  }

  Widget _chips(BuildContext context, List<OfficialPost> posts) {
    final cs = Theme.of(context).colorScheme;
    final present = {for (final p in posts) p.category};
    final options = <OfficialCategory?>[
      null,
      for (final c in OfficialCategory.values)
        if (c == OfficialCategory.personal || present.contains(c)) c,
    ];
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
        children: [
          for (final c in options)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(officialCategoryLabel(context, c)),
                selected: _filter == c,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _filter == c ? cs.onPrimary : cs.onSurface,
                ),
                selectedColor: cs.primary,
                backgroundColor: cs.surface.withValues(alpha: 0.72),
                side: BorderSide.none,
                shape: const StadiumBorder(),
                onSelected: (_) {
                  Haptics.tap();
                  setState(() => _filter = c);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _pinStrip(BuildContext context, OfficialPost post) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Material(
      color: cs.surface.withValues(alpha: 0.88),
      child: InkWell(
        onTap: () {
          final ctx = _postKeys[post.id]?.currentContext;
          if (ctx != null) {
            Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 300),
              alignment: 0.1,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Row(
            children: [
              Container(width: 2, height: 30, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      OfficialChatTexts.pinned(context),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: cs.primary,
                      ),
                    ),
                    Text(
                      post.text(locale).title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: cs.onSurface),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = diff == 0
        ? OfficialChatTexts.today(context)
        : diff == 1
        ? OfficialChatTexts.yesterday(context)
        : (day.year == now.year
              ? DateFormat.MMMMd(locale).format(day)
              : DateFormat.yMMMMd(locale).format(day));
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: cs.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Сообщение Secretly: пузырь входящего + кнопка под ним (как у ботов
/// Telegram), пока беда не исправлена.
class OfficialNoticeBubble extends StatelessWidget {
  const OfficialNoticeBubble({
    super.key,
    required this.notice,
    required this.onAction,
  });

  final OfficialNotice notice;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    // Тот же входящий пузырь, что в обычном чате (chat_screen, «Chat
    // Diagnosis» 21.11.2026): тёмная тема — поверхность на ступень светлее.
    final fill = dark
        ? (Color.lerp(cs.surface, cs.surfaceContainerHigh, 0.35) ??
              cs.surfaceContainerHigh)
        : cs.surfaceContainerHigh;
    final border = cs.outlineVariant.withValues(alpha: dark ? 0.1 : 0.2);
    final labelColor = notice.kind == OfficialNoticeKind.delivery &&
            !notice.isResolved
        ? cs.error
        : cs.primary;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.Hm(locale).format(
      DateTime.fromMillisecondsSinceEpoch(notice.createdAtMs),
    );
    final note = OfficialChatTexts.note(context, notice);
    final hasAction =
        notice.kind != OfficialNoticeKind.welcome && !notice.isResolved;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.82;
    const radius = BorderRadius.only(
      topLeft: Radius.circular(18),
      topRight: Radius.circular(18),
      bottomRight: Radius.circular(18),
      bottomLeft: Radius.circular(6),
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth.clamp(0, 420)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: radius,
                  border: Border.all(color: border, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        OfficialChatTexts.label(context, notice.kind)
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: labelColor,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        OfficialChatTexts.title(context, notice.kind),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                          height: 1.3,
                        ),
                      ),
                      for (final p in OfficialChatTexts.body(context, notice))
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: SelectableText(
                            p,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurface,
                              height: 1.4,
                            ),
                          ),
                        ),
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            note,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (notice.isResolved) ...[
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              OfficialChatTexts.resolved(context),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                          ],
                          const Spacer(),
                          Text(
                            time,
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (hasAction)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Material(
                    color: fill.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onAction,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Center(
                          child: Text(
                            OfficialChatTexts.action(context, notice.kind),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cs.primary,
                            ),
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
    );
  }
}
