// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
//
// 🔴 ЖИВЫЕ РАМКИ: двадцать четыре персонажа из набора `profile_fx`.
//
// Чем они отличаются от двадцати рамок в `cosmetics_catalog.dart`. Те — ПЕТЛИ:
// у каждой есть период, кадры пекутся в атлас и потом просто показываются. У
// этих периода нет: движение считают пружины, а моменты подёргиваний берутся
// из случайных чисел — ровно ради этого макет и написан («неровный ритм»).
// Поэтому они не идут через атлас и не участвуют в проверке шва петли: печь
// нечего. Живут на своём тикере, который считает настоящее `dt`.
//
// 🔴 ДВА СЛОЯ БЕЗ ДВУХ СЛОЁВ. Набор просит класть уши, хвост и волну ПОД фото,
// а кольцо и лапки — поверх. Его собственный виджет `AnimatedAvatarFrame`
// рисует фотографию сам; у нас её рисует вызывающая сторона — портрет собирают
// `FramedAvatar` и `Avatar`, — и перекраивать их нельзя: телефон выпущен.
// Выход тот же, что на бумаге: задние части рисуются с вырезанным кругом
// фотографии. Видно ровно то же, а порядок слоёв у вызывающей стороны не
// меняется ни на строчку.
//
// 🔴 СИСТЕМА КООРДИНАТ. Набор рисует на холсте 200×200, круг фотографии в нём
// r = `sim.av` (55–58 % холста). У нас квадрат `size`, фото занимает 0.86 от
// него. Значит холст рамки шире квадрата примерно в полтора раза и СОЗНАТЕЛЬНО
// вылезает за него: там живут уши, руки и ноты. `CustomPaint` не обрезает,
// `FramedAvatar` складывает слои с `Clip.none` — рисунок доходит целиком.
import 'package:secretly_app/perf/perf_switches.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../thermal_guard.dart';
import '../wave1_l10n.dart';
import 'cosmetic_animation_scope.dart';
import 'cosmetic_motion_gate.dart';
import 'decoration_clock.dart';
import '../motion/decoration_pacer.dart';
import 'profile_fx.dart';
import 'package:secretly_app/ui/icons/adaptive_icons.dart';

// 🔴 Наружу отдаём только то, чем пользуется приложение, и БЕЗ `AvatarFrame`:
// так называется и перечисление набора, и наш класс записи каталога. Две
// одинаковые фамилии в одном файле — это не стиль, а будущая путаница.
export 'profile_fx.dart' show FrameSim, FramePalette, FrameInputs;

/// Идентификатор рамки в профиле → персонаж набора.
///
/// 🔴 ИДЕНТИФИКАТОРЫ НЕ РАВНЫ ИМЕНАМ ПЕРЕЧИСЛЕНИЯ, И ЭТО НАМЕРЕННО. Строка
/// лежит в `profile_meta` у человека и у всех, кто его видит; переименование
/// набора не должно сбрасывать чужой выбор на «без рамки». Первые три — те,
/// что уже стояли у людей до прихода набора.
const Map<String, AvatarFrame> kLiveFrameKinds = <String, AvatarFrame>{
  'cat': AvatarFrame.ryzhik,
  'coder': AvatarFrame.coder,
  'music': AvatarFrame.music,
  'aquarium': AvatarFrame.aquarium,
  'slime': AvatarFrame.slime,
  'octopus': AvatarFrame.octopus,
  'bird': AvatarFrame.bird,
  'lava_lamp': AvatarFrame.lavaLamp,
  'ghost': AvatarFrame.ghost,
  'streak': AvatarFrame.streak,
  'level_up': AvatarFrame.levelUp,
  'live': AvatarFrame.live,
  'bubble_gum': AvatarFrame.bubbleGum,
  'stickers': AvatarFrame.stickers,
  'aura': AvatarFrame.aura,
  'glitch': AvatarFrame.glitch,
  'social_battery': AvatarFrame.socialBattery,
  'typing': AvatarFrame.typing,
  'saturn': AvatarFrame.saturn,
  'vinyl': AvatarFrame.vinyl,
  'weather': AvatarFrame.weather,
  'sleep': AvatarFrame.sleep,
  'pixel': AvatarFrame.pixel,
  'chrome': AvatarFrame.chrome,
};

/// Рамки, пришедшие отдельно от основного набора, — у них нет значения в его
/// перечислении, и заводить ради двух штук копию перечисления незачем.
const List<String> kOwnFrameIds = <String>['drift', 'astronaut'];

/// 🔴 13.11.2026: ПЕРЕДЕЛАННЫЕ СТАРЫЕ РАМКИ. Те же id, что лежат в
/// `profile_meta` у людей, — вместо запечённой петли теперь живая симуляция
/// (`profile_fx/frames/classic.dart`). Старые сборки по этим id рисуют свою
/// прежнюю рамку, так что выбор человека не теряется ни у кого.
const List<String> kClassicFrameIds = <String>[
  'cosmic', 'gold', 'orbit', 'neon', 'stars', 'aurora', 'pulse', 'ember', 'nebula', 'electric', 'flame', 'smoke', 'bears', 'rainbow', 'butterfly', 'comet', 'sakura', 'phoenix', 'frost', 'prism',
];

