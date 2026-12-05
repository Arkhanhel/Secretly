// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Лента официального чата с relay: `GET /v1/official/feed?after=N` и
/// картинки `GET /v1/official/assets/{sha256}`. Одинаково для всех, без
/// идентификаторов устройства. Доверия ответу нет: подпись поста проверяет
/// [verifyOfficialRaw], картинку — сверка SHA-256.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'resilient_http_client.dart';

typedef OfficialFeedRow = ({int seq, String raw, String sig});
typedef OfficialFeedPage = ({List<OfficialFeedRow> posts, int lastSeq});

class OfficialFeedClient {
  OfficialFeedClient({required this.baseUrl, http.Client? httpClient})
    : _http = httpClient ?? createResilientHttpClient();

  final Uri baseUrl;
  final http.Client _http;

  Uri _url(String path) {
    final raw = baseUrl.toString();
    final base = raw.endsWith('/') ? raw : '$raw/';
    return Uri.parse(base).resolve(path);
  }

  Future<OfficialFeedPage> fetch(int after) async {
    final res = await _http
        .get(_url('v1/official/feed?after=${after < 0 ? 0 : after}'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw StateError('official feed http ${res.statusCode}');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! Map) throw StateError('official feed: bad body');
    final posts = <OfficialFeedRow>[];
    final list = body['posts'];
    if (list is List) {
      for (final p in list) {
        if (p is! Map) continue;
        final seq = p['seq'];
        final raw = p['raw'];
        final sig = p['sig'];
        if (seq is int && raw is String && sig is String) {
          posts.add((seq: seq, raw: raw, sig: sig));
        }
      }
    }
    final last = body['last_seq'];
    return (posts: posts, lastSeq: last is int ? last : 0);
  }

  /// Картинка поста; байты отдаются, только если SHA-256 совпал с подписанным.
  Future<Uint8List?> asset(String sha256Hex) async {
    final res = await _http
        .get(_url('v1/official/assets/$sha256Hex'))
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) return null;
    final bytes = res.bodyBytes;
    if (sha256.convert(bytes).toString() != sha256Hex) return null;
    return bytes;
  }

  void close() => _http.close();
}
