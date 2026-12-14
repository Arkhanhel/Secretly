// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:secretly_app/security/auth_signer.dart';
import 'package:secretly_app/security/device_keys.dart';
import 'package:secretly_app/security/duress_push_silencer.dart';
import 'package:secretly_app/security/profile_space.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

// А0 (12.12.2026): обманка кода принуждения не вытесняет push настоящего
// профиля — сперва его push снимается подписанным запросом.

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.root);
  final String root;
  @override
  Future<String?> getApplicationDocumentsPath() async => p.join(root, 'docs');
  @override
  Future<String?> getApplicationSupportPath() async =>
      p.join(root, 'support');
  @override
  Future<String?> getTemporaryPath() async => p.join(root, 'tmp');
}

Future<MainPushIdentity> _identity() async => MainPushIdentity(
  deviceId: 'dev-main',
  keyPair: await Ed25519().newKeyPair(),
  relayBaseUrl: Uri.parse('https://relay.example'),
  platforms: const <String>['android'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;

  setUp(() async {
    ProfileSpaceRuntime.resetForTesting();
    DuressPushSilencer.resetForTesting();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    root = await Directory.systemTemp.createTemp('secretly_silencer_');
    PathProviderPlatform.instance = _FakePaths(root.path);
  });

  tearDown(() async {
    ProfileSpaceRuntime.resetForTesting();
    DuressPushSilencer.resetForTesting();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    await root.delete(recursive: true);
  });

  group('loadMainIdentity', () {
    test('без устройства, локального профиля или ключа — снимать нечего', () async {
      final keys = DeviceKeys.create();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(
        await DuressPushSilencer.loadMainIdentity(
          prefs: await SharedPreferences.getInstance(),
          deviceKeys: keys,
          platformsOverride: const <String>['android'],
        ),
        isNull,
      );

      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'device_id': 'dev-1',
        'profile_id': 'LOCAL-abc',
      });
      expect(
        await DuressPushSilencer.loadMainIdentity(
          prefs: await SharedPreferences.getInstance(),
          deviceKeys: keys,
          platformsOverride: const <String>['android'],
        ),
        isNull,
      );

      // Ключа нет — и он НЕ создаётся.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'device_id': 'dev-1',
        'profile_id': 'P-1',
      });
      expect(
        await DuressPushSilencer.loadMainIdentity(
          prefs: await SharedPreferences.getInstance(),
          deviceKeys: keys,
          platformsOverride: const <String>['android'],
        ),
        isNull,
      );
      expect(
        await keys.loadIdentityKeyPairIfPresent(
          profileId: 'P-1',
          deviceId: 'dev-1',
        ),
        isNull,
      );
    });

    test('берёт номер устройства, ключ и адрес реле из привязки', () async {
      final keys = DeviceKeys.create();
      final created = await keys.loadIdentityKeyPair(
        profileId: 'P-1',
        deviceId: 'dev-1',
      );
      SharedPreferences.setMockInitialValues(<String, Object>{
        'device_id': 'dev-1',
        'profile_id': 'P-1',
        'server_binding_v1':
            'keys=https://keys.example;relay=https://relay.example',
      });
      final identity = await DuressPushSilencer.loadMainIdentity(
        prefs: await SharedPreferences.getInstance(),
        deviceKeys: keys,
        platformsOverride: const <String>['ios', 'ios_voip'],
      );
      expect(identity, isNotNull);
      expect(identity!.deviceId, 'dev-1');
      expect(identity.relayBaseUrl.toString(), 'https://relay.example');
      expect(identity.platforms, <String>['ios', 'ios_voip']);
      expect(
        (await identity.keyPair.extractPublicKey()).bytes,
        (await created.extractPublicKey()).bytes,
      );
    });
  });

  group('mayRegisterInActiveSpace', () {
    test('настоящий профиль регистрирует как раньше', () async {
      DuressPushSilencer.setPendingForTesting(await _identity());
      DuressPushSilencer.silenceOverride = (_) async => false;
      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isTrue);
    });

    test('обманка ждёт снятия push настоящего профиля', () async {
      await ProfileSpaceRuntime.enter(ProfileSpace.alt);
      DuressPushSilencer.setPendingForTesting(await _identity());
      var calls = 0;
      var succeed = false;
      DuressPushSilencer.silenceOverride = (_) async {
        calls++;
        return succeed;
      };

      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isFalse);
      expect(DuressPushSilencer.hasPending, isTrue);

      succeed = true;
      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isTrue);
      expect(DuressPushSilencer.hasPending, isFalse);

      // Снято — больше не ходим на сервер.
      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isTrue);
      expect(calls, 2);
    });

    test('обманка без настоящего профиля регистрирует сразу', () async {
      await ProfileSpaceRuntime.enter(ProfileSpace.alt);
      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isTrue);
    });

    test('настоящий профиль стёрт — вытеснение его устройства и нужно', () async {
      await ProfileSpaceRuntime.enter(ProfileSpace.alt);
      DuressPushSilencer.setPendingForTesting(
        await _identity(),
        mainWiped: true,
      );
      var calls = 0;
      DuressPushSilencer.silenceOverride = (_) async {
        calls++;
        return false;
      };
      expect(await DuressPushSilencer.mayRegisterInActiveSpace(), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
    });

    test('вход в настоящий профиль сбрасывает ожидание', () async {
      DuressPushSilencer.setPendingForTesting(await _identity());
      DuressPushSilencer.clear();
      expect(DuressPushSilencer.hasPending, isFalse);
    });
  });

  test('запрос снятия подписан ключом настоящего устройства', () async {
    final identity = MainPushIdentity(
      deviceId: 'dev-main',
      keyPair: await Ed25519().newKeyPair(),
      relayBaseUrl: Uri.parse('https://relay.example'),
      platforms: const <String>['ios', 'ios_voip'],
    );
    final publicKey = await identity.keyPair.extractPublicKey();
    final seen = <String>[];
    DuressPushSilencer.httpClientFactoryOverride = () => MockClient((
      http.Request req,
    ) async {
      expect(req.url.toString(), 'https://relay.example/v1/push/dev-main');
      expect(req.headers['x-secretly-device-id'], 'dev-main');
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      expect(body['token'], '');
      expect(body['enabled'], false);
      final platform = body['platform'] as String;
      seen.add(platform);
      final msg = AuthSigner.relayHttpPushTokenSetMessage(
        deviceId: 'dev-main',
        token: '',
        platform: platform,
        enabled: false,
        policyB64: '',
        tsMs: int.parse(req.headers['x-secretly-ts-ms']!),
        nonceB64: req.headers['x-secretly-nonce-b64']!,
      );
      final ok = await Ed25519().verify(
        msg,
        signature: Signature(
          base64Decode(req.headers['x-secretly-signature-b64']!),
          publicKey: publicKey,
        ),
      );
      expect(ok, isTrue);
      return http.Response('{}', 200);
    });

    await ProfileSpaceRuntime.enter(ProfileSpace.alt);
    DuressPushSilencer.setPendingForTesting(identity);
    expect(await DuressPushSilencer.ensureMainSilenced(), isTrue);
    expect(seen, <String>['ios', 'ios_voip']);
  });

  test('отказ реле — push не считается снятым', () async {
    DuressPushSilencer.httpClientFactoryOverride = () =>
        MockClient((_) async => http.Response('nope', 401));
    DuressPushSilencer.setPendingForTesting(await _identity());
    expect(await DuressPushSilencer.ensureMainSilenced(), isFalse);
    expect(DuressPushSilencer.hasPending, isTrue);
  });
}
