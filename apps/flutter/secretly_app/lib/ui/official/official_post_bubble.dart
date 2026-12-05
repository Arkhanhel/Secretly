// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// Пост из админ-панели в официальном чате: тот же входящий пузырь, что у
/// напоминаний этапа 1; баннер сверху, метка категории, заголовок, текст,
/// до двух кнопок под пузырём (как у ботов Telegram).
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_controller.dart';
import '../../app/official_feed.dart';
import '../animations/page_transitions.dart';
import '../delivery_reliability_screen.dart';
import '../haptics.dart';
import '../safe_backup_screen.dart';
import '../security_settings_screen.dart';
import '../support_screen.dart';
import '../wave1_l10n.dart';

String officialPostKindLabel(BuildContext context, OfficialPostKind kind) =>
    switch (kind) {
      OfficialPostKind.security => wave1Text(
        context,
        ru: 'Безопасность',
        en: 'Security',
        uk: 'Безпека',
        es: 'Seguridad',
        pt: 'Segurança',
        ptBr: 'Segurança',
        fr: 'Sécurité',
        de: 'Sicherheit',
      ),
      OfficialPostKind.update => wave1Text(
        context,
        ru: 'Обновление',
        en: 'Update',
        uk: 'Оновлення',
        es: 'Actualización',
        pt: 'Atualização',
        ptBr: 'Atualização',
        fr: 'Mise à jour',
        de: 'Update',
      ),
      OfficialPostKind.news => wave1Text(
        context,
        ru: 'Новости',
        en: 'News',
        uk: 'Новини',
        es: 'Novedades',
        pt: 'Novidades',
        ptBr: 'Novidades',
        fr: 'Actualités',
        de: 'Neuigkeiten',
      ),
      OfficialPostKind.tip => wave1Text(
        context,
        ru: 'Совет',
        en: 'Tip',
        uk: 'Порада',
        es: 'Consejo',
        pt: 'Dica',
        ptBr: 'Dica',
        fr: 'Astuce',
        de: 'Tipp',
      ),
      OfficialPostKind.promo => wave1Text(
        context,
        ru: 'Предложение',
        en: 'Offer',
        uk: 'Пропозиція',
        es: 'Oferta',
        pt: 'Oferta',
        ptBr: 'Oferta',
        fr: 'Offre',
        de: 'Angebot',
      ),
      OfficialPostKind.giveaway => wave1Text(
        context,
        ru: 'Розыгрыш',
        en: 'Giveaway',
        uk: 'Розіграш',
        es: 'Sorteo',
        pt: 'Sorteio',
        ptBr: 'Sorteio',
        fr: 'Concours',
        de: 'Gewinnspiel',
      ),
    };

String officialCategoryLabel(BuildContext context, OfficialCategory? c) =>
    switch (c) {
      null => wave1Text(
        context,
        ru: 'Все',
        en: 'All',
        uk: 'Усі',
        es: 'Todo',
        pt: 'Tudo',
        ptBr: 'Tudo',
        fr: 'Tout',
        de: 'Alle',
      ),
      OfficialCategory.security => officialPostKindLabel(
        context,
        OfficialPostKind.security,
      ),
      OfficialCategory.updates => wave1Text(
        context,
        ru: 'Обновления',
        en: 'Updates',
        uk: 'Оновлення',
        es: 'Actualizaciones',
        pt: 'Atualizações',
        ptBr: 'Atualizações',
        fr: 'Mises à jour',
        de: 'Updates',
      ),
      OfficialCategory.news => officialPostKindLabel(
        context,
        OfficialPostKind.news,
      ),
      OfficialCategory.promo => wave1Text(
        context,
        ru: 'Акции',
        en: 'Offers',
        uk: 'Акції',
        es: 'Ofertas',
        pt: 'Ofertas',
        ptBr: 'Ofertas',
        fr: 'Offres',
        de: 'Angebote',
      ),
      OfficialCategory.personal => wave1Text(
        context,
        ru: 'Личное',
        en: 'Personal',
        uk: 'Особисте',
        es: 'Personal',
        pt: 'Pessoal',
        ptBr: 'Pessoal',
        fr: 'Personnel',
        de: 'Persönlich',
      ),
    };

/// Цвет метки — только из темы приложения.
Color officialPostKindColor(ColorScheme cs, OfficialPostKind kind) =>
    switch (kind) {
      OfficialPostKind.security => cs.error,
      OfficialPostKind.update => cs.primary,
      OfficialPostKind.news || OfficialPostKind.tip => cs.tertiary,
      OfficialPostKind.promo || OfficialPostKind.giveaway => cs.secondary,
    };

