// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import '../../../l10n/app_localizations.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/app_controller.dart';
import '../../welcome/particle_logo_background.dart';
import '../../welcome/welcome_style.dart';
import '../app/desktop_app_view_model.dart';

/// Real QR-link onboarding for fresh desktop installs.
///
/// Flow:
/// 1. On first frame, asks [AppController.createDesktopLinkRequest] to mint a
///    new server-backed identity for this desktop and return a
///    [DesktopLinkRequest] (or surface a [DesktopLinkFailure]).
/// 2. Renders the request's QR payload (built via
///    [AppController.buildDesktopLinkQrPayload]) so the user can scan it on
///    their phone.
/// 3. Rebuilds on the shared controller tick to reflect status transitions
///    (pending → scanned → applied) and to surface errors. Once the controller
///    accepts a sync bundle and clears [AppController.requiresDesktopProfileSelection],
///    [DesktopProductionApp] swaps this screen out for the shell — no action
///    needed here beyond rebuilding.
class DesktopOnboardingScreen extends StatefulWidget {
  const DesktopOnboardingScreen({
    super.key,
    required this.vm,
    this.onBack,
    @visibleForTesting this.clock,
  });

  /// Часы экрана — подменяются только в проверках паузы между попытками.
  final DateTime Function()? clock;

  /// Вернуться к выбору способа входа. `null` — выбора нет и возвращаться
  /// некуда (так было до 23.09.2026, когда привязка была единственным входом).
  ///
  /// 🔴 Сам экран привязки при этом НЕ ТРОНУТ: он был единственным рабочим
  /// входом, и переделывать его ради нового выбора значило бы поставить под
  /// удар то, что работает.
  final VoidCallback? onBack;

  /// The controller seam. [controller] is derived from it, so every
  /// `widget.controller` use site below keeps working unchanged.
  final DesktopAppViewModel vm;
  AppController get controller => vm.controller;

  @override
  State<DesktopOnboardingScreen> createState() =>
      _DesktopOnboardingScreenState();
}

class _DesktopOnboardingScreenState extends State<DesktopOnboardingScreen> {
  /// Подписи экрана. Короткая дорога: `AppLocalizations.of(context)!` в
  /// каждой строке читался бы хуже самой подписи.
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  DesktopLinkRequest? _request;
  String? _qrPayload;
  String? _errorMessage;
  bool _busy = false;

  /// A link request is valid for ten minutes. Nothing used to notice when that
  /// ran out: the screen kept showing the dead QR, the refresh button reads
  /// «Ожидаем подтверждения…» and is disabled while waiting, so the user was
  /// left scanning a code that could never work and got no feedback at all.
  /// Field report: "отсканировал, но подключения нет" — the QR on screen had
  /// expired four minutes earlier.
  Timer? _ticker;

  /// Time left on the current request. A [ValueNotifier] rather than
  /// `setState` so the once-a-second countdown repaints only the caption —
  /// rebuilding the whole subtree would re-encode the QR bitmap every tick.
  final ValueNotifier<Duration> _timeLeft =
      ValueNotifier<Duration>(Duration.zero);

  /// 🔴 ПОВТОР С ПАУЗОЙ, А НЕ КАЖДУЮ СЕКУНДУ (30.09.2026). Когда обновить
  /// истёкший код не удавалось, мёртвый код оставался на месте, и раз в
  /// секунду уходил новый запрос к серверу ключей — без конца, пока тот не
  /// ответит. Теперь мёртвый код убирается, ошибка названа, «Повторить»
  /// под рукой, а сами мы пробуем снова через 30 с, 1, 2, 4… минуты (не реже
  /// раза в 10 минут). [_timeLeft] в это время отсчитывает паузу.
  int _failedRequests = 0;

  /// Когда пробовать снова самим. `null` — сами не пробуем.
  DateTime? _retryAt;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  void _scheduleRetry() {
    _request = null;
    _qrPayload = null;
    // Компьютер удалён с аккаунта — код не появится, пока человек не
    // выберет выход ниже; стучаться в сервер незачем.
    if (widget.controller.desktopDeviceRemovedFromAccount) {
      _retryAt = null;
      return;
    }
    _failedRequests += 1;
    final seconds = 30 * (1 << (_failedRequests - 1).clamp(0, 5));
    final pause = Duration(seconds: seconds > 600 ? 600 : seconds);
    _retryAt = _now().add(pause);
    _timeLeft.value = pause;
  }

