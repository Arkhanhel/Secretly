// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import '../../../../l10n/app_localizations.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/app_controller.dart';
import '../../../../app/elite_badges.dart';
import '../../../premium/cosmetics_catalog.dart'
    show
        kDefaultProfileCoverId,
        kSPrintDefaultCover,
        coverBackWidgetFor,
        coverFrontWidgetFor,
        coverWidgetFor,
        kAllAvatarFrames,
        kAllProfileCovers,
        kStaffProfileCovers,
        staffCoverById;
import '../../../../entitlements/cosmetic_catalog.dart'
    show CosmeticKind, isCosmeticAllowed, isStaffCoverId, kNoProfileCoverId;
import '../../design/tokens.dart';
import '../../primitives/avatar.dart';
import '../../primitives/context_menu.dart';
import '../../primitives/desktop_button.dart';
import '../../primitives/desktop_dialog.dart';
import '../../primitives/desktop_snackbar.dart';
import '../../primitives/desktop_text_field.dart';
import '../../primitives/hover_listener.dart';
import '../emoji_grid.dart';
import '../../primitives/editable_avatar.dart';
import '../outgoing_media.dart' show OutgoingMediaPrep;
import 'avatar_crop_dialog.dart';
import 'avatar_preview_dialog.dart';
import 'details_action_row.dart';
import 'details_header.dart';
import 'details_headline.dart';
import 'details_info_section.dart';

/// Мой профиль — В ПРАВОЙ ПАНЕЛИ, а не отдельной страницей.
///
/// 🔴 ПОЧЕМУ ПЕРЕЕХАЛО (13.09.2026, прямое указание владельца). Свой профиль
/// открывался поверх всего окна отдельным «рабочим столом» с боковым списком
/// разделов — то есть так, как не открывается больше ни один профиль в этом
/// приложении. Чужой профиль живёт в правой панели, комната живёт в правой
/// панели, а свой почему-то закрывал собой переписку целиком.
///
/// Теперь он ровно там же и выглядит так же: обложка, портрет с рамкой, имя,
/// строка действий, разделы. Разница только в том, что здесь всё можно
/// изменить — и каждое изменение открывается ОТДЕЛЬНЫМ МАЛЕНЬКИМ ОКНОМ
/// посередине, а не уводит человека с экрана переписки.
class SelfProfileView extends StatefulWidget {
  const SelfProfileView({
    super.key,
    required this.controller,
    required this.onClose,
    this.onOpenDeviceSettings,
    this.onOpenAppearanceSettings,
    this.embedded = false,
  });

  final AppController controller;
  final VoidCallback onClose;

  /// Раздел «Профиль» в окне настроек (02.12.2026): заголовок и крестик даёт
  /// само окно, своя шапка панели здесь была бы вторым заголовком.
  final bool embedded;

  /// Открыть настройки на разделе «Сессии и устройства».
  ///
  /// 🔴 Строка «Устройства» здесь была и НИЧЕГО не открывала: вместо действия
  /// в ней было написано «Настройки → Устройства», то есть маршрут словами.
  /// Нет обработчика — строки нет вовсе: указатель в никуда хуже отсутствия
  /// указателя.
  final VoidCallback? onOpenDeviceSettings;

  /// Открыть настройки на разделе «Внешний вид».
  ///
  /// 🔴 ССЫЛКА, А НЕ КОПИЯ ОРГАНОВ УПРАВЛЕНИЯ. В макете тема, акцент и рамка
  /// стоят на одном экране профиля. Рамка здесь и есть — она про ЭТОТ
  /// профиль и живёт только тут. А тема и акцент — настройки ОКНА, и у них
  /// уже есть своё место в настройках; поставить те же переключатели ещё и
  /// сюда значило бы завести один выбор в двух местах, ровно как было с
  /// подтемами комнаты и с выходом из аккаунта.
  final VoidCallback? onOpenAppearanceSettings;

  @override
  State<SelfProfileView> createState() => _SelfProfileViewState();
}

/// Как украшение выглядит — портретом с рамкой или полоской обложки.
class _CosmeticPreview extends StatelessWidget {
  const _CosmeticPreview({
    required this.id,
    required this.frame,
    required this.name,
    required this.avatarPath,
    this.ownerProfileId,
  });

