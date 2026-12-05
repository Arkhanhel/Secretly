// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т2.2 (п. 19): галерея телефона при ошибке крутила
// скелетон бесконечно и не видела новых вложений, пока открыта.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/ui/widgets/conversation_media_gallery.dart';

class _Ctrl extends AppController {
  int calls = 0;
  bool fail = true;
  String signature = 's1';
  final StreamController<void> changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changed => changes.stream;

  @override
  Future<String> conversationMediaSignature(String convoId) async => signature;

  @override
  Future<List<ChatEvent>> loadEventsAll(String convoId, {int limit = 5000}) async {
    calls++;
    if (fail) throw StateError('база заперта');
    return const <ChatEvent>[];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget app(AppController c) => MaterialApp(
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: ConversationMediaGallerySection(controller: c, convoId: 'c1'),
      ),
    ),
  );

  testWidgets('ошибка — объяснение и «Повторить»; новое вложение — перечитка', (
    t,
  ) async {
    final ctrl = _Ctrl();
    await t.pumpWidget(app(ctrl));
    await t.pump();
    await t.pump();
    expect(find.text('Не удалось загрузить вложения'), findsOneWidget);
    expect(ctrl.calls, 1);

    ctrl.fail = false;
    await t.tap(find.text('Повторить'));
    await t.pump();
    await t.pump();
    expect(ctrl.calls, 2);
    expect(find.text('Не удалось загрузить вложения'), findsNothing);

    // Изменение без новых вложений — не перечитывает.
    ctrl.changes.add(null);
    await t.pump(const Duration(milliseconds: 700));
    await t.pump();
    expect(ctrl.calls, 2);

    // Пришло вложение — отпечаток другой, галерея перечитывается.
    ctrl.signature = 's2';
    ctrl.changes.add(null);
    await t.pump(const Duration(milliseconds: 700));
    await t.pump();
    expect(ctrl.calls, 3);
  });
}
