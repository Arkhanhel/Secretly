// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста» — инструменты редактора длинных сообщений
/// (docs/TZ_TEXT_STUDIO_2026-11-29.md).
///
/// 29.11.2026, владелец: «нижняя панель после нажатия на карандашик должна
/// расшириться на весь экран, и прямо там продолжается ввод; внизу прямо в
/// этой панели появляются иконки редактора; клавиатура не скрывается и не
/// открывается сама». Поэтому редактор — это НЕ отдельный экран: панель
/// ввода чата растёт сама (то же поле, тот же фокус, та же клавиатура), а
/// здесь — всё, что она умеет в развёрнутом виде: стили, списки, ссылки,
/// типографика, орфография, перевод, умные правки, поиск, история,
/// «как увидит».
library;

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../translation/translation_languages.dart';
import '../../../translation/translation_service.dart';
import '../../chat_message_mentions.dart';
import '../../chat_screen_l10n.dart';
import '../../icons/adaptive_icons.dart';
import '../../motion/app_dialogs.dart' show appSheetAnimationStyle;
import '../../motion/press_feedback.dart';
import '../../secretly_snackbar.dart';
import '../../widgets/apple_menu.dart';
import '../composer_spell_check.dart';
import 'studio_diff.dart';
import 'studio_draft_history.dart';
import 'studio_markup.dart';
import 'studio_text_controller.dart';
import 'studio_typography.dart';

/// Выключатель всей «Студии текста». `false` — карандаша нет, поле ввода
/// как раньше.
const bool kTextStudio = true;

/// Мягкий предел одного сообщения: длиннее — предложение разделить.
const int kTextStudioSoftLimit = 4096;

/// Умное действие (ИИ на устройстве), которое умеет движок.
class StudioAiAction {
  const StudioAiAction(this.id, this.label, this.icon);
  final String id;
  final String label;
  final IconData icon;
}

/// Подключение умных правок. `null` у [actions] — недоступно на устройстве:
/// кнопки ✨ нет.
class StudioSmartEdits {
  const StudioSmartEdits({
    required this.actions,
    required this.run,
    required this.unlocked,
    required this.openPaywall,
  });

  final Future<List<StudioAiAction>?> Function(BuildContext context, String languageCode) actions;
  final Future<String?> Function(
    String text,
    String actionId,
    String? instruction,
    String languageCode,
  ) run;

  /// Premium (или монетизация выключена).
  final bool Function() unlocked;
  final Future<void> Function(BuildContext context) openPaywall;
}


