// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import '../../../l10n/app_localizations.dart';
import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../../diagnostics/diag_log.dart';
import '../../../links/link_preview_draft.dart';
import '../design/tokens.dart';
import '../primitives/desktop_snackbar.dart';
import 'desktop_mentions.dart';
import 'desktop_voice_recorder.dart';
import 'link_preview_card.dart';
import 'outgoing_media.dart' show DesktopClipboardMedia;
import '../services/desktop_ui_prefs.dart';
import '../primitives/glass.dart';
import '../primitives/avatar.dart';
import '../primitives/desktop_button.dart';
import '../primitives/desktop_tooltip.dart';
import '../primitives/hover_listener.dart';
import '../primitives/motion_widgets.dart';

/// Reply / Edit context displayed above the composer.
///
/// Carries the target message's logical [payloadEventId] so that, on send, the
/// thread can route a reply through `sendMessage(replyToPayloadEventId: …)` or
/// an edit through `editTextMessage(payloadEventId: …)`. Without it the reply
/// target / edit target is lost and the action silently no-ops (reply) or
/// duplicates the message (edit).
class ComposerContext {
  const ComposerContext.reply({
    required this.authorName,
    required this.preview,
    this.payloadEventId,
  }) : isEdit = false;
  const ComposerContext.edit({required this.preview, this.payloadEventId})
    : authorName = '',
      isEdit = true;
  final String authorName;
  final String preview;
  final bool isEdit;

  /// Logical payload-event id of the message being replied to / edited.
  final String? payloadEventId;
}