  @override
  void initState() {
    super.initState();
    // Rebuild on the shared, debounced tick rather than a subscription of
    // this screen's own.
    //
    // NOT diffed, deliberately: this screen is what the user stares at while a
    // phone scans the QR, and the transitions it must catch (request accepted,
    // profile appears, auth state moves) are exactly the ones a signature
    // could get wrong. Stranding someone on a dead QR is the failure this
    // screen already had once — see the field report above.
    widget.vm.ticks.addListener(_onTick_);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startRequest());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _timeLeft.dispose();
    widget.vm.ticks.removeListener(_onTick_);
    super.dispose();
  }

  /// Controller tick: something moved, redraw the pairing state.
  ///
  /// Named with a trailing underscore to stay clear of [_onTick], which is the
  /// once-a-second countdown and a different thing entirely.
  void _onTick_() {
    if (mounted) setState(() {});
  }

  /// Keeps the countdown honest and replaces the code the moment it dies.
  void _onTick() {
    if (!mounted) return;
    final req = _request;
    if (req == null) {
      final retryAt = _retryAt;
      if (retryAt == null) {
        _timeLeft.value = Duration.zero;
        return;
      }
      final left = retryAt.difference(_now());
      _timeLeft.value = left.isNegative ? Duration.zero : left;
      if (left > Duration.zero || _busy) return;
      unawaited(_startRequest());
      return;
    }
    final leftMs = req.expiresAtMs - _now().millisecondsSinceEpoch;
    _timeLeft.value = Duration(milliseconds: leftMs > 0 ? leftMs : 0);
    if (leftMs > 0 || _busy) return;

    // Expired. Do NOT mint a replacement while a pairing is actually in
    // flight — the phone has already scanned and is waiting on confirmation,
    // and minting would cancel the very request it is answering.
    final state = widget.controller.authFlowState;
    if (state == AuthFlowState.qrScannedWaitConfirm ||
        state == AuthFlowState.bundleApplying) {
      return;
    }
    unawaited(_startRequest());
  }

  Future<void> _startRequest() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _errorMessage = null;
    });
    try {
      final request = await widget.controller.createDesktopLinkRequest(
        deviceLabel: 'Secretly Desktop',
      );
      if (!mounted) return;
      setState(() {
        _request = request;
        _qrPayload = widget.controller.buildDesktopLinkQrPayload(request);
        _busy = false;
        _failedRequests = 0;
        _retryAt = null;
      });
      // Seed the countdown immediately so the caption never shows a stale
      // value for the first second of a brand-new code.
      final leftMs = request.expiresAtMs - _now().millisecondsSinceEpoch;
      _timeLeft.value = Duration(milliseconds: leftMs > 0 ? leftMs : 0);
    } on DesktopLinkFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorMessage = failure.message;
        _scheduleRetry();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _scheduleRetry();
        // 🔴 НЕ `e.toString()`.
        //
        // Так на экран человеку попадал текст исключения Dart — например
        // «Bad state: publishKeys returned ok=false» прямо под надписью «QR
        // недоступен». Понять из этого нельзя ничего, а сделать тем более:
        // человек видит слово «ошибка» и не знает, ждать ему, перезапускать
        // или звать на помощь.
        //
        // Известные причины приходят сюда типизированными
        // ([DesktopLinkFailure]) и показываются своим текстом выше. Всё
        // остальное — это «мы сами не знаем», и честнее сказать именно так,
        // добавив то единственное, что человек может сделать. Подробность
        // остаётся в журнале, где ей и место.
        _errorMessage = _l10n.desktopPairingPrepareFailed;
      });
    }
  }

  Future<void> _cancelAndRetry() async {
    final req = _request;
    if (req != null) {
      try {
        await widget.controller.cancelDesktopLinkRequest(req.requestId);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _request = null;
      _qrPayload = null;
    });
    await _startRequest();
  }

  WelcomeBackgroundMood? _lastMood;

  /// Пока телефон подтверждает и переносит переписку, фон «работает».
  void _syncMood() {
    final state = widget.controller.authFlowState;
    final working = state == AuthFlowState.qrScannedWaitConfirm ||
        state == AuthFlowState.bundleApplying;
    final mood = working ? WelcomeBackgroundMood.work : null;
    if (mood == _lastMood) return;
    _lastMood = mood;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) WelcomeBackdrop.setMood(context, mood);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = WelcomeStyle.of(context);
    final extraError = _extraError;
    _syncMood();
    return Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 56,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          WelcomeHeading(
                            title: _l10n.welcomeDesktopQrTitle,
                            // 🔴 Подписи — ТЕЛЕФОННЫЕ, из тех же ключей, что
                            // рисует телефон (01.10.2026): человек ищет на
                            // телефоне кнопку с тем же названием.
                            body: desktopPairingHowToText(_l10n),
                            titleSize: 34,
                          ),
                          const SizedBox(height: 30),
                          _qrCard(s),
                          const SizedBox(height: 22),
                          _statusLine(s),
                          const SizedBox(height: 6),
                          _validityLine(s),
                          // The status line ALREADY renders
                          // `controller.authFlowError` whenever the flow is in
                          // `authError`, and `_errorMessage` is set from the
                          // very same failure — show the second copy only
                          // when it says something the status line does not
                          // (seen twice on a live account 08.09.2026).
                          if (extraError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              extraError,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: s.error,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(width: 280, child: _actionButton()),
                          if (widget.controller
                              .desktopDeviceRemovedFromAccount) ...[
                            const SizedBox(height: 12),
                            _recoveryBlock(s),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.onBack != null)
          Positioned(
            top: 12,
            left: 16,
            child: WelcomeBackButton(
              tooltip: _l10n.desktopAuthBack,
              onPressed: widget.onBack,
            ),
          ),
      ],
    );
  }

  Widget _qrCard(WelcomeStyle s) {
    final payload = _qrPayload;
    // 02.12.2026: 260 вместо 200 — код стал ссылкой (на ~45 знаков
    // длиннее), а на Windows при 100 % масштабе модуль в 2,5 пикселя камера
    // телефона брала не всегда.
    const size = 260.0;
    return Container(
      width: 296,
      height: 296,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s.fluent ? 8 : 28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 80,
            offset: Offset(0, 30),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: payload == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_busy)
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF0A0A0A),
                    ),
                  )
                else
                  const Icon(
                    Icons.qr_code_2_rounded,
                    size: 48,
                    color: Colors.black38,
                  ),
                const SizedBox(height: 12),
                Text(
                  _busy
                      ? _l10n.desktopPairingPreparingQr
                      : _l10n.desktopPairingQrUnavailable,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF0A0A0A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : QrImageView(
              data: payload,
              version: QrVersions.auto,
              size: size,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Color(0xFF0A0A0A),
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Color(0xFF0A0A0A),
              ),
            ),
    );
  }

  /// Countdown under the code. Without it an expired QR is indistinguishable
  /// from a live one, which is exactly how a user ends up scanning a dead
  /// code over and over.
  Widget _validityLine(WelcomeStyle s) {
    return ValueListenableBuilder<Duration>(
      valueListenable: _timeLeft,
      builder: (ctx, left, _) {
        final caption = s.caption.copyWith(fontSize: 12.5);
        const warning = Color(0xFFFF9F0A);
        if (_request == null) {
          // Пауза перед следующей попыткой — видна, а не угадывается.
          if (_retryAt == null || _busy) return const SizedBox.shrink();
          return Text(
            _l10n.desktopPairingRetryIn(left.inSeconds),
            textAlign: TextAlign.center,
            style: caption,
          );
        }
        if (left <= Duration.zero) {
          return Text(
            _l10n.desktopPairingCodeExpired,
            textAlign: TextAlign.center,
            style: caption.copyWith(color: warning),
          );
        }
        final m = left.inMinutes;
        final sec = left.inSeconds % 60;
        final expiringSoon = left.inSeconds <= 60;
        return Text(
          _l10n.desktopPairingCodeValidFor(
            '$m:${sec.toString().padLeft(2, '0')}',
          ),
          textAlign: TextAlign.center,
          style: expiringSoon ? caption.copyWith(color: warning) : caption,
        );
      },
    );
  }

  /// [_errorMessage], unless the status line is already saying it.
  ///
  /// Compared by text rather than by state, because the duplication is a
  /// property of the two STRINGS coinciding — the flow can reach `authError`
  /// through paths that set a different `_errorMessage`, and that one is worth
  /// showing.
  String? get _extraError {
    final message = _errorMessage;
    if (message == null || message.trim().isEmpty) return null;
    final status = _authFlowLabel(widget.controller.authFlowState);
    return message.trim() == status.trim() ? null : message;
  }

  /// Строка состояния с «дышащей» точкой, как в макете: зелёная — ждём
  /// сканирования, синяя — телефон подтверждает, красная — ошибка.
  Widget _statusLine(WelcomeStyle s) {
    final state = widget.controller.authFlowState;
    final label = _authFlowLabel(state);
    var dot = const Color(0xFF34D399);
    var color = s.textSecondary;
    if (state == AuthFlowState.authError) {
      dot = s.error;
      color = s.error;
    }
    if (state == AuthFlowState.bundleApplying ||
        state == AuthFlowState.qrScannedWaitConfirm) {
      dot = s.focus;
      color = s.text;
    }
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BreathingDot(color: dot),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Shown only when this desktop's device id is gone from the account.
  ///
  /// Without it the screen is a dead end: generating a QR calls keys-setup,
  /// keys-setup refuses because the device was removed, and the instruction
  /// above ("scan from your phone") cannot be followed because no code is ever
  /// produced. This is the way out — and it is a separate, explicit button
  /// rather than something the retry does silently, because it discards this
  /// desktop's device identity.
  Widget _recoveryBlock(WelcomeStyle s) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _l10n.desktopPairingRevoked,
          textAlign: TextAlign.center,
          style: s.caption,
        ),
        const SizedBox(height: 12),
        WelcomePrimaryButton(
          label: _repairing
              ? _l10n.desktopPairingPreparingNew
              : _l10n.desktopPairingConnectAsNew,
          onPressed: (_repairing || _busy) ? null : _resetIdentityAndRetry,
        ),
      ],
    );
  }

  bool _repairing = false;

  Future<void> _resetIdentityAndRetry() async {
    if (_repairing) return;
    setState(() {
      _repairing = true;
      _errorMessage = null;
    });
    try {
      await widget.controller.resetDesktopDeviceIdentityForRepair();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _repairing = false;
        // Не текст исключения — см. пояснение в [_startRequest].
        _errorMessage = _l10n.desktopPairingIdentityResetFailed;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _repairing = false);
    // The identity is fresh; ask for a code with it.
    await _startRequest();
  }

  Widget _actionButton() {
    final state = widget.controller.authFlowState;
    // Only a pairing that is genuinely mid-flight should lock the button.
    // It used to be disabled in every "waiting" state, so once the code
    // expired the user had a dead QR and no way to ask for a new one.
    final pairingInFlight = state == AuthFlowState.qrScannedWaitConfirm ||
        state == AuthFlowState.bundleApplying;
    final canRetry = !_busy && !pairingInFlight;
    return WelcomeTextButton(
      label: pairingInFlight
          ? _l10n.desktopPairingWaitingConfirm
          : (_busy
                ? _l10n.desktopPairingPreparingQr
                // Кода нет, потому что сорвалось, — кнопка так и называется.
                : (_retryAt != null
                      ? _l10n.desktopDevicesRetry
                      : _l10n.desktopPairingNewQr)),
      onPressed: canRetry ? _cancelAndRetry : null,
    );
  }

  String _authFlowLabel(AuthFlowState s) {
    switch (s) {
      case AuthFlowState.unauthenticated:
        return _busy
            ? _l10n.desktopPairingCreatingRequest
            : _l10n.desktopPairingReadyToScan;
      case AuthFlowState.qrSessionPending:
        return _l10n.desktopPairingWaitingScan;
      case AuthFlowState.qrScannedWaitConfirm:
        return _l10n.desktopPairingScannedConfirmOnPhone;
      case AuthFlowState.bundleApplying:
        return _l10n.desktopPairingFetchingProfile;
      case AuthFlowState.authenticated:
        return _l10n.desktopPairingConnectedLoading;
      case AuthFlowState.authError:
        return widget.controller.authFlowError ??
            _l10n.desktopPairingConnectionError;
    }
  }

}

/// Как дойти на телефоне до кнопки привязки — подписями самого телефона:
/// вкладка настроек (`settingsTitle`), плитка «Устройства» (`devicesSection`)
/// и кнопка сканирования (`devicesConnectDevice`, та же строка, что у
/// `devices_auth_screen.dart`). Свой перевод этих подписей здесь разошёлся бы
/// с телефоном на первой же правке.
@visibleForTesting
String desktopPairingHowToText(AppLocalizations l10n) =>
    l10n.desktopPairingHowTo(
      l10n.settingsTitle,
      l10n.devicesSection,
      l10n.devicesConnectDevice,
    );

/// Точка состояния, которая мягко «дышит» (в макете — `sfBreath`). При
/// выключенных анимациях стоит.
class _BreathingDot extends StatefulWidget {
  const _BreathingDot({required this.color});

  final Color color;

  @override
  State<_BreathingDot> createState() => _BreathingDotState();
}

class _BreathingDotState extends State<_BreathingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still || WelcomeBackdropTesting.still) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