/// Состояние и действия развёрнутой панели ввода. Живёт, пока открыт чат;
/// работает прямо с полем ввода чата ([c]), его отменой/повтором и фокусом.
class TextStudioTools extends ChangeNotifier {
  TextStudioTools({
    required StudioTextController controller,
    required UndoHistoryController undo,
    required TickerProvider vsync,
    required BuildContext Function() context,
    required this.convoId,
    required this.recipientName,
    this.smartEdits,
    GlobalKey? fieldKey,
  })  : _c = controller,
        _undo = undo,
        _contextOf = context,
        _fieldKey = fieldKey {
    _flashAnim = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 900))
      ..addListener(() {
        final r = _flashRange;
        if (r != null) _c.setFlash(r, 1 - Curves.easeIn.transform(_flashAnim.value));
      });
    _c.addListener(_onChanged);
    _find.addListener(_onFindChanged);
    _prevText = _c.text;
    _prevSel = _c.selection;
  }

  final StudioTextController _c;
  final UndoHistoryController _undo;
  final BuildContext Function() _contextOf;
  final GlobalKey? _fieldKey;
  final String convoId;
  final String Function() recipientName;
  final StudioSmartEdits? smartEdits;

  BuildContext get context => _contextOf();
  bool _alive = true;
  final bool _finished = false;

  late final AnimationController _flashAnim;
  TextRange? _flashRange;
  late final StudioDraftHistory _history = StudioDraftHistory(convoId);
  Timer? _historyTimer;

  bool _formatsOpen = false;
  bool _findOpen = false;
  final TextEditingController _find = TextEditingController();
  final TextEditingController _replace = TextEditingController();
  int _findIndex = 0;
  List<StudioAiAction>? _aiActions;
  bool _aiBusy = false;
  bool _translating = false;
  bool _spellBusy = false;
  bool _aiLoaded = false;

  /// Модель правит текст — поле только для чтения.
  bool get aiBusy => _aiBusy;
  bool get findOpen => _findOpen;
  UndoHistoryController get undo => _undo;

  bool get _ios => Platform.isIOS;
  String? _statsFor;
  StudioStats _stats = const StudioStats(chars: 0, words: 0, paragraphs: 0);

  StudioStats get stats {
    if (!identical(_statsFor, _c.text)) {
      _statsFor = _c.text;
      _stats = StudioStats.of(_c.text);
    }
    return _stats;
  }

  String _t({
    required String ru,
    required String en,
    String? uk,
    String? de,
    String? es,
    String? fr,
    String? pt,
  }) =>
      chatText(context, ru: ru, en: en, uk: uk, de: de, es: es, fr: fr, pt: pt, ptBr: pt);

  void _openFind() {
    _findOpen = true;
    notifyListeners();
  }

  void _setFormats(bool open) {
    _formatsOpen = open;
    notifyListeners();
  }

  /// Панель развернулась: подтянуть умные правки (один раз), снять снимок.
  void onExpanded() {
    if (!_aiLoaded) {
      _aiLoaded = true;
      unawaited(_loadAi());
    }
    unawaited(_history.maybeSnapshot(_c.text, force: true));
  }

  /// Панель свернулась: закрыть поиск, вернуть инструменты.
  void onCollapsed() {
    if (_findOpen) _closeFind();
    _formatsOpen = false;
    unawaited(_history.maybeSnapshot(_c.text, force: true));
    notifyListeners();
  }

  String _prevText = '';
  TextSelection _prevSel = const TextSelection.collapsed(offset: -1);
  void _onChanged() {
    // Подсветка вставки и поиска тоже «меняют» контроллер — 60 раз в
    // секунду; ни текст, ни выделение не изменились — ничего не делаем.
    if (_c.text == _prevText && _c.selection == _prevSel) return;
    final textChanged = _c.text != _prevText;
    _prevText = _c.text;
    _prevSel = _c.selection;
    if (textChanged) {
      _historyTimer?.cancel();
      _historyTimer = Timer(const Duration(seconds: 2), () {
        if (_alive) unawaited(_history.maybeSnapshot(_c.text));
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    _historyTimer?.cancel();
    _flashAnim.dispose();
    _c.removeListener(_onChanged);
    _find.dispose();
    _replace.dispose();
    super.dispose();
  }

  Future<void> _loadAi() async {
    final s = smartEdits;
    if (s == null) return;
    final actions = await s.actions(context, _languageOfText());
    if (!_alive) return;
    { _aiActions = (actions == null || actions.isEmpty) ? null : actions; notifyListeners(); }
  }

  String _languageOfText() {
    final t = _c.text;
    if (RegExp(r'[іїєґ]', caseSensitive: false).hasMatch(t)) return 'uk';
    if (RegExp(r'[а-яё]', caseSensitive: false).hasMatch(t)) return 'ru';
    return Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
  }

  // ───────────────────────── действия ─────────────────────────

  void _apply(TextEditingValue v) {
    HapticFeedback.selectionClick();
    final before = _c.text;
    _c.value = v;
    
    // Что поменялось — подсветить, если это заметный кусок.
    final after = v.text;
    var a = 0;
    while (a < before.length && a < after.length && before.codeUnitAt(a) == after.codeUnitAt(a)) {
      a++;
    }
    var bb = before.length, ba = after.length;
    while (bb > a && ba > a && before.codeUnitAt(bb - 1) == after.codeUnitAt(ba - 1)) {
      bb--;
      ba--;
    }
    // Не резать эмодзи пополам (суррогатные пары UTF-16).
    bool high(int c) => c >= 0xD800 && c <= 0xDBFF;
    if (a > 0 && a < after.length && high(after.codeUnitAt(a - 1))) a--;
    if (ba > 0 && ba < after.length && high(after.codeUnitAt(ba - 1))) ba++;
    if (ba - a >= 4) {
      _flashRange = TextRange(start: a, end: ba);
      _flashAnim.forward(from: 0);
    }
  }

  void _toggle(StudioInline s) => _apply(toggleInline(_c.value, s));

  /// Чек-лист: строка уже пункт — отметить/снять отметку (доступно и
  /// экранному диктору), иначе — сделать пунктом.
  void _checklist() {
    final v = _c.value;
    final at = v.selection.isValid ? v.selection.start : v.text.length;
    final ls = at <= 0 ? 0 : v.text.lastIndexOf('\n', at - 1) + 1;
    final line = v.text.substring(ls);
    if (v.selection.isCollapsed && RegExp(r'^\s*(☐|☑) ').hasMatch(line)) {
      _apply(toggleCheckAtCaret(v));
    } else {
      _line(StudioLine.check);
    }
  }
  void _line(StudioLine s) => _apply(toggleLine(_c.value, s));

  void _codeBlock() {
    final v = _c.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    final inner = v.text.substring(sel.start, sel.end);
    final before = sel.start > 0 && v.text[sel.start - 1] != '\n' ? '\n' : '';
    final block = '$before```\n$inner\n```';
    _apply(TextEditingValue(
      text: v.text.replaceRange(sel.start, sel.end, block),
      selection: TextSelection.collapsed(
        offset: sel.start + before.length + 4 + inner.length,
      ),
    ));
  }

  Future<void> _link() async {
    final v = _c.value;
    final sel = v.selection.isValid ? v.selection : TextSelection.collapsed(offset: v.text.length);
    final label = TextEditingController(text: v.text.substring(sel.start, sel.end));
    final url = TextEditingController();
    // Буфер обмена сами не читаем: на iPhone это системный запрос «Разрешить
    // вставку» на каждое нажатие. Адрес вставляется в поле обычным образом.
    if (!_alive) return;
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(_t(ru: 'Ссылка', en: 'Link', uk: 'Посилання', de: 'Link', es: 'Enlace', fr: 'Lien', pt: 'Link')),
        content: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _dialogField(label, _t(ru: 'Текст', en: 'Text', uk: 'Текст', de: 'Text', es: 'Texto', fr: 'Texte', pt: 'Texto')),
              const SizedBox(height: 8),
              _dialogField(url, 'https://…', keyboard: TextInputType.url),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t(ru: 'Отмена', en: 'Cancel', uk: 'Скасувати', de: 'Abbrechen', es: 'Cancelar', fr: 'Annuler', pt: 'Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t(ru: 'Готово', en: 'Done', uk: 'Готово', de: 'Fertig', es: 'Listo', fr: 'OK', pt: 'Concluir')),
          ),
        ],
      ),
    );
    final normalized = normalizeLinkUrl(url.text);
    if (ok == true && normalized != null) {
      _apply(insertLink(v, label: label.text, url: normalized));
    } else if (ok == true && _alive) {
      _toast(_t(ru: 'Нужен адрес вида https://…', en: 'Enter an address like https://…', uk: 'Потрібна адреса на кшталт https://…'));
    }
    label.dispose();
    url.dispose();
  }

  Widget _dialogField(TextEditingController c, String hint, {TextInputType? keyboard}) {
    if (_ios) {
      return CupertinoTextField(controller: c, placeholder: hint, keyboardType: keyboard, autofocus: c.text.isEmpty);
    }
    return TextField(
      controller: c,
      keyboardType: keyboard,
      decoration: InputDecoration(hintText: hint, isDense: true),
    );
  }

  void _typography() {
    final v = _c.value;
    final sel = v.selection;
    final whole = !sel.isValid || sel.isCollapsed;
    final start = whole ? 0 : sel.start;
    final end = whole ? v.text.length : sel.end;
    final fixed = applyTypography(v.text.substring(start, end), lang: _languageOfText());
    if (fixed == v.text.substring(start, end)) {
      _toast(_t(ru: 'Типографика уже в порядке', en: 'Typography is already fine', uk: 'Типографіка вже в порядку'));
      return;
    }
    _apply(TextEditingValue(
      text: v.text.replaceRange(start, end, fixed),
      selection: whole
          ? TextSelection.collapsed(offset: (v.selection.baseOffset).clamp(0, v.text.length - (end - start) + fixed.length))
          : TextSelection(baseOffset: start, extentOffset: start + fixed.length),
    ));
    _toast(
      _t(ru: 'Кавычки, тире и пробелы поправлены', en: 'Quotes, dashes and spaces fixed', uk: 'Лапки, тире і пробіли виправлено'),
      undo: true,
    );
  }

  void _toast(String text, {bool undo = false}) {
    final m = ScaffoldMessenger.maybeOf(context);
    m?.hideCurrentSnackBar();
    m?.showSnackBar(SecretlySnackBar(
      content: Text(text),
      duration: const Duration(seconds: 3),
      action: undo
          ? SnackBarAction(
              label: _t(ru: 'Отменить', en: 'Undo', uk: 'Скасувати', de: 'Rückgängig', es: 'Deshacer', fr: 'Annuler', pt: 'Desfazer'),
              onPressed: () => _undo.undo(),
            )
          : null,
    ));
  }

  // ───────────────────────── орфография ─────────────────────────

  Future<void> _spellPass() async {
    if (_spellBusy) return;
    { _spellBusy = true; notifyListeners(); }
    final service = MultiLocaleSpellCheckService(debounce: Duration.zero);
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('ru');
    List<SuggestionSpan>? spans;
    try {
      spans = await service.fetchSpellCheckSuggestions(locale, _c.text);
    } catch (_) {}
    if (!_alive) return;
    { _spellBusy = false; notifyListeners(); }
    final found = (spans ?? const <SuggestionSpan>[])
        .where((s) => s.range.end <= _c.text.length)
        .toList();
    if (found.isEmpty) {
      _toast(_t(ru: 'Ошибок не найдено', en: 'No spelling mistakes found', uk: 'Помилок не знайдено', de: 'Keine Fehler gefunden', es: 'Sin errores', fr: 'Aucune faute', pt: 'Nenhum erro'));
      return;
    }
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      isScrollControlled: true,
      builder: (ctx) => _SpellSheet(
        controller: _c,
        initial: found,
        recheck: () async {
          try {
            return await service.fetchSpellCheckSuggestions(locale, _c.text) ?? const <SuggestionSpan>[];
          } catch (_) {
            return const <SuggestionSpan>[];
          }
        },
        title: _t(ru: 'Орфография', en: 'Spelling', uk: 'Орфографія', de: 'Rechtschreibung', es: 'Ortografía', fr: 'Orthographe', pt: 'Ortografia'),
        skipLabel: _t(ru: 'Пропустить', en: 'Skip', uk: 'Пропустити', de: 'Überspringen', es: 'Omitir', fr: 'Ignorer', pt: 'Ignorar'),
        doneLabel: _t(ru: 'Всё исправлено', en: 'All fixed', uk: 'Усе виправлено'),
      ),
    );
  }

  // ───────────────────────── перевод ─────────────────────────

  Future<void> _translate() async {
    final langs = kPopularTranslationLanguages;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  _t(ru: 'Перевести черновик на…', en: 'Translate draft to…', uk: 'Перекласти чернетку на…', de: 'Entwurf übersetzen in…', es: 'Traducir borrador a…', fr: 'Traduire le brouillon en…', pt: 'Traduzir rascunho para…'),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              for (final l in langs)
                ListTile(
                  leading: Text(l.flag, style: const TextStyle(fontSize: 22)),
                  title: Text(l.name),
                  onTap: () => Navigator.pop(ctx, l.code),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !_alive) return;
    final v = _c.value;
    final sel = v.selection;
    final part = sel.isValid && !sel.isCollapsed ? v.text.substring(sel.start, sel.end) : v.text;
    // Значки разметки модель перевода портит — переводим чистый текст.
    final plain = clearFormatting(TextEditingValue(text: part)).text;
    // Ожидание — на самой кнопке, без отдельного окна: «Назад» на Android
    // закрывал окно ожидания, а потом закрывалась уже сама Студия.
    { _translating = true; notifyListeners(); }
    String? out;
    try {
      out = await MessageTranslationService.instance.translate(text: plain, targetBcp: picked);
    } catch (_) {}
    if (!_alive || _finished) return;
    { _translating = false; notifyListeners(); }
    if (_c.text != v.text) {
      _toast(_t(ru: 'Текст изменился, пока шёл перевод — попробуйте ещё раз', en: 'The text changed during translation — try again', uk: 'Текст змінився під час перекладу — спробуйте ще раз'));
      return;
    }
    if (out == null || out.trim().isEmpty) {
      _toast(_t(ru: 'Не удалось перевести', en: 'Could not translate', uk: 'Не вдалося перекласти'));
      return;
    }
    final translated = out;
    final choice = await _resultSheet(
      title: _t(ru: 'Перевод', en: 'Translation', uk: 'Переклад', de: 'Übersetzung', es: 'Traducción', fr: 'Traduction', pt: 'Tradução'),
      body: Text(translated),
      note: part != plain ? _t(ru: 'Форматирование при переводе не переносится.', en: 'Formatting is not kept in translation.', uk: 'Форматування під час перекладу не зберігається.') : null,
      primary: _t(ru: 'Заменить', en: 'Replace', uk: 'Замінити', de: 'Ersetzen', es: 'Reemplazar', fr: 'Remplacer', pt: 'Substituir'),
      secondary: _t(ru: 'Добавить ниже', en: 'Add below', uk: 'Додати нижче', de: 'Unten anfügen', es: 'Añadir debajo', fr: 'Ajouter dessous', pt: 'Adicionar abaixo'),
    );
    if (!_alive || _finished) return;
    if (choice == 1) {
      final s = sel.isValid && !sel.isCollapsed ? sel : TextSelection(baseOffset: 0, extentOffset: v.text.length);
      _apply(TextEditingValue(
        text: v.text.replaceRange(s.start, s.end, translated),
        selection: TextSelection.collapsed(offset: s.start + translated.length),
      ));
    } else if (choice == 2) {
      final end = sel.isValid && !sel.isCollapsed ? sel.end : v.text.length;
      final insert = '\n\n$translated';
      _apply(TextEditingValue(
        text: v.text.replaceRange(end, end, insert),
        selection: TextSelection.collapsed(offset: end + insert.length),
      ));
    }
  }

  /// 0 — закрыто, 1 — главное действие, 2 — второе.
  Future<int> _resultSheet({
    required String title,
    required Widget body,
    String? note,
    required String primary,
    String? secondary,
  }) async {
    final r = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.5),
                child: SingleChildScrollView(child: SelectionArea(child: body)),
              ),
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(note, style: Theme.of(ctx).textTheme.bodySmall),
              ],
              const SizedBox(height: 16),
              FilledButton(onPressed: () => Navigator.pop(ctx, 1), child: Text(primary)),
              if (secondary != null)
                TextButton(onPressed: () => Navigator.pop(ctx, 2), child: Text(secondary)),
            ],
          ),
        ),
      ),
    );
    return r ?? 0;
  }

  // ───────────────────────── умные правки ─────────────────────────

  Future<void> _smart() async {
    final s = smartEdits;
    final actions = _aiActions;
    if (s == null || actions == null || _aiBusy) return;
    if (!s.unlocked()) {
      await s.openPaywall(context);
      if (!_alive || !s.unlocked()) return;
    }
    if (!_alive) return;
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<StudioAiAction>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                _t(ru: 'Умные правки · на этом телефоне', en: 'Smart edits · on this device', uk: 'Розумні правки · на цьому телефоні', de: 'Smarte Korrekturen · auf dem Gerät', es: 'Ediciones inteligentes · en el dispositivo', fr: 'Corrections intelligentes · sur l’appareil', pt: 'Edições inteligentes · no aparelho'),
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                _t(ru: 'Текст не покидает телефон.', en: 'Your text never leaves the phone.', uk: 'Текст не залишає телефон.'),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ),
            for (final a in actions)
              ListTile(
                leading: Icon(a.icon),
                title: Text(a.label),
                onTap: () => Navigator.pop(ctx, a),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !_alive) return;
    String? instruction;
    if (picked.id == 'custom') {
      final c = TextEditingController();
      if (!context.mounted) return;
      final ok = await showAdaptiveDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog.adaptive(
          title: Text(_t(ru: 'Что сделать с текстом?', en: 'What should I do with the text?', uk: 'Що зробити з текстом?')),
          content: Material(
            type: MaterialType.transparency,
            child: _dialogField(c, _t(ru: 'Например: сделай вежливее', en: 'E.g. make it more polite', uk: 'Наприклад: зроби ввічливіше')),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_t(ru: 'Отмена', en: 'Cancel', uk: 'Скасувати'))),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(_t(ru: 'Готово', en: 'Done', uk: 'Готово'))),
          ],
        ),
      );
      instruction = c.text.trim();
      c.dispose();
      if (ok != true || instruction.isEmpty) return;
    }
    final v = _c.value;
    final sel = v.selection;
    final ranged = sel.isValid && !sel.isCollapsed;
    final start = ranged ? sel.start : 0;
    final end = ranged ? sel.end : v.text.length;
    final source = v.text.substring(start, end);
    if (source.trim().isEmpty) return;
    { _aiBusy = true; notifyListeners(); }
    String? result;
    try {
      result = await s.run(source, picked.id, instruction, _languageOfText());
    } catch (_) {}
    if (!_alive || _finished) return;
    { _aiBusy = false; notifyListeners(); }
    if (_c.text != v.text) {
      _toast(_t(ru: 'Текст изменился, пока модель думала — попробуйте ещё раз', en: 'The text changed while the model was working — try again', uk: 'Текст змінився, поки модель думала — спробуйте ще раз'));
      return;
    }
    if (result == null || result.trim().isEmpty || result == source) {
      _toast(_t(ru: 'Модель не предложила правок', en: 'No changes suggested', uk: 'Модель не запропонувала правок'));
      return;
    }
    final after = result;
    final diff = await compute(_diffJob, (source, after));
    if (!_alive || _finished) return;
    if (!context.mounted) return;
    final ink = Theme.of(context).colorScheme.onSurface;
    final choice = await _resultSheet(
      title: picked.label,
      body: Text.rich(TextSpan(children: [
        for (final p in diff)
          TextSpan(
            text: p.text,
            style: switch (p.op) {
              DiffOp.same => null,
              DiffOp.insert => TextStyle(
                  color: const Color(0xFF2E9E5B),
                  decoration: TextDecoration.underline,
                  decorationColor: const Color(0xFF2E9E5B).withValues(alpha: 0.6),
                ),
              DiffOp.delete => TextStyle(
                  color: ink.withValues(alpha: 0.45),
                  decoration: TextDecoration.lineThrough,
                ),
            },
          ),
      ])),
      primary: _t(ru: 'Принять', en: 'Accept', uk: 'Прийняти', de: 'Übernehmen', es: 'Aceptar', fr: 'Accepter', pt: 'Aceitar'),
      secondary: _t(ru: 'Отклонить', en: 'Discard', uk: 'Відхилити', de: 'Verwerfen', es: 'Descartar', fr: 'Rejeter', pt: 'Descartar'),
    );
    if (choice == 1 && _alive && !_finished && _c.text == v.text) {
      _apply(TextEditingValue(
        text: v.text.replaceRange(start, end, after),
        selection: TextSelection(baseOffset: start, extentOffset: start + after.length),
      ));
      _toast(_t(ru: 'Правки приняты', en: 'Edits applied', uk: 'Правки прийнято'), undo: true);
    }
  }

  // ───────────────────────── найти и заменить ─────────────────────────

  String _lastQuery = '';
  void _onFindChanged() {
    // Слушатель срабатывает и на движение курсора в строке поиска — счётчик
    // сбрасываем только при смене самого запроса.
    if (_find.text == _lastQuery) return;
    _lastQuery = _find.text;
    _findIndex = 0;
    _c.setSearch(_find.text, current: _find.text.isEmpty ? -1 : 0);
    _revealMatch();
    notifyListeners();
  }

  void _stepFind(int d) {
    final m = _c.searchMatches();
    if (m.isEmpty) return;
    _findIndex = (_findIndex + d) % m.length;
    if (_findIndex < 0) _findIndex += m.length;
    _c.setSearch(_find.text, current: _findIndex);
    _revealMatch();
    notifyListeners();
  }

  void _revealMatch() {
    final m = _c.searchMatches();
    if (m.isEmpty || _findIndex >= m.length) return;
    final at = m[_findIndex];
    _c.selection = TextSelection(baseOffset: at, extentOffset: at + _find.text.length);
    // Поле без фокуса само к выделению не прокручивает — просим явно.
    final editable = _fieldKey?.currentContext?.findAncestorStateOfType<EditableTextState>() ??
        _findEditable(_fieldKey?.currentContext);
    editable?.bringIntoView(TextPosition(offset: at));
  }

  EditableTextState? _findEditable(BuildContext? ctx) {
    EditableTextState? found;
    void visit(Element e) {
      if (found != null) return;
      if (e is StatefulElement && e.state is EditableTextState) {
        found = e.state as EditableTextState;
        return;
      }
      e.visitChildren(visit);
    }
    if (ctx is Element) visit(ctx);
    return found;
  }



  void _replaceOne() {
    final m = _c.searchMatches();
    if (m.isEmpty || _findIndex >= m.length) return;
    final at = m[_findIndex];
    final text = _c.text.replaceRange(at, at + _find.text.length, _replace.text);
    _c.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: at + _replace.text.length));
    // Следующее — ПОСЛЕ вставленного: «кот» → «котик» не зацикливается.
    final after = _c.searchMatches();
    final next = after.indexWhere((i) => i >= at + _replace.text.length);
    _findIndex = next < 0 ? 0 : next;
    _c.setSearch(_find.text, current: after.isEmpty ? -1 : _findIndex);
    _revealMatch();
    notifyListeners();
  }

  void _replaceAll() {
    final q = _find.text;
    if (q.isEmpty) return;
    final n = _c.searchMatches().length;
    if (n == 0) return;
    final text = _c.text.replaceAll(RegExp(RegExp.escape(q), caseSensitive: false), _replace.text);
    _c.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _c.setSearch(q);
    _toast(_t(ru: 'Заменено: $n', en: 'Replaced: $n', uk: 'Замінено: $n'), undo: true);
    notifyListeners();
  }

  void _closeFind() {
    _find.clear();
    _replace.clear();
    _c.setSearch('');
    { _findOpen = false; notifyListeners(); }
  }

  // ───────────────────────── история, просмотр ─────────────────────────

  Future<void> _showHistory() async {
    await _history.maybeSnapshot(_c.text, force: true);
    final list = (await _history.load()).reversed.toList();
    if (!_alive) return;
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<StudioSnapshot>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  _t(ru: 'История черновика', en: 'Draft history', uk: 'Історія чернетки', de: 'Entwurfsverlauf', es: 'Historial del borrador', fr: 'Historique du brouillon', pt: 'Histórico do rascunho'),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              for (final s in list)
                ListTile(
                  title: Text(
                    s.text.replaceAll('\n', ' ').trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(_ago(s.atMs)),
                  trailing: s.text == _c.text ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.pop(ctx, s),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked.text == _c.text || !_alive) return;
    _apply(TextEditingValue(text: picked.text, selection: TextSelection.collapsed(offset: picked.text.length)));
    _toast(_t(ru: 'Версия восстановлена', en: 'Version restored', uk: 'Версію відновлено'), undo: true);
  }

  String _ago(int ms) {
    final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ms));
    if (d.inMinutes < 1) return _t(ru: 'только что', en: 'just now', uk: 'щойно');
    if (d.inHours < 1) return _t(ru: '${d.inMinutes} мин назад', en: '${d.inMinutes} min ago', uk: '${d.inMinutes} хв тому');
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Future<void> _preview() async {
    final cs = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: appSheetAnimationStyle,
      isScrollControlled: true,
      builder: (ctx) {
        final style = TextStyle(color: cs.onPrimary, fontSize: _ios ? 17 : 16, height: 1.3);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _t(ru: 'Так увидит ${recipientName()}', en: '${recipientName()} will see', uk: 'Так побачить ${recipientName()}'),
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.82),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
                        child: Text.rich(TextSpan(
                          style: style,
                          children: buildChatMessageTextSpans(
                            context: ctx,
                            text: _c.text.trim(),
                            mentions: const [],
                            baseStyle: style,
                            isOutgoing: true,
                            selfProfileId: '',
                            currentUserCanReceiveAdminMentions: false,
                          ),
                        )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

}

/// Пружина iOS без лишнего отскока: как `spring(response: 0.42,
/// dampingFraction: 0.86)` в SwiftUI (перелёт ≈ 0,5 %), на отрезке 0,5 с.
class IosSpringCurve extends Curve {
  const IosSpringCurve();

  @override
  double transformInternal(double t) {
    const response = 0.42, damping = 0.86, total = 0.5;
    const w0 = 2 * math.pi / response;
    final wd = w0 * math.sqrt(1 - damping * damping);
    final time = t * total;
    return 1 -
        math.exp(-damping * w0 * time) *
            (math.cos(wd * time) + (damping * w0 / wd) * math.sin(wd * time));
  }
}

/// Значок внутри пилюли: отклик Telegram, выключенный — тускнеет плавно.
class _PillIcon extends StatelessWidget {
  const _PillIcon({required this.icon, required this.tooltip, required this.onTap, required this.color});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: PressFeedback(
        enabled: enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: enabled ? 1 : 0.32,
                child: Icon(icon, size: 22, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «⋯» — на iPhone меню iOS (стекло, раскрытие из угла), на Android —
/// прежнее меню Material ([AppPopupMenuButton]).
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.items, required this.color, required this.tooltip});
  final List<(String, IconData, VoidCallback)> items;
  final Color color;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return AppPopupMenuButton<int>(
      tooltip: tooltip,
      icon: Icon(AdaptiveIcons.more_horiz_rounded, size: 22, color: color),
      position: PopupMenuPosition.under,
      onSelected: (i) => items[i].$3(),
      itemBuilder: (_) => [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            child: Row(
              children: [
                Icon(items[i].$2, size: 20),
                const SizedBox(width: 12),
                Text(items[i].$1),
              ],
            ),
          ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.selected,
    required this.height,
    required this.ink,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final double height;
  final Color ink;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.longPress,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: PressFeedback(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 42,
              height: height,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 38,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected ? accent.withValues(alpha: 0.18) : accent.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: selected ? accent : ink),
                      duration: const Duration(milliseconds: 180),
                      builder: (context, c, _) => Icon(icon, size: 21, color: c),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Проход орфографии: ошибка за ошибкой, варианты — касанием.
class _SpellSheet extends StatefulWidget {
  const _SpellSheet({
    required this.controller,
    required this.initial,
    required this.recheck,
    required this.title,
    required this.skipLabel,
    required this.doneLabel,
  });

  final StudioTextController controller;
  final List<SuggestionSpan> initial;
  final Future<List<SuggestionSpan>> Function() recheck;
  final String title;
  final String skipLabel;
  final String doneLabel;

  @override
  State<_SpellSheet> createState() => _SpellSheetState();
}

class _SpellSheetState extends State<_SpellSheet> {
  late List<SuggestionSpan> _left = widget.initial;
  final Set<String> _skipped = <String>{};

  List<SuggestionSpan> get _visible {
    final t = widget.controller.text;
    return _left
        .where((s) => s.range.end <= t.length && !_skipped.contains(t.substring(s.range.start, s.range.end)))
        .toList();
  }

  bool _busy = false;

  Future<void> _fix(SuggestionSpan s, String word, String original) async {
    final c = widget.controller;
    // Пока идёт перепроверка, места остальных ошибок устарели — ждём; и
    // правим, только если на месте то же самое слово.
    if (_busy || s.range.end > c.text.length) return;
    if (c.text.substring(s.range.start, s.range.end) != original) return;
    setState(() => _busy = true);
    HapticFeedback.selectionClick();
    c.value = TextEditingValue(
      text: c.text.replaceRange(s.range.start, s.range.end, word),
      selection: TextSelection.collapsed(offset: s.range.start + word.length),
    );
    final again = await widget.recheck();
    if (mounted) {
      setState(() {
        _left = again;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.controller.text;
    final list = _visible;
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: list.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(widget.doneLabel, style: theme.textTheme.titleMedium),
              )
            : ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  Text('${widget.title} · ${list.length}', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final s in list.take(30))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.substring(s.range.start, s.range.end),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              decoration: TextDecoration.underline,
                              decorationStyle: TextDecorationStyle.wavy,
                              decorationColor: theme.colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final w in s.suggestions.take(4))
                                ActionChip(
                                  label: Text(w),
                                  onPressed: _busy ? null : () => _fix(s, w, t.substring(s.range.start, s.range.end)),
                                ),
                              ActionChip(
                                label: Text(widget.skipLabel),
                                onPressed: () => setState(() => _skipped.add(t.substring(s.range.start, s.range.end))),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Сравнение для умных правок — в отдельном потоке: на 10 000 знаков
/// таблица слов на миллионы ячеек.
List<DiffPiece> _diffJob((String, String) p) => wordDiff(p.$1, p.$2);

// ───────────────────────── части развёрнутой панели ─────────────────────────

/// Верх развёрнутой панели: «свернуть», счётчик, отмена/повтор, «⋯».
class StudioTopRow extends StatelessWidget {
  const StudioTopRow({
    super.key,
    required this.tools,
    required this.iconColor,
    required this.onCollapse,
  });

  final TextStudioTools tools;
  final Color iconColor;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final t = tools;
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: t,
      builder: (context, _) {
        final st = t.stats;
        final over = t._c.text.runes.length > kTextStudioSoftLimit;
        final label = t._t(
          ru: '${st.chars} зн. · ${st.words} сл.${st.readMinutes > 0 ? ' · ~${st.readMinutes} мин' : ''}',
          en: '${st.chars} chars · ${st.words} words${st.readMinutes > 0 ? ' · ~${st.readMinutes} min' : ''}',
          uk: '${st.chars} зн. · ${st.words} сл.${st.readMinutes > 0 ? ' · ~${st.readMinutes} хв' : ''}',
        );
        return Row(
          children: [
            _PillIcon(
              icon: AdaptiveIcons.collapse_rounded,
              tooltip: t._t(ru: 'Свернуть', en: 'Collapse', uk: 'Згорнути'),
              onTap: onCollapse,
              color: iconColor,
            ),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: over ? const Color(0xFFE0A030) : cs.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ),
            ValueListenableBuilder<UndoHistoryValue>(
              valueListenable: t._undo,
              builder: (context, u, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PillIcon(
                    icon: AdaptiveIcons.undo_rounded,
                    tooltip: t._t(ru: 'Отменить', en: 'Undo', uk: 'Скасувати'),
                    onTap: u.canUndo
                        ? () {
                            HapticFeedback.selectionClick();
                            t._undo.undo();
                          }
                        : null,
                    color: iconColor,
                  ),
                  _PillIcon(
                    icon: AdaptiveIcons.redo_rounded,
                    tooltip: t._t(ru: 'Повторить', en: 'Redo', uk: 'Повторити'),
                    onTap: u.canRedo
                        ? () {
                            HapticFeedback.selectionClick();
                            t._undo.redo();
                          }
                        : null,
                    color: iconColor,
                  ),
                ],
              ),
            ),
            _MoreMenu(
              color: iconColor,
              tooltip: t._t(ru: 'Ещё', en: 'More', uk: 'Ще'),
              items: [
                (t._t(ru: 'Найти и заменить', en: 'Find and replace', uk: 'Знайти й замінити'), AdaptiveIcons.search_rounded, () {
                  t._openFind();
                }),
                (t._t(ru: 'Как увидит собеседник', en: 'Preview', uk: 'Як побачить співрозмовник'), AdaptiveIcons.visibility_outlined, t._preview),
                (t._t(ru: 'История черновика', en: 'Draft history', uk: 'Історія чернетки'), AdaptiveIcons.history_rounded, t._showHistory),
                (t._t(ru: 'Снять форматирование', en: 'Clear formatting', uk: 'Зняти форматування'), AdaptiveIcons.format_clear_rounded, () => t._apply(clearFormatting(t._c.value))),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// «Найти и заменить» — под верхней строкой развёрнутой панели.
class StudioFindBar extends StatelessWidget {
  const StudioFindBar({super.key, required this.tools});
  final TextStudioTools tools;

  @override
  Widget build(BuildContext context) {
    final t = tools;
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: t,
      builder: (context, _) {
        final n = t._c.searchMatches().length;
        InputDecoration deco(String hint) => InputDecoration(
              hintText: hint,
              isDense: true,
              filled: true,
              fillColor: cs.onSurface.withValues(alpha: 0.06),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            );
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 4, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: TextField(controller: t._find, autofocus: true, decoration: deco(t._t(ru: 'Найти', en: 'Find', uk: 'Знайти')))),
                  const SizedBox(width: 6),
                  Text(n == 0 ? '0' : '${t._findIndex + 1}/$n', style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
                  IconButton(tooltip: t._t(ru: 'Предыдущее', en: 'Previous', uk: 'Попереднє'), icon: const Icon(Icons.keyboard_arrow_up_rounded), onPressed: n == 0 ? null : () => t._stepFind(-1)),
                  IconButton(tooltip: t._t(ru: 'Следующее', en: 'Next', uk: 'Наступне'), icon: const Icon(Icons.keyboard_arrow_down_rounded), onPressed: n == 0 ? null : () => t._stepFind(1)),
                  IconButton(tooltip: t._t(ru: 'Закрыть поиск', en: 'Close search', uk: 'Закрити пошук'), icon: const Icon(Icons.close_rounded), onPressed: t._closeFind),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: TextField(controller: t._replace, decoration: deco(t._t(ru: 'Заменить на', en: 'Replace with', uk: 'Замінити на')))),
                  TextButton(onPressed: n == 0 ? null : t._replaceOne, child: Text(t._t(ru: 'Заменить', en: 'Replace', uk: 'Замінити'))),
                  TextButton(onPressed: n == 0 ? null : t._replaceAll, child: Text(t._t(ru: 'Все', en: 'All', uk: 'Усі'))),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Иконки редактора внизу развёрнутой панели — просто строкой, без
/// отдельных островков (листаются вбок, если не помещаются). «Стили»
/// переключает строку на стили и обратно. [appear] — насколько панель
/// раскрыта (0…1): иконки проявляются по очереди, «волной».
class StudioToolStrip extends StatelessWidget {
  const StudioToolStrip({
    super.key,
    required this.tools,
    required this.iconColor,
    required this.appear,
    required this.height,
  });

  final TextStudioTools tools;
  final Color iconColor;
  final double appear;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = tools;
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: t,
      builder: (context, _) {
        final v = t._c.value;
        bool on(StudioInline x) => v.selection.isValid && !v.selection.isCollapsed && isInlineActive(v, x);
        final formats = <(IconData, String, VoidCallback, bool)>[
          (AdaptiveIcons.chevron_left_rounded, t._t(ru: 'Назад к инструментам', en: 'Back to tools', uk: 'Назад до інструментів'), () {
            HapticFeedback.selectionClick();
            t._setFormats(false);
          }, false),
          (AdaptiveIcons.format_bold_rounded, t._t(ru: 'Жирный', en: 'Bold', uk: 'Жирний'), () => t._toggle(StudioInline.bold), on(StudioInline.bold)),
          (AdaptiveIcons.format_italic_rounded, t._t(ru: 'Курсив', en: 'Italic', uk: 'Курсив'), () => t._toggle(StudioInline.italic), on(StudioInline.italic)),
          (AdaptiveIcons.format_strikethrough_rounded, t._t(ru: 'Зачёркнутый', en: 'Strikethrough', uk: 'Закреслений'), () => t._toggle(StudioInline.strike), on(StudioInline.strike)),
          (AdaptiveIcons.code_rounded, t._t(ru: 'Моноширинный', en: 'Monospace', uk: 'Моноширинний'), () => t._toggle(StudioInline.mono), on(StudioInline.mono)),
          (AdaptiveIcons.data_object_rounded, t._t(ru: 'Блок кода', en: 'Code block', uk: 'Блок коду'), t._codeBlock, false),
          (AdaptiveIcons.blur_on_rounded, t._t(ru: 'Спойлер', en: 'Spoiler', uk: 'Спойлер'), () => t._toggle(StudioInline.spoiler), on(StudioInline.spoiler)),
          (AdaptiveIcons.format_clear_rounded, t._t(ru: 'Снять', en: 'Clear', uk: 'Зняти'), () => t._apply(clearFormatting(t._c.value)), false),
        ];
        final toolsList = <(IconData, String, VoidCallback, bool)>[
          if (t._aiActions != null)
            (AdaptiveIcons.auto_awesome_rounded, t._t(ru: 'Умные правки', en: 'Smart edits', uk: 'Розумні правки'), t._smart, t._aiBusy),
          (AdaptiveIcons.text_fields_rounded, t._t(ru: 'Стили', en: 'Styles', uk: 'Стилі'), () {
            HapticFeedback.selectionClick();
            t._setFormats(true);
          }, false),
          (AdaptiveIcons.format_list_bulleted_rounded, t._t(ru: 'Список', en: 'List', uk: 'Список'), () => t._line(StudioLine.bullet), false),
          (AdaptiveIcons.format_list_numbered_rounded, t._t(ru: 'Нумерация', en: 'Numbered list', uk: 'Нумерація'), () => t._line(StudioLine.numbered), false),
          (AdaptiveIcons.checklist_rounded, t._t(ru: 'Чек-лист', en: 'Checklist', uk: 'Чек-лист'), t._checklist, false),
          (AdaptiveIcons.format_quote_rounded, t._t(ru: 'Цитата', en: 'Quote', uk: 'Цитата'), () => t._line(StudioLine.quote), false),
          (AdaptiveIcons.link_rounded, t._t(ru: 'Ссылка', en: 'Link', uk: 'Посилання'), t._link, false),
          (AdaptiveIcons.auto_fix_high_rounded, t._t(ru: 'Типографика', en: 'Typography', uk: 'Типографіка'), t._typography, false),
          (AdaptiveIcons.spellcheck_rounded, t._t(ru: 'Орфография', en: 'Spelling', uk: 'Орфографія'), t._spellPass, t._spellBusy),
          (AdaptiveIcons.translate_rounded, t._t(ru: 'Перевести', en: 'Translate', uk: 'Перекласти'), t._translate, t._translating),
        ];
        final items = t._formatsOpen ? formats : toolsList;
        return SizedBox(
          height: height,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: const IosSpringCurve(),
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(a),
                child: child,
              ),
            ),
            child: ListView(
              key: ValueKey(t._formatsOpen),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              children: [
                for (var i = 0; i < items.length; i++)
                  _waveIn(
                    i,
                    _ToolButton(
                      icon: items[i].$1,
                      label: items[i].$2,
                      onTap: items[i].$3,
                      selected: items[i].$4,
                      height: height,
                      ink: iconColor,
                      accent: cs.primary,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Иконка i проявляется на своём отрезке раскрытия — «волна» слева направо.
  Widget _waveIn(int i, Widget child) {
    final start = (0.25 + i * 0.045).clamp(0.0, 0.8);
    final v = ((appear - start) / 0.35).clamp(0.0, 1.0);
    final e = const IosSpringCurve().transform(v);
    return Opacity(
      opacity: e.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - e)),
        child: Transform.scale(scale: 0.8 + 0.2 * e, child: child),
      ),
    );
  }
}