/// Эксклюзивная коллекция рамок (13.11.2026, `profile_fx/frames/collection.dart`).
/// Старые сборки этих id не знают и рисуют портрет без рамки — не ломаются.
/// 'flow' («Поток») убрана 23.11.2026 по решению владельца: у кого выбрана,
/// портрет рисуется без рамки, как у неизвестного id.
const List<String> kCollectionFrameIds = <String>[
  'dragon', 'ferro', 'jelly', 'beads', 'liquid', 'gears', 'flock', 'pwave', 'spiro',
];

List<String> get kLiveFrameIds => <String>[
  ...kLiveFrameKinds.keys,
  ...kOwnFrameIds,
  ...kClassicFrameIds,
  ...kCollectionFrameIds,
];

bool isLiveFrameId(String? id) =>
    id != null &&
    (kLiveFrameKinds.containsKey(id) ||
        kOwnFrameIds.contains(id) ||
        kClassicFrameIds.contains(id) ||
        kCollectionFrameIds.contains(id));

/// Ниже этого размера движения нет вовсе: портрет меньше пальца, и дёргающееся
/// ухо на нём читается как дефект отрисовки, а не как жизнь.
///
/// 🔴 Порог опущен с 56 до 36 по решению владельца от 23.09.2026: в шапке
/// переписки (42) и на значке профиля внизу (40) персонаж должен ЖИТЬ. Там он
/// на экране один-два, и кадр стоит около 0.3 мс — это ничто. Списки же
/// обходятся без движения не по размеру, а по месту: они гасят тикер через
/// `TickerMode`, см. `chats_screen.dart`.
const double kLiveFrameMinAnimatedPx = 36;

/// Ниже этого размера рисуется одно кольцо, без ушей, рук и нот.
///
/// 🔴 24 — это уже не «список чатов», а значок размером с букву: там персонажа
/// не разглядеть при любом желании. Прежние 48 отрезали его и в шапке
/// переписки, и в строке списка — владелец 23.09.2026 попросил вернуть
/// персонажа везде, и вылет за квадрат стал не бедой, а условием: места под
/// уши и наушники вызывающая сторона обязана не обрезать.
const double kLiveFrameFullPx = 24;

/// Персонаж по идентификатору из профиля. `null` — рамка не живая.
FrameSim? makeLiveFrame(String? id) {
  if (id == null) return null;
  final own = createOwnFrameSim(id);
  if (own != null) return own;
  final kind = kLiveFrameKinds[id];
  return kind == null ? null : createFrameSim(kind);
}

// ─────────────────────── разбудить персонажа ───────────────────────

/// Нажатие, которое персонаж чувствует.
///
/// 🔴 ПОЧЕМУ ОБЛАСТЬ, А НЕ ПАРАМЕТР. Рамку рисует не тот, кто знает про
/// нажатие: портрет собирают `FramedAvatar` и `Avatar`, а те зовут
/// `frame.builder(size)` — подпись, общая у всех сорока четырёх рамок. Чтобы
/// передать нажатие параметром, пришлось бы менять эту подпись и каждое место
/// вызова, включая экраны телефона. Область передаёт его сквозь них, ничего не
/// трогая: кто рисует живую рамку — подпишется, остальные не заметят.
class LiveFramePressScope extends InheritedNotifier<ValueNotifier<bool>> {
  const LiveFramePressScope({
    super.key,
    required ValueNotifier<bool> pressed,
    required super.child,
  }) : super(notifier: pressed);

  /// `false`, если области нет: рамка в списке чатов и в шапке переписки живёт
  /// сама по себе, будить её некому.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<LiveFramePressScope>()
          ?.notifier
          ?.value ??
      false;

  /// Сам переключатель — для кнопки. `null` там, где области нет.
  ///
  /// Читает БЕЗ подписки: кнопке незачем перестраиваться от чужого нажатия,
  /// она и так перестроится от своего.
  static ValueNotifier<bool>? controllerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LiveFramePressScope>()?.notifier;
}

/// Сколько длится «особое» состояние, прежде чем персонаж сам вернётся в покой.
///
/// 🔴 ВОЗВРАТ ПО ВРЕМЕНИ, А НЕ ВТОРЫМ НАЖАТИЕМ. Решение владельца от
/// 23.09.2026. Нажатие здесь — это не переключатель настройки, а тычок: кота
/// погладили, призрак сказал «бу», пластинку скретчнули. Оставлять человека с
/// кнопкой «выключить обратно» значит превращать шалость в режим, про который
/// надо помнить.
///
/// Числа подобраны на глаз по длине самого действия: разовые выходки короче,
/// «режимы» вроде дедлайна и гравитации длиннее. Одно место — чтобы правка
/// ритма была правкой таблицы, а не поиском по коду.
const Map<String, double> _kLiveFrameActionSeconds = <String, double>{
  'cat': 3.0,
  'coder': 4.0,
  'music': 2.5,
  'aquarium': 3.0,
  'slime': 1.6,
  'octopus': 3.0,
  'bird': 2.2,
  'lava_lamp': 3.5,
  'ghost': 1.8,
  'streak': 2.0,
  'level_up': 2.6,
  'live': 2.0,
  'bubble_gum': 2.0,
  'stickers': 2.6,
  'aura': 2.4,
  'glitch': 1.8,
  'social_battery': 2.8,
  'typing': 2.4,
  'saturn': 3.0,
  'vinyl': 1.8,
  'weather': 3.2,
  'sleep': 2.6,
  'pixel': 2.0,
  'chrome': 2.4,
  'drift': 3.4,
  'astronaut': 3.0,
  // 13.11.2026 — длительности из дизайн-референса (`dur` каждой рамки).
  'cosmic': 1.2,
  'gold': 1.3,
  'orbit': 1.6,
  'neon': 1.4,
  'stars': 1.6,
  'aurora': 1.8,
  'pulse': 0.8,
  'ember': 1.5,
  'nebula': 1.6,
  'electric': 0.9,
  'flame': 1.4,
  'smoke': 1.4,
  'bears': 2.4,
  'rainbow': 1.3,
  'butterfly': 1.6,
  'comet': 1.6,
  'sakura': 1.5,
  'phoenix': 1.8,
  'frost': 1.9,
  'prism': 1.5,
  'dragon': 1.7,
  'ferro': 1.2,
  'jelly': 1.0,
  'beads': 1.2,
  'liquid': 1.2,
  'gears': 1.8,
  'flow': 1.8,
  'flock': 1.3,
  'pwave': 1.2,
  'spiro': 0.8,
};

