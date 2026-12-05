// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../build_variant.dart';
import '../../billing/show_paywall.dart';
import '../../entitlements/feature_gate.dart';
import '../widgets/premium_glass.dart' show kPremiumGold;
import '../chat_screen_l10n.dart';
import '../paywall_screen.dart' show PaywallTrigger;
import 'voice_transcript_polish.dart';
import 'voice_transcription.dart';
import 'voice_transcription_prefs.dart';
import 'package:secretly_app/ui/apple_controls.dart';
import 'package:secretly_app/ui/icons/adaptive_icons.dart';

/// Telegram-style voice-to-text affordance.
///
/// Split into a controller + two views on purpose: the TRIGGER lives OUTSIDE the
/// bubble (a bare icon beside it) while the TRANSCRIPT renders INSIDE, under the
/// waveform. They are in different parts of the widget tree, so the state they
/// share — the text, whether it is expanded, whether a transcription is running
/// — cannot live in either of them and is held here instead.
///
/// Own one per message (keyed by eventId) and dispose it with the screen.
enum VoiceTxState { idle, working, shown, failed }

class VoiceTranscriptionController extends ChangeNotifier {
  VoiceTranscriptionController({
    required this.eventId,
    required this.appController,
    required this.resolveAudioFile,
    this.incoming = false,
  }) {
    // Surface a previously-cached transcript (collapsed) so re-opening a chat
    // never re-transcribes.
    _svc.cachedTranscript(eventId).then((t) {
      if (_disposed) return;
      if (t == null) {
        unawaited(_maybeAutoTranscribe());
        return;
      }
      _text = t;
      _state = VoiceTxState.shown;
      // Автоматически расшифрованное входящее показывается раскрытым — как
      // у Telegram (29.11.2026).
      _expanded = incoming && _autoOn;
      notifyListeners();
    });
  }

  /// Входящее (чужое) голосовое — его можно расшифровывать само.
  final bool incoming;

  bool get _autoOn =>
      VoiceTranscriptionPrefs.instance.auto != VoiceAutoTranscribe.off;

  /// Автоматическая расшифровка входящих (Premium, 29.11.2026): включена в
  /// настройках, голосовое чужое, расшифровки ещё нет, сеть подходит
  /// (модель может понадобиться скачать).
  Future<void> _maybeAutoTranscribe() async {
    final prefs = VoiceTranscriptionPrefs.instance;
    await prefs.load();
    if (_disposed || !incoming || !kVoiceTranscriptionAvailable) return;
    if (prefs.auto == VoiceAutoTranscribe.off || !unlocked) return;
    if (prefs.auto == VoiceAutoTranscribe.wifi) {
      try {
        final net = await Connectivity().checkConnectivity();
        if (!net.contains(ConnectivityResult.wifi) &&
            !net.contains(ConnectivityResult.ethernet)) {
          return;
        }
      } catch (_) {
        return;
      }
    }
    if (_disposed || _state != VoiceTxState.idle) return;
    await _run(expandWhenDone: true, appLanguage: null);
  }

  /// Stable per-message id used as the transcript cache key.
  final String eventId;
  final AppController appController;

  /// Lazily resolves the decrypted/cached voice file (only called on demand).
  final Future<File> Function() resolveAudioFile;

  final VoiceTranscriptionService _svc = VoiceTranscriptionService.instance;
  bool _disposed = false;

  VoiceTxState _state = VoiceTxState.idle;
  String? _text;
  bool _expanded = false;

  VoiceTxState get state => _state;
  String? get text => _text;
  bool get expanded => _expanded;
  ValueListenable<double?> get downloadProgress => _svc.downloadProgress;

  bool get unlocked => FeatureGate.isUnlocked(
    appController.entitlementStateNow,
    GatedFeature.voiceToText,
  );

  /// Tap on the trigger. Needs a context only for the paywall.
  Future<void> onTap(BuildContext context) async {
    if (_state == VoiceTxState.working) return;
    final appLanguage = Localizations.maybeLocaleOf(context)?.languageCode;
    if (_text != null) {
      _expanded = !_expanded;
      notifyListeners();
      return;
    }
    // Пробные без Premium (29.11.2026): несколько в неделю, как у Telegram.
    final prefs = VoiceTranscriptionPrefs.instance;
    await prefs.load();
    var trial = false;
    if (!unlocked) {
      if (prefs.freeLeft() > 0) {
        trial = true;
      } else {
        if (!context.mounted) return;
        await showPaywall(context, PaywallTrigger.general);
        if (_disposed || !unlocked) return;
      }
    }
    final ok = await _run(expandWhenDone: true, appLanguage: appLanguage);
    // Пробная тратится только на удачную расшифровку.
    if (ok && trial) await prefs.takeFree();
  }

  Future<bool> _run({
    required bool expandWhenDone,
    required String? appLanguage,
  }) async {
    _state = VoiceTxState.working;
    notifyListeners();
    String? text;
    try {
      final file = await resolveAudioFile();
      text = await _svc.transcribe(
        eventId: eventId,
        audioPath: file.path,
        // Язык приложения — первая подсказка модели (29.11.2026).
        appLanguage: appLanguage,
      );
    } catch (_) {
      text = null;
    }
    if (_disposed) return false;
    _text = text;
    _state = text != null ? VoiceTxState.shown : VoiceTxState.failed;
    _expanded = text != null && expandWhenDone;
    notifyListeners();
    return text != null;
  }