  /// Свой профиль — для обложек команды (23.11.2026).
  final String? ownerProfileId;

  /// `null` — «без рамки» / «без обложки»: показываем голый портрет и пустую
  /// полоску, чтобы отказ тоже был виден глазом.
  final String? id;
  final bool frame;
  final String name;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    final c = DColors.of(context);
    if (frame) {
      return Avatar(
        name: name,
        image: Avatar.fileImage(avatarPath),
        frameId: id,
        // В сетке рамок кадров десяток: анимировать их все разом — это та
        // самая вечная перерисовка, которой в этом окне уже платили
        // процентами процессора.
        allowAnimatedFrame: false,
        size: 54,
      );
    }
    final cover = coverWidgetFor(id, ownerProfileId: ownerProfileId);
    return ClipRRect(
      borderRadius: BorderRadius.circular(DRadii.sm),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: cover ?? ColoredBox(color: c.bg),
      ),
    );
  }
}

class _SelfProfileViewState extends State<SelfProfileView> {
  /// Подписи своего профиля.
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  /// Фото, которое здесь показывается. Не `controller.myAvatarPath`: на
  /// спаренном компьютере своего файла нет — лицо приезжает вместе с
  /// метаданными профиля, и показать надо именно его.
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    unawaited(_reloadAvatar());
    // 🔴 Открыли свой профиль — забираем СВЕЖЕЕ опубликованное лицо.
    //
    // Рамка, обложка, ник и эмодзи-статус живут у каждого устройства своей
    // копией и догоняют друг друга обходом раз в десять минут. Этого хватает,
    // чтобы устройства сошлись сами, но мало, когда человек СМОТРИТ на свой
    // профиль: он ждёт правды сейчас, а не через десять минут.
    unawaited(widget.controller.refreshMyProfileMetaNow());
  }

  Future<void> _reloadAvatar() async {
    final path = await widget.controller.resolvedOwnAvatarPath();
    if (!mounted) return;
    setState(() => _avatarPath = path);
  }

  AppController get _c => widget.controller;

  // ── Мини-окна ──────────────────────────────────────────────────────

  /// Правка одной строки профиля отдельным окном.
  ///
  /// Поле ввода прямо в панели шириной 330 точек читается плохо, а «О себе»
  /// там и вовсе не помещается. Окно посередине даёт тексту место и ясно
  /// отделяет правку от просмотра.
  Future<void> _editLine({
    required String title,
    required String initial,
    required int maxLength,
    required Future<void> Function(String value) save,
    bool multiline = false,
  }) async {
    final ctrl = TextEditingController(text: initial);
    try {
      final saved = await DesktopDialog.show<String>(
        context,
        title: title,
        size: DDialogSize.small,
        body: DesktopTextField(
          controller: ctrl,
          autofocus: true,
          maxLength: maxLength,
          minLines: multiline ? 3 : 1,
          maxLines: multiline ? 5 : 1,
          onSubmitted: multiline
              ? null
              : (v) => Navigator.of(context).maybePop(v),
        ),
        primary: DDialogAction(
          label: l10n.saveAction,
          onPressed: () => Navigator.of(context).maybePop(ctrl.text),
        ),
        secondary: DDialogAction(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );
      if (saved == null || !mounted) return;
      await save(saved.trim());
      if (mounted) setState(() {});
    } finally {
      ctrl.dispose();
    }
  }

  /// Выбор эмодзи-статуса — ВЕСЬ каталог телефона (29.09.2026).
  ///
  /// 🔴 Здесь было 16 знаков, вписанных руками («короткий набор лучше полной
  /// клавиатуры»), пять из них вне каталога Noto — не анимировались нигде и
  /// на телефоне не выбирались. У телефона — 611 знаков с категориями и
  /// поиском. Жалоба владельца: «эмодзи-статусы на ПК имеют не все эмодзи».
  ///
  /// Статус — украшение Premium, как на телефоне (`_ensureCosmeticAccess`):
  /// геттер скрывает его у бесплатного тарифа, и без этой проверки ПК ставил
  /// статус, которого никто не видел.
  Future<void> _pickEmojiStatus() async {
    final allowed = isCosmeticAllowed(
      _c.entitlementStateNow,
      CosmeticKind.avatarFrame,
      'x',
    );
    if (!allowed) {
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfileEmojiStatusPremiumOnly,
      );
      return;
    }
    final current = _c.myEmojiStatus ?? '';
    final picked = await DesktopDialog.show<String>(
      context,
      title: l10n.desktopProfileEmojiStatus,
      size: DDialogSize.small,
      body: _EmojiStatusPickerBody(current: current),
      primary: current.isEmpty
          ? null
          : DDialogAction(
              label: l10n.desktopProfileClearStatus,
              kind: DButtonKind.tonal,
              onPressed: () => Navigator.of(context).maybePop(''),
            ),
      secondary: DDialogAction(
        label: l10n.cancel,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
    if (picked == null || !mounted) return;
    await _c.setMyEmojiStatus(picked.isEmpty ? null : picked);
    if (mounted) setState(() {});
  }

  /// Применить рамку из полосы в панели — тем же путём, что и выбор в сетке.
  ///

  /// Frame / cover picker. Both are premium cosmetics; the controller's
  /// getters already return null when the tier does not allow them, so a
  /// lapsed subscription simply stops rendering the choice rather than
  /// losing it.
  bool _cosmeticAllowed({required bool frame, required String id}) =>
      // Обложки команды не продаются: открыты только со знаком команды.
      (!frame && isStaffCoverId(id))
      ? EliteBadges.instance.isTeam(_c.profileId)
      : isCosmeticAllowed(
          _c.entitlementStateNow,
          frame ? CosmeticKind.avatarFrame : CosmeticKind.profileCover,
          id,
        );

  Future<void> _pickCosmetic({required bool frame}) async {
    final currentId = frame ? _c.myFrameId : _c.myCoverId;
    final name = _c.myNickname.trim();
    final display = name.isEmpty ? 'Secretly' : name;
    final avatarPath = (_avatarPath ?? '').trim();
    final hasAvatar = avatarPath.isNotEmpty;
    // Закрытые обложки команды — сразу после «Без обложки», и только у
    // человека со знаком команды (23.11.2026).
    final team = !frame && EliteBadges.instance.isTeam(_c.profileId);
    final ids = <String?>[
      null, // «Без рамки» / «Без обложки» — removal must always be reachable
      if (team) ...kStaffProfileCovers.map((c) => c.id),
      ...(frame
          ? kAllAvatarFrames.map((f) => f.id)
          : kAllProfileCovers.map((c) => c.id)),
    ];
    final picked = await DesktopDialog.show<String>(
      context,
      title: frame ? l10n.desktopProfileAvatarFrame : l10n.desktopProfileCover,
      size: DDialogSize.medium,
      body: SizedBox(
        height: 320,
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: DSpace.s,
            crossAxisSpacing: DSpace.s,
            // Под превью нужна высота: квадратная плитка держит и рамку на
            // портрете, и полоску обложки.
            childAspectRatio: 0.95,
          ),
          itemCount: ids.length,
          itemBuilder: (ctx, i) {
            final id = ids[i];
            final selected = id == currentId;
            final locked = id != null && !_cosmeticAllowed(frame: frame, id: id);
            final label = id == null
                ? (frame ? l10n.desktopProfileNoFrame : l10n.desktopProfileNoCover)
                : (frame
                      // 🔴 Не `name(true)`: подпись плитки — это подпись
                      // окна, а окно переведено на восемь языков. Русское имя
                      // здесь оставалось единственной строкой, которая не
                      // слушалась выбора языка.
                      ? kAllAvatarFrames
                            .firstWhere((f) => f.id == id)
                            .nameLocalized(ctx)
                      : (staffCoverById(id) ??
                                kAllProfileCovers.firstWhere((c) => c.id == id))
                            .nameLocalized(ctx));
            return HoverListener(
              // Sentinel: DesktopDialog.show returns null when DISMISSED, so
              // "no frame" cannot also be null or the two would be identical.
              onTap: () => Navigator.of(ctx).maybePop(id ?? '__none'),
              builder: (c2, hovered, pressed) => Container(
                padding: const EdgeInsets.all(DSpace.xs),
                decoration: BoxDecoration(
                  color: selected
                      ? DColors.of(ctx).accentPrimary.withValues(alpha: 0.18)
                      : (hovered
                            ? DColors.of(ctx).hover
                            : DColors.of(ctx).elevated),
                  borderRadius: BorderRadius.circular(DRadii.md),
                  border: Border.all(
                    color: selected
                        ? DColors.of(ctx).accentPrimary
                        : DColors.of(ctx).borderSubtle,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🔴 УКРАШЕНИЕ ВЫБИРАЮТ ГЛАЗАМИ, А НЕ ПО СПИСКУ ИМЁН.
                    //
                    // Здесь стоял один текст: «Аврора», «Космос», «Пульс» —
                    // и человек, который за эти рамки платит, узнавал, как
                    // они выглядят, только применив каждую по очереди. Показ
                    // ничего не стоит: и рамка, и обложка умеют рисовать себя
                    // сами (`builder`), тем же кодом, что и в профиле.
                    // Замок — в углу превью: часть рамок бесплатна (13.11.2026),
                    // и без него человек узнаёт о Premium, только нажав.
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _CosmeticPreview(
                          id: id,
                          frame: frame,
                          name: display,
                          avatarPath: hasAvatar ? avatarPath : null,
                          ownerProfileId: _c.profileId,
                        ),
                        if (locked)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Icon(
                              Icons.lock_rounded,
                              size: 14,
                              color: DColors.of(ctx).textSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DType.tiny.copyWith(
                        color: DColors.of(ctx).textPrimary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      secondary: DDialogAction(
        label: l10n.cancel,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
    if (picked == null || !mounted) return;
    final value = picked == '__none' ? null : picked;
    if (value != null && !_cosmeticAllowed(frame: frame, id: value)) {
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfileCosmeticPremiumOnly,
      );
      return;
    }
    try {
      if (frame) {
        await _c.setMyFrame(value);
      } else {
        await _c.setMyCover(value);
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfileApplyFailed(desktopErrorText(e)),
        kind: DSnackKind.error,
      );
    }
  }

  /// Picks a new avatar from disk.
  ///
  /// Bytes go through the shared setter, which downscales and re-encodes on a
  /// worker, so a 12-megapixel photo does not become the profile picture
  /// verbatim.
  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result == null || result.files.isEmpty) return;
      final path = result.files.first.path;
      // HEIC с iPhone Flutter не читает — сначала системная перекодировка.
      final bytes = path == null
          ? result.files.first.bytes
          : await OutgoingMediaPrep.decodableImageBytes(path);
      if (!mounted) return;
      final Uint8List? cropped;
      try {
        cropped = (bytes == null || bytes.isEmpty)
            ? throw const FormatException('empty')
            : await showDesktopAvatarCropDialog(
                context,
                bytes: bytes,
                round: true,
              );
      } on FormatException {
        if (!mounted) return;
        DesktopSnackbar.show(
          context,
          message: l10n.desktopProfileReadFailed,
          kind: DSnackKind.error,
        );
        return;
      }
      if (cropped == null || !mounted) return;
      await _c.setMyAvatarFromImageBytes(cropped);
      if (!mounted) return;
      await _reloadAvatar();
      if (!mounted) return;
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfilePhotoUpdated,
        kind: DSnackKind.success,
      );
    } catch (e) {
      if (!mounted) return;
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfilePhotoFailed(desktopErrorText(e)),
        kind: DSnackKind.error,
      );
    }
  }

  /// «Удалить фото» из меню портрета — с подтверждением, как в Telegram.
  Future<void> _confirmRemoveAvatar() async {
    final ok = await DesktopDialog.show<bool>(
      context,
      title: l10n.desktopAvatarRemoveConfirmTitle,
      size: DDialogSize.small,
      body: Text(
        l10n.desktopAvatarRemoveConfirmBody,
        style: DType.body.copyWith(color: DColors.of(context).textSecondary),
      ),
      primary: DDialogAction(
        label: l10n.desktopRoomEditPhotoRemove,
        kind: DButtonKind.danger,
        onPressed: () => Navigator.of(context).maybePop(true),
      ),
      secondary: DDialogAction(
        label: l10n.cancel,
        kind: DButtonKind.ghost,
        onPressed: () => Navigator.of(context).maybePop(false),
      ),
    );
    if (ok == true && mounted) await _removeAvatar();
  }

  Future<void> _removeAvatar() async {
    try {
      await _c.removeMyAvatar();
      if (!mounted) return;
      await _reloadAvatar();
    } catch (e) {
      if (!mounted) return;
      DesktopSnackbar.show(
        context,
        message: l10n.desktopProfilePhotoRemoveFailed(desktopErrorText(e)),
        kind: DSnackKind.error,
      );
    }
  }

  // ── Разметка ───────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = _c.myNickname.trim();
    final display = name.isEmpty ? 'Secretly' : name;
    final bio = _c.myBio.trim();
    final id = _c.profileId;
    final hasLocalAvatar = (_c.myAvatarPath ?? '').trim().isNotEmpty;
    final colors = DColors.of(context);
    final avatarPath = (_avatarPath ?? '').trim();
    final hasAvatar = avatarPath.isNotEmpty;

    return Column(
      children: [
        if (!widget.embedded)
        DetailsHeader(
          title: l10n.desktopProfileMine,
          // Идентификатор переехал под имя (макет): здесь он был бы вторым
          // разом на одном экране, а повтор читается как две разные строки.
          subtitle: null,
          onClose: widget.onClose,
          menuSections: const <List<CtxMenuItem>>[],
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DetailsHeadline(
                  name: display,
                  // ◆ ПОД ИМЕНЕМ — ИДЕНТИФИКАТОР, а не присутствие (макет).
                  //
                  // Своё присутствие и так очевидно: человек сидит перед этим
                  // окном. А свой Secretly ID — единственное, чем он делится,
                  // чтобы с ним связались, и искать его в «Информации» ниже
                  // приходилось каждый раз.
                  idLine: _c.profileId,
                  eliteProfileId: _c.profileId,
                  // ◆ «Редактировать» — ПЛИТКОЙ В ВЕРХНЕМ РЯДУ, слева от
                  // обложки (решение владельца 23.09.2026).
                  //
                  // Была кнопка с подписью рядом с именем. Она стояла в потоке
                  // содержимого и отодвигала портрет вниз, а читалась как часть
                  // имени, хотя относится ко всему профилю. Наверху уже лежат
                  // кнопки про панель и обложку — правка профиля из того же
                  // разряда, и там она ничего не смещает.
                  //
                  // Сама правка прежняя: это по-прежнему вход в «Имя», и строки
                  // «Имя» и «О себе» ниже никуда не делись.
                  onEdit: () => unawaited(
                    _editLine(
                      title: l10n.desktopProfileName,
                      initial: name,
                      maxLength: 40,
                      save: (v) => _c.setMyNickname(v),
                    ),
                  ),
                  // 🔴 ДВА СЛОЯ, КАК НА ТЕЛЕФОНЕ. Задний — сцена без ближнего
                  // края диска, передний — сам край, он проходит ПЕРЕД лицом, и
                  // портрет читается как находящийся внутри дыры, а не
                  // наклеенный на неё. Раньше слой был один.
                  avatarDiameter: 88,
                  // Обложки нет — «Отпечаток S», как на телефоне (23.11.2026).
                  cover: _c.myCoverId == kNoProfileCoverId
                      ? null
                      : coverBackWidgetFor(
                              _c.myCoverId,
                              ownerProfileId: _c.profileId,
                            ) ??
                            (kSPrintDefaultCover
                                ? coverBackWidgetFor(kDefaultProfileCoverId)
                                : null),
                  coverFront: coverFrontWidgetFor(_c.myCoverId),
                  // 🔴 «Сменить обложку» — кнопка ПОВЕРХ самой обложки, как в
                  // макете. Раньше обложку меняли только из ряда действий
                  // ниже, и связи между кнопкой и картинкой не было никакой.
                  //
                  // Когда обложки нет, кнопки тоже нет: «сменить» на пустом
                  // месте нечего, там работает «Обложка» в ряду действий.
                  onChangeCover: _c.myCoverId == null
                      ? null
                      : () => unawaited(_pickCosmetic(frame: false)),
                  emojiStatus: _c.myEmojiStatus,
                  premiumBadge: _c.myPremiumBadge,
                  frameId: _c.myFrameId,
                  // 🔴 БЕЙДЖ КАМЕРЫ НА ПОРТРЕТЕ — очевидный вход в смену фото.
                  //
                  // Нажатие по портрету открывало ТОЛЬКО предпросмотр, а
                  // поменять фото можно было кнопкой «Фото» ниже и строкой
                  // «Заменить фото» ещё ниже. Во всех мессенджерах камера в
                  // углу своего портрета означает ровно одно, и человек
                  // сначала жмёт туда. Раньше он попадал в просмотр.
                  //
                  // Предпросмотр никуда не делся — он на самом портрете; в
                  // углу камера. Два действия, два места.
                  // 🔴 ПОРТРЕТ — КАК В TELEGRAM (29.09.2026): наведение
                  // затемняет его и показывает камеру, щелчок — меню «Выбрать
                  // фото… / Открыть / Удалить фото». Камера в углу осталась:
                  // без мыши наведения нет. Раньше щелчок открывал только
                  // просмотр, а «Убрать фото» пряталось внизу.
                  avatar: DesktopEditableAvatar(
                    size: 88,
                    framed: _c.myFrameId != null,
                    cornerRing: colors.chatList,
                    avatar: Avatar(
                      name: display,
                      image: hasAvatar ? Avatar.fileImage(avatarPath) : null,
                      frameId: _c.myFrameId,
                      allowAnimatedFrame: true,
                      size: 88,
                    ),
                    onChoose: () => unawaited(_pickAvatar()),
                    onOpen: hasAvatar
                        ? () => showAvatarPreviewDialog(
                            context,
                            name: display,
                            imagePath: avatarPath,
                          )
                        : null,
                    onRemove: hasLocalAvatar
                        ? () => unawaited(_confirmRemoveAvatar())
                        : null,
                    // Фото с телефона файлом на этом ПК не является, и сервер
                    // пустое значение читает как «мнения нет» — удалить его
                    // отсюда нельзя. Говорим, где можно.
                    removeUnavailableHint: (hasAvatar && !hasLocalAvatar)
                        ? l10n.desktopAvatarRemoveOnPhone
                        : null,
                  ),
                ),
                DetailsActionRow(
                  items: [
                    DetailsActionItem(
                      icon: CupertinoIcons.photo,
                      label: l10n.desktopChatsPhoto,
                      onPressed: () => unawaited(_pickAvatar()),
                    ),
                    DetailsActionItem(
                      icon: CupertinoIcons.circle,
                      label: l10n.desktopProfileFrameShort,
                      onPressed: () => unawaited(_pickCosmetic(frame: true)),
                      active: _c.myFrameId != null,
                    ),
                    DetailsActionItem(
                      icon: CupertinoIcons.photo_on_rectangle,
                      label: l10n.desktopProfileCoverShort,
                      onPressed: () => unawaited(_pickCosmetic(frame: false)),
                      active: _c.myCoverId != null,
                    ),
                    DetailsActionItem(
                      icon: CupertinoIcons.smiley,
                      label: l10n.desktopProfileStatus,
                      onPressed: () => unawaited(_pickEmojiStatus()),
                      active: (_c.myEmojiStatus ?? '').isNotEmpty,
                    ),
                  ],
                ),
                const SizedBox(height: DSpace.s),
                // 🔴 ПОЛОСЫ РАМОК ЗДЕСЬ БОЛЬШЕ НЕТ (решение владельца
                // 23.09.2026). Она показывала первые несколько кружков прямо в
                // профиле, дублируя кнопку «Рамка» из ряда выше: два входа в
                // одно и то же, причём меньший показывал не все варианты.
                // Кнопка «Рамка» осталась — за ней полная сетка.
                // Заголовка у раздела нет: строка сама называет и что за ней,
                // и куда она ведёт — тем же порядком, что строка «Устройства»
                // ниже (сверху описание, снизу название раздела настроек).
                if (widget.onOpenAppearanceSettings != null)
                  DetailsInfoSection(
                    children: [
                      DetailsInfoRow(
                        icon: CupertinoIcons.paintbrush,
                        label: l10n.desktopSettingsAppearanceLabel,
                        value: l10n.desktopProfileAppearanceHint,
                        onTap: widget.onOpenAppearanceSettings,
                      ),
                    ],
                  ),
                DetailsInfoSection(
                  title: l10n.desktopAccountProfile,
                  children: [
                    DetailsInfoRow(
                      icon: CupertinoIcons.person,
                      label: l10n.desktopProfileName,
                      value: display,
                      onTap: () => unawaited(
                        _editLine(
                          title: l10n.desktopProfileName,
                          initial: name,
                          maxLength: 40,
                          save: (v) => _c.setMyNickname(v),
                        ),
                      ),
                    ),
                    DetailsInfoRow(
                      icon: CupertinoIcons.text_alignleft,
                      label: l10n.desktopProfileAbout,
                      value: bio.isEmpty ? l10n.desktopProfileEmpty : bio,
                      multiline: true,
                      onTap: () => unawaited(
                        _editLine(
                          title: l10n.desktopProfileAbout,
                          initial: bio,
                          maxLength: 140,
                          multiline: true,
                          save: (v) => _c.setMyBio(v),
                        ),
                      ),
                    ),
                    DetailsInfoRow(
                      icon: CupertinoIcons.lock,
                      label: 'Secretly ID',
                      value: id,
                      copyValue: id,
                    ),
                  ],
                ),
                const SizedBox(height: DSpace.s),
                DetailsInfoSection(
                  title: l10n.desktopProfilePhoto,
                  children: [
                    // Порядок как у соседних строк: СВЕРХУ действие, снизу
                    // пояснение. «Проверить контакт» в карточке собеседника
                    // устроен так же.
                    DetailsInfoRow(
                      icon: CupertinoIcons.photo,
                      value: hasAvatar ? l10n.desktopProfileReplacePhoto : l10n.desktopProfilePickPhoto,
                      // 🔴 «Убрать» убирает ФАЙЛ, выбранный здесь. Фотография,
                      // приехавшая с телефона, файлом на этом компьютере не
                      // является, и сервер удаление не принимает: пустое
                      // значение он читает как «мнения нет». Поэтому строки
                      // там нет, а вместо неё — прямой ответ, где это
                      // делается.
                      label: hasLocalAvatar
                          ? l10n.desktopProfilePickedHere
                          : (hasAvatar
                                ? l10n.desktopProfileSyncedWithPhone
                                : l10n.desktopProfileNotPicked),
                      onTap: () => unawaited(_pickAvatar()),
                    ),
                    if (hasLocalAvatar)
                      DetailsInfoRow(
                        icon: CupertinoIcons.trash,
                        value: l10n.desktopProfileRemovePhoto,
                        label: l10n.desktopProfileInitialsStay,
                        onTap: () => unawaited(_removeAvatar()),
                      ),
                  ],
                ),
                const SizedBox(height: DSpace.s),
                DetailsInfoSection(
                  title: l10n.desktopProfileAccount,
                  children: [
                    DetailsInfoRow(
                      icon: CupertinoIcons.phone,
                      label: l10n.desktopProfileRecovery,
                      value:
                          l10n.desktopProfileRecoveryHint,
                      multiline: true,
                    ),
                    if (widget.onOpenDeviceSettings != null)
                      DetailsInfoRow(
                        icon: CupertinoIcons.qrcode,
                        label: l10n.desktopDevicesTitle,
                        value: l10n.desktopProfileDevicesHint,
                        onTap: widget.onOpenDeviceSettings,
                      ),
                  ],
                ),
                const SizedBox(height: DSpace.l),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Тело окна эмодзи-статуса: поиск по словам и общая сетка ПК.
class _EmojiStatusPickerBody extends StatefulWidget {
  const _EmojiStatusPickerBody({required this.current});
  final String current;

  @override
  State<_EmojiStatusPickerBody> createState() => _EmojiStatusPickerBodyState();
}

class _EmojiStatusPickerBodyState extends State<_EmojiStatusPickerBody> {
  final _query = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 400,
      child: Column(
        children: [
          DesktopTextField(
            controller: _query,
            hintText: l10n.desktopEmojiSearchHint,
            prefixIcon: CupertinoIcons.search,
            autofocus: true,
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: DSpace.xs),
          Expanded(
            child: DesktopEmojiGrid(
              query: _q,
              recentsKey: kDesktopStatusRecentsKey,
              selected: widget.current.isEmpty ? null : widget.current,
              onPicked: (e) => Navigator.of(context).maybePop(e),
            ),
          ),
        ],
      ),
    );
  }
}