Duration liveFrameActionDuration(String? id) => Duration(
  milliseconds: (((id == null ? null : _kLiveFrameActionSeconds[id]) ?? 2.6) *
          1000)
      .round(),
);

/// Держатель нажатия: заводит переключатель, кладёт его над [child] и сам
/// возвращает персонажа в покой, когда выходка доиграна.
///
/// 🔴 ОБЁРТКА, А НЕ ПЕРЕДЕЛКА ЭКРАНА. Шапка профиля — большой `build` без
/// состояния; превращать её в `StatefulWidget` ради одного `bool` значило бы
/// тронуть три десятка строк в файле, где каждая правка ведёт к телефону.
/// Обёртка добавляет ровно одну строку, а кнопка достаёт переключатель через
/// `Builder` — он оказывается НИЖЕ держателя в дереве, хотя в коде написан
/// раньше.
/// Скорость портрета, который тащат пальцем, — логические точки в секунду.
///
/// 🔴 13.11.2026: рамки переделки (огонь, дым, сакура, стая, феррофлюид…)
/// чувствуют «ветер» от движения портрета: −0.5 × его скорость. Источник один —
/// превью на экране выбора, где портрет можно потянуть. Рамка подписывается
/// БЕЗ зависимости (см. [LiveFrameView]): скорость меняется каждый кадр, и
/// перестраивать из-за неё виджет незачем — её читает тикер.
class LiveFrameWindScope extends InheritedNotifier<ValueNotifier<Offset>> {
  const LiveFrameWindScope({
    super.key,
    required ValueNotifier<Offset> velocity,
    required super.child,
  }) : super(notifier: velocity);
}

class LiveFramePressHost extends StatefulWidget {
  const LiveFramePressHost({super.key, required this.frameId, required this.child});

  /// Рамка, чьё время возврата берём.
  final String? frameId;

  final Widget child;

  @override
  State<LiveFramePressHost> createState() => _LiveFramePressHostState();
}

class _LiveFramePressHostState extends State<LiveFramePressHost> {
  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);
  Timer? _back;

  @override
  void initState() {
    super.initState();
    _pressed.addListener(_scheduleReturn);
  }

  void _scheduleReturn() {
    _back?.cancel();
    if (!_pressed.value) return;
    // Повторное нажатие во время выходки продлевает её, а не обрывает:
    // таймер заводится заново от последнего нажатия.
    _back = Timer(liveFrameActionDuration(widget.frameId), () {
      if (mounted) _pressed.value = false;
    });
  }

  @override
  void dispose() {
    _back?.cancel();
    _pressed.removeListener(_scheduleReturn);
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      LiveFramePressScope(pressed: _pressed, child: widget.child);
}