  /// Без замочка: Premium или остались пробные на этой неделе.
  bool get canTranscribe =>
      unlocked || VoiceTranscriptionPrefs.instance.freeLeft() > 0;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// The trigger, parked OUTSIDE the bubble: a bare icon, no label, no plate, no
/// background — it must read as a quiet affordance next to the bubble rather
/// than compete with it. While transcribing it becomes a small spinner (with the
/// model-download progress, which can take a while on first use); the wordy
/// states the old inline version showed are gone by design.
class VoiceTranscriptionIconButton extends StatelessWidget {
  const VoiceTranscriptionIconButton({
    super.key,
    required this.tx,
    required this.color,
  });

  final VoiceTranscriptionController tx;

  /// Tint to blend with — the bubble's foreground colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Настройки — ради замочка: пробные кончились или появились.
      listenable: Listenable.merge(<Listenable>[
        tx,
        VoiceTranscriptionPrefs.instance,
      ]),
      builder: (context, _) {
        // Облегчённая сборка: расшифровывать нечем (whisper в пакет не едет) —
        // значка нет вовсе, вместо нажатия в пустоту. Уже лежащую на диске
        // расшифровку значок по-прежнему разворачивает: плагин там не нужен,
        // поэтому проверка внутри построителя — она ждёт чтения кэша.
        if (!kVoiceTranscriptionAvailable && tx.text == null) {
          return const SizedBox.shrink();
        }
        // Как у кнопки перевода текста: приглушённо, ярче — когда текст
        // показан.
        final muted = color.withValues(alpha: tx.expanded ? 0.75 : 0.5);
        if (tx.state == VoiceTxState.working) {
          // Тот же размер, что у значка, — пузырь не сдвигается.
          return SizedBox(
            width: 40,
            height: 40,
            child: Center(child: ValueListenableBuilder<double?>(
              valueListenable: tx.downloadProgress,
              builder: (context, progress, _) => SizedBox(
                width: 14,
                height: 14,
                child: SecretlySpinner(
                  strokeWidth: 1.6,
                  color: muted,
                  value: progress?.clamp(0.0, 1.0),
                ),
              ),
            )),
          );
        }
        final IconData icon;
        final String tooltip;
        if (tx.text != null) {
          icon = tx.expanded
              ? AdaptiveIcons.expand_less_rounded
              : AdaptiveIcons.voice_transcribe;
          tooltip = tx.expanded
              ? chatText(context, ru: 'Скрыть текст', en: 'Hide text', uk: 'Сховати текст', es: 'Ocultar texto', pt: 'Ocultar texto', ptBr: 'Ocultar texto', fr: 'Masquer le texte', de: 'Text ausblenden')
              : chatText(context, ru: 'Показать текст', en: 'Show text', uk: 'Показати текст', es: 'Mostrar texto', pt: 'Mostrar texto', ptBr: 'Mostrar texto', fr: 'Afficher le texte', de: 'Text anzeigen');
        } else if (tx.state == VoiceTxState.failed) {
          icon = AdaptiveIcons.error_outline_rounded;
          tooltip = chatText(context, ru: 'Не удалось распознать', en: "Couldn't transcribe", uk: 'Не вдалося розпізнати', es: 'No se pudo transcribir', pt: 'Não foi possível transcrever', ptBr: 'Não foi possível transcrever', fr: 'Transcription impossible', de: 'Transkription fehlgeschlagen');
        } else {
          icon = AdaptiveIcons.voice_transcribe;
          tooltip = chatText(context, ru: 'Показать текст', en: 'Show text', uk: 'Показати текст', es: 'Mostrar texto', pt: 'Mostrar texto', ptBr: 'Mostrar texto', fr: 'Afficher le texte', de: 'Text anzeigen');
        }
        return Semantics(
          button: true,
          label: tooltip,
          child: Tooltip(
            message: tooltip,
            // Зона нажатия 40×40, как у перевода (29.11.2026): по 24×24
            // промах уходил в пузырь и запускал голосовое.
            child: InkResponse(
              onTap: () => tx.onTap(context),
              radius: 20,
              containedInkWell: false,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, size: 16, color: muted),
                    // Premium hint for free users who have not unlocked
                    // on-device voice-to-text. A gold padlock — the app's
                    // established "locked behind Premium" mark (see the
                    // cosmetics screen) — rather than a star, which reads as
                    // "premium user" elsewhere. Never gates an existing
                    // transcript.
                    if (tx.text == null && !tx.canTranscribe)
                      const Positioned(
                        right: -3,
                        top: -3,
                        child: Icon(
                          AdaptiveIcons.lock_rounded,
                          size: 9,
                          color: kPremiumGold,
                        ),
                      ),
                  ],
                )),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The transcript itself, rendered INSIDE the bubble under the waveform, where
/// it has the full bubble width to wrap into. Collapsed → nothing at all.
class VoiceTranscriptionBody extends StatelessWidget {
  const VoiceTranscriptionBody({
    super.key,
    required this.tx,
    required this.color,
    this.background,
  });

  final VoiceTranscriptionController tx;
  final Color color;

  /// Своя подложка — для кружка, у которого нет пузыря (текст лежит прямо
  /// на обоях). `null` — лёгкая подложка цветом текста внутри пузыря.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        tx,
        VoiceTranscriptionPrefs.instance,
      ]),
      builder: (context, _) {
        final raw = tx.text;
        final show = raw != null && tx.expanded;
        // Мат — звёздочками, если так выбрано в настройках (на показе, не в
        // кэше: выключил — увидел как есть).
        final text = !show
            ? ''
            : (VoiceTranscriptionPrefs.instance.hideProfanity
                ? maskProfanity(raw)
                : raw);
        // Раскрытие плавное, как у Telegram, а не скачком.
        return AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !show
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                    decoration: BoxDecoration(
                      color: background ?? color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    // Выделяется и копируется, как текст сообщения.
                    child: SelectableText(
                      text,
                      style: TextStyle(
                        color: color.withValues(alpha: 0.92),
                        fontSize: 13.5,
                        height: 1.32,
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
