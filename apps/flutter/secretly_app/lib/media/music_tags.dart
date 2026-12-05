// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:audiotags/audiotags.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/e2e_payload_v1.dart' show AttachmentEventV1;

/// Название и исполнитель песни.
@immutable
class MusicTags {
  const MusicTags({this.title, this.artist});

  final String? title;
  final String? artist;

  bool get isEmpty => title == null && artist == null;
}

/// 🔴 ТЕГИ ПЕСНИ — ОДИН ЧТЕЦ НА ВСЕ УСТРОЙСТВА (17.09.2026).
///
/// Библиотека тегов (`audiotags`, Rust) на iPhone ОТКЛЮЧЕНА — `AudioTags.read`
/// там молча возвращает пусто. Из-за этого песни с iPhone уходили с именем
/// файла вместо названия и без исполнителя, а полученную песню iPhone не мог
/// подписать и сам. На iPhone теги читает система (AVFoundation, канал
/// `secretly/music_tags` в `AppDelegate.swift`): разбор чужого файла остаётся
/// в системном компоненте, который обновляет Apple, — так же, как у PDF.
///
/// На остальных устройствах сначала читает библиотека, а если не справилась —
/// система (AVFoundation на Mac, MediaMetadataRetriever на Android; тот же
/// канал). Библиотека не видит M4A, у которого служебный блок `moov` стоит
/// после данных, — так по умолчанию пишет, например, ffmpeg, — и такие песни
/// уходили без подписи. На Windows и Linux системного пути нет.
///
/// Никогда не бросает: не прочлось — `null`.
class MusicTagReader {
  MusicTagReader._();

  static const MethodChannel _channel = MethodChannel('secretly/music_tags');

  /// Подмена для тестов: в тестах нет ни библиотеки, ни системного канала.
  @visibleForTesting
  static Future<MusicTags?> Function(String path)? readOverride;

  static Future<MusicTags?> read(String path) async {
    final override = readOverride;
    if (override != null) return override(path);
    if (kIsWeb || path.trim().isEmpty) return null;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _readWithSystem(path);
    }
    MusicTags? fromLibrary;
    try {
      final tag = await AudioTags.read(path);
      fromLibrary = _tags(tag?.title, tag?.trackArtist);
    } catch (_) {
      fromLibrary = null;
    }
    if (fromLibrary != null) return fromLibrary;
    return _readWithSystem(path);
  }

  /// Сколько ждать системного чтения. Android разбирает файлы по одному в
  /// своём потоке: застрявший файл не должен держать отправку или
  /// воспроизведение (17.09.2026).
  @visibleForTesting
  static Duration systemReadTimeout = const Duration(seconds: 5);

  static Future<MusicTags?> _readWithSystem(String path) async {
    try {
      final raw = await _channel
          .invokeMapMethod<String, Object?>(
            'read',
            <String, Object?>{'path': path},
          )
          .timeout(systemReadTimeout);
      if (raw == null) return null;
      return _tags(raw['title'] as String?, raw['artist'] as String?);
    } catch (_) {
      return null;
    }
  }

  static MusicTags? _tags(String? title, String? artist) {
    final tags = MusicTags(
      title: normalizeMusicLabel(title),
      artist: normalizeMusicLabel(artist),
    );
    return tags.isEmpty ? null : tags;
  }
}

/// 🔴 ОБЛОЖКА ПЕСНИ (04.12.2026, владелец: «у отправленной музыки нет фото,
/// которое должно быть на самом деле»).
///
/// Картинка уже лежит ВНУТРИ файла (ID3 APIC, MP4 covr) — у отправителя и у
/// получателя, как только файл скачан. Поэтому в сообщение ничего не
/// добавляется: старые сборки и протокол не меняются, обложку каждый
/// телефон достаёт из файла сам.
///
/// iPhone и Android — система (AVFoundation / MediaMetadataRetriever, тот же
/// канал `secretly/music_tags`, метод `artwork`), уже уменьшенная до 256 px.
/// ПК — библиотека тегов. Старая сборка без метода — просто `null`.
///
/// Память по пути файла: тот же пузырь при перестройке получает обложку
/// сразу ([cached]), без мигания «круг → обложка».
class MusicArtworkReader {
  MusicArtworkReader._();

  static const MethodChannel _channel = MethodChannel('secretly/music_tags');

  /// Подмена для тестов.
  @visibleForTesting
  static Future<Uint8List?> Function(String path)? readOverride;

  static const int _memoLimit = 48;
  static final Map<String, Uint8List?> _memo = <String, Uint8List?>{};
  static final Map<String, Future<Uint8List?>> _inFlight =
      <String, Future<Uint8List?>>{};

  /// Уже прочитано: `true` — ответ в [cached] (может быть `null`: обложки нет).
  static bool isKnown(String path) => _memo.containsKey(path);

  static Uint8List? cached(String path) => _memo[path];

  @visibleForTesting
  static void resetForTest() {
    _memo.clear();
    _inFlight.clear();
  }

  static Future<Uint8List?> read(String path) {
    if (path.trim().isEmpty || kIsWeb) return Future<Uint8List?>.value(null);
    if (_memo.containsKey(path)) return Future<Uint8List?>.value(_memo[path]);
    return _inFlight[path] ??= _readUncached(path).then((bytes) {
      _inFlight.remove(path);
      if (_memo.length >= _memoLimit) _memo.remove(_memo.keys.first);
      _memo[path] = bytes;
      return bytes;
    });
  }

  static Future<Uint8List?> _readUncached(String path) async {
    final override = readOverride;
    if (override != null) return override(path);
    final mobile =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
    if (!mobile) {
      try {
        final tag = await AudioTags.read(path);
        final pics = tag?.pictures ?? const [];
        if (pics.isNotEmpty && pics.first.bytes.isNotEmpty) {
          return pics.first.bytes;
        }
      } catch (_) {}
    }
    try {
      final raw = await _channel
          .invokeMethod<Uint8List>('artwork', <String, Object?>{'path': path})
          .timeout(MusicTagReader.systemReadTimeout);
      return (raw == null || raw.isEmpty) ? null : raw;
    } catch (_) {
      return null;
    }
  }
}

/// Подпись из тега без лишних пробелов; пустая — `null`.
String? normalizeMusicLabel(String? value) {
  if (value == null) return null;
  final compact = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return compact.isEmpty ? null : compact;
}

/// Название песни из сообщения — если это НАСТОЯЩИЙ тег.
///
/// 🔴 Телефон долго клал в «название» имя файла: теги читались уже после
/// того, как очередь забрала подписи (а на iPhone не читались вовсе), и в
/// сообщение уходило `track.mp3` вместо названия. Такое «название» ничего не
/// говорит, но стоит ПЕРВЫМ в порядке показа и заслоняет теги, которые
/// получатель мог бы прочитать из самого файла. Поэтому название, совпадающее
/// с именем файла, за тег не считается.
String? taggedMusicTitle(AttachmentEventV1 a) {
  final title = normalizeMusicLabel(a.musicTitle);
  if (title == null) return null;
  final filename = normalizeMusicLabel(a.filename);
  if (filename != null && filename.toLowerCase() == title.toLowerCase()) {
    return null;
  }
  return title;
}

/// Исполнитель из сообщения; пустой — `null`.
String? taggedMusicArtist(AttachmentEventV1 a) =>
    normalizeMusicLabel(a.musicArtist);