/// Подписи кнопки, которая будит персонажа.
///
/// 🔴 ЖИВУТ ЗДЕСЬ, А НЕ В ARB. Это не подпись окна, а свойство КОНКРЕТНОЙ
/// рамки — как её название, которое тоже лежит таблицей в каталоге. Добавить
/// рамку значит добавить сюда одну строку, а не восемь файлов переводов.
///
/// Глагол у каждого персонажа свой и взят из макета: кота гладят, у кодера
/// дедлайн, пластинку скретчат. Общее «Оживить» на все двадцать четыре было бы
/// короче, но перестало бы объяснять, что именно сейчас произойдёт.
///
/// Подпись ОДНА, а не пара: состояние возвращается само, и «Хватит» на кнопке
/// было бы обещанием, которого она больше не выполняет.
const Map<String, Map<String, String>> _kLiveFrameActions = {
  'cat': {'ru': 'Погладить', 'en': 'Pet', 'uk': 'Погладити', 'es': 'Acariciar', 'pt': 'Fazer festa', 'fr': 'Caresser', 'de': 'Streicheln'},
  'coder': {'ru': 'Дедлайн!', 'en': 'Deadline!', 'uk': 'Дедлайн!', 'es': '¡Fecha límite!', 'pt': 'Prazo!', 'fr': 'Deadline !', 'de': 'Deadline!'},
  'music': {'ru': 'Пауза', 'en': 'Pause', 'uk': 'Пауза', 'es': 'Pausa', 'pt': 'Pausa', 'fr': 'Pause', 'de': 'Pause'},
  'aquarium': {'ru': 'Покормить', 'en': 'Feed', 'uk': 'Погодувати', 'es': 'Dar de comer', 'pt': 'Alimentar', 'fr': 'Nourrir', 'de': 'Füttern'},
  'slime': {'ru': 'Ткнуть', 'en': 'Poke', 'uk': 'Штовхнути', 'es': 'Tocar', 'pt': 'Cutucar', 'fr': 'Toucher', 'de': 'Anstupsen'},
  'octopus': {'ru': 'Обнять', 'en': 'Hug', 'uk': 'Обійняти', 'es': 'Abrazar', 'pt': 'Abraçar', 'fr': 'Câliner', 'de': 'Umarmen'},
  'bird': {'ru': 'Спугнуть', 'en': 'Startle', 'uk': 'Сполохати', 'es': 'Espantar', 'pt': 'Assustar', 'fr': 'Faire fuir', 'de': 'Aufscheuchen'},
  'lava_lamp': {'ru': 'Нагреть', 'en': 'Heat up', 'uk': 'Нагріти', 'es': 'Calentar', 'pt': 'Aquecer', 'fr': 'Chauffer', 'de': 'Aufheizen'},
  'ghost': {'ru': 'Бу!', 'en': 'Boo!', 'uk': 'Бу!', 'es': '¡Bu!', 'pt': 'Bu!', 'fr': 'Bouh !', 'de': 'Buh!'},
  'streak': {'ru': '+1 день', 'en': '+1 day', 'uk': '+1 день', 'es': '+1 día', 'pt': '+1 dia', 'fr': '+1 jour', 'de': '+1 Tag'},
  'level_up': {'ru': '+25 XP', 'en': '+25 XP', 'uk': '+25 XP', 'es': '+25 XP', 'pt': '+25 XP', 'fr': '+25 XP', 'de': '+25 XP'},
  'live': {'ru': 'Лайкнуть', 'en': 'Like', 'uk': 'Лайкнути', 'es': 'Dar like', 'pt': 'Curtir', 'fr': 'Aimer', 'de': 'Liken'},
  'bubble_gum': {'ru': 'Лопнуть', 'en': 'Pop', 'uk': 'Луснути', 'es': 'Reventar', 'pt': 'Estourar', 'fr': 'Faire éclater', 'de': 'Platzen'},
  'stickers': {'ru': 'Отклеить', 'en': 'Peel off', 'uk': 'Відклеїти', 'es': 'Despegar', 'pt': 'Descolar', 'fr': 'Décoller', 'de': 'Ablösen'},
  'aura': {'ru': 'Сменить вайб', 'en': 'Switch vibe', 'uk': 'Змінити вайб', 'es': 'Cambiar vibra', 'pt': 'Mudar a vibe', 'fr': 'Changer de vibe', 'de': 'Vibe wechseln'},
  'glitch': {'ru': 'Сломать', 'en': 'Break it', 'uk': 'Зламати', 'es': 'Romper', 'pt': 'Quebrar', 'fr': 'Casser', 'de': 'Kaputtmachen'},
  'social_battery': {'ru': 'Зарядить', 'en': 'Charge', 'uk': 'Зарядити', 'es': 'Cargar', 'pt': 'Carregar', 'fr': 'Recharger', 'de': 'Aufladen'},
  'typing': {'ru': 'Отправить', 'en': 'Send', 'uk': 'Надіслати', 'es': 'Enviar', 'pt': 'Enviar', 'fr': 'Envoyer', 'de': 'Senden'},
  'saturn': {'ru': 'Гравитация', 'en': 'Gravity', 'uk': 'Гравітація', 'es': 'Gravedad', 'pt': 'Gravidade', 'fr': 'Gravité', 'de': 'Schwerkraft'},
  'vinyl': {'ru': 'Скретч!', 'en': 'Scratch!', 'uk': 'Скретч!', 'es': '¡Scratch!', 'pt': 'Scratch!', 'fr': 'Scratch !', 'de': 'Scratch!'},
  'weather': {'ru': 'Солнце', 'en': 'Sunshine', 'uk': 'Сонце', 'es': 'Sol', 'pt': 'Sol', 'fr': 'Soleil', 'de': 'Sonne'},
  'sleep': {'ru': 'Разбудить', 'en': 'Wake up', 'uk': 'Розбудити', 'es': 'Despertar', 'pt': 'Acordar', 'fr': 'Réveiller', 'de': 'Wecken'},
  'pixel': {'ru': 'Взорвать', 'en': 'Blow up', 'uk': 'Підірвати', 'es': 'Explotar', 'pt': 'Explodir', 'fr': 'Faire exploser', 'de': 'Sprengen'},
  'drift': {'ru': 'Газу!', 'en': 'Floor it!', 'uk': 'Газу!', 'es': '¡A fondo!', 'pt': 'Acelera!', 'fr': 'Plein gaz !', 'de': 'Vollgas!'},
  'astronaut': {'ru': 'Оттолкнуть', 'en': 'Push off', 'uk': 'Відштовхнути', 'es': 'Empujar', 'pt': 'Empurrar', 'fr': 'Pousser', 'de': 'Abstoßen'},
  'chrome': {'ru': 'Капнуть', 'en': 'Drip', 'uk': 'Крапнути', 'es': 'Gotear', 'pt': 'Pingar', 'fr': 'Goutte', 'de': 'Tropfen'},
  // 13.11.2026 — переделанные старые рамки и эксклюзивная коллекция.
  'cosmic': {'ru': 'Волна', 'en': 'Wave', 'uk': 'Хвиля', 'es': 'Onda', 'pt': 'Onda', 'fr': 'Onde', 'de': 'Welle'},
  'gold': {'ru': 'Звон', 'en': 'Ding', 'uk': 'Дзень', 'es': 'Tintineo', 'pt': 'Tilintar', 'fr': 'Tinter', 'de': 'Klingen'},
  'orbit': {'ru': 'Разгон', 'en': 'Boost', 'uk': 'Розгін', 'es': 'Acelerar', 'pt': 'Acelerar', 'fr': 'Accélérer', 'de': 'Beschleunigen'},
  'neon': {'ru': 'Перезажечь', 'en': 'Relight', 'uk': 'Перезапалити', 'es': 'Reencender', 'pt': 'Reacender', 'fr': 'Rallumer', 'de': 'Neu zünden'},
  'stars': {'ru': 'Встряхнуть', 'en': 'Shake', 'uk': 'Струсити', 'es': 'Sacudir', 'pt': 'Sacudir', 'fr': 'Secouer', 'de': 'Schütteln'},
  'aurora': {'ru': 'Буря', 'en': 'Storm', 'uk': 'Буря', 'es': 'Tormenta', 'pt': 'Tempestade', 'fr': 'Tempête', 'de': 'Sturm'},
  'pulse': {'ru': 'Импульс', 'en': 'Pulse', 'uk': 'Імпульс', 'es': 'Pulso', 'pt': 'Pulso', 'fr': 'Impulsion', 'de': 'Impuls'},
  'ember': {'ru': 'Подуть', 'en': 'Blow', 'uk': 'Подути', 'es': 'Soplar', 'pt': 'Soprar', 'fr': 'Souffler', 'de': 'Pusten'},
  'nebula': {'ru': 'Сжать', 'en': 'Squeeze', 'uk': 'Стиснути', 'es': 'Apretar', 'pt': 'Apertar', 'fr': 'Presser', 'de': 'Drücken'},
  'electric': {'ru': 'Разряд', 'en': 'Zap', 'uk': 'Розряд', 'es': 'Descarga', 'pt': 'Descarga', 'fr': 'Décharge', 'de': 'Entladung'},
  'flame': {'ru': 'Вспышка', 'en': 'Flare', 'uk': 'Спалах', 'es': 'Llamarada', 'pt': 'Labareda', 'fr': 'Flambée', 'de': 'Aufflammen'},
  'smoke': {'ru': 'Кольцо', 'en': 'Smoke ring', 'uk': 'Кільце', 'es': 'Aro de humo', 'pt': 'Anel', 'fr': 'Rond de fumée', 'de': 'Rauchring'},
  'bears': {'ru': 'Ку-ку', 'en': 'Peekaboo', 'uk': 'Ку-ку', 'es': '¡Cucú!', 'pt': 'Achou!', 'fr': 'Coucou !', 'de': 'Kuckuck!'},
  'rainbow': {'ru': 'Веер', 'en': 'Fan out', 'uk': 'Віяло', 'es': 'Abanico', 'pt': 'Leque', 'fr': 'Éventail', 'de': 'Fächer'},
  'butterfly': {'ru': 'Спугнуть', 'en': 'Startle', 'uk': 'Сполохати', 'es': 'Espantar', 'pt': 'Assustar', 'fr': 'Faire fuir', 'de': 'Aufscheuchen'},
  'comet': {'ru': 'Разгон', 'en': 'Boost', 'uk': 'Розгін', 'es': 'Acelerar', 'pt': 'Acelerar', 'fr': 'Accélérer', 'de': 'Beschleunigen'},
  'sakura': {'ru': 'Ветер', 'en': 'Wind', 'uk': 'Вітер', 'es': 'Viento', 'pt': 'Vento', 'fr': 'Vent', 'de': 'Wind'},
  'phoenix': {'ru': 'Расправить', 'en': 'Spread wings', 'uk': 'Розправити', 'es': 'Desplegar', 'pt': 'Abrir as asas', 'fr': 'Déployer', 'de': 'Ausbreiten'},
  'frost': {'ru': 'Расколоть', 'en': 'Shatter', 'uk': 'Розколоти', 'es': 'Romper', 'pt': 'Estilhaçar', 'fr': 'Briser', 'de': 'Zersplittern'},
  'prism': {'ru': 'Качнуть луч', 'en': 'Swing the beam', 'uk': 'Хитнути промінь', 'es': 'Mover el rayo', 'pt': 'Mover o raio', 'fr': 'Balancer le rayon', 'de': 'Strahl schwenken'},
  'dragon': {'ru': 'Рывок', 'en': 'Dash', 'uk': 'Ривок', 'es': 'Embestida', 'pt': 'Arrancada', 'fr': 'Élan', 'de': 'Vorstoß'},
  'ferro': {'ru': 'Импульс', 'en': 'Pulse', 'uk': 'Імпульс', 'es': 'Pulso', 'pt': 'Pulso', 'fr': 'Impulsion', 'de': 'Impuls'},
  'jelly': {'ru': 'Сжать', 'en': 'Squeeze', 'uk': 'Стиснути', 'es': 'Apretar', 'pt': 'Apertar', 'fr': 'Presser', 'de': 'Drücken'},
  'beads': {'ru': 'Толкнуть', 'en': 'Push', 'uk': 'Штовхнути', 'es': 'Empujar', 'pt': 'Empurrar', 'fr': 'Pousser', 'de': 'Schubsen'},
  'liquid': {'ru': 'Встряхнуть', 'en': 'Shake', 'uk': 'Струсити', 'es': 'Sacudir', 'pt': 'Sacudir', 'fr': 'Secouer', 'de': 'Schütteln'},
  'gears': {'ru': 'Завести', 'en': 'Wind up', 'uk': 'Завести', 'es': 'Dar cuerda', 'pt': 'Dar corda', 'fr': 'Remonter', 'de': 'Aufziehen'},
  'flow': {'ru': 'Закрутить', 'en': 'Swirl', 'uk': 'Закрутити', 'es': 'Arremolinar', 'pt': 'Girar', 'fr': 'Tourbillonner', 'de': 'Wirbeln'},
  'flock': {'ru': 'Спугнуть', 'en': 'Startle', 'uk': 'Сполохати', 'es': 'Espantar', 'pt': 'Assustar', 'fr': 'Faire fuir', 'de': 'Aufscheuchen'},
  'pwave': {'ru': 'Сначала', 'en': 'Restart', 'uk': 'Спочатку', 'es': 'Reiniciar', 'pt': 'Recomeçar', 'fr': 'Recommencer', 'de': 'Neu starten'},
  'spiro': {'ru': 'Сменить узор', 'en': 'New pattern', 'uk': 'Змінити візерунок', 'es': 'Cambiar patrón', 'pt': 'Mudar padrão', 'fr': 'Changer de motif', 'de': 'Muster wechseln'},
};

