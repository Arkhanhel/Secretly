// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Хранилище официального чата «Secretly» (этап 1, только устройство).
///
/// Сверка ([reconcileOfficialNotices]) — при запуске, при возврате из фона и
/// после экранов «Надёжность доставки» / «Резервная копия». Одновременно идёт
/// одна сверка; вызов во время неё дожидается её же (single-flight).
library;

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../reliability/delivery_reliability_service.dart';
import '../storage/app_db.dart';
import '../transport/official_feed_client.dart';
import 'official_chat.dart';
import 'official_feed.dart';

/// Помехи доставки из проверки системы → то, о чём пишем в чат.
/// Режим энергосбережения iPhone не считаем (см. [OfficialDeliveryIssue]).
List<OfficialDeliveryIssue> officialIssuesFromStatus(
  DeliveryReliabilityStatus status,
) => [
  for (final i in status.issues)
    switch (i) {
      ReliabilityIssue.notificationsDisabled =>
        OfficialDeliveryIssue.notificationsDisabled,
      ReliabilityIssue.batteryRestricted =>
        OfficialDeliveryIssue.batteryRestricted,
      ReliabilityIssue.backgroundDataBlocked =>
        OfficialDeliveryIssue.backgroundDataBlocked,
      ReliabilityIssue.backgroundRefreshOff =>
        OfficialDeliveryIssue.backgroundRefreshOff,
      ReliabilityIssue.lowPowerMode => null,
    },
].whereType<OfficialDeliveryIssue>().toList(growable: false);

class OfficialChatStore {
  OfficialChatStore({
    required AppDb? Function() db,
    required String? Function() profileKey,
    required Future<OfficialConditions> Function() conditions,
    int Function()? nowMs,
    Future<OfficialFeedPage> Function(int after)? fetchFeed,
    OfficialDevice Function()? device,
    List<String>? feedKeys,
    Future<Uint8List?> Function(String sha256Hex)? fetchAsset,
    this.feedInterval = const Duration(minutes: 15),
  }) : _db = db,
       _fetchAsset = fetchAsset,
       _profileKey = profileKey,
       _conditions = conditions,
       _fetchFeed = fetchFeed,
       _device = device,
       _feedKeys = feedKeys ?? officialPubkeys(),
       _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// Скрытые категории — у каждого профиля свои (безопасность не скрыть).
  static String hiddenPrefsKey(String profileKey) =>
      'official_chat_hidden_v1_$profileKey';

  /// «Без звука» — у каждого профиля своё. 🔴 Общий ключ выдал бы
  /// настройку настоящего профиля пустому (код под принуждением).
  static String mutedPrefsKey(String profileKey) =>
      'official_chat_muted_v1_$profileKey';

  final AppDb? Function() _db;
  final String? Function() _profileKey;
  final Future<OfficialConditions> Function() _conditions;
  final Future<OfficialFeedPage> Function(int after)? _fetchFeed;
  final OfficialDevice Function()? _device;
  final List<String> _feedKeys;
  final Future<Uint8List?> Function(String sha256Hex)? _fetchAsset;
  final int Function() _nowMs;
  final Map<String, Future<Uint8List?>> _imageLoads = {};

  /// Картинка поста: сначала кеш на диске, потом relay. Байты отдаются,
  /// только если SHA-256 совпал с тем, что в подписанном посте.
  Future<Uint8List?> image(String sha256Hex) =>
      _imageLoads[sha256Hex] ??= _loadImage(sha256Hex).then((v) {
        if (v == null) _imageLoads.remove(sha256Hex); // повторим позже
        return v;
      });

