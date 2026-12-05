// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Расшифровка голосовых, этап 1 (29.11.2026, владелец: «в Telegram это
/// очень грамотно расписано»). Чистая логика без плагина — проверяется
/// тестами:
///
/// * какие языки человек знает (язык приложения + языки телефона) — чтобы
///   короткое русское голосовое не стало «болгарским» текстом;
/// * затравка — образец грамотной фразы: Whisper подстраивает под неё
///   запятые и заглавные;
/// * выкидывание «выдуманного»: на тишине Whisper пишет «Продолжение
///   следует…», «Субтитры сделал…» — фразы из обучающих субтитров;
/// * абзацы по длинным паузам вместо одной стены текста.
library;

/// Языки, которые понимает модель Whisper (коды ISO-639-1). Не весь список —
/// только те, что встречаются у наших людей; остальные идут как «авто».
const Set<String> kWhisperLanguages = <String>{
  'ru', 'uk', 'en', 'be', 'kk', 'pl', 'de', 'fr', 'es', 'pt', 'it', 'nl',
  'cs', 'sk', 'bg', 'sr', 'hr', 'sl', 'ro', 'hu', 'lt', 'lv', 'et', 'fi',
  'sv', 'no', 'da', 'tr', 'az', 'ka', 'hy', 'uz', 'he', 'ar', 'fa', 'hi',
  'zh', 'ja', 'ko', 'vi', 'th', 'id', 'ms', 'el',
};

/// Языки человека по порядку важности, без повторов: сначала язык
/// приложения, потом языки телефона. Только поддержанные моделью.
List<String> preferredWhisperLanguages({
  String? appLanguage,
  Iterable<String> deviceLanguages = const <String>[],
}) {
  final out = <String>[];
  void add(String? code) {
    final c = (code ?? '').trim().toLowerCase();
    // «pt_BR», «zh-Hans» → «pt», «zh».
    final base = c.split(RegExp('[-_]')).first;
    if (base.isEmpty || !kWhisperLanguages.contains(base)) return;
    if (!out.contains(base)) out.add(base);
  }

  add(appLanguage);
  for (final d in deviceLanguages) {
    add(d);
  }
  return out;
}

/// Близкие языки, которые модель путает на коротких записях.
const List<Set<String>> _confusableLanguages = <Set<String>>[
  {'ru', 'uk', 'be', 'bg', 'sr', 'mk', 'kk'},
  {'pl', 'cs', 'sk'},
  {'hr', 'sr', 'bs', 'sl'},
  {'es', 'pt', 'gl', 'ca'},
  {'no', 'nn', 'da', 'sv'},
  {'ms', 'id'},
  {'de', 'nl', 'lb'},
];

/// Взять ли язык человека вместо определённого моделью. Модель назвала
/// язык, которого человек не знает, — на коротком голосовом это почти
/// всегда ошибка определения, а не собеседник-болгарин.
///
/// [probability] — уверенность модели; наш мост whisper.cpp её не отдаёт
/// (`-1`). Тогда меняем язык только внутри группы близких: «болгарский» у
/// русскоязычного — ошибка, а «английский» — скорее настоящий английский.
bool shouldRetryWithPreferredLanguage({
  required String detected,
  required double probability,
  required List<String> preferred,
}) {
  if (preferred.isEmpty) return false;
  final d = detected.trim().toLowerCase();
  if (d.isEmpty || d == 'unknown' || d == 'auto') return true;
  if (preferred.contains(d)) return false;
  if (probability >= 0) {
    // Уверенно чужой язык (≥ 0,8) — верим: с иностранцем тоже переписываются.
    return probability < 0.8;
  }
  return preferredReplacementFor(d, preferred) != null;
}

/// Свой язык из группы близких к [detected], иначе первый свой.
String preferredLanguageFor(String detected, List<String> preferred) =>
    preferredReplacementFor(detected.trim().toLowerCase(), preferred) ??
    preferred.first;

String? preferredReplacementFor(String detected, List<String> preferred) {
  for (final group in _confusableLanguages) {
    if (!group.contains(detected)) continue;
    for (final p in preferred) {
      if (group.contains(p)) return p;
    }
  }
  return null;
}