const String _kSiteDownload = 'https://www.secretlyapp.com/download';
const String _kPlayUrl =
    'https://play.google.com/store/apps/details?id=com.secretly.secretly_app';

/// Нажатие кнопки поста: ссылка — во внешний браузер, только на наши адреса
/// (проверено при разборе); переход — на экран приложения из закрытого списка.
Future<void> openOfficialButton(
  BuildContext context,
  AppController controller,
  OfficialButton button,
) async {
  if (!button.isSafe) return;
  Haptics.tap();
  if (button.action == 'url') {
    await launchUrl(Uri.parse(button.target), mode: LaunchMode.externalApplication);
    return;
  }
  final nav = Navigator.of(context);
  switch (button.target) {
    case 'update':
      await launchUrl(
        Uri.parse(Platform.isAndroid ? _kPlayUrl : _kSiteDownload),
        mode: LaunchMode.externalApplication,
      );
    case 'support':
      if (controller.supportConfig.isUsable) {
        await nav.push(
          SecretlyPageRoute(builder: (_) => SupportScreen(controller: controller)),
        );
      }
    case 'backup':
      await nav.push(
        SecretlyPageRoute(builder: (_) => SafeBackupScreen(controller: controller)),
      );
    case 'reliability':
      await nav.push(
        SecretlyPageRoute(
          builder: (_) => DeliveryReliabilityScreen(
            healthLoader: controller.deliveryHealthCounters,
          ),
        ),
      );
    case 'security':
      await nav.push(
        SecretlyPageRoute(
          builder: (_) => SecuritySettingsScreen(controller: controller),
        ),
      );
    default:
      return;
  }
}

class OfficialPostBubble extends StatelessWidget {
  const OfficialPostBubble({
    super.key,
    required this.post,
    required this.loadImage,
    required this.onButton,
  });

  final OfficialPost post;
  final Future<Uint8List?> Function(String sha256Hex) loadImage;
  final void Function(OfficialButton button) onButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final fill = dark
        ? (Color.lerp(cs.surface, cs.surfaceContainerHigh, 0.35) ??
              cs.surfaceContainerHigh)
        : cs.surfaceContainerHigh;
    final border = cs.outlineVariant.withValues(alpha: dark ? 0.1 : 0.2);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = post.text(locale);
    final time = DateFormat.Hm(locale).format(
      DateTime.fromMillisecondsSinceEpoch(post.publishedAtMs),
    );
    final maxWidth = MediaQuery.sizeOf(context).width * 0.82;
    const radius = BorderRadius.only(
      topLeft: Radius.circular(18),
      topRight: Radius.circular(18),
      bottomRight: Radius.circular(18),
      bottomLeft: Radius.circular(6),
    );
    final image = post.image;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth.clamp(0, 420)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: radius,
                  border: Border.all(color: border, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (image != null)
                        AspectRatio(
                          aspectRatio: (image.w > 0 && image.h > 0)
                              ? (image.w / image.h).clamp(0.6, 2.4)
                              : 1200 / 630,
                          child: FutureBuilder<Uint8List?>(
                            future: loadImage(image.sha256),
                            builder: (context, snap) {
                              final bytes = snap.data;
                              if (bytes == null) {
                                return ColoredBox(
                                  color: cs.surfaceContainerHighest,
                                );
                              }
                              return Image.memory(
                                bytes,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                                errorBuilder: (_, _, _) => ColoredBox(
                                  color: cs.surfaceContainerHighest,
                                ),
                              );
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    officialPostKindLabel(context, post.kind)
                                        .toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: officialPostKindColor(cs, post.kind),
                                    ),
                                  ),
                                ),
                                if (post.pin) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.push_pin_rounded,
                                    size: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              text.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                                height: 1.3,
                              ),
                            ),
                            for (final p in text.body.split(RegExp(r'\n\s*\n')))
                              if (p.trim().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: SelectableText(
                                    p.trim(),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurface,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                time,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (post.buttons.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      for (var i = 0; i < post.buttons.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: Material(
                            color: fill.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onButton(post.buttons[i]),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                  horizontal: 8,
                                ),
                                child: Center(
                                  child: Text(
                                    post.buttonLabel(post.buttons[i], locale),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
