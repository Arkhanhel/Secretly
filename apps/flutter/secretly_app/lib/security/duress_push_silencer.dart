// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../transport/resilient_http_client.dart';
import '../transport/server_clock.dart';
import 'auth_signer.dart';
import 'device_keys.dart';
import 'profile_space.dart';

/// А0 (12.12.2026): push настоящего профиля при входе кодом принуждения.
///
/// 🔴 ЗАЧЕМ. На реле один push-токен телефона принадлежит одному устройству:
/// когда обманка регистрировала тот же токен, реле помечало настоящее
/// устройство вытесненным (`superseded_at_ms`), и отправители переставали
/// слать ему копии — сообщения настоящему профилю ТЕРЯЛИСЬ навсегда. А если
/// обманка токен не берёт, реле продолжает будить телефон от имени настоящего
/// профиля, и в обманке всплывают его уведомления и звонки с именами.
///
/// КАК. Пока процесс ещё в `main` (шлюз PIN или замок приложения), берём номер
/// устройства и ключ личности настоящего профиля — только из памяти, на диск
/// ничего не пишется — и подписанным запросом снимаем его push-токены
/// (`enabled=false`). Сообщения ему копятся на реле и придут, когда человек
/// откроет настоящий профиль: тот при запуске зарегистрирует токен снова.
/// Обманка регистрирует свой токен только после успешного снятия; до того —
/// повторяет попытки (если снять не вышло, лучше без push в обманке, чем
/// потеря сообщений или чужие имена на экране).
///
/// Если настоящий профиль стирается, ждать нечего: его устройство мертво, и
/// вытеснение его обманкой — то, что нужно.
///
/// Сервер видит момент снятия — как и раньше видел момент вытеснения.
class DuressPushSilencer {
  DuressPushSilencer._();

  static const String _relayHttpBaseUrlEnv = String.fromEnvironment(
    'SECRETLY_RELAY_HTTP_BASE_URL',
    defaultValue: '',
  );
  static const String _relayHttpBaseUrlLegacyEnv = String.fromEnvironment(
    'SECRETLY_RELAY_BASE_URL',
    defaultValue: '',
  );

  /// Те же ключи, что у контроллера (`AppController._prefs*Key`).
  static const String _prefsDeviceIdKey = 'device_id';
  static const String _prefsProfileIdKey = 'profile_id';
  static const String _prefsServerBindingKey = 'server_binding_v1';

  static MainPushIdentity? _pending;
  static bool _mainWiped = false;
  static Future<bool>? _inFlight;

  /// Для тестов: подмена отправки запроса.
  @visibleForTesting
  static Future<bool> Function(MainPushIdentity identity)? silenceOverride;

  /// Для тестов: подмена HTTP-клиента настоящей отправки.
  @visibleForTesting
  static http.Client Function()? httpClientFactoryOverride;

  /// Есть ли настоящий профиль, чей push ещё не снят.
  static bool get hasPending => _pending != null;

  /// Вызывать в `main`, ДО стирания и до перехода в `alt`. Никогда не бросает.
  static Future<void> captureMain({required bool mainWillBeWiped}) async {
    _mainWiped = mainWillBeWiped;
    try {
      if (ProfileSpaceRuntime.active != ProfileSpace.main) return;
      final prefs = await SharedPreferences.getInstance();
      final identity = await loadMainIdentity(
        prefs: prefs,
        deviceKeys: DeviceKeys.create(),
      );
      _pending = identity;
      if (identity != null) unawaited(_attempt());
    } catch (_) {
      // Не смогли прочитать — значит, и снимать нечего; обманка не должна
      // зависнуть без push навсегда.
      _pending = null;
    }
  }

  /// Можно ли текущему пространству регистрировать push-токен.
  static Future<bool> mayRegisterInActiveSpace() async {
    if (ProfileSpaceRuntime.active != ProfileSpace.alt) return true;
    return ensureMainSilenced();
  }

  /// `true`, когда настоящий профиль больше не будет разбужен этим токеном.
  static Future<bool> ensureMainSilenced() async {
    if (_pending == null) return true;
    if (_mainWiped) {
      unawaited(_attempt());
      return true;
    }
    return _attempt();
  }

  /// Вход в настоящий профиль: снимать больше нечего.
  static void clear() {
    _pending = null;
    _mainWiped = false;
  }