/// Отправить записанное голосовое: путь к `.m4a`, длительность и волна (см.
/// `desktop_voice_recorder.dart`). Когда отправка кончилась — удачно или
/// нет, — поле ввода удаляет файл само.
typedef DesktopSendVoice =
    Future<void> Function(String path, int durationMs, List<int> waveform);

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.onSend,
    this.onScheduleSend,
    this.onAttach,
    this.onEmoji,
    this.onVoice,
    this.onSendVoice,
    this.onPasteImage,
    this.onPasteFiles,
    this.onTypingActivity,
    this.context,
    this.onClearContext,
    this.attachAnchorKey,
    this.emojiAnchorKey,
    this.placeholder,
    this.topicTitle,
    this.mentionTargets = const <DesktopMentionTarget>[],
    this.autofocus = false,
    this.linkPreviewDraft,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;

  /// Спросить время и отправить отложенно. Возвращает `true`, если время
  /// выбрано и сообщение поставлено в очередь, — тогда поле чистится.
  final Future<bool> Function(String text)? onScheduleSend;

  /// E7: an image pasted from the clipboard (Cmd/Ctrl+V). When wired, the
  /// composer intercepts paste, and if the clipboard holds an image it hands
  /// the bytes here instead of pasting text; plain text still pastes normally.
  final ValueChanged<Uint8List>? onPasteImage;

  /// ⌘V со скопированными в Finder файлами — их пути.
  final ValueChanged<List<String>>? onPasteFiles;

  /// E9: fired on each keystroke while the field is non-empty, so the host can
  /// emit a (throttled) typing signal to the peer.
  final VoidCallback? onTypingActivity;
  final VoidCallback? onAttach;
  final VoidCallback? onEmoji;
  final VoidCallback? onVoice;

  /// E7: a recorded voice note is ready to send — receives the temp file path
  /// (AAC-LC `.m4a`, like the phone), its duration in ms and its waveform.
  /// When wired, the mic button records instead of invoking [onVoice].
  final DesktopSendVoice? onSendVoice;
  final ComposerContext? context;
  final VoidCallback? onClearContext;
  final GlobalKey? attachAnchorKey;
  final GlobalKey? emojiAnchorKey;
  /// Пусто — берём подпись из переводов при отрисовке.
  final String? placeholder;

  /// Тема, в которую уходит сообщение. `null` — «Общий» или личная переписка.
  ///
  /// 🔴 ДО ЭТОГО ТЕМА ЖИЛА ТОЛЬКО В ПЛЕЙСХОЛДЕРЕ — и исчезала с первым же
  /// набранным символом. Самая дорогая ошибка в мессенджере с темами —
  /// написать не туда, а подсказка пропадала ровно в тот момент, когда
  /// человек начинал писать.
  final String? topicTitle;

  /// Кого можно позвать через «@». Пусто — подстановки нет вовсе (личная
  /// переписка, комната без загруженного состава).
  final List<DesktopMentionTarget> mentionTargets;

  final bool autofocus;

  /// Карточка ссылки, которая уйдёт вместе с сообщением, — над полем, как
  /// карточка ответа. `null` — превью выключены или идёт правка.
  final OutgoingLinkPreviewDraft? linkPreviewDraft;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  /// Подписи поля ввода.
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  final _focus = FocusNode();
  bool _hasText = false;

  // E7 voice recording (AAC-LC `.m4a` + waveform → a voice note everywhere).
  DesktopVoiceRecorder? _recorder;
  bool _recording = false;

  /// Голосовое, которое не ушло (01.12.2026): запись больше не стирается при
  /// сбое — над полем полоса «Голосовое не отправлено» с повтором и
  /// удалением. Живёт, пока открыта переписка (поле ввода — её).
  ({String path, int durMs, List<int> waveform})? _unsentVoice;
  bool _voiceRetrying = false;

  /// Запись начинается: проверки и запуск ждут систему. Второе нажатие в это
  /// время раньше заводило вторую запись — два таймера и два файла.
  bool _recStarting = false;
  Timer? _recTimer;
  int _recMs = 0;
  String? _recPath;
  StreamSubscription<double>? _recLevels;
  final List<double> _recSamples = <double>[];
  static const int _recMinMs = 700;

  @override
  void initState() {
    super.initState();
    // Seed from the controller so a pre-loaded draft shows Send (not the mic)
    // on first build — the change listener fires only on later edits.
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onChange);
    // 🔴 РАМКА ФОКУСА БЫЛА НАПИСАНА, НО НЕ ПЕРЕРИСОВЫВАЛАСЬ.
    //
    // Цвет рамки читает `_focus.hasFocus`, а подписки на узел не было ни
    // одной: `TextField` перестраивает себя сам, но рамку рисует контейнер
    // ВОКРУГ него — из `build` этого состояния. Поэтому акцент появлялся не
    // по щелчку в поле, а с первым набранным символом (его перерисовывал
    // `_onChange`), и пропадал не по уходу фокуса, а когда что-то ещё
    // случайно перестраивало композер.
    _focus.addListener(_onFocus);
    widget.linkPreviewDraft?.addListener(_onLinkDraft);
    // Записи, брошенные падением или выключением посреди записи, — прочь;
    // один раз за запуск (30.09.2026).
    unawaited(DesktopVoiceFiles.sweepOnce());
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(Composer old) {
    super.didUpdateWidget(old);
    if (!identical(old.linkPreviewDraft, widget.linkPreviewDraft)) {
      old.linkPreviewDraft?.removeListener(_onLinkDraft);
      widget.linkPreviewDraft?.addListener(_onLinkDraft);
    }
    // 🔴 Выбрали «Ответить» или «Изменить» — курсор в поле, как в Telegram
    // (30.09.2026). Раньше карточка ответа появлялась, а печатать было некуда:
    // фокус оставался на ленте, и первое нажатие клавиши уходило в никуда.
    if (widget.context != null && !identical(old.context, widget.context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  /// Появилась или пропала карточка ссылки — меняется форма поля (скругление
  /// сверху уходит к карточке).
  void _onLinkDraft() {
    if (mounted) setState(() {});
  }

  bool get _linkBarVisible {
    final d = widget.linkPreviewDraft;
    return d != null && (d.preview != null || d.loading);
  }

  void _onChange() {
    final has = widget.controller.text.trim().isNotEmpty;
    if (has != _hasText) setState(() => _hasText = has);
    if (has) widget.onTypingActivity?.call();
    _syncMentions();
  }

  // ── Подстановка участников по «@» ────────────────────────────────────────
  //
  // Без неё нужный ярлык не набрать: он собирается из имени по правилам
  // (пробелы в подчёркивания, знаки прочь), и угадать «@Игорь_Петров» по
  // виду «Игорь Петров» человек не обязан. А не угадав — отправит обычный
  // текст, и позванный об этом не узнает.

  List<DesktopMentionTarget> _mentionMatches = const <DesktopMentionTarget>[];
  DesktopMentionDraft? _mentionDraft;
  int _mentionCursor = 0;

  /// Человек закрыл список Escape'ом — не открывать его снова, пока он не
  /// начнёт новое «@». Иначе Escape не закрывал бы ничего.
  bool _mentionDismissed = false;

  void _syncMentions() {
    if (widget.mentionTargets.isEmpty) {
      if (_mentionDraft != null) setState(() => _mentionDraft = null);
      return;
    }
    final v = widget.controller.value;
    final sel = v.selection;
    final draft = (sel.isValid && sel.isCollapsed)
        ? desktopMentionDraft(text: v.text, caret: sel.baseOffset)
        : null;
    if (draft == null) {
      _mentionDismissed = false;
      if (_mentionDraft != null) {
        setState(() {
          _mentionDraft = null;
          _mentionMatches = const <DesktopMentionTarget>[];
        });
      }
      return;
    }
    if (_mentionDismissed) return;
    final matches = desktopMentionMatches(
      targets: widget.mentionTargets,
      query: draft.query,
    );
    setState(() {
      _mentionDraft = matches.isEmpty ? null : draft;
      _mentionMatches = matches;
      if (_mentionCursor >= matches.length) _mentionCursor = 0;
    });
  }

  void _applyMention(DesktopMentionTarget t) {
    final draft = _mentionDraft;
    if (draft == null) return;
    final text = widget.controller.text;
    // Пробел после ярлыка ставим сами: без него следующее слово прилипнет к
    // имени, и разбор на отправке упоминания уже не увидит — у него граница
    // обязана быть разделителем.
    final inserted = '${t.token} ';
    final next = text.replaceRange(draft.start, draft.end, inserted);
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(
        offset: draft.start + inserted.length,
      ),
    );
    setState(() {
      _mentionDraft = null;
      _mentionMatches = const <DesktopMentionTarget>[];
      _mentionCursor = 0;
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _focus.removeListener(_onFocus);
    widget.linkPreviewDraft?.removeListener(_onLinkDraft);
    _recTimer?.cancel();
    unawaited(_recLevels?.cancel());
    // Ушли из переписки посреди записи (поле ввода живёт, пока открыта его
    // переписка): запись выбрасываем, а не оставляем на диске. Запись, что
    // ещё только начинается, уберёт сам [_startRecording].
    final rec = _recorder;
    final path = _recPath;
    if (_recording) {
      unawaited(() async {
        try {
          await rec?.cancel();
        } catch (_) {}
        await DesktopVoiceFiles.delete(path);
        await rec?.dispose();
      }());
    } else if (!_recStarting) {
      unawaited(rec?.dispose());
    }
    // Неотправленное голосовое уходит вместе с перепиской: файл не
    // оставляем на диске без хозяина.
    final unsent = _unsentVoice;
    if (unsent != null) unawaited(DesktopVoiceFiles.delete(unsent.path));
    _focus.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (_recording || _recStarting) return;
    _recStarting = true;
    final rec = _recorder ??= DesktopVoiceRecorder.create();
    String? path;
    try {
      // 🔴 Раньше любая беда глоталась пустым `catch`, и кнопка микрофона
      // просто не делала ничего. Теперь — проверки до записи и слова.
      final failure = await desktopVoicePreflight(rec);
      if (failure != null) {
        _voiceFailed(failure);
        return;
      }
      if (!mounted) return;
      path = await DesktopVoiceFiles.newPath();
      await rec.start(path);
      if (!mounted) {
        // Переписку закрыли, пока запись начиналась.
        try {
          await rec.cancel();
        } catch (_) {}
        await DesktopVoiceFiles.delete(path);
        return;
      }
      _recSamples.clear();
      _recLevels = rec
          .amplitudeDb(const Duration(milliseconds: 90))
          .listen(
            (db) => _recSamples.add(desktopVoiceLevel(db)),
            onError: (Object _) {},
          );
      setState(() {
        _recording = true;
        _recPath = path;
        _recMs = 0;
      });
      _recTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (mounted) setState(() => _recMs += 200);
      });
    } catch (e) {
      await DesktopVoiceFiles.delete(path);
      _voiceFailed(DesktopVoiceFailure.startFailed, e);
    } finally {
      _recStarting = false;
      // Поле ввода закрыли, пока запись начиналась: его `dispose` оставил
      // микрофон нам.
      if (!mounted) unawaited(rec.dispose());
    }
  }

  void _voiceFailed(DesktopVoiceFailure why, [Object? error]) {
    logDesktopVoiceFailure(why, error);
    if (!mounted) return;
    DesktopSnackbar.show(
      context,
      message: desktopVoiceFailureText(why, l10n),
      kind: DSnackKind.error,
    );
  }

  Future<void> _stopRecording({required bool send}) async {
    // Признак записи снимаем СРАЗУ: второе «отправить» (Enter и щелчок почти
    // разом) раньше доходило сюда, пока шла остановка, и голосовое уходило
    // дважды.
    if (!_recording) return;
    _recTimer?.cancel();
    _recTimer = null;
    unawaited(_recLevels?.cancel());
    _recLevels = null;
    final durMs = _recMs;
    final waveform = buildDesktopVoiceWaveform(_recSamples);
    _recSamples.clear();
    final recordedPath = _recPath;
    _recPath = null;
    if (mounted) {
      setState(() => _recording = false);
    } else {
      _recording = false;
    }
    String? path;
    try {
      path = await _recorder?.stop();
    } catch (_) {
      path = null;
    }
    path ??= recordedPath;
    final onSend = widget.onSendVoice;
    if (!send || durMs < _recMinMs || path == null || onSend == null) {
      await DesktopVoiceFiles.delete(path);
      return;
    }
    await _sendVoiceFile(path, durMs, waveform);
  }

  /// Отправить записанное. Ушло — файл больше не нужен (личная переписка
  /// прочитала байты, комната скопировала их в свой кэш). Не ушло — запись
  /// ОСТАЁТСЯ и ждёт повтора: раньше она стиралась и при сбое, и голосовое
  /// пропадало безвозвратно.
  Future<void> _sendVoiceFile(
    String path,
    int durMs,
    List<int> waveform,
  ) async {
    final onSend = widget.onSendVoice;
    if (onSend == null) {
      await DesktopVoiceFiles.delete(path);
      return;
    }
    try {
      await onSend(path, durMs, waveform);
      final old = _unsentVoice;
      if (old != null && old.path == path && mounted) {
        setState(() => _unsentVoice = null);
      }
      await DesktopVoiceFiles.delete(path);
    } catch (e) {
      DiagLog.event('voice', 'send_failed', <String, Object?>{
        'error': e.runtimeType.toString(),
      });
      final previous = _unsentVoice;
      if (!mounted) {
        await DesktopVoiceFiles.delete(path);
        return;
      }
      setState(
        () => _unsentVoice = (path: path, durMs: durMs, waveform: waveform),
      );
      // Новая неудачная запись заменяет прежнюю — прежняя не копится на диске.
      if (previous != null && previous.path != path) {
        await DesktopVoiceFiles.delete(previous.path);
      }
    }
  }

  Future<void> _retryUnsentVoice() async {
    final v = _unsentVoice;
    if (v == null || _voiceRetrying) return;
    setState(() => _voiceRetrying = true);
    try {
      await _sendVoiceFile(v.path, v.durMs, v.waveform);
    } finally {
      if (mounted) setState(() => _voiceRetrying = false);
    }
  }

  Future<void> _discardUnsentVoice() async {
    final v = _unsentVoice;
    if (v == null) return;
    setState(() => _unsentVoice = null);
    await DesktopVoiceFiles.delete(v.path);
  }

  Widget _unsentVoiceBar(DColorSet c) {
    final l10n = AppLocalizations.of(context)!;
    Widget action(String label, VoidCallback? onTap, {bool danger = false}) =>
        HoverListener(
          onTap: onTap,
          builder: (ctx, hovered, pressed) => DPressScale(
            pressed: pressed,
            scale: 0.94,
            child: AnimatedContainer(
              duration: DMotion.fast,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (danger ? c.danger : c.accentPrimary).withValues(
                  alpha: hovered ? 0.22 : 0.12,
                ),
                borderRadius: BorderRadius.circular(DRadii.pill),
              ),
              child: Text(
                label,
                style: DType.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: danger ? c.danger : c.accentPrimary,
                ),
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 2),
      child: Row(
        children: [
          Icon(FluentIcons.mic_off_24_regular, size: 16, color: c.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.desktopVoiceNotSent,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DType.caption.copyWith(color: c.textPrimary),
            ),
          ),
          action(l10n.uploadRetry, _voiceRetrying ? null : _retryUnsentVoice),
          const SizedBox(width: 6),
          action(l10n.delete, () => unawaited(_discardUnsentVoice()),
              danger: true),
        ],
      ),
    );
  }

  static String _fmtRec(int ms) {
    final s = ms ~/ 1000;
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  /// Сколько раз отправляли — по нему самолётик на кнопке улетает и при
  /// отправке клавишей, а не только щелчком (05.10.2026).
  int _sendTick = 0;

  void _trySend() {
    final txt = widget.controller.text.trim();
    if (txt.isEmpty) return;
    widget.onSend(txt);
    widget.controller.clear();
    if (mounted) setState(() => _sendTick++);
  }

  /// Отложенная отправка. Поле чистим ТОЛЬКО когда время выбрано: передумав,
  /// человек обязан найти набранное на месте.
  Future<void> _trySendLater() async {
    final ask = widget.onScheduleSend;
    if (ask == null) return;
    final txt = widget.controller.text.trim();
    if (txt.isEmpty) return;
    final sent = await ask(txt);
    if (!mounted || !sent) return;
    widget.controller.clear();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    // 🔴 СПИСОК УЧАСТНИКОВ ЗАБИРАЕТ КЛАВИШИ ПЕРВЫМ, пока он открыт.
    //
    // Иначе Enter отправлял бы сообщение с недонабранным «@иг» вместо того,
    // чтобы подставить выбранного, а стрелки уводили бы курсор в тексте
    // мимо списка.
    if (_mentionDraft != null && _mentionMatches.isNotEmpty) {
      if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
        setState(
          () => _mentionCursor = (_mentionCursor + 1) % _mentionMatches.length,
        );
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
        setState(
          () => _mentionCursor =
              (_mentionCursor - 1 + _mentionMatches.length) %
              _mentionMatches.length,
        );
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.enter ||
          e.logicalKey == LogicalKeyboardKey.numpadEnter ||
          e.logicalKey == LogicalKeyboardKey.tab) {
        _applyMention(_mentionMatches[_mentionCursor]);
        return KeyEventResult.handled;
      }
      if (e.logicalKey == LogicalKeyboardKey.escape) {
        // Закрываем список, а не карточку ответа: закрывается то, что
        // человек открыл последним.
        setState(() {
          _mentionDismissed = true;
          _mentionDraft = null;
          _mentionMatches = const <DesktopMentionTarget>[];
        });
        return KeyEventResult.handled;
      }
    }
    // E7: Cmd/Ctrl+V — intercept so a clipboard IMAGE attaches instead of
    // doing nothing. Only when paste-image is wired, so plain-text contexts
    // keep the TextField's native paste. _handlePaste falls back to text.
    final isPaste =
        e.logicalKey == LogicalKeyboardKey.keyV &&
        (HardwareKeyboard.instance.isMetaPressed ||
            HardwareKeyboard.instance.isControlPressed);
    if (isPaste &&
        (widget.onPasteImage != null || widget.onPasteFiles != null)) {
      unawaited(_handlePaste());
      return KeyEventResult.handled;
    }
    final isEnter =
        e.logicalKey == LogicalKeyboardKey.enter ||
        e.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    // The «Enter отправляет сообщение» setting used to be a dead switch —
    // Enter always sent. It now decides which of Enter / Shift+Enter sends and
    // which inserts a newline; returning `ignored` lets the TextField insert
    // the newline itself.
    final sendOnThisChord = shouldSendOnEnter(
      enterToSend: DesktopUiPrefs.enterToSend.value,
      shiftPressed: shift,
    );
    if (!sendOnThisChord) return KeyEventResult.ignored;
    _trySend();
    return KeyEventResult.handled;
  }

  /// E7 paste handler: image on the clipboard → attach via [onPasteImage];
  /// otherwise replicate a plain-text paste at the caret (since we consumed
  /// the key event to get first crack at the image).
  Future<void> _handlePaste() async {
    // 🔴 Сперва файлы, потом картинка: у файла, скопированного в Finder, в
    // буфере лежит ещё и его значок — см. [DesktopClipboardMedia.files].
    final onFiles = widget.onPasteFiles;
    if (onFiles != null) {
      final paths = await DesktopClipboardMedia.files();
      if (!mounted) return;
      if (paths.isNotEmpty) {
        onFiles(paths);
        return;
      }
    }
    final onImage = widget.onPasteImage;
    if (onImage != null) {
      final img = await DesktopClipboardMedia.image();
      if (!mounted) return;
      if (img != null) {
        onImage(img);
        return;
      }
    }
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (!mounted) return;
      final text = data?.text;
      if (text == null || text.isEmpty) return;
      final ctl = widget.controller;
      final sel = ctl.selection;
      final start = sel.isValid ? sel.start : ctl.text.length;
      final end = sel.isValid ? sel.end : ctl.text.length;
      final newText = ctl.text.replaceRange(start, end, text);
      ctl.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start + text.length),
      );
    } catch (_) {
      // best-effort
    }
  }

  Widget _recordingBar(DColorSet c) {
    // 🔴 Escape во время записи — отменить запись, как в Telegram (30.09.2026).
    // Поле ввода на время записи убрано, фокус с ним уходил, и Escape
    // доставался окну: оно закрывало переписку, а запись обрывалась молча.
    // Полоса записи сама берёт фокус; Enter — отправить.
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(_stopRecording(send: false)),
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            unawaited(_stopRecording(send: true)),
      },
      child: Focus(
        autofocus: true,
        child: _recordingRow(c),
      ),
    );
  }

  Widget _recordingRow(DColorSet c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          DesktopIconButton(
            icon: FluentIcons.delete_24_regular,
            tooltip: l10n.desktopComposerCancelRec,
            onPressed: () => unawaited(_stopRecording(send: false)),
          ),
          const SizedBox(width: 8),
          // Точка записи мягко «дышит» — ровно в такт часам записи, без своей
          // бесконечной анимации (05.10.2026).
          AnimatedOpacity(
            opacity: (_recMs ~/ 800).isEven ? 1 : 0.35,
            duration: DMotion.of(context, const Duration(milliseconds: 700)),
            curve: DMotion.easeInOut,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.danger,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: c.danger.withValues(alpha: 0.45),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            l10n.desktopComposerRecording(_fmtRec(_recMs)),
            style: DType.body.copyWith(color: c.textPrimary),
          ),
          const Spacer(),
          _RoundIcon(
            icon: FluentIcons.send_24_filled,
            color: c.accentPrimary,
            tooltip: l10n.desktopComposerSendVoice,
            onTap: () => unawaited(_stopRecording(send: true)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    return AnimatedContainer(
      duration: DMotion.fast,
      // 🔴 Поле ввода СЖАТО по высоте, и это не экономия ради экономии.
      //
      // Было 56 точек минимальной высоты плюс 12 снизу — под однострочное
      // сообщение отдавалась полоса в 80 точек, то есть примерно полторы
      // строки переписки на каждом экране. У поля ввода нет содержимого,
      // которое стоило бы этой высоты: оно пустое большую часть времени.
      //
      // Размеры взяты из макета: 52 точки поля, 10 снизу. Кнопки внутри при
      // этом не уменьшены — по ним попадают мышью.
      //
      // 🔴 28.09.2026, владелец: «островки должны быть меньше и более
      // закруглённые, а информация и кнопки внутри — не меньше». Край 12,
      // как у шапки, а не 16: оба островка стоят на одной вертикали.
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      // 🔴 ВОКРУГ ПОЛЯ ВВОДА НЕТ НИКАКОЙ ПАНЕЛИ (13.09.2026, макет владельца).
      //
      // Было: сплошная плашка цвета переписки с чертой сверху. Она отрезала
      // низ окна ровной линией, и лента упиралась в неё, как в пол. В макете
      // поле ввода ПЛАВАЕТ над перепиской: вокруг него прозрачно, сообщения
      // уходят под него и гаснут в затенении у нижней границы.
      //
      // Затенение рисует не поле ввода, а сама лента — см. `_bottomFade` в
      // `chat_thread_panel.dart`: оно должно лежать ПОД полем и НАД
      // сообщениями, а изнутри поля этого слоя не построить.
      //
      // 🔴 ПОДТВЕРЖДЕНО ПОВТОРНО 15.09.2026. Исходник макета от 14.09 рисует
      // под полем подложку `rgba(10,14,20,.8)` с чертой сверху — то есть
      // прямо обратное. Владельцу задан вопрос в лоб («плавает или лежит на
      // подложке?»), ответ: ПЛАВАЕТ.
      //
      // Одно с другим не складывается: подложка и затенение ленты дают
      // двойной пол — сперва градиент, потом ещё и сплошная полоса с чертой.
      // Поэтому расхождение с макетом здесь осознанное, а не забытое.
      decoration: const BoxDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_mentionDraft != null && _mentionMatches.isNotEmpty)
            _MentionList(
              items: _mentionMatches,
              cursor: _mentionCursor,
              onPick: _applyMention,
              onHover: (i) => setState(() => _mentionCursor = i),
            ),
          // 🔴 ПОЛЕ ВВОДА — ОДИН ОСТРОВОК МАТОВОГО СТЕКЛА (24.09.2026).
          //
          // Превью ссылки, карточка ответа и само поле были тремя плашками с
          // общей рамкой, каждая со своей заливкой. Теперь это одно стекло,
          // как у телефона: лента под ним видна размытой. Рамка — только в
          // фокусе, цвета акцента; в покое край задаёт само стекло.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
          Expanded(
          child: _GlassFrame(
            focused: _focus.hasFocus,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          // Карточка ссылки — над карточкой ответа: ответ ближе к полю, потому
          // что относится к набираемому, а карточка — к ссылке внутри него.
          //
          // Обе карточки РАСКРЫВАЮТСЯ над полем и сворачиваются обратно
          // (05.10.2026): поле плавно растёт, лента над ним плавно уступает
          // место, а не прыгает на высоту карточки.
          DExpand(
            open: _unsentVoice != null,
            alignment: Alignment.bottomCenter,
            child: _unsentVoice != null
                ? _unsentVoiceBar(c)
                : const SizedBox.shrink(),
          ),
          DExpand(
            open: _linkBarVisible,
            alignment: Alignment.bottomCenter,
            child: _linkBarVisible
                ? DesktopLinkPreviewDraftBar(
                    draft: widget.linkPreviewDraft!,
                    frameColor: Colors.transparent,
                    frameWidth: 0,
                    fill: Colors.transparent,
                  )
                : const SizedBox.shrink(),
          ),
          DExpand(
            open: widget.context != null,
            alignment: Alignment.bottomCenter,
            child: widget.context != null
                ? _contextCard(c, widget.context!, roundTop: !_linkBarVisible)
                : const SizedBox.shrink(),
          ),
          Container(
            // Геометрия из макета: содержимое от 34 точек, поля 10/8, то есть
            // внешняя высота около 52; радиус 12.
            //
            // 🔴 Высота ВЛИЯЕТ НА ЗАТЕНЕНИЕ ЛЕНТЫ: она измеряется живьём
            // (`_MeasuredComposer` → `_composerHeight`), и лента резервирует
            // под неё место. Менять её «на глаз» нельзя — проверено, что
            // затенение не прыгает.
            //
            // 🔴 28.09.2026: 46 точек при тех же кнопках 36 и том же тексте
            // 14/20 — сжаты только поля (5 сверху и снизу). Радиус стекла —
            // половина высоты: однострочное поле — таблетка.
            constraints: const BoxConstraints(minHeight: 46, maxHeight: 240),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            // Поле ↔ полоса записи перетекают друг в друга (05.10.2026):
            // старое уезжает и гаснет, новое приезжает на его место.
            child: DSwapSwitcher(
              offset: 0.35,
              child: _recording
                ? KeyedSubtree(
                    key: const ValueKey<String>('rec'),
                    child: _recordingBar(c),
                  )
                : Row(
                    key: const ValueKey<String>('input'),
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: EdgeInsets.zero,
                        child: DesktopIconButton(
                          key: widget.attachAnchorKey,
                          // «+», а не скрепка: в макете слева от поля стоит
                          // именно плюс. Скрепка обещает только файл, плюс —
                          // всё, что можно добавить (фото, файл, и дальше).
                          icon: FluentIcons.add_24_regular,
                          tooltip: l10n.desktopComposerAttach,
                          onPressed: widget.onAttach,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Focus(
                            onKeyEvent: _onKey,
                            child: TextField(
                              controller: widget.controller,
                              focusNode: _focus,
                              autofocus: widget.autofocus,
                              maxLines: 8,
                              minLines: 1,
                              textInputAction: TextInputAction.newline,
                              style: DType.body.copyWith(color: c.textPrimary),
                              cursorColor: c.accentPrimary,
                              cursorWidth: 1.5,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: widget.placeholder ?? l10n.desktopThreadMessageHint,
                                hintStyle: DType.body.copyWith(
                                  color: c.textSecondary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.zero,
                        child: DesktopIconButton(
                          key: widget.emojiAnchorKey,
                          icon: FluentIcons.emoji_24_regular,
                          tooltip: l10n.desktopComposerEmoji,
                          onPressed: widget.onEmoji,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: EdgeInsets.zero,
                        // 🔴 МИКРОФОН И ОТПРАВКА БОЛЬШЕ НЕ ИСКЛЮЧАЮТ ДРУГ
                        // ДРУГА.
                        //
                        // Была одна кнопка на два действия: есть текст —
                        // «отправить», нет текста — «записать». То есть
                        // записать голосовое, не стерев начатый черновик,
                        // было НЕЛЬЗЯ; а стереть его, чтобы добраться до
                        // микрофона, — значит потерять написанное.
                        //
                        // В макете обе кнопки стоят рядом ОДНОВРЕМЕННО, и
                        // именно на кадре с уже набранным текстом.
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _RoundIcon(
                              icon: FluentIcons.mic_24_regular,
                              // 🔴 ПОДСКАЗКА ОБЕЩАЛА УДЕРЖАНИЕ, А РАБОТАЕТ
                              // НАЖАТИЕ. Кнопка запускает запись обычным
                              // нажатием и останавливает её отдельной кнопкой
                              // в полосе записи — ни `onLongPress`, ни
                              // `onLongPressEnd` в этом файле нет вовсе.
                              // Человек жал и держал, ничего не происходило
                              // по отпусканию, и он решал, что запись
                              // сломана.
                              //
                              // Для стола нажатие уместнее удержания:
                              // голосовое на компьютере пишут не
                              // пятисекундное. Поэтому исправлена подпись, а
                              // не поведение.
                              tooltip: l10n.desktopComposerRecordVoice,
                              onTap: widget.onSendVoice != null
                                  ? () => unawaited(_startRecording())
                                  : widget.onVoice,
                            ),
                            // Отправка — отдельным круглым островом справа
                            // от поля (макет «Desktop Islands», 01.12.2026).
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
          const SizedBox(width: 10),
          // Отправка ВИДНА всегда, но без текста погашена: исчезающая кнопка
          // сдвигала бы поле, а главное действие не должно прыгать.
          Padding(
            // Середина кнопки — на середине однострочного поля.
            padding: const EdgeInsets.only(bottom: 2),
            child: _SendButton(
              onTap: _hasText ? _trySend : null,
              onScheduleTap: widget.onScheduleSend == null
                  ? null
                  : _trySendLater,
              launches: _sendTick,
              size: 52,
              round: true,
            ),
          ),
            ],
          ),
          // 🔴 СЛУЖЕБНАЯ СТРОКА ПОД ПОЛЕМ — ТОЛЬКО РАДИ ТЕМЫ (28.09.2026).
          //
          // Владелец: «островки меньше, компактнее и профессиональнее — в
          // стиле Telegram/Discord». Под полем стояла строка «Enter —
          // отправить» с замком — ещё 18 точек под каждым чатом. Ни Telegram,
          // ни Discord такой строки не держат. Её слова не выброшены: подсказка
          // клавиш (она по-прежнему ЧИТАЕТ настройку) и «сквозное шифрование»
          // — в подсказке кнопки «Отправить», куда тянется тот, кто хочет
          // проверить. Строка остаётся только у комнаты с темами: чип темы
          // говорит, КУДА уйдёт сообщение, и прятать его нельзя.
          if ((widget.topicTitle ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DSpace.s),
              child: Row(
                children: [_TopicChip(title: widget.topicTitle!.trim())],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _contextCard(
    DColorSet c,
    ComposerContext ctx, {
    bool roundTop = true,
  }) {
    final icon = ctx.isEdit
        ? FluentIcons.edit_24_regular
        : FluentIcons.arrow_reply_24_regular;
    // Средняя точка, а не тире: в макете «Ответ · Игорь». Тире между словом
    // и именем читается как «Ответ минус Игорь».
    final title = ctx.isEdit ? l10n.desktopComposerEditing : l10n.desktopComposerReplyTo(ctx.authorName);
    return AnimatedSize(
      duration: DMotion.fast,
      child: Container(
        // Отступы из макета: 7 сверху и снизу, 9 слева (под значок) и 10
        // справа.
        padding: const EdgeInsets.fromLTRB(9, 7, 10, 7),
        decoration: BoxDecoration(
          // Внутри стеклянного островка: своей заливки и рамки нет, шов с
          // полем — одна волосяная черта.
          border: Border(bottom: BorderSide(color: c.borderHairline)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Порядок из макета: сперва ЗНАЧОК (он называет, что это —
              // ответ или правка), потом полоска, потом текст. Полоска первой
              // не говорила ничего: цветная черта у левого края есть и у
              // цитаты в пузыре, и у выделенной строки списка.
              // #6FA8F7 — служебный синий ленты: им же набраны имя автора в
              // чужом пузыре и галочки доставки. Сам `accentPrimary` (#3E8BF5)
              // на шаг темнее и на подложке поля читается глуше.
              Icon(icon, size: 17, color: c.deliveryIndicator),
              const SizedBox(width: 9),
              Container(
                width: 2,
                height: 26,
                decoration: BoxDecoration(
                  color: c.deliveryIndicator,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: DType.caption.copyWith(
                        fontSize: 11.5,
                        color: c.deliveryIndicator,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      ctx.preview,
                      style: DType.caption.copyWith(
                        fontSize: 11.5,
                        color: c.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              DesktopIconButton(
                icon: FluentIcons.dismiss_24_regular,
                tooltip: l10n.desktopComposerCancelAction,
                size: 26,
                iconSize: 16,
                // · Скруглённый квадрат, а не таблетка (макет): значок стоит
                // ВНУТРИ карточки с радиусом 12, и кружок в её углу спорил с
                // её собственной формой.
                radius: DRadii.r8,
                onPressed: widget.onClearContext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Кнопка отправки — залитая градиентом, как в макете.
///
/// 🔴 Единственное действие поля ввода, ради которого поле и существует.
/// Прозрачным кружком среди таких же прозрачных кружков оно ничем не
/// отличалось от «прикрепить» и «эмодзи» — то есть главное действие выглядело
/// как служебное. Заливка тем же градиентом, что у своих пузырей, связывает
/// кнопку с тем, что она производит.
class _SendButton extends StatefulWidget {
  const _SendButton({
    required this.onTap,
    this.onScheduleTap,
    this.launches = 0,
    this.size = 34,
    this.round = false,
  });

  /// Сторона кнопки.
  final double size;

  /// Круглый остров со стрелкой вверх (макет «Desktop Islands»): без текста —
  /// матовое стекло, с текстом — заливка акцентом.
  final bool round;

  final VoidCallback? onTap;

  /// Счётчик отправок поля: сменился — самолётик улетает.
  final int launches;

  final VoidCallback? onScheduleTap;

  @override
  State<_SendButton> createState() => _SendButtonState();
}

/// 🔴 ОТПРАВКА — ДВИЖЕНИЕ, А НЕ ЩЕЛЧОК (05.10.2026, «всё плавным и
/// дорогим»).
///
/// Без текста кнопка чуть меньше и погашена; с первой буквой — подрастает
/// и загорается: готова. Нажатие вжимает её, а самолётик УЛЕТАЕТ вверх
/// вправо, и на его место из-за угла влетает новый: видно, что сообщение
/// ушло, ещё до того, как оно появилось в ленте.
class _SendButtonState extends State<_SendButton> {
  void _send() => widget.onTap?.call();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    final onTap = widget.onTap;
    final enabled = onTap != null;
    final current = ValueKey<int>(widget.launches);
    return ValueListenableBuilder<bool>(
      valueListenable: DesktopUiPrefs.enterToSend,
      builder: (ctx, enterToSend, child) => DesktopTooltip(
        message: enabled
            ? '${enterToSend ? l10n.desktopComposerSendHint : l10n.desktopComposerSendHintShift}'
                '\n${l10n.desktopSecurityE2ee}'
            : l10n.desktopComposerWriteFirst,
        child: child!,
      ),
      child: HoverListener(
        onTap: enabled ? _send : null,
        onSecondaryTapDown: (enabled && widget.onScheduleTap != null)
            ? (_) => widget.onScheduleTap!()
            : null,
        cursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        builder: (ctx, hovered, pressed) => AnimatedScale(
          scale: pressed && enabled ? 0.88 : (enabled ? 1.0 : 0.92),
          duration: DMotion.of(
            ctx,
            pressed ? DMotion.press : DMotion.release,
          ),
          curve: pressed ? DMotion.standard : DMotion.decelerate,
          child: AnimatedContainer(
            duration: DMotion.of(ctx, DMotion.base),
            curve: DMotion.standard,
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: enabled
                    ? [c.accentPrimary, c.accentPrimaryAlt]
                    : widget.round
                    ? [
                        c.elevated.withValues(alpha: 0.78),
                        c.elevated.withValues(alpha: 0.62),
                      ]
                    : [c.elevated, c.elevated],
              ),
              borderRadius: BorderRadius.circular(
                widget.round ? widget.size / 2 : 11,
              ),
              border: Border.all(
                color: enabled
                    ? Colors.transparent
                    : (widget.round
                          ? Colors.white.withValues(
                              alpha: c.isDark ? 0.10 : 0.6,
                            )
                          : c.borderSubtle),
              ),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: c.accentPrimaryAlt.withValues(
                          alpha: hovered ? 0.45 : 0.32,
                        ),
                        blurRadius: hovered ? 24 : 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  // Пустой список тоже перетекает: свечение гаснет плавно.
                  : const [],
            ),
            child: AnimatedSwitcher(
              duration: DMotion.of(ctx, DMotion.xslow),
              reverseDuration: DMotion.of(ctx, DMotion.medium),
              switchInCurve: DMotion.decelerate,
              switchOutCurve: DMotion.accelerate,
              transitionBuilder: (child, anim) {
                final incoming = child.key == current;
                // Уходящий улетает вверх вправо, новый влетает снизу слева.
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: incoming
                        ? const Offset(-0.9, 0.9)
                        : const Offset(1.1, -1.1),
                    end: Offset.zero,
                  ).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                );
              },
              child: KeyedSubtree(
                key: current,
                child: DMorphIcon(
                  widget.round
                      ? CupertinoIcons.arrow_up
                      : FluentIcons.send_24_filled,
                  size: widget.round ? 22 : 19,
                  color: enabled ? Colors.white : c.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    this.color,
    this.tooltip,
    this.onTap,
  });
  final IconData icon;
  final Color? color;
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    final fg = color ?? c.textPrimary;
    final btn = HoverListener(
      onTap: onTap,
      builder: (ctx, hovered, pressed) => DPressScale(
        pressed: pressed,
        scale: 0.88,
        child: AnimatedContainer(
          duration: DMotion.fast,
          curve: DMotion.standard,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: hovered
                ? (color != null ? c.selected : c.hover)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(DRadii.pill),
          ),
          child: Center(child: DMorphIcon(icon, size: 18, color: fg)),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

/// Чип «в тему «Общий»» под полем ввода.
///
/// 🔴 ПОЧЕМУ ОН НУЖЕН, ЕСЛИ ТЕМА И ТАК НАПИСАНА В ПЛЕЙСХОЛДЕРЕ.
///
/// Потому что плейсхолдер исчезает с первым набранным символом — то есть
/// ровно тогда, когда человек начинает писать. Самая дорогая ошибка в
/// мессенджере с темами это написать не туда; чип отвечает на вопрос «куда я
/// пишу» всё время, пока идёт набор.
class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = DColors.of(context);
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: c.hover,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            FluentIcons.number_symbol_16_regular,
            size: 14,
            color: c.textTertiary,
          ),
          const SizedBox(width: 5),
          Text(
            l10n.desktopComposerToTopic(title),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DType.tiny.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Список тех, кого можно позвать, — над полем ввода.
///
/// Стоит НАД полем, а не под ним: поле у нижнего края окна, и список под ним
/// уехал бы за границу. По той же причине он ограничен по высоте и
/// прокручивается — в комнате на тридцать человек иначе перекрыло бы всю
/// переписку.
class _MentionList extends StatelessWidget {
  const _MentionList({
    required this.items,
    required this.cursor,
    required this.onPick,
    required this.onHover,
  });

  final List<DesktopMentionTarget> items;
  final int cursor;
  final ValueChanged<DesktopMentionTarget> onPick;
  final ValueChanged<int> onHover;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: DSpace.s),
      constraints: const BoxConstraints(maxHeight: 216),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: BorderRadius.circular(DRadii.r12),
        border: Border.all(color: c.borderSubtle),
        boxShadow: DShadows.popover,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final t = items[i];
          final active = i == cursor;
          return HoverListener(
            onTap: () => onPick(t),
            cursor: SystemMouseCursors.click,
            builder: (ctx, hovered, pressed) {
              if (hovered && !active) onHover(i);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                color: active ? c.hover : Colors.transparent,
                child: Row(
                  children: [
                    if (t.isBroadcast)
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.accentPrimary.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          FluentIcons.people_24_regular,
                          size: 15,
                          color: c.deliveryIndicator,
                        ),
                      )
                    else
                      Avatar(
                        name: t.title,
                        image: Avatar.fileImage(t.avatarPath),
                        size: 26,
                      ),
                    const SizedBox(width: DSpace.s),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DType.label.copyWith(
                              fontSize: 12.5,
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if ((t.subtitle ?? '').isNotEmpty)
                            Text(
                              t.subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DType.tiny.copyWith(
                                color: c.textTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DSpace.s),
                    // Сам ярлык виден заранее: человек должен знать, что
                    // попадёт в текст, ДО нажатия — имя и ярлык совпадают не
                    // всегда.
                    Text(
                      t.token,
                      style: DType.meta.copyWith(color: c.textTertiary),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Стекло поля ввода с рамкой фокуса.
///
/// Рамка — только когда курсор в поле, цвета акцента: видно, куда пойдёт
/// набор. В покое край задаёт само стекло с бликом по верхней кромке.
class _GlassFrame extends StatelessWidget {
  const _GlassFrame({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  static const double _radius = 23;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    return DesktopGlass(
      radius: _radius,
      child: AnimatedContainer(
        duration: DMotion.fast,
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(
            // Рамка ОБЩАЯ на карточку ответа и поле: при наборе это один
            // блок, а не два — шов между ними её не режет.
            color: focused ? c.accentPrimary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: child,
      ),
    );
  }
}