/// Подпись кнопки для рамки [id]. `null` — у рамки нет действия, и кнопку
/// показывать нельзя: пустая кнопка хуже отсутствующей.
String? liveFrameActionLabel(BuildContext context, String? id) =>
    liveFrameActionLabelForLocale(wave1LocaleTagFromContext(context), id);

/// То же, но по метке языка — без дерева виджетов, чтобы полноту переводов
/// можно было проверить обычным тестом, а не поднимая экран.
String? liveFrameActionLabelForLocale(String localeTag, String? id) {
  if (id == null) return null;
  final row = _kLiveFrameActions[id];
  if (row == null) return null;
  // pt_BR берёт португальские глаголы: они совпадают, а отдельная строка
  // разъехалась бы при первой же правке.
  return row[localeTag] ??
      (localeTag == 'pt_BR' ? row['pt'] : null) ??
      row['en']!;
}

// ─────────────────────────── показ ───────────────────────────

/// Рамка-персонаж на квадрате [size].
///
/// Рисуется в координатах набора (холст 200×200) и СОЗНАТЕЛЬНО выходит за
/// квадрат: там уши, руки и ноты. Вызывающая сторона не должна обрезать.
class LiveFrameView extends StatefulWidget {
  const LiveFrameView({
    super.key,
    required this.size,
    required this.id,
    this.pressed = false,
  });

