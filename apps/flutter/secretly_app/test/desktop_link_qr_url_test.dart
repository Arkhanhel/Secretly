// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';

import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/desktop_link_flow.dart';
import 'package:secretly_app/security/qr_payload.dart';

/// QR привязки ПК — ссылка (02.12.2026): камера телефона открывает
/// приложение, сканер «Контактов» ведёт на подтверждение, а старые телефоны
/// читают её прежним разбором.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const request = DesktopLinkRequest(
    requestId: 'a1b2c3d4e5f60718293a4b5c6d7e8f90',
    targetProfileId: 'OD3S-WHK6-ABCD-E-FGHIJKL',
    targetDeviceId: '3a215e00-1111-2222-3333-444455555419',
    requestNonce: '0f1e2d3c4b5a69788796a5b4c3d2e1f0',
    deviceLabel: 'MacBook Pro (macOS)',
    createdAtMs: 1795000000000,
    expiresAtMs: 1795000600000,
    status: 'pending',
    identityKeyB64: 'q+/aBcDeFgHiJkLmNoPqRsTuVwXyZ0123456789abc=',
  );

  /// Разбор телефонов до 02.12.2026 — дословно (`_parseDesktopLinkQrPayload`
  /// без раскодирования подписи).
  Map<String, String> oldPhoneParse(String raw) {
    final out = <String, String>{};
    for (final p in raw.trim().split(RegExp(r'[\n&]+'))) {
      final idx = p.indexOf('=');
      if (idx <= 0) continue;
      final k = p.substring(0, idx).trim().toLowerCase();
      final v = p.substring(idx + 1).trim();
      if (k.isEmpty || v.isEmpty) continue;
      out[k] = v;
    }
    return out;
  }

  late final String raw;
  setUpAll(() => raw = AppController().buildDesktopLinkQrPayload(request));

  test('QR — ссылка на links.secretlyapp.com, поля после #', () {
    final uri = Uri.parse(raw);
    expect(uri.scheme, 'https');
    expect(uri.host, 'links.secretlyapp.com');
    expect(uri.path, '/link-device');
    expect(uri.query, isEmpty, reason: 'до сервера ссылок ничего не доходит');
    expect(uri.fragment, contains('type=$desktopLinkQrType'));
    expect(raw, isNot(contains(' ')), reason: 'пробел рвёт ссылку в камере');
    expect(raw, isNot(contains('\n')));
  });

  test('новый телефон: все поля, подпись раскодирована', () {
    final p = DesktopLinkQrPayload.tryParse(raw)!;
    expect(p.requestId, request.requestId);
    expect(p.targetProfileId, request.targetProfileId);
    expect(p.targetDeviceId, request.targetDeviceId);
    expect(p.requestNonce, request.requestNonce);
    expect(p.deviceLabel, 'MacBook Pro (macOS)');
    expect(p.expiresAtMs, request.expiresAtMs);
    expect(p.identityKeyB64, request.identityKeyB64);
    expect(p.serverBinding, startsWith('keys='));
  });

  test('ссылка из камеры (Uri.toString) разбирается так же', () {
    final p = DesktopLinkQrPayload.tryParse(Uri.parse(raw).toString())!;
    expect(p.requestId, request.requestId);
    expect(p.identityKeyB64, request.identityKeyB64);
  });

  test('старый телефон читает новый QR прежним разбором', () {
    final m = oldPhoneParse(raw);
    expect(m['type'], desktopLinkQrType);
    expect(m['request_id'], request.requestId);
    expect(m['target_profile_id'], request.targetProfileId);
    expect(m['target_device_id'], request.targetDeviceId);
    expect(m['request_nonce'], request.requestNonce);
    expect(m['expires_at_ms'], '${request.expiresAtMs}');
    expect(m['identity_key'], request.identityKeyB64);
    expect(m['server_binding'], startsWith('keys='));
  });

  test('старый текстовый QR (ПК до 02.12) новый телефон по-прежнему читает', () {
    final legacy = [
      'type=$desktopLinkQrType',
      'request_id=r1',
      'target_profile_id=p1',
      'target_device_id=d1',
      'request_nonce=n1',
      'device_label=MacBook Pro (macOS)',
      'expires_at_ms=5',
    ].join('\n');
    final p = DesktopLinkQrPayload.tryParse(legacy)!;
    expect(p.requestId, 'r1');
    expect(p.deviceLabel, 'MacBook Pro (macOS)');
  });

  test('QR профиля привязкой ПК не считается, и наоборот', () {
    expect(
      DesktopLinkQrPayload.tryParse(
        'https://links.secretlyapp.com/profile/OD3S-WHK6-ABCD-E-FGHIJKL',
      ),
      isNull,
    );
    expect((QrPayload.tryParse(raw).secretlyId ?? '').trim(), isEmpty);
  });
}
