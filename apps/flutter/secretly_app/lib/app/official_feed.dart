// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Официальный чат «Secretly», этап 2: посты из админ-панели.
///
/// Пост подписан редакционным ключом, который есть только в админ-панели
/// владельца; открытый ключ зашит в сборку ([kOfficialPubkeysB64]). Пока ключа
/// в сборке нет — лента не запрашивается вовсе. Подпись — по точным байтам
/// поста; неподписанное, чужое или изменённое отбрасывается молча.
///
/// Кому показывать, решает УСТРОЙСТВО (платформа, сборка, язык, доля) —
/// сервер не знает ни кто что получил, ни кто что прочитал.
/// ТЗ: `docs/OFFICIAL_CHAT_STAGE2_PLAN_2026-11-27.md`.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../entitlements/entitlement_signature.dart' show verifyEd25519B64;

/// Открытые редакционные ключи (base64, через запятую: рабочий и запасной).
const String kOfficialPubkeysB64 = String.fromEnvironment(
  'SECRETLY_OFFICIAL_PUBKEYS_B64',
);

List<String> officialPubkeys([String raw = kOfficialPubkeysB64]) => [
  for (final p in raw.split(','))
    if (p.trim().isNotEmpty) p.trim(),
];

enum OfficialPostKind {
  security('security'),
  update('update'),
  news('news'),
  tip('tip'),
  promo('promo'),
  giveaway('giveaway');

  const OfficialPostKind(this.key);
  final String key;

  static OfficialPostKind? fromKey(String? key) {
    for (final k in values) {
      if (k.key == key) return k;
    }
    return null;
  }
}

/// Категория для фильтров и переключателей. Безопасность не выключается.
enum OfficialCategory {
  security,
  updates,
  news,
  promo,
  personal;

  static OfficialCategory of(OfficialPostKind kind) => switch (kind) {
    OfficialPostKind.security => security,
    OfficialPostKind.update => updates,
    OfficialPostKind.news || OfficialPostKind.tip => news,
    OfficialPostKind.promo || OfficialPostKind.giveaway => promo,
  };
}

class OfficialText {
  const OfficialText({required this.title, this.body = ''});
  final String title;
  final String body;
}

/// Кнопка поста. Только закрытый список действий: ссылка на наш сайт или
/// магазин, переход на экран приложения. Полей ввода нет в принципе.
class OfficialButton {
  const OfficialButton({
    required this.labels,
    required this.action,
    required this.target,
  });

  final Map<String, String> labels;
  final String action;
  final String target;

  static const Set<String> allowedHosts = {
    'secretlyapp.com',
    'www.secretlyapp.com',
    'links.secretlyapp.com',
    'apps.apple.com',
    'play.google.com',
  };

  static const Set<String> allowedDeeplinks = {
    'update',
    'support',
    'backup',
    'reliability',
    'security',
    'premium',
  };

  /// Разрешена ли кнопка на этом устройстве.
  bool get isSafe {
    if (action == 'url') {
      final uri = Uri.tryParse(target);
      return uri != null &&
          uri.scheme == 'https' &&
          allowedHosts.contains(uri.host.toLowerCase()) &&
          uri.userInfo.isEmpty;
    }
    if (action == 'deeplink') return allowedDeeplinks.contains(target);
    return false;
  }
}

class OfficialImage {
  const OfficialImage({required this.sha256, this.w = 0, this.h = 0});
  final String sha256;
  final int w;
  final int h;

  static final RegExp _hex = RegExp(r'^[0-9a-f]{64}$');
  bool get isValid => _hex.hasMatch(sha256);
}

class OfficialAudience {
  const OfficialAudience({
    this.platforms = const <String>[],
    this.minBuild = 0,
    this.maxBuild = 0,
    this.locales = const <String>[],
    this.rolloutPct = 100,
  });

  final List<String> platforms;
  final int minBuild;
  final int maxBuild;
  final List<String> locales;
  final int rolloutPct;
}

class OfficialPost {
  const OfficialPost({
    required this.seq,
    required this.id,
    required this.kind,
    required this.publishedAtMs,
    required this.content,
    this.priority = 'normal',
    this.expiresAtMs = 0,
    this.pin = false,
    this.image,
    this.buttons = const <OfficialButton>[],
    this.audience = const OfficialAudience(),
    this.readAtMs,
  });

  final int seq;
  final String id;
  final OfficialPostKind kind;
  final String priority;
  final int publishedAtMs;
  final int expiresAtMs;
  final bool pin;
  final Map<String, OfficialText> content;
  final OfficialImage? image;
  final List<OfficialButton> buttons;
  final OfficialAudience audience;
  final int? readAtMs;

  bool get isRead => readAtMs != null;
  OfficialCategory get category => OfficialCategory.of(kind);

  /// Поднимает чат наверх, пока не прочитано.
  bool get isImportant =>
      kind == OfficialPostKind.security ||
      priority == 'important' ||
      priority == 'critical';

  OfficialPost withRead(int? readAtMs) => OfficialPost(
    seq: seq,
    id: id,
    kind: kind,
    priority: priority,
    publishedAtMs: publishedAtMs,
    expiresAtMs: expiresAtMs,
    pin: pin,
    content: content,
    image: image,
    buttons: buttons,
    audience: audience,
    readAtMs: readAtMs,
  );

  /// Текст на языке устройства: точный, затем без региона, затем английский.
  OfficialText text(String localeTag) {
    final tag = localeTag.replaceAll('-', '_');
    final base = tag.split('_').first;
    return content[tag] ??
        content[base] ??
        content['en'] ??
        (content.values.isEmpty
            ? const OfficialText(title: '')
            : content.values.first);
  }

