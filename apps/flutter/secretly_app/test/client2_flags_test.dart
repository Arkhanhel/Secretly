// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Блок `client2` подписанного /v1/config (ТЗ остатка аудита §0.1): подпись
// побайтово как у Rust `client2_signing_message`, отказ — все доли 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/client2_flags.dart';
import 'package:secretly_app/entitlements/entitlement_signature.dart';

void main() {
  test('подписываемое сообщение — тот же образец, что в Rust', () {
    expect(
      client2SigningMessage(
        sharesInOrder: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        issuedAtMs: 1760000000123,
      ),
      'secretly-client2-v1|1|2|3|4|5|6|7|8|9|10|1760000000123',
    );
    // Порядок полей в подписи = порядок перечисления.
    expect(Client2Feature.values.map((f) => f.key).toList(), [
      'voice_lane_share',
      'album_pipeline_share',
      'durable_uploads_share',
      'finalize_detach_share',
      'download_raf_share',
      'stable_part_share',
      'quarantine_sql_filter_share',
      'wake_single_flight_share',
      'search_fts_share',
      'streaming_upload_share',
    ]);
  });

  test('не подтверждено или нет блока — всё выключено', () {
    final cfg = {
      'client2': {'wake_single_flight_share': 100},
    };
    expect(
      Client2Flags.fromConfigResponse(cfg, verified: false),
      Client2Flags.defaults,
    );
    expect(
      Client2Flags.fromConfigResponse(const {}, verified: true),
      Client2Flags.defaults,
    );
    expect(
      Client2Flags.defaults.enabledFor(Client2Feature.wakeSingleFlight, 'd1'),
      isFalse,
    );
  });

  test('доли зажаты, ведро устойчиво и растёт без выключения', () {
    final f = Client2Flags.fromConfigResponse({
      'client2': {
        'wake_single_flight_share': 250,
        'stable_part_share': -5,
        'download_raf_share': 30,
      },
    }, verified: true);
    expect(f.shareOf(Client2Feature.wakeSingleFlight), 100);
    expect(f.shareOf(Client2Feature.stablePart), 0);
    expect(f.enabledFor(Client2Feature.wakeSingleFlight, 'x'), isTrue);
    expect(f.enabledFor(Client2Feature.stablePart, 'x'), isFalse);
    expect(f.enabledFor(Client2Feature.downloadRaf, ''), isFalse);

    final ids = List.generate(400, (i) => 'device-$i');
    bool on(int share, String id) => Client2Flags({
      Client2Feature.downloadRaf: share,
    }).enabledFor(Client2Feature.downloadRaf, id);
    final at30 = ids.where((id) => on(30, id)).toSet();
    final at60 = ids.where((id) => on(60, id)).toSet();
    expect(at60.containsAll(at30), isTrue);
    expect(at30.length, inInclusiveRange(80, 160));
  });
}
