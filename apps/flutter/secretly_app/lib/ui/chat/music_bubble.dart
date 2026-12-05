// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Пузырь песни как у Telegram (04.12.2026, владелец: «загрузка… как у
/// видео, просто в виде круглой иконки загрузки… у отправленной музыки нет
/// фото… название трека, ниже чуть мельче исполнитель»).
///
/// * Слева круг — ОБЛОЖКА из самого файла ([MusicArtworkReader]); нет
///   обложки — прежний синий круг.
/// * Пока песня уходит, на круге кольцо хода отправки и «×» (отмена) — как
///   у видео; текст «12 % · 1,2 МБ/с» внизу пузыря больше не пишется.
/// * Название — одна строка, исполнитель ниже мельче; размер пузыря прежний
///   (владелец: «не меняй размер пузырю»), круг 42 как раньше.
///
/// Откат одной строкой: [kMusicBubbleV2] = false — прежний пузырь.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../media/music_tags.dart';
import '../icons/adaptive_icons.dart';

/// Выключатель нового пузыря песни.
const bool kMusicBubbleV2 = true;

/// Обложки песен по blobId — на всё время работы приложения: открыл чат
/// снова — обложка сразу, без мигания «синий круг → обложка».
final Map<String, Uint8List?> musicArtworkByBlobId = <String, Uint8List?>{};

/// Отправленная песня: номер сообщения → файл, с которого она уходила.
/// Пузырь «уходит» сменяется пузырём «ушло» — обложка остаётся та же, без
/// повторного чтения и без мигания.
final Map<String, String> musicArtworkPathByEventId = <String, String>{};

/// Обложка сообщения из памяти: по blobId, иначе по файлу, с которого
/// песня уходила.
Uint8List? cachedMusicArtwork({String? blobId, String? payloadEventId}) {
  if (blobId != null) {
    final b = musicArtworkByBlobId[blobId];
    if (b != null) return b;
  }
  final path = payloadEventId == null
      ? null
      : musicArtworkPathByEventId[payloadEventId];
  return path == null ? null : MusicArtworkReader.cached(path);
}

/// Круг слева в пузыре песни: обложка (или синий круг), значок
/// «играть/пауза», а при отправке — кольцо хода и «×».
class MusicCoverButton extends StatelessWidget {
  const MusicCoverButton({
    super.key,
    this.artwork,
    this.artworkPath,
    required this.isPlaying,
    this.isLoading = false,
    this.uploading = false,
    this.uploadProgress,
    this.onTap,
    this.onCancel,
    this.isMe = true,
    this.size = 42,
  });

  /// Готовая обложка (из памяти чата).
  final Uint8List? artwork;

  /// Файл, из которого обложку прочитать, если [artwork] нет (заготовка).
  final String? artworkPath;
  final bool isPlaying;
  final bool isLoading;

  /// Песня ещё уходит: кольцо и «×».
  final bool uploading;

  /// Доля отправки 0…1; `null` при [uploading] — кольцо крутится.
  final double? uploadProgress;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;
  final bool isMe;
  final double size;

  static const Color accent = Color(0xFF5C9CEF);

  @override
  Widget build(BuildContext context) {
    final path = artworkPath;
    if (artwork == null && path != null && path.isNotEmpty) {
      return FutureBuilder<Uint8List?>(
        future: MusicArtworkReader.read(path),
        initialData: MusicArtworkReader.cached(path),
        builder: (context, snap) => _build(context, snap.data),
      );
    }
    return _build(context, artwork);
  }

  Widget _build(BuildContext context, Uint8List? art) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 3.0;
    final px = (size * dpr).round();
    final hasArt = art != null && art.isNotEmpty;
    final Widget base = hasArt
        ? Image.memory(
            art,
            key: const ValueKey('music-cover-art'),
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: px,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => const ColoredBox(color: accent),
          )
        : const ColoredBox(color: accent);

    final Widget overlay;
    if (uploading) {
      overlay = Stack(
        alignment: Alignment.center,
        children: [
          Container(color: Colors.black.withValues(alpha: hasArt ? 0.42 : 0.0)),
          Padding(
            padding: const EdgeInsets.all(3),
            child: SizedBox.expand(
              child: uploadProgress == null
                  ? const CircularProgressIndicator(
                      strokeWidth: 2.2,
                      strokeCap: StrokeCap.round,
                      color: Colors.white,
                    )
                  : TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: uploadProgress!.clamp(0.02, 1.0)),
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOut,
                      builder: (_, v, _) => CircularProgressIndicator(
                        value: v,
                        strokeWidth: 2.2,
                        strokeCap: StrokeCap.round,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
            ),
          ),
          Icon(AdaptiveIcons.close_rounded, size: 18, color: Colors.white),
        ],
      );
    } else {
      overlay = Stack(
        alignment: Alignment.center,
        children: [
          if (hasArt)
            Container(color: Colors.black.withValues(alpha: 0.30)),
          Opacity(
            opacity: isLoading ? 0.72 : 1,
            child: Icon(
              isPlaying
                  ? AdaptiveIcons.pause_rounded
                  : AdaptiveIcons.play_arrow_rounded,
              size: isPlaying ? 22 : 26,
              color: Colors.white,
            ),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: uploading ? onCancel : onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isMe ? 0.16 : 0.12),
                blurRadius: isMe ? 10 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: SizedBox.expand(
                    key: ValueKey<bool>(hasArt),
                    child: base,
                  ),
                ),
                overlay,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
