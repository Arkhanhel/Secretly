// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Официальный чат «Secretly» — этап 1: только на устройстве (27.11.2026).
///
/// Владелец: «нельзя удалить, можно убрать уведомления, написать нельзя,
/// нижней панели нет». ТЗ полного варианта — `docs/TZ_OFFICIAL_CHAT_2026-11-19.md`
/// (подписанная лента с сервера — этап 2, на этом же экране).
///
/// Что важно для совместимости:
///  * чата НЕТ в таблице `conversations` — он не попадает ни в удаление,
///    ни в архив, ни в папки, ни в зеркало на свои устройства, ни в резервную
///    копию; старые сборки (и второе устройство со старой сборкой) о нём не
///    знают и не могут завести «собеседника» `secretly:official`;
///  * напоминания собирает само устройство из того, что оно и так знает
///    (проверка доставки, была ли хоть одна резервная копия) — на сервер
///    ничего не уходит;
///  * тексты — на языке приложения в момент показа, в базе только вид и
///    состояние.
library;

import 'official_feed.dart';

/// Идентификатор строки в списке. Ни один формат собеседника на него не
/// похож: `<pid>`, `req:<pid>`, `group:<id>`.
const String kOfficialConvoId = 'secretly:official';

bool isOfficialConvoId(String? convoId) => convoId == kOfficialConvoId;

/// Вид сообщения. Новое — только добавлением: неизвестный вид из базы
/// пропускается, а не роняет экран.
enum OfficialNoticeKind {
  welcome('welcome'),
  delivery('delivery'),
  backup('backup');

  const OfficialNoticeKind(this.key);
  final String key;

  static OfficialNoticeKind? fromKey(String? key) {
    for (final k in values) {
      if (k.key == key) return k;
    }
    return null;
  }
}

/// Помеха доставке, о которой стоит написать. Режим энергосбережения iPhone
/// сюда НЕ входит: это временный выбор человека, система сама показывает
/// его жёлтой батареей; из-за него красная рамка висела над чатами часами.
enum OfficialDeliveryIssue {
  notificationsDisabled('notifications'),
  batteryRestricted('battery'),
  backgroundDataBlocked('background_data'),
  backgroundRefreshOff('background_refresh');

  const OfficialDeliveryIssue(this.key);
  final String key;

  static OfficialDeliveryIssue? fromKey(String key) {
    for (final i in values) {
      if (i.key == key) return i;
    }
    return null;
  }
}

class OfficialNotice {
  const OfficialNotice({
    required this.id,
    required this.kind,
    required this.createdAtMs,
    this.readAtMs,
    this.resolvedAtMs,
    this.issues = const <OfficialDeliveryIssue>[],
  });

  final String id;
  final OfficialNoticeKind kind;
  final int createdAtMs;
  final int? readAtMs;

  /// Исправлено (копия сохранена, доставка в порядке): сообщение остаётся в
  /// ленте с отметкой «✓ Исправлено», кнопка исчезает.
  final int? resolvedAtMs;

  /// Только у [OfficialNoticeKind.delivery]: что мешает сейчас.
  final List<OfficialDeliveryIssue> issues;

  bool get isRead => readAtMs != null;
  bool get isResolved => resolvedAtMs != null;

  /// Важное непрочитанное поднимает чат наверх списка (решение Р-1).
  bool get isImportant =>
      kind == OfficialNoticeKind.delivery ||
      kind == OfficialNoticeKind.backup;

  OfficialNotice copyWith({
    int? readAtMs,
    int? resolvedAtMs,
    bool clearResolved = false,
    List<OfficialDeliveryIssue>? issues,
  }) => OfficialNotice(
    id: id,
    kind: kind,
    createdAtMs: createdAtMs,
    readAtMs: readAtMs ?? this.readAtMs,
    resolvedAtMs: clearResolved ? null : (resolvedAtMs ?? this.resolvedAtMs),
    issues: issues ?? this.issues,
  );

  String get issuesKey => issues.map((i) => i.key).join(',');

  static List<OfficialDeliveryIssue> parseIssues(String? raw) => [
    for (final part in (raw ?? '').split(','))
      if (OfficialDeliveryIssue.fromKey(part.trim()) case final i?) i,
  ];

  @override
  bool operator ==(Object other) =>
      other is OfficialNotice &&
      other.id == id &&
      other.kind == kind &&
      other.createdAtMs == createdAtMs &&
      other.readAtMs == readAtMs &&
      other.resolvedAtMs == resolvedAtMs &&
      other.issuesKey == issuesKey;

  @override
  int get hashCode =>
      Object.hash(id, kind, createdAtMs, readAtMs, resolvedAtMs, issuesKey);
}

/// Что сейчас известно устройству. `null` — не знаем (проверка не прошла,
/// профиль не готов): по неизвестному ничего не создаём и не закрываем.
class OfficialConditions {
  const OfficialConditions({this.deliveryIssues, this.hasAnyBackup});

  final List<OfficialDeliveryIssue>? deliveryIssues;

  /// Была ли на этом устройстве хоть одна успешная резервная копия (своя,
  /// на сервере или автоматическая).
  final bool? hasAnyBackup;
}

/// Первые минуты после появления чата о доставке не пишем: iPhone до ответа
/// на системный вопрос «присылать уведомления?» отвечает «выключены»
/// (`authorizationStatus != .authorized`), Android 13 — так же до разрешения.
/// Иначе новый человек сразу получал бы ложную тревогу.
const Duration kOfficialDeliveryGrace = Duration(minutes: 10);