/// Образец грамотной речи на языке [language] — затравка модели. Короткий:
/// длинная затравка начинает «просачиваться» в текст.
String? initialPromptFor(String? language) {
  // Без имён и подробностей: затравка не должна «просачиваться» в текст.
  switch ((language ?? '').trim().toLowerCase()) {
    case 'ru':
      return 'Привет! Да, конечно, давай так и сделаем. Ты как, сможешь в субботу?';
    case 'uk':
      return 'Привіт! Так, звісно, давай так і зробимо. Ти як, зможеш у суботу?';
    case 'be':
      return 'Прывітанне! Так, вядома, давай так і зробім. Ты як, зможаш у суботу?';
    case 'en':
      return "Hi! Yes, of course, let's do that. Can you make it on Saturday?";
    case 'de':
      return 'Hallo! Ja, klar, lass uns das so machen. Kannst du am Samstag?';
    case 'fr':
      return "Salut ! Oui, bien sûr, faisons comme ça. Tu peux samedi ?";
    case 'es':
      return '¡Hola! Sí, claro, hagámoslo así. ¿Puedes el sábado?';
    case 'pt':
      return 'Olá! Sim, claro, vamos fazer assim. Podes no sábado?';
    case 'pl':
      return 'Cześć! Tak, jasne, zróbmy tak. Dasz radę w sobotę?';
  }
  return null;
}

/// Кусок расшифровки — то, что нужно для сборки текста.
class TxSegment {
  const TxSegment({
    required this.text,
    required this.start,
    required this.end,
    this.noSpeechProbability = 0,
  });

  final String text;
  final Duration start;
  final Duration end;
  final double noSpeechProbability;
}

/// Фразы из обучающих субтитров, которые Whisper «слышит» в тишине и шуме.
/// Выкидывается только кусок, который ЦЕЛИКОМ из такой фразы, — настоящая
/// речь со словом «спасибо» не трогается.
final List<RegExp> _hallucinations = <RegExp>[
  RegExp(r'^продолжение следует', caseSensitive: false),
  RegExp(r'^субтитр', caseSensitive: false),
  RegExp(r'^редактор субтитров', caseSensitive: false),
  RegExp(r'^корректор', caseSensitive: false),
  RegExp(r'^спасибо за просмотр', caseSensitive: false),
  RegExp(r'^подписывайтесь на канал', caseSensitive: false),
  RegExp(r'^ставьте лайк', caseSensitive: false),
  RegExp(r'^дякую за перегляд', caseSensitive: false),
  RegExp(r'^субтитри', caseSensitive: false),
  RegExp(r'^thanks? (you )?for watching', caseSensitive: false),
  RegExp(r'^subtitles? (by|created)', caseSensitive: false),
  RegExp(r'amara\.org', caseSensitive: false),
  RegExp(r'dimatorzok', caseSensitive: false),
  RegExp(r'^vielen dank fürs zuschauen', caseSensitive: false),
  RegExp(r'^sous-titr', caseSensitive: false),
  RegExp(r'^\[.*\]$'),
  RegExp(r'^\(.*\)$'),
  RegExp(r'^[♪♫\s.…-]+$'),
];

bool _isHallucination(TxSegment s) {
  final t = s.text.trim();
  if (t.isEmpty) return true;
  // Кусок, который модель сама считает тишиной, и при этом короткий.
  if (s.noSpeechProbability > 0.75 && t.length < 40) return true;
  final bare = t.replaceAll(RegExp(r'^[\s"«»„“—–-]+|[\s"«»„“.!?…]+$'), '');
  return _hallucinations.any((r) => r.hasMatch(bare.isEmpty ? t : bare));
}

/// Пауза, после которой начинается новый абзац.
const Duration kTranscriptParagraphPause = Duration(milliseconds: 1500);

/// Абзац длиннее — делится на ближайшем конце предложения.
const int kTranscriptParagraphSoftLimit = 420;