  String buttonLabel(OfficialButton b, String localeTag) {
    final tag = localeTag.replaceAll('-', '_');
    return b.labels[tag] ??
        b.labels[tag.split('_').first] ??
        b.labels['en'] ??
        (b.labels.values.isEmpty ? '' : b.labels.values.first);
  }
}

/// Надгробие: снять пост `id`.
class OfficialRetract {
  const OfficialRetract(this.id);
  final String id;
}

String _s(Object? v) => v is String ? v : '';
int _i(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

/// Разбор точных байтов поста. `null` — не пост и не надгробие (или новая
/// версия формата, которую эта сборка не знает — пропускается молча).
Object? parseOfficialRaw(String raw, {int seq = 0, int? readAtMs}) {
  Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } catch (_) {
    return null;
  }
  if (decoded is! Map<String, dynamic>) return null;
  if (decoded['v'] != 1) return null;
  final retract = decoded['retract'];
  if (retract is String && retract.isNotEmpty) return OfficialRetract(retract);
  final kind = OfficialPostKind.fromKey(_s(decoded['kind']));
  final id = _s(decoded['id']);
  if (kind == null || id.isEmpty) return null;
  final content = <String, OfficialText>{};
  final rawContent = decoded['content'];
  if (rawContent is Map) {
    rawContent.forEach((lang, v) {
      if (lang is String && v is Map) {
        final title = _s(v['title']).trim();
        if (title.isNotEmpty) {
          content[lang] = OfficialText(title: title, body: _s(v['body']).trim());
        }
      }
    });
  }
  if (content.isEmpty) return null;
  OfficialImage? image;
  final rawImage = decoded['image'];
  if (rawImage is Map) {
    final img = OfficialImage(
      sha256: _s(rawImage['sha256']),
      w: _i(rawImage['w']),
      h: _i(rawImage['h']),
    );
    if (img.isValid) image = img;
  }
  final buttons = <OfficialButton>[];
  final rawButtons = decoded['buttons'];
  if (rawButtons is List) {
    for (final b in rawButtons.take(2)) {
      if (b is! Map) continue;
      final labels = <String, String>{};
      final rawLabels = b['labels'];
      if (rawLabels is Map) {
        rawLabels.forEach((k, v) {
          if (k is String && v is String && v.trim().isNotEmpty) {
            labels[k] = v.trim();
          }
        });
      }
      final button = OfficialButton(
        labels: labels,
        action: _s(b['action']),
        target: _s(b['target']),
      );
      if (labels.isNotEmpty && button.isSafe) buttons.add(button);
    }
  }
  final a = decoded['audience'];
  final audience = a is Map
      ? OfficialAudience(
          platforms: [
            if (a['platforms'] is List)
              for (final p in a['platforms'] as List)
                if (p is String) p,
          ],
          minBuild: _i(a['min_build']),
          maxBuild: _i(a['max_build']),
          locales: [
            if (a['locales'] is List)
              for (final l in a['locales'] as List)
                if (l is String) l,
          ],
          rolloutPct: a.containsKey('rollout_pct')
              ? _i(a['rollout_pct']).clamp(0, 100)
              : 100,
        )
      : const OfficialAudience();
  final priority = _s(decoded['priority']);
  return OfficialPost(
    seq: seq,
    id: id,
    kind: kind,
    priority: priority.isEmpty ? 'normal' : priority,
    publishedAtMs: _i(decoded['published_at_ms']),
    expiresAtMs: _i(decoded['expires_at_ms']),
    pin: decoded['pin'] == true,
    content: content,
    image: image,
    buttons: buttons,
    audience: audience,
    readAtMs: readAtMs,
  );
}

/// Подпись поста одним из ключей сборки.
Future<bool> verifyOfficialRaw({
  required String raw,
  required String sigB64,
  List<String>? keys,
}) async {
  final list = keys ?? officialPubkeys();
  if (list.isEmpty || sigB64.trim().isEmpty) return false;
  final message = utf8.encode(raw);
  for (final k in list) {
    try {
      if (await verifyEd25519B64(
        publicKeyB64: k,
        signatureB64: sigB64.trim(),
        message: message,
      )) {
        return true;
      }
    } catch (_) {}
  }
  return false;
}

/// Чем устройство отвечает на «мне ли это».
class OfficialDevice {
  const OfficialDevice({
    required this.platform,
    required this.build,
    required this.localeTag,
    required this.profileId,
  });

  /// `ios`, `android`, `macos`, `windows`, `linux`.
  final String platform;
  final int build;
  final String localeTag;
  final String profileId;
}

/// Доля: `sha256('official-<id>|<profileId>')` — два первых байта % 100.
/// Расширение доли не выключает уже попавших.
int officialRolloutBucket(String postId, String profileId) {
  final d = sha256.convert(utf8.encode('official-$postId|$profileId')).bytes;
  return ((d[0] << 8) | d[1]) % 100;
}

bool officialPostVisible(
  OfficialPost post,
  OfficialDevice device, {
  required int nowMs,
}) {
  if (post.expiresAtMs > 0 && nowMs >= post.expiresAtMs) return false;
  final a = post.audience;
  if (a.platforms.isNotEmpty && !a.platforms.contains(device.platform)) {
    return false;
  }
  if (a.minBuild > 0 && device.build < a.minBuild) return false;
  if (a.maxBuild > 0 && device.build > a.maxBuild) return false;
  if (a.locales.isNotEmpty) {
    final tag = device.localeTag.replaceAll('-', '_');
    final base = tag.split('_').first;
    if (!a.locales.contains(tag) && !a.locales.contains(base)) return false;
  }
  if (a.rolloutPct < 100) {
    if (device.profileId.isEmpty) return false;
    if (officialRolloutBucket(post.id, device.profileId) >= a.rolloutPct) {
      return false;
    }
  }
  return true;
}
