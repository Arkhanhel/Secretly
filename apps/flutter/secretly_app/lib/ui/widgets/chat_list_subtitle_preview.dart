// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../messages/message_delivery_state.dart';
import '../chat/chat_list_row_parts.dart';
import '../chat/plain_preview_text.dart';
import '../icons/app_icons.dart';
import '../wave1_l10n.dart';
import 'broken_media_box.dart';

class ChatListSubtitlePreview extends StatefulWidget {
  const ChatListSubtitlePreview({
    super.key,
    required this.controller,
    required this.convoId,
    required this.previewVersion,
    required this.subtitleFallback,
    this.rowV2 = false,
    this.unreadCount = 0,
    this.lines = 1,
  });

  /// Строк превью (06.12.2026, «как в Telegram»): 2 — текст чата в две
  /// строки, у комнаты автор и текст отдельными рядами. 1 — прежний вид.
  final int lines;

  final AppController controller;
  final String convoId;
  final int previewVersion;
  final String subtitleFallback;

  /// Строка по макету 3b (22.11.2026): 14,5, светлее при новом, галочки в
  /// начале своего последнего сообщения, квадратная миниатюра фото.
  /// `false` — прежний вид.
  final bool rowV2;

  /// Непрочитанные строки: при них превью светлее и без галочек.
  final int unreadCount;

  @override
  State<ChatListSubtitlePreview> createState() =>
      _ChatListSubtitlePreviewState();
}

class _ChatListSubtitlePreviewState extends State<ChatListSubtitlePreview> {
  static const int _previewCacheMaxEntries = 160;
  static final Map<String, ChatListPreview> _previewCache =
      <String, ChatListPreview>{};
  // Last resolved preview per conversation (version-independent). Used as the
  // initialData fallback so a versioned cache-miss shows the previous real
  // preview during the brief async re-resolve, never the raw-id fallback — this
  // is what kills the "peer id flashes in the subtitle" flicker.
  static final Map<String, ChatListPreview> _lastByConvo =
      <String, ChatListPreview>{};

  ChatListPreview? _preview;
  Future<ChatListPreview>? _future;
  int _loadSeq = 0;

  ChatListPreview? _seedPreview(String convoId, int previewVersion) =>
      _exactCached(convoId, previewVersion) ?? _lastByConvo[convoId];

  /// Точное попадание в кэш — и одновременно продление жизни записи.
  ///
  /// Ключ включает `previewVersion`, поэтому попадание означает, что запрос
  /// вернёт ровно эти же данные. Раньше запрос всё равно уходил, и один кадр
  /// списка стоил ~40 расшифровок и несколько запросов в БД НА КАЖДУЮ строку —
  /// при том, что ответ уже лежал рядом.
  ///
  /// `remove` + повторная вставка держат порядок ключей как LRU: выселение
  /// (`_previewCache.keys.first`) иначе выбрасывало бы самые ранние по вставке
  /// записи, то есть в длинном списке — те самые, что видны на экране.
  ChatListPreview? _exactCached(String convoId, int previewVersion) {
    final key = _cacheKey(convoId, previewVersion);
    final hit = _previewCache.remove(key);
    if (hit == null) return null;
    _previewCache[key] = hit;
    return hit;
  }

  @override
  void initState() {
    super.initState();
    _preview = _seedPreview(widget.convoId, widget.previewVersion);
    _future = _futureFor(widget.convoId, widget.previewVersion);
  }