/// Текст из кусков: без выдуманного, без зацикленных повторов, с абзацами
/// по длинным паузам. Пусто — `null`.
String? assembleTranscript(List<TxSegment> segments) {
  final kept = <TxSegment>[];
  for (final s in segments) {
    if (_isHallucination(s)) continue;
    // Зацикливание: тот же кусок третий раз подряд — дальше не берём.
    if (kept.length >= 2) {
      final a = kept[kept.length - 1].text.trim().toLowerCase();
      final b = kept[kept.length - 2].text.trim().toLowerCase();
      if (a == b && a == s.text.trim().toLowerCase()) continue;
    }
    kept.add(s);
  }
  if (kept.isEmpty) return null;

  final paragraphs = <StringBuffer>[StringBuffer()];
  TxSegment? prev;
  for (final s in kept) {
    final text = s.text.trim();
    final cur = paragraphs.last;
    final pause = prev == null ? Duration.zero : s.start - prev.end;
    final sentenceEnded = cur.isNotEmpty &&
        RegExp(r'[.!?…]["»”)]?$').hasMatch(cur.toString());
    final newParagraph = cur.isNotEmpty &&
        (pause >= kTranscriptParagraphPause ||
            (cur.length >= kTranscriptParagraphSoftLimit && sentenceEnded));
    if (newParagraph) {
      paragraphs.add(StringBuffer(text));
    } else {
      if (cur.isNotEmpty) cur.write(' ');
      cur.write(text);
    }
    prev = s;
  }
  final out = paragraphs
      .map((p) => _capitalize(p.toString().replaceAll(RegExp(r'\s+'), ' ').trim()))
      .where((p) => p.isNotEmpty)
      .join('\n\n');
  return out.isEmpty ? null : out;
}

String _capitalize(String s) {
  if (s.isEmpty) return s;
  final first = s.runes.first;
  final ch = String.fromCharCode(first);
  return ch.toUpperCase() + s.substring(ch.length);
}

/// Корни матерных слов (рус., укр., англ.). Слово, НАЧИНАЮЩЕЕСЯ с корня
/// (с приставками «за-», «на-», «от-», «по-», «вы-», «у-», «раз-» и т. п.),
/// закрывается звёздочками, кроме первой буквы: «х**». Список осознанно
/// узкий — лучше пропустить редкое, чем испортить обычное слово
/// («скребу», «оскорблять», «hello»).
const List<String> _profanityRoots = <String>[
  'хуй', 'хуё', 'хуе', 'хую', 'хуя', 'хуи', 'пизд', 'ебат', 'ебал', 'ебан',
  'ебну', 'ебл', 'ебу', 'ебё', 'ёб', 'еби', 'бля', 'мудак', 'мудил',
  'залуп', 'пидор', 'пидар', 'гандон', 'шлюх', 'сука', 'суки', 'сучк',
  'дроч', 'манда',
  'хуй', 'пізд', 'їба', 'їбу', 'єба',
  'fuck', 'shit', 'bitch', 'cunt', 'asshole', 'motherf', 'dick', 'pussy',
];

const List<String> _profanityPrefixes = <String>[
  '', 'за', 'на', 'от', 'по', 'вы', 'у', 'раз', 'рас', 'до', 'при', 'пере',
  'с', 'съ', 'об', 'объ', 'под', 'подъ', 'из', 'изъ', 'вз', 'въ', 'на',
];

final RegExp _wordRe = RegExp(r"[\p{L}\p{M}'’]+", unicode: true);

bool _isProfane(String lower) {
  for (final pre in _profanityPrefixes) {
    if (!lower.startsWith(pre)) continue;
    final rest = lower.substring(pre.length);
    for (final root in _profanityRoots) {
      if (rest.startsWith(root)) {
        // «ебу» не должно ловить «ебучий»? ловит — и это верно; а «сука»
        // в «сукам» тоже. Исключения — обычные слова на те же буквы.
        if (_profanityExceptions.contains(lower)) return false;
        return true;
      }
    }
  }
  return false;
}

/// Обычные слова, совпадающие с корнем: не трогаем.
const Set<String> _profanityExceptions = <String>{
  'сукно', 'сукна', 'сукном', 'бляха', 'бляхи', 'бляшка', 'бляшки',
  'дрочена', 'мандарин', 'мандарины', 'мандат', 'мандата', 'мандаты',
  'мандолина', 'мандраж', 'ебуркнуть',
  'dickens', 'dickinson', 'shitake', 'shiitake', 'cocktail',
  'учебу', 'учебе', 'учеба',
  'потребу', 'требу', 'требуют',
};

/// Мат — звёздочками, первая буква остаётся: «х**», «f***».
String maskProfanity(String text) => text.replaceAllMapped(_wordRe, (m) {
      final w = m.group(0)!;
      if (w.length < 3) return w;
      if (!_isProfane(w.toLowerCase())) return w;
      final first = String.fromCharCode(w.runes.first);
      return first + '*' * (w.runes.length - 1);
    });