  final double size;
  final String id;

  /// Единственный вход набора. Обычно приходит из [LiveFramePressScope];
  /// параметром его задают проверки и витрины.
  final bool pressed;

  @override
  State<LiveFrameView> createState() => _LiveFrameViewState();
}

class _LiveFrameViewState extends State<LiveFrameView>
    with PacedTickerProviderStateMixin {
  @override
  bool get restsWhenIdle => true;

  // Не `late final`: тикер, созданный лениво, был бы построен уже внутри
  // dispose(), а createTicker смотрит TickerMode на умершем элементе.
  Ticker? _ticker;
  FrameSim? _sim;
  double _last = 0;
  bool _animated = false;

  /// Рамка хоть раз сделала шаг движения.
  bool _hasMoved = false;

  /// Нажатие из области над портретом.
  bool _scopePressed = false;

  /// Скорость перетаскиваемого портрета, если над рамкой есть такая область.
  ValueNotifier<Offset>? _wind;

  bool get _pressed => widget.pressed || _scopePressed;

  @visibleForTesting
  FrameSim? get debugSim => _sim;

  @override
  void initState() {
    super.initState();
    _sim = _freshSim(widget.id);
  }

  /// Персонаж, у которого УЖЕ есть поза.
  ///
  /// 🔴 Свежая симуляция стоит в стартовой точке: координаты ушей, призрака,
  /// машины и нот — ноль, то есть левый верхний угол холста. Живой рамке это
  /// не мешает — первый же кадр тикера всё расставит. А неподвижной мешало:
  /// флаг «анимирую» стартует с `false`, и в списке, где движения нет,
  /// `_syncTicker` выходил раньше, чем доходил до `settle()`. Персонаж так и
  /// оставался в углу — в ленте чатов, в сетке выбора и в шапке переписки на
  /// время перехода между экранами. Теперь поза считается сразу, при любом
  /// режиме: полторы секунды симуляции, как и задумано в наборе.
  FrameSim? _freshSim(String id) {
    final sim = makeLiveFrame(id);
    if (sim == null) return null;
    sim.active = _pressed;
    sim.settle();
    return sim;
  }

  @override
  void didUpdateWidget(covariant LiveFrameView old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      _sim?.dispose();
      _sim = _freshSim(widget.id);
      _hasMoved = false;
    }
    if (old.size != widget.size) _syncTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 🔴 Подписка на область идёт ЗДЕСЬ, а не в build: так состояние узнаёт о
    // нажатии, даже если кадр в этот миг рисует тикер, а не перестроение.
    _wind = context
        .getInheritedWidgetOfExactType<LiveFrameWindScope>()
        ?.notifier;
    final pressed = LiveFramePressScope.of(context);
    if (pressed != _scopePressed) {
      _scopePressed = pressed;
      final sim = _sim;
      if (sim != null) {
        sim.active = _pressed;
        // 🔴 Состояние ставится СРАЗУ, а не ближайшим кадром тикера: тот
        // считает время по стенным часам, и запаздывание в 16 мс видно
        // глазу, а на неподвижном портрете не происходило бы ничего.
        if (!_animated) sim.settle();
      }
    }
    _syncTicker();
  }

  void _syncTicker() {
    // 🔴 Четыре условия, и каждое стоило отдельного разбора: настройка
    // «украшения собеседников» (списки и чат), немой тикер под закрытым
    // маршрутом, «меньше движения» в системе и размер. Ниже 56 точек персонаж
    // превращается в кашу, и набор прямо велит показывать кадр.
    final allowed =
        CosmeticAnimationScope.of(context) &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        widget.size >= kLiveFrameMinAnimatedPx;
    if (allowed == _animated) return;
    _animated = allowed;
    if (allowed) {
      _last = DateTime.now().millisecondsSinceEpoch / 1000.0;
      // ПК: общие часы украшений вместо тикера на каждом обновлении экрана,
      // см. [DecorationClock]. На телефоне часы выключены — как раньше.
      if (DecorationClock.enabled) {
        DecorationClock.subscribe(_onClock);
      } else {
        (_ticker ??= createTicker(_onTick)).start();
      }
    } else {
      DecorationClock.unsubscribe(_onClock);
      _ticker?.stop();
      // ПК: рамка, уже бывшая в движении, замирает там, где была, — она
      // засыпает в простое и просыпается от мыши каждые несколько секунд,
      // и прыжок позы на каждом засыпании был бы виден (15.11.2026).
      if (DecorationClock.enabled && _hasMoved) return;
      // Неподвижный кадр — не нулевая секунда: набор прогоняет полторы
      // секунды симуляции, чтобы поза была осмысленной, а не стартовой.
      _sim?.settle();
    }
  }

  void _onClock() => _onTick(Duration.zero);

  void _onTick(Duration _) {
    // Держим картинку, пока устройство греется или пока список летит: в эти
    // мгновения каждая миллисекунда принадлежит прокрутке.
    if (!ThermalGuard.effectsAllowed.value) return;
    if (CosmeticMotionGate.holdAnimations) return;
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
    // Тот же потолок, что у петель: пружинам 60 кадров в секунду достаточно,
    // а на 120-герцевом экране это ровно вдвое меньше работы.
    final dt = now - _last;
    if (dt < 1 / 60) return;
    _last = now;
    // Шаг Эйлера разваливается на длинном кадре: ограничение в 33 мс — то же,
    // что в наборе, и оно же спасает после возвращения из фона.
    final sim = _sim;
    if (sim == null) return;
    final wind = _wind?.value;
    if (wind != null) {
      // Точки экрана → координаты холста набора: портрет диаметром
      // size·avatarFraction соответствует 2·av на холсте 200 × 200.
      final k = sim.av * 2 / (widget.size * LiveFramePainter.avatarFraction);
      sim
        ..ivx = -0.5 * wind.dx * k
        ..ivy = -0.5 * wind.dy * k;
    }
    _hasMoved = true;
    sim
      ..active = _pressed
      ..tick(dt > 1 / 30 ? 1 / 30 : dt);
  }

  @override
  void dispose() {
    DecorationClock.unsubscribe(_onClock);
    _ticker?.dispose();
    _sim?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sim = _sim;
    if (sim == null || PerfOverrides.noFrames) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final palette = FramePalette(
      ThemeData.estimateBrightnessForColor(scheme.surface) == Brightness.dark,
      // 🔴 Не макетный белый, а ПОВЕРХНОСТЬ, на которой лежит портрет: этим
      // цветом рисуется ободок между фотографией и кольцом, и чужой цвет
      // выдал бы себя полоской.
      scheme.surface,
    );
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: LiveFramePainter(
            sim: sim,
            palette: palette,
            ringOnly: widget.size < kLiveFrameFullPx,
          ),
        ),
      ),
    );
  }
}