/// Напоминание о копии — не в первый день: сначала приветствие, о копии —
/// через сутки, когда человек уже пользуется приложением.
const Duration kOfficialBackupReminderDelay = Duration(hours: 24);

/// Повтор той же беды в течение суток после исправления не плодит новое
/// сообщение: прежнее открывается снова (без нового «непрочитанного»).
const Duration kOfficialReopenWindow = Duration(hours: 24);

/// Чистая сверка: прежние сообщения + нынешнее состояние → новые сообщения.
/// Возвращает полный список (порядок — по времени создания); изменённые и
/// добавленные отличаются от прежних по `==`.
List<OfficialNotice> reconcileOfficialNotices({
  required List<OfficialNotice> existing,
  required OfficialConditions conditions,
  required int nowMs,
  required String Function(OfficialNoticeKind kind) newId,
}) {
  final out = [...existing];

  OfficialNotice? latest(OfficialNoticeKind kind) {
    OfficialNotice? best;
    for (final n in out) {
      if (n.kind != kind) continue;
      if (best == null || n.createdAtMs >= best.createdAtMs) best = n;
    }
    return best;
  }

  void replace(OfficialNotice from, OfficialNotice to) {
    final i = out.indexOf(from);
    if (i >= 0) out[i] = to;
  }

  // Приветствие — один раз и навсегда.
  var welcome = latest(OfficialNoticeKind.welcome);
  if (welcome == null) {
    welcome = OfficialNotice(
      id: newId(OfficialNoticeKind.welcome),
      kind: OfficialNoticeKind.welcome,
      createdAtMs: nowMs,
    );
    out.add(welcome);
  }

  void track({
    required OfficialNoticeKind kind,
    required bool? problem,
    List<OfficialDeliveryIssue> issues = const <OfficialDeliveryIssue>[],
  }) {
    if (problem == null) return;
    final last = latest(kind);
    if (problem) {
      if (last != null && !last.isResolved) {
        if (last.issuesKey != issues.map((i) => i.key).join(',')) {
          replace(last, last.copyWith(issues: issues));
        }
        return;
      }
      if (last != null &&
          last.isResolved &&
          nowMs - last.resolvedAtMs! < kOfficialReopenWindow.inMilliseconds) {
        replace(last, last.copyWith(clearResolved: true, issues: issues));
        return;
      }
      out.add(
        OfficialNotice(
          id: newId(kind),
          kind: kind,
          createdAtMs: nowMs,
          issues: issues,
        ),
      );
    } else if (last != null && !last.isResolved) {
      replace(last, last.copyWith(resolvedAtMs: nowMs));
    }
  }

  final issues = conditions.deliveryIssues;
  final deliveryGrace =
      nowMs - welcome.createdAtMs < kOfficialDeliveryGrace.inMilliseconds;
  final deliveryProblem = issues?.isNotEmpty;
  track(
    kind: OfficialNoticeKind.delivery,
    // В первые минуты беда ещё не повод писать (но исправление — всегда).
    problem: (deliveryProblem == true && deliveryGrace)
        ? null
        : deliveryProblem,
    issues: issues ?? const <OfficialDeliveryIssue>[],
  );
  final hasBackup = conditions.hasAnyBackup;
  final backupDue =
      nowMs - welcome.createdAtMs >= kOfficialBackupReminderDelay.inMilliseconds;
  track(
    kind: OfficialNoticeKind.backup,
    // Копия появилась — закрываем всегда; нет копии — напоминаем, когда пора.
    problem: hasBackup == null
        ? null
        : (hasBackup ? false : (backupDue ? true : null)),
  );

  out.sort((a, b) {
    final t = a.createdAtMs.compareTo(b.createdAtMs);
    return t != 0 ? t : a.id.compareTo(b.id);
  });
  return out;
}

/// Сводка для строки списка.
class OfficialChatSummary {
  const OfficialChatSummary({
    required this.lastAtMs,
    required this.unread,
    required this.importantUnread,
    required this.last,
    this.lastPost,
  });

  final int lastAtMs;
  final int unread;
  final bool importantUnread;

  /// Последнее сообщение устройства (если оно новее последнего поста).
  final OfficialNotice? last;

  /// Последний пост из админ-панели (если он новее последнего сообщения).
  final OfficialPost? lastPost;

  bool get isEmpty => last == null && lastPost == null;

  static OfficialChatSummary of(
    List<OfficialNotice> notices, {
    List<OfficialPost> posts = const <OfficialPost>[],
  }) {
    var unread = 0;
    var important = false;
    OfficialNotice? last;
    for (final n in notices) {
      if (!n.isRead) {
        unread++;
        if (n.isImportant && !n.isResolved) important = true;
      }
      if (last == null || n.createdAtMs >= last.createdAtMs) last = n;
    }
    OfficialPost? lastPost;
    for (final p in posts) {
      if (!p.isRead) {
        unread++;
        if (p.isImportant) important = true;
      }
      if (lastPost == null || p.publishedAtMs >= lastPost.publishedAtMs) {
        lastPost = p;
      }
    }
    final noticeAt = last?.createdAtMs ?? 0;
    final postAt = lastPost?.publishedAtMs ?? 0;
    final postNewer = lastPost != null && postAt >= noticeAt;
    return OfficialChatSummary(
      lastAtMs: noticeAt > postAt ? noticeAt : postAt,
      unread: unread,
      importantUnread: important,
      last: postNewer ? null : last,
      lastPost: postNewer ? lastPost : null,
    );
  }
}