  Future<Uint8List?> _loadImage(String sha) async {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) return null;
    File? file;
    try {
      final dir = Directory(
        '${(await getApplicationSupportDirectory()).path}/official_assets',
      );
      file = File('${dir.path}/$sha');
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (sha256.convert(bytes).toString() == sha) return bytes;
        await file.delete();
      }
    } catch (_) {
      file = null;
    }
    final fetch = _fetchAsset;
    if (fetch == null) return null;
    try {
      final bytes = await fetch(sha);
      if (bytes == null || sha256.convert(bytes).toString() != sha) return null;
      if (file != null) {
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
      }
      return bytes;
    } catch (_) {
      return null;
    }
  }

  /// Не чаще: лента одна на всех, свежесть в минутах не важна.
  final Duration feedInterval;
  int _lastFeedFetchMs = 0;

  /// Посты из админ-панели, видимые этому устройству (подпись верна, не
  /// сняты, не истекли, аудитория совпала), по времени.
  final ValueNotifier<List<OfficialPost>> posts =
      ValueNotifier<List<OfficialPost>>(const <OfficialPost>[]);

  final ValueNotifier<Set<OfficialCategory>> hidden =
      ValueNotifier<Set<OfficialCategory>>(const <OfficialCategory>{});

  /// Лента включена в этой сборке (есть редакционный ключ).
  bool get feedEnabled => _feedKeys.isNotEmpty && _fetchFeed != null;

  /// Сообщения по времени (старые первыми).
  final ValueNotifier<List<OfficialNotice>> notices =
      ValueNotifier<List<OfficialNotice>>(const <OfficialNotice>[]);

  /// «Без звука»: счётчик серый и чат не поднимается наверх.
  final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  Future<void>? _inFlight;
  String? _loadedProfile;
  int _seq = 0;

  /// Посты не из скрытых категорий.
  List<OfficialPost> get shownPosts => [
    for (final p in posts.value)
      if (!hidden.value.contains(p.category)) p,
  ];

  OfficialChatSummary get summary =>
      OfficialChatSummary.of(notices.value, posts: shownPosts);

  /// Загруженное принадлежит профилю [profileId] (иначе — не показывать).
  bool isFor(String? profileId) {
    final id = (profileId ?? '').trim();
    return id.isNotEmpty && _loadedProfile == id;
  }

  /// [forceFeed] — спросить ленту, не дожидаясь [feedInterval] (открыт чат).
  Future<void> refresh({bool forceFeed = false}) {
    final running = _inFlight;
    if (running != null) return running;
    final f = _refreshOnce(forceFeed: forceFeed)
        .whenComplete(() => _inFlight = null);
    _inFlight = f;
    return f;
  }

  Future<void> _refreshOnce({bool forceFeed = false}) async {
    final db = _db();
    final profile = (_profileKey() ?? '').trim();
    if (db == null || profile.isEmpty) {
      // Профиль закрыт или не готов — ничего чужого на экране.
      _loadedProfile = null;
      _clearShown();
      return;
    }
    if (_loadedProfile != profile) {
      // Сменился профиль: прежние сообщения и «без звука» — не его.
      _loadedProfile = profile;
      _lastFeedFetchMs = 0;
      _clearShown();
      await _loadMuted(profile);
    }
    final existing = [
      for (final row in await db.officialNoticesAll()) ?_fromRow(row),
    ];
    OfficialConditions conditions;
    try {
      conditions = await _conditions();
    } catch (_) {
      conditions = const OfficialConditions();
    }
    final now = _nowMs();
    final next = reconcileOfficialNotices(
      existing: existing,
      conditions: conditions,
      nowMs: now,
      newId: (kind) => kind == OfficialNoticeKind.welcome
          ? 'welcome'
          : '${kind.key}-$now-${_seq++}',
    );
    final changed = [
      for (final n in next)
        if (!existing.contains(n)) _toRow(n),
    ];
    if (changed.isNotEmpty) await db.officialNoticesUpsert(changed);
    if (!listEquals(notices.value, next)) notices.value = next;
    await _syncFeed(db, now: now, force: forceFeed, next: next);
  }

  void _clearShown() {
    if (notices.value.isNotEmpty) notices.value = const <OfficialNotice>[];
    if (posts.value.isNotEmpty) posts.value = const <OfficialPost>[];
  }

  Future<void> _syncFeed(
    AppDb db, {
    required int now,
    required bool force,
    required List<OfficialNotice> next,
  }) async {
    if (!feedEnabled) return;
    final fetch = _fetchFeed!;
    // Ещё не спрашивали в этом профиле — спросить сейчас.
    final due =
        _lastFeedFetchMs == 0 ||
        (force
            ? now - _lastFeedFetchMs >= 60 * 1000
            : now - _lastFeedFetchMs >= feedInterval.inMilliseconds);
    if (due) {
      _lastFeedFetchMs = now;
      // Что было до появления чата у этого человека — прочитано: старые
      // новости не сваливаются в непрочитанные новому пользователю.
      final welcomeAt = next
          .where((n) => n.kind == OfficialNoticeKind.welcome)
          .map((n) => n.createdAtMs)
          .fold<int>(now, (a, b) => b < a ? b : a);
      try {
        var after = await db.officialFeedMaxSeq();
        for (var page = 0; page < 5; page++) {
          final res = await fetch(after);
          if (res.posts.isEmpty) break;
          final rows = <Map<String, Object?>>[];
          for (final r in res.posts) {
            if (r.seq <= after) continue;
            if (!await verifyOfficialRaw(raw: r.raw, sigB64: r.sig, keys: _feedKeys)) {
              continue; // чужое или изменённое — молча мимо
            }
            final parsed = parseOfficialRaw(r.raw);
            final postId = parsed is OfficialPost
                ? parsed.id
                : (parsed is OfficialRetract ? 'retract:${parsed.id}' : null);
            if (postId == null) continue;
            final old = parsed is OfficialPost &&
                parsed.publishedAtMs > 0 &&
                parsed.publishedAtMs < welcomeAt;
            rows.add({
              'seq': r.seq,
              'post_id': postId,
              'raw': r.raw,
              'sig': r.sig,
              'read_at_ms': (parsed is OfficialRetract || old) ? now : null,
            });
          }
          await db.officialFeedInsert(rows);
          after = res.posts.map((r) => r.seq).fold(after, (a, b) => b > a ? b : a);
          if (after >= res.lastSeq) break;
        }
      } catch (_) {
        // Сеть — не повод ничего ломать: покажем то, что уже есть.
      }
    }
    await _loadPosts(db, now: now);
  }

  Future<void> _loadPosts(AppDb db, {required int now}) async {
    final device = _device?.call();
    final retracted = <String>{};
    final all = <OfficialPost>[];
    for (final row in await db.officialFeedAll()) {
      final raw = row['raw'] as String? ?? '';
      final parsed = parseOfficialRaw(
        raw,
        seq: row['seq'] as int? ?? 0,
        readAtMs: row['read_at_ms'] as int?,
      );
      if (parsed is OfficialRetract) retracted.add(parsed.id);
      if (parsed is OfficialPost) all.add(parsed);
    }
    // Последняя версия поста с тем же id побеждает (повтор публикации).
    final byId = <String, OfficialPost>{};
    for (final p in all) {
      byId[p.id] = p;
    }
    final visible = [
      for (final p in byId.values)
        if (!retracted.contains(p.id) &&
            (device == null || officialPostVisible(p, device, nowMs: now)))
          p,
    ]..sort((a, b) {
        final t = a.publishedAtMs.compareTo(b.publishedAtMs);
        return t != 0 ? t : a.seq.compareTo(b.seq);
      });
    if (!listEquals(posts.value, visible)) posts.value = visible;
  }

  Future<void> setCategoryHidden(OfficialCategory category, bool value) async {
    if (category == OfficialCategory.security) return; // нельзя
    final profile = (_profileKey() ?? '').trim();
    if (profile.isEmpty) return;
    final next = {...hidden.value};
    value ? next.add(category) : next.remove(category);
    hidden.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(hiddenPrefsKey(profile), [
      for (final c in next) c.name,
    ]);
  }

  /// Чат открыт — всё прочитано (только на устройстве, никуда не уходит).
  Future<void> markAllRead() async {
    final noticesUnread = notices.value.any((n) => !n.isRead);
    final postsUnread = posts.value.any((p) => !p.isRead);
    if (!noticesUnread && !postsUnread) return;
    final now = _nowMs();
    final db = _db();
    if (db != null) {
      if (noticesUnread) await db.officialNoticesMarkAllRead(now);
      if (postsUnread) await db.officialFeedMarkAllRead(now);
    }
    if (noticesUnread) {
      notices.value = [
        for (final n in notices.value) n.isRead ? n : n.copyWith(readAtMs: now),
      ];
    }
    if (postsUnread) {
      posts.value = [
        for (final p in posts.value) p.isRead ? p : p.withRead(now),
      ];
    }
  }

  Future<void> setMuted(bool value) async {
    final profile = (_profileKey() ?? '').trim();
    if (profile.isEmpty) return;
    muted.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(mutedPrefsKey(profile), value);
  }

  Future<void> _loadMuted(String profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      muted.value = prefs.getBool(mutedPrefsKey(profile)) ?? false;
      hidden.value = {
        for (final name in prefs.getStringList(hiddenPrefsKey(profile)) ??
            const <String>[])
          for (final c in OfficialCategory.values)
            if (c.name == name && c != OfficialCategory.security) c,
      };
    } catch (_) {
      muted.value = false;
      hidden.value = const <OfficialCategory>{};
    }
  }

  static OfficialNotice? _fromRow(Map<String, Object?> row) {
    final kind = OfficialNoticeKind.fromKey(row['kind'] as String?);
    final id = row['id'] as String?;
    final created = row['created_at_ms'];
    if (kind == null || id == null || created is! int) return null;
    return OfficialNotice(
      id: id,
      kind: kind,
      createdAtMs: created,
      readAtMs: row['read_at_ms'] as int?,
      resolvedAtMs: row['resolved_at_ms'] as int?,
      issues: OfficialNotice.parseIssues(row['detail'] as String?),
    );
  }

  static Map<String, Object?> _toRow(OfficialNotice n) => <String, Object?>{
    'id': n.id,
    'kind': n.kind.key,
    'created_at_ms': n.createdAtMs,
    'read_at_ms': n.readAtMs,
    'resolved_at_ms': n.resolvedAtMs,
    'detail': n.issuesKey,
  };

  void dispose() {
    notices.dispose();
    posts.dispose();
    hidden.dispose();
    muted.dispose();
  }
}
