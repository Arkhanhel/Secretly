// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// «Серебристый»: серая полоса шапки без размытия (оно даёт нагрузку), плотнее
// прежних 45 % (06.12.2026, владелец).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/ui/widgets/frosted_header_island.dart';

void main() {
  testWidgets('серая полоса без размытия, плотность kSilverBandAlpha', (t) async {
    const band = Color(0xFF1F1F1F);
    await t.pumpWidget(
      const MaterialApp(
        home: SystemTopFadeLayer(height: 120, silverBand: band),
      ),
    );
    final box = t.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(SystemTopFadeLayer),
        matching: find.byType(DecoratedBox),
      ),
    );
    final g = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    for (final c in g.colors) {
      expect(c.a, closeTo(kSilverBandAlpha, 0.01));
    }
    expect(find.byType(BackdropFilter), findsNothing);
    expect(kSilverBandAlpha, inInclusiveRange(0.5, 0.7));
  });
}
