// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// 🔴 ДЕСКТОП: НЕ ТЕРЯТЬ ТО, ЧТО ЧЕЛОВЕК ОТПРАВИЛ (01.12.2026, сверка с
// мобильной 1.9.2).
//
//   · не ушло и пузыря нет — текст, ответ и правка возвращаются в поле
//     (телефон: 1497f1e1);
//   · у красного сообщения в меню «Повторить отправку» и «Отменить»;
//   · пачка файлов при сбое сети остаётся красной с повтором, а не исчезает;
//   · голосовое при сбое не стирается — над полем полоса с повтором;
//   · метка «удалить у всех» действует только от автора (телефон: 4e142ac1).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/app/pending_attachment_upload.dart';
import 'package:secretly_app/l10n/app_localizations.dart';
import 'package:secretly_app/l10n/app_localizations_ru.dart';
import 'package:secretly_app/ui/desktop/app/desktop_media_send.dart';
import 'package:secretly_app/ui/desktop/chat/chat_thread_panel.dart';
import 'package:secretly_app/ui/desktop/chat/message_bubble.dart';
import 'package:secretly_app/ui/desktop/chat/message_context_menu.dart';
import 'package:secretly_app/ui/desktop/design/colors.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  final l10n = AppLocalizationsRu();

  group('меню красного сообщения', () {
    test('🔴 «Повторить» и «Отменить» — первыми', () {
      final sections = MessageContextMenu.sections(
        l10n: l10n,
        isSelf: true,
        canEdit: false,
        canDelete: true,
        canPin: false,
        onCopy: () {},
        onDelete: () {},
        onRetrySend: () {},
        onCancelSend: () {},
      );
      expect(sections.first.map((i) => i.label), [
        'Повторить отправку',
        'Отменить отправку',
      ]);
    });

    test('у обычного сообщения этих пунктов нет', () {
      final labels = MessageContextMenu.sections(
        l10n: l10n,
        isSelf: true,
        canEdit: true,
        canDelete: true,
        canPin: false,
        onCopy: () {},
      ).expand((s) => s).map((i) => i.label);
      expect(labels, isNot(contains('Повторить отправку')));
    });
  });

  group('пачка файлов при сбое', () {
    PendingAttachmentBatchUpload batch() => PendingAttachmentBatchUpload(
      id: 'b1',
      items: [
        PendingPhotoUpload(
          id: 'i1',
          filePath: '/tmp/report.pdf',
          mime: 'application/pdf',
          caption: '',
          totalBytes: 1000,
          asFile: true,
        ),
      ],
      hints: const [PendingUploadHints()],
      convoId: 'c1',
    );

    test('🔴 в сбое — красная строка без круга загрузки', () {
      final b = batch()..failedError = StateError('offline');
      final rows = desktopUploadRows(
        [b],
        selfName: 'Я',
        timeLabel: (_) => '12:00',
      );
      expect(rows, hasLength(1));
      expect(rows.single.delivery, DeliveryStatus.failed);
      expect(rows.single.attachment!.uploadProgress, isNull);
      // По строке находится пачка — повтор и отмена бьют в неё.
      expect(rows.single.authorSeed, '${kUploadRowPrefix}b1');
    });

    test('идёт загрузка — «отправляется» с прогрессом', () {
      final rows = desktopUploadRows(
        [batch()],
        selfName: 'Я',
        timeLabel: (_) => '12:00',
      );
      expect(rows.single.delivery, DeliveryStatus.sending);
      expect(rows.single.attachment!.uploadProgress, isNotNull);
    });

    test('контроллер оставляет пачку при сбое, который повтор исправит', () {
      final app = _read('lib/app/app_controller.dart');
      final i = app.indexOf('Future<void> _runPendingAttachmentBatchUpload(');
      final body = app.substring(i, i + 7000);
      expect(body, contains('pendingUploadFailureIsRetryable(e)'));
      expect(body, contains('batch.failedError = e;'));
      expect(app, contains('bool retryAttachmentBatchUpload('));
    });
  });

  testWidgets('🔴 не ушло и пузыря нет — текст и ответ возвращаются в поле', (
    t,
  ) async {
    t.view.physicalSize = const Size(1200, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    DesktopComposerSubmission? sent;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DColors(
          colors: kDColorsDark,
          child: Scaffold(
            body: ChatThreadPanel(
              header: const ChatHeader(name: 'Анна'),
              isDirect: true,
              messages: const [],
              onSend: (s) {
                sent = s;
                // Отправка не удалась, пузыря не появилось.
                s.onNotSent?.call();
              },
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    final field = find.byType(TextField).last;
    await t.enterText(field, 'Привет, это важно');
    await t.pump();
    final ctl = t.widget<TextField>(field).controller!;
    // Кнопка отправки — круглый остров со стрелкой справа от поля.
    await t.tap(find.byIcon(CupertinoIcons.arrow_up));
    await t.pump();
    expect(sent, isNotNull);
    expect(ctl.text, 'Привет, это важно');
  });

  group('страховка по исходникам', () {
    test('🔴 метка удаления — через общую проверку автора', () {
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      final i = chats.indexOf(
        'Future<void> _collectDeletedPayloadEventIds(',
      );
      final body = chats.substring(i, i + 1800);
      expect(body, contains('widget.controller.authorizeDeleteForAll('));
      expect(body, isNot(contains('_deletedPayloadEventIds.addAll(ids)')));
    });

    test('🔴 голосовое при сбое не стирается', () {
      final composer = _read('lib/ui/desktop/chat/composer.dart');
      expect(composer, contains('_unsentVoice = (path: path'));
      expect(composer, contains('l10n.desktopVoiceNotSent'));
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      final i = chats.indexOf('Future<void> _onSendVoice(');
      expect(chats.substring(i, i + 2600), contains('rethrow;'));
    });

    test('метка «изменено» заполняется из общего editedPayloadIds', () {
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      expect(chats, contains('widget.controller.editedPayloadIds(_convoId)'));
      expect(chats, contains('msg.copyWith(edited: true)'));
    });

    test('🔴 отключённое устройство — предупреждение в подвале списка', () {
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      expect(chats, contains('deviceRemoved: widget.controller.ownDeviceRemoved'));
      final footer = _read('lib/ui/desktop/chat/chat_list_footer.dart');
      expect(footer, contains('l10n.desktopOwnDeviceRemoved'));
    });

    test('🔴 пересылка: файлы — очередью целевой переписки, сбой не рвёт хвост', () {
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      final i = chats.indexOf('Future<void> _forwardMessages(');
      final body = chats.substring(i, i + 4200);
      expect(body, contains('_queueForwardedFiles('));
      // Ошибка одного сообщения считается, а не обрывает цикл.
      expect(body, contains('failed++;'));
      expect(body, isNot(contains('} catch (e) {\n      if (!mounted) return;\n      DesktopSnackbar')));
      final q = chats.indexOf('Future<int?> _queueForwardedFiles(');
      expect(chats.substring(q, q + 3200),
          contains('widget.controller.enqueueAttachmentBatchUpload('));
      // Голосовое и кружок — мимо очереди: у пачки нет волны и круга.
      final f = chats.indexOf('bool _forwardQueueable(');
      expect(chats.substring(f, f + 900), contains('a.videoNote'));
    });

    test('«Отправить всё равно» повторяет красный пузырь, а не шлёт копию', () {
      final chats = _read('lib/ui/desktop/app/desktop_chats_section.dart');
      expect(chats, contains('failedOutgoingInsertedSince('));
      expect(chats, contains('retryOutgoingEventSend(localEventId: failedId)'));
    });
  });
}