/// Рисует персонажа в координатах набора, подгоняя круг фотографии под наш.
class LiveFramePainter extends CustomPainter {
  LiveFramePainter({
    required this.sim,
    required this.palette,
    this.ringOnly = false,
  }) : super(repaint: sim);

  final FrameSim sim;
  final FramePalette palette;

  /// Рисовать одно кольцо — см. [kLiveFrameFullPx].
  final bool ringOnly;

  /// Доля квадрата, которую занимает фотография у `FramedAvatar`.
  static const double avatarFraction = 0.86;

  /// Весь холст МИНУС круг фотографии. Задние части персонажа рисуются только
  /// здесь — это и заменяет второй слой под аватаром.
  static Path photoHole(FrameSim sim) => Path.combine(
    PathOperation.difference,
    Path()..addRect(const Rect.fromLTRB(-260, -260, 460, 460)),
    Path()..addOval(
      Rect.fromCircle(center: Offset(sim.cx, sim.cy), radius: sim.av),
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    // Светлая тема (24.11.2026): «дневной тон» набора + слой насыщенности,
    // см. `profile_fx/util.dart`. Фотографию рисует вызывающая сторона — в слой
    // она не попадает.
    final day = kFxDayTone && !palette.dark;
    if (!day) {
      _paintLive(canvas, size);
      return;
    }
    canvas.saveLayer((Offset.zero & size).inflate(size.width), fxDayLayerPaint);
    paintFxDay(true, () => _paintLive(canvas, size));
    canvas.restore();
  }

  void _paintLive(Canvas canvas, Size size) {
    final k = (size.width * avatarFraction / 2) / sim.av;
    canvas.save();
    if (ringOnly) {
      // 🔴 13.11.2026: у части рамок переделки кольцо не одно — «Неон»
      // рисует снаружи розовые дуги. В значке размером с букву они легли бы
      // на имя соседа, поэтому кольцо держится в своём квадрате (с запасом
      // в край кольца, как и раньше).
      canvas.clipRect((Offset.zero & size).inflate(size.width * 0.05));
    }
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(k);
    canvas.translate(-sim.cx, -sim.cy);

    if (!ringOnly) {
      // Задние части — с вырезанным кругом фотографии: в наборе их закрывает
      // непрозрачная подложка под аватаром, у нас — сама фотография.
      canvas.save();
      canvas.clipPath(photoHole(sim));
      sim.back(canvas, palette);
      canvas.restore();
    }

    // Кольцо и ободок идут в преобразовании тела — оно сжимает их на ударе.
    sim.withBody(canvas, () {
      if (sim.drawRing) sim.paintRing(canvas);
      // 🔴 Ободок кольцевой полоской, а не кругом. В наборе здесь сплошной
      // круг подложки ПОД фотографией; у нас фотографию рисует вызывающая
      // сторона, и сплошной круг закрыл бы лицо.
      if (!sim.noGap) {
        canvas.drawCircle(
          Offset(sim.cx, sim.cy),
          sim.av + 1.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = palette.bg,
        );
      }
      // Слой ПОВЕРХ фотографии в преобразовании тела — морозная виньетка
      // «Инея». Фото под этой накладкой уже лежит, так что порядок тот же,
      // что в дизайн-референсе: кольцо → ободок → фото → mid → front.
      if (!ringOnly && sim.hasMid) sim.mid(canvas, palette);
    });

    if (!ringOnly) sim.front(canvas, palette);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LiveFramePainter old) =>
      old.sim != sim || old.palette != palette || old.ringOnly != ringOnly;
}

/// Кнопка, которая будит персонажа живой рамки.
///
/// 🔴 ПОЧЕМУ У СТРОКИ ПРИСУТСТВИЯ, А НЕ СРЕДИ ТРЁХ БОЛЬШИХ ДЕЙСТВИЙ. Ряд ниже
/// («Фото», «Обложки», «Настройки») — это то, что МЕНЯЕТ профиль. Здесь ничего
/// не меняется: нажатие живёт до следующего нажатия и никуда не сохраняется.
/// Место в углу у присутствия отведено владельцем 23.09.2026.
///
/// 🔴 ПОДПИСЬ, А НЕ ЗНАЧОК. «Погладить», «Дедлайн!», «Пауза» — три разных
/// действия, и по одному значку не догадаться, какое именно. Глагол приходит
/// из каталога рамки, поэтому новая рамка приносит свою подпись сама.
class LiveFrameWakeButton extends StatelessWidget {
  const LiveFrameWakeButton({
    super.key,
    required this.frameId,
    required this.onCover,
  });

  final String frameId;

  /// Шапка раскрыта и кнопка лежит на обложке: там свои цвета, как у имени и
  /// присутствия рядом.
  final bool onCover;

  @override
  Widget build(BuildContext context) {
    final press = LiveFramePressScope.controllerOf(context);
    final active = LiveFramePressScope.of(context);
    final label = liveFrameActionLabel(context, frameId);
    if (label == null || press == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final ink = onCover ? Colors.white : scheme.primary;
    final fill = onCover
        ? Colors.white.withValues(alpha: active ? 0.30 : 0.18)
        : scheme.primary.withValues(alpha: active ? 0.26 : 0.13);

    return Semantics(
      container: true,
      button: true,
      toggled: active,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => press.value = !press.value,
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(999),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔴 Значок НЕ меняется на «паузу», когда выходка идёт.
                  // Пауза обещала бы, что нажатие её остановит, а она
                  // заканчивается сама — обещание было бы ложным.
                  Icon(AdaptiveIcons.bolt_rounded, size: 14, color: ink),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