  @override
  void didUpdateWidget(covariant ChatListSubtitlePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.convoId != widget.convoId ||
        oldWidget.previewVersion != widget.previewVersion) {
      _preview = _seedPreview(widget.convoId, widget.previewVersion);
      _future = _futureFor(widget.convoId, widget.previewVersion);
      setState(() {});
    }
  }

  /// `null` при точном попадании: `FutureBuilder` с `future: null` показывает
  /// `initialData`, то есть тот же самый кэшированный результат, только без
  /// похода в базу.
  Future<ChatListPreview>? _futureFor(String convoId, int previewVersion) {
    if (_previewCache.containsKey(_cacheKey(convoId, previewVersion))) {
      return null;
    }
    return _loadFor(convoId, previewVersion);
  }

  String _cacheKey(String convoId, int previewVersion) =>
      '$convoId#$previewVersion';

  Future<ChatListPreview> _loadFor(String convoId, int previewVersion) async {
    final requestSeq = ++_loadSeq;
    // Свип удаления не нужен: `listConversations`, который построил этот
    // список, уже прогнал его по всем чатам разом. Иначе на экране из
    // двенадцати строк он выполнялся бы двенадцать раз подряд.
    final preview = await widget.controller.lastMessagePreviewRich(
      convoId,
      applyRetention: false,
    );
    final key = _cacheKey(convoId, previewVersion);
    if (!_previewCache.containsKey(key) &&
        _previewCache.length >= _previewCacheMaxEntries) {
      _previewCache.remove(_previewCache.keys.first);
    }
    _previewCache[key] = preview;
    _lastByConvo[convoId] = preview;
    if (!mounted ||
        requestSeq != _loadSeq ||
        convoId != widget.convoId ||
        previewVersion != widget.previewVersion) {
      return preview;
    }
    setState(() {
      _preview = preview;
    });
    return preview;
  }

  String _formatLabel(BuildContext context, ChatListPreview preview) {
    // Подпись под фото/файлом — вместо «Фотография»/«Файл»; миниатюра или
    // значок слева остаются (24.11.2026).
    final caption = (preview.caption ?? '').trim();
    if (caption.isNotEmpty &&
        (preview.kind == ChatListPreviewKind.photo ||
            preview.kind == ChatListPreviewKind.file ||
            preview.kind == ChatListPreviewKind.music)) {
      return caption.replaceAll('\n', ' ');
    }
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

  /// Галочка своего последнего сообщения (только без непрочитанных: иначе
  /// последним писал не ты).
  ChatListTick _tickFor(ChatListPreview p) {
    if (widget.unreadCount > 0) return ChatListTick.none;
    final dev = (p.senderDeviceId ?? '').trim();
    if (dev.isEmpty || !widget.controller.isOwnDeviceId(dev)) {
      return ChatListTick.none;
    }
    final st = MessageLocalState.normalize(p.senderLocalState ?? '');
    switch (st) {
      case MessageLocalState.read:
        return ChatListTick.read;
      case MessageLocalState.delivered:
      case MessageLocalState.deliveredToAnyDevice:
      case MessageLocalState.deliveredToAllKnownDevices:
        return ChatListTick.delivered;
      case MessageLocalState.sent:
      case MessageLocalState.sentToServer:
      case MessageLocalState.queuedRemote:
        return ChatListTick.sent;
      // В пути — часики, как в пузыре (иначе в списке пусто).
      case MessageLocalState.pending:
      case MessageLocalState.sending:
      case MessageLocalState.retry:
      case MessageLocalState.queuedLocal:
      case MessageLocalState.encrypting:
      case MessageLocalState.retryWait:
        return ChatListTick.sending;
      default:
        return ChatListTick.none;
    }
  }

  Widget _buildV2(BuildContext context, ChatListPreview? preview) {
    final c = chatListColors(context);
    final unread = widget.unreadCount > 0;
    final textStyle = TextStyle(
      fontSize: 14.5,
      color: unread ? c.previewOn : c.previewOff,
    );
    if (preview == null || preview.kind == ChatListPreviewKind.empty) {
      return Text(
        widget.subtitleFallback,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textStyle,
      );
    }
    final label = _formatLabel(context, preview);
    final text = label.isNotEmpty ? label : widget.subtitleFallback;
    final sn = (preview.senderName ?? '').trim();
    final isRoom = widget.convoId.startsWith('group:');
    final tick = _tickFor(preview);
    final thumb = _thumbFor(preview);
    Widget? leading;
    if (thumb != null) {
      leading = thumb;
    } else if (preview.kind == ChatListPreviewKind.photo &&
        preview.imageBlobIds.isNotEmpty) {
      leading = _PhotoMiniCircle(
        controller: widget.controller,
        blobId: preview.imageBlobIds.first,
        size: 18,
        square: true,
      );
    } else if (preview.kind != ChatListPreviewKind.text) {
      leading = Icon(
        preview.isVideo
            ? AppIcons.video
            : switch (preview.kind) {
                ChatListPreviewKind.voice => AppIcons.mic,
                ChatListPreviewKind.music => AppIcons.musicNote,
                ChatListPreviewKind.file => AppIcons.fileOutline,
                ChatListPreviewKind.photo => AppIcons.photo,
                _ => AppIcons.attach,
              },
        size: 16,
        color: c.accent,
      );
    }
    if (widget.lines >= 2) {
      // Как в Telegram: галочка и миниатюра стоят в начале текста, а текст
      // переносится под них (две строки у чата). Сообщение в две строки —
      // и здесь две строки; длинное слово рвётся по буквам.
      final lined = preview.kind == ChatListPreviewKind.text &&
              (preview.textLines ?? '').isNotEmpty &&
              !(isRoom && sn.isNotEmpty)
          ? preview.textLines!
          : text;
      final shown = chatPreviewBreakable(lined);
      final body = Text.rich(
        TextSpan(
          children: [
            if (tick != ChatListTick.none)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: ChatListTickGlyph(key: ValueKey(tick), tick: tick),
              ),
            if (leading != null) ...[
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: leading,
                ),
              ),
            ],
            TextSpan(text: shown),
          ],
        ),
        maxLines: isRoom && sn.isNotEmpty ? 1 : widget.lines,
        overflow: TextOverflow.ellipsis,
        style: textStyle.copyWith(height: 1.25),
      );
      if (isRoom && sn.isNotEmpty) {
        // Комната — три ряда: название (в строке выше), кто написал, текст.
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(height: 1.25, color: c.name),
            ),
            body,
          ],
        );
      }
      return body;
    }
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: ChatListTickGlyph(key: ValueKey(tick), tick: tick),
        ),
        if (leading != null) ...[leading, const SizedBox(width: 4)],
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (isRoom && sn.isNotEmpty)
                  TextSpan(
                    text: '$sn: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: unread ? c.name : c.previewOn,
                    ),
                  ),
                TextSpan(text: text),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ],
    );
  }

  /// Мини-превью фото и видео в строке (06.12.2026): скачанный снимок, а если
  /// его нет — миниатюра, которую отправитель положил в само сообщение. Нет
  /// ни того, ни другого — `null` (значок, как раньше). Только в виде
  /// «как в Telegram» ([ChatListSubtitlePreview.lines] ≥ 2).
  Widget? _thumbFor(ChatListPreview p) {
    if (widget.lines < 2) return null;
    final media = p.kind == ChatListPreviewKind.photo || p.isVideo;
    if (!media) return null;
    final blob = p.kind == ChatListPreviewKind.photo && p.imageBlobIds.isNotEmpty
        ? p.imageBlobIds.first
        : null;
    final bytes = _decodeThumb(p.thumbB64);
    if (blob == null && bytes == null) return null;
    return _ListMediaThumb(
      controller: widget.controller,
      blobId: blob,
      thumb: bytes,
      video: p.isVideo,
    );
  }

  static final Map<String, Uint8List?> _thumbCache = <String, Uint8List?>{};

  static Uint8List? _decodeThumb(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    if (_thumbCache.containsKey(b64)) return _thumbCache[b64];
    Uint8List? out;
    try {
      out = base64Decode(b64);
    } catch (_) {}
    if (_thumbCache.length > 200) _thumbCache.remove(_thumbCache.keys.first);
    _thumbCache[b64] = out;
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChatListPreview>(
      future: _future,
      initialData: _preview,
      builder: (context, snap) {
        final preview = snap.data;
        if (widget.rowV2) return _buildV2(context, preview);
        final subStyle = TextStyle(
          fontSize: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
        if (preview == null || preview.kind == ChatListPreviewKind.empty) {
          return Text(
            widget.subtitleFallback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subStyle,
          );
        }

        final label = _formatLabel(context, preview);
        final sn = (preview.senderName ?? '').trim();
        final isRoom = widget.convoId.startsWith('group:');
        Widget? senderPrefix;
        if (isRoom && sn.isNotEmpty) {
          senderPrefix = Text(
            '$sn: ',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          );
        }

        if (preview.kind == ChatListPreviewKind.text) {
          final text = label.isNotEmpty ? label : widget.subtitleFallback;
          if (senderPrefix != null) {
            return Row(
              children: [
                senderPrefix,
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: subStyle,
                  ),
                ),
              ],
            );
          }
          return Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subStyle,
          );
        }

        Widget leading;
        if (preview.kind == ChatListPreviewKind.photo &&
            preview.imageBlobIds.isNotEmpty) {
          leading = Padding(
            padding: const EdgeInsets.only(top: 1),
            child: _StraightPhotoMiniPreview(
              controller: widget.controller,
              blobIds: preview.imageBlobIds,
            ),
          );
        } else {
          final icon = switch (preview.kind) {
            ChatListPreviewKind.music => AppIcons.musicNote,
            ChatListPreviewKind.file => AppIcons.fileOutline,
            ChatListPreviewKind.link => AppIcons.attach,
            _ => AppIcons.attach,
          };
          leading = Icon(icon, size: 16);
        }

        final text = label.isNotEmpty ? label : widget.subtitleFallback;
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
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DefaultTextStyle.of(
                  context,
                ).style.copyWith(fontSize: 14, color: accentColor),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StraightPhotoMiniPreview extends StatelessWidget {
  const _StraightPhotoMiniPreview({
    required this.controller,
    required this.blobIds,
  });

  final AppController controller;
  final List<String> blobIds;

  @override
  Widget build(BuildContext context) {
    final unique = blobIds
        .map((blobId) => blobId.trim())
        .where((blobId) => blobId.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final ids = unique.take(3).toList(growable: false);
    if (ids.isEmpty) {
      return const Icon(AppIcons.photo, size: 16);
    }

    const thumbSize = 16.0;
    const gap = 1.25;
    final width = (thumbSize * ids.length) + (gap * (ids.length - 1));

    return SizedBox(
      width: width,
      height: thumbSize,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < ids.length; index++) ...[
            if (index > 0) const SizedBox(width: gap),
            _PhotoMiniCircle(
              controller: controller,
              blobId: ids[index],
              size: thumbSize,
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoMiniCircle extends StatefulWidget {
  const _PhotoMiniCircle({
    required this.controller,
    required this.blobId,
    required this.size,
    this.square = false,
  });

  final AppController controller;
  final String blobId;
  final double size;

  /// Макет 3b: квадрат со скруглением 5 вместо кружка.
  final bool square;

  @override
  State<_PhotoMiniCircle> createState() => _PhotoMiniCircleState();
}

class _PhotoMiniCircleState extends State<_PhotoMiniCircle> {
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
  void didUpdateWidget(covariant _PhotoMiniCircle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blobId != widget.blobId) {
      _file = _fileCache[widget.blobId];
      _future = _load();
    }
  }

  Future<File?> _load() async {
    final file = await widget.controller.cachedAttachmentFileByBlobId(
      widget.blobId,
    );
    _fileCache[widget.blobId] = file;
    if (mounted) {
      setState(() {
        _file = file;
      });
    }
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: widget.size,
      height: widget.size,
      padding: const EdgeInsets.all(0.45),
      decoration: BoxDecoration(
        shape: widget.square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: widget.square ? BorderRadius.circular(5) : null,
        color: cs.surface.withValues(alpha: 0.96),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.42),
          width: 0.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.square ? 4.5 : widget.size / 2,
        ),
        child: FutureBuilder<File?>(
          future: _future,
          initialData: _file,
          builder: (context, snap) {
            final file = snap.data;
            if (file == null || !file.existsSync()) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.92),
                ),
                child: Icon(
                  AppIcons.photo,
                  size: widget.size * 0.58,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.76),
                ),
              );
            }
            return Image.file(
              file,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, _, _) => const BrokenMediaBox(iconSize: 10),
            );
          },
        ),
      ),
    );
  }
}