  static Future<bool> _attempt() {
    final running = _inFlight;
    if (running != null) return running;
    final identity = _pending;
    if (identity == null) return Future<bool>.value(true);
    final future = () async {
      bool ok;
      try {
        ok = await (silenceOverride ?? _silence)(identity);
      } catch (_) {
        ok = false;
      }
      if (ok && identical(_pending, identity)) _pending = null;
      return ok;
    }();
    _inFlight = future;
    return future.whenComplete(() => _inFlight = null);
  }

  @visibleForTesting
  static Future<MainPushIdentity?> loadMainIdentity({
    required SharedPreferences prefs,
    required DeviceKeys deviceKeys,
    List<String>? platformsOverride,
  }) async {
    final deviceId = (prefs.getString(_prefsDeviceIdKey) ?? '').trim();
    final profileId = (prefs.getString(_prefsProfileIdKey) ?? '').trim();
    if (deviceId.isEmpty ||
        profileId.isEmpty ||
        profileId.startsWith('LOCAL-')) {
      return null;
    }
    final platforms = platformsOverride ?? _platforms();
    if (platforms.isEmpty) return null;
    final keyPair = await deviceKeys.loadIdentityKeyPairIfPresent(
      profileId: profileId,
      deviceId: deviceId,
    );
    if (keyPair == null) return null;
    return MainPushIdentity(
      deviceId: deviceId,
      keyPair: keyPair,
      relayBaseUrl: _relayBaseUrl(prefs.getString(_prefsServerBindingKey)),
      platforms: platforms,
    );
  }

  /// Для тестов: платформы push вместо определяемых по ОС.
  @visibleForTesting
  static List<String>? platformsOverride;

  static List<String> _platforms() {
    final forced = platformsOverride;
    if (forced != null) return forced;
    if (Platform.isAndroid) return const <String>['android'];
    if (Platform.isIOS) return const <String>['ios', 'ios_voip'];
    return const <String>[];
  }

  static Uri _relayBaseUrl(String? binding) {
    for (final part in (binding ?? '').split(';')) {
      final p = part.trim();
      if (!p.startsWith('relay=')) continue;
      final raw = p.substring('relay='.length).trim();
      final uri = Uri.tryParse(raw);
      if (raw.isNotEmpty && uri != null) return uri;
    }
    final primary = _relayHttpBaseUrlEnv.trim();
    if (primary.isNotEmpty) return Uri.parse(primary);
    final legacy = _relayHttpBaseUrlLegacyEnv.trim();
    if (legacy.isNotEmpty) return Uri.parse(legacy);
    return Uri.parse('http://127.0.0.1:8082');
  }

  static Future<bool> _silence(MainPushIdentity identity) async {
    final client = (httpClientFactoryOverride ?? createResilientHttpClient)();
    try {
      for (final platform in identity.platforms) {
        final tsMs = ServerClock.instance.nowMs();
        final nonceB64 = AuthSigner.randomNonceB64(bytes: 16);
        final msg = AuthSigner.relayHttpPushTokenSetMessage(
          deviceId: identity.deviceId,
          token: '',
          platform: platform,
          enabled: false,
          policyB64: '',
          tsMs: tsMs,
          nonceB64: nonceB64,
        );
        final sigB64 = await AuthSigner.signEd25519B64(
          identityKeyPair: identity.keyPair,
          message: msg,
        );
        final resp = await client
            .post(
              identity.relayBaseUrl.resolve('/v1/push/${identity.deviceId}'),
              headers: {
                'content-type': 'application/json',
                'x-secretly-device-id': identity.deviceId,
                'x-secretly-ts-ms': tsMs.toString(),
                'x-secretly-nonce-b64': nonceB64,
                'x-secretly-signature-b64': sigB64,
              },
              body: jsonEncode({
                'token': '',
                'platform': platform,
                'enabled': false,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (resp.statusCode < 200 || resp.statusCode >= 300) return false;
      }
      return true;
    } finally {
      client.close();
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    _pending = null;
    _mainWiped = false;
    _inFlight = null;
    silenceOverride = null;
    httpClientFactoryOverride = null;
    platformsOverride = null;
  }

  @visibleForTesting
  static void setPendingForTesting(
    MainPushIdentity? identity, {
    bool mainWiped = false,
  }) {
    _pending = identity;
    _mainWiped = mainWiped;
  }
}

/// Чем подписать снятие push настоящего профиля. Живёт только в памяти.
class MainPushIdentity {
  MainPushIdentity({
    required this.deviceId,
    required this.keyPair,
    required this.relayBaseUrl,
    required this.platforms,
  });

  final String deviceId;
  final SimpleKeyPair keyPair;
  final Uri relayBaseUrl;
  final List<String> platforms;
}