/// Квадратик 18 со скруглением 4 в строке списка: снимок с диска (если уже
/// скачан) или миниатюра отправителя; у видео — маленький «▶» поверх.
/// Декодируется в размер квадрата, а не целым снимком.
class _ListMediaThumb extends StatefulWidget {
  const _ListMediaThumb({
    required this.controller,
    required this.blobId,
    required this.thumb,
    required this.video,
  });

  final AppController controller;
  final String? blobId;
  final Uint8List? thumb;
  final bool video;

  static const double size = 18;

  @override
  State<_ListMediaThumb> createState() => _ListMediaThumbState();
}

class _ListMediaThumbState extends State<_ListMediaThumb> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _ListMediaThumb old) {
    super.didUpdateWidget(old);
    if (old.blobId != widget.blobId) {
      _file = null;
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.blobId;
    if (id == null || id.isEmpty) return;
    final cached = _PhotoMiniCircleState._fileCache[id];
    if (cached != null) {
      _file = cached;
      return;
    }
    try {
      final f = await widget.controller.cachedAttachmentFileByBlobId(id);
      _PhotoMiniCircleState._fileCache[id] = f;
      if (mounted && f != null) setState(() => _file = f);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    const side = _ListMediaThumb.size;
    // Ширина с запасом ×3: у широкого снимка высота после уменьшения не
    // должна стать меньше квадрата (иначе «обложка» растянет и размоет).
    final px = (side * MediaQuery.devicePixelRatioOf(context) * 3).round();
    final cs = Theme.of(context).colorScheme;
    final f = _file;
    final Widget image = f != null
        ? Image.file(
            f,
            cacheWidth: px,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _fallback(cs),
          )
        : widget.thumb != null
        ? Image.memory(
            widget.thumb!,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => _fallback(cs),
          )
        : _fallback(cs);
    return SizedBox(
      width: side,
      height: side,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          fit: StackFit.expand,
          children: [
            image,
            if (widget.video)
              const Center(
                child: Icon(Icons.play_arrow_rounded, size: 12, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fallback(ColorScheme cs) => ColoredBox(
    color: cs.surfaceContainerHighest.withValues(alpha: 0.92),
    child: Icon(
      widget.video ? AppIcons.video : AppIcons.photo,
      size: 11,
      color: cs.onSurfaceVariant.withValues(alpha: 0.76),
    ),
  );
}
