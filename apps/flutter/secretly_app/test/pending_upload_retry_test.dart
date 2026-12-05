// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// О2 (разбор медиа 15.11.2026): сорвавшаяся по сети отправка не исчезает —
// пузырь «не отправлено» с повтором; бесполезный повтор не предлагается.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/pending_attachment_upload.dart';
import 'package:secretly_app/attachments/attachment_failure.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/storage/app_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('что повторяемо, а что нет', () {
    bool r(AttachmentFailureCode c) =>
        AppController.pendingUploadFailureIsRetryable(AttachmentFailure(c));
    expect(r(AttachmentFailureCode.serviceUnavailable), isTrue);
    expect(r(AttachmentFailureCode.uploadTimedOut), isTrue);
    expect(r(AttachmentFailureCode.serverStorageFull), isTrue);
    expect(r(AttachmentFailureCode.tooLarge), isFalse);
    expect(r(AttachmentFailureCode.contactBlocked), isFalse);
    expect(r(AttachmentFailureCode.metadataScrubFailed), isFalse);
    expect(r(AttachmentFailureCode.uploadCanceled), isFalse);
    // Сообщение уже записано и может уйти само — повтор дал бы второе.
    expect(r(AttachmentFailureCode.finalizeTimedOut), isFalse);
    expect(
      AppController.pendingUploadFailureIsRetryable(
        StateError('blob upload failed: 502 bad gateway'),
      ),
      isTrue,
    );
  });

  test('🔴 сбой — пузырь остаётся «не отправлено»; повтор снова в очереди',
      () async {
    final dir = Directory.systemTemp.createTempSync('retry_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File(p.join(dir.path, 'doc.pdf'))..writeAsBytesSync([1, 2, 3]);
    final controller = AppController();
    final pending = PendingPhotoUpload(
      id: 'u1',
      filePath: f.path,
      mime: 'application/pdf',
      caption: '',
      totalBytes: 3,
      convoId: 'C',
      targetId: 'PEER',
      filename: 'doc.pdf',
      asFile: true,
    );
    final errors = <Object>[];
    final sub = controller.attachmentUploadErrors.listen((e) => errors.add(e));
    addTearDown(sub.cancel);

    controller.enqueuePhotoUpload(pending);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // Без базы и сети отправка падает «не готово» — это повторяемый сбой.
    expect(controller.pendingPhotoUploadsFor('C'), [pending]);
    expect(pending.failed, isTrue);
    expect(errors, hasLength(1), reason: 'причина всё равно сообщается');

    expect(controller.retryPhotoUpload('C', 'u1'), isTrue);
    expect(pending.failed, isFalse, reason: 'сразу после нажатия — снова идёт');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(pending.failed, isTrue);
    expect(controller.pendingPhotoUploadsFor('C'), [pending]);

    expect(controller.retryPhotoUpload('C', 'нет-такого'), isFalse);
  });

  test('отказ, который повтор не исправит, — пузырь уходит, как раньше',
      () async {
    final controller = AppController();
    final pending = PendingPhotoUpload(
      id: 'u2',
      filePath: '/нет/такого/файла.pdf',
      mime: 'application/pdf',
      caption: '',
      totalBytes: 3,
      convoId: 'C2',
      targetId: 'PEER',
      asFile: true,
    );
    controller.enqueuePhotoUpload(pending);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(controller.pendingPhotoUploadsFor('C2'), isEmpty);
  });

  test('отмена — пузырь уходит молча, без сообщения об ошибке', () async {
    final dir = Directory.systemTemp.createTempSync('cancel_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File(p.join(dir.path, 'a.pdf'))..writeAsBytesSync([1]);
    final controller = AppController();
    final errors = <Object>[];
    final sub = controller.attachmentUploadErrors.listen(errors.add);
    addTearDown(sub.cancel);
    final pending = PendingPhotoUpload(
      id: 'u3',
      filePath: f.path,
      mime: 'application/pdf',
      caption: '',
      totalBytes: 1,
      convoId: 'C3',
      targetId: 'PEER',
      asFile: true,
    )..cancelToken.cancel();
    controller.enqueuePhotoUpload(pending);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(controller.pendingPhotoUploadsFor('C3'), isEmpty);
    expect(errors, isEmpty);
  });

  test('О2: запись «не отправлено» читается обратно без потерь', () {
    final u = PendingPhotoUpload(
      id: 'u9',
      filePath: '/x/clip.mp4',
      mime: 'video/mp4',
      caption: '',
      totalBytes: 99,
      convoId: 'G',
      targetId: 'G',
      isGroup: true,
      topicId: 't1',
      filename: 'clip.mp4',
      waveform: const [1, 2, 3],
      durationMs: 1200,
    );
    final back = AppController.failedUploadFromJson(
      AppController.failedUploadToJson(u),
    )!;
    expect(back.id, 'u9');
    expect(back.filePath, '/x/clip.mp4');
    expect(back.mime, 'video/mp4');
    expect(back.isGroup, isTrue);
    expect(back.topicId, 't1');
    expect(back.filename, 'clip.mp4');
    expect(back.waveform, [1, 2, 3]);
    expect(back.durationMs, 1200);
    expect(AppController.failedUploadFromJson({'id': 1}), isNull);
  });

  // Аудит 27.11.2026, п. 8: «записано ли» решает номер ЭТОЙ заготовки и
  // строка с ним в базе, а не общий счётчик — успешная отправка в другом
  // чате больше не снимает повтор с неудачной.
  test('О2: запись чужой отправки не снимает повтор', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    // Сбой до записи: номера ещё нет.
    expect(await AppController.pendingUploadRowRecorded(db, null), isFalse);
    expect(await AppController.pendingUploadRowRecorded(db, ' '), isFalse);
    // Номер выдан, но запись не состоялась (сбой insertEvent).
    expect(await AppController.pendingUploadRowRecorded(db, 'pid-A'), isFalse);
    // Тем временем в другом чате успешно записалось вложение B.
    await db.insertEvent(
      eventId: 'local:pid-B',
      convoId: 'chat-B',
      type: 'att',
      senderDeviceId: 'me',
      ciphertextB64: '',
      createdAtMs: 1,
      localState: 'pending',
      payloadEventId: 'pid-B',
    );
    expect(await AppController.pendingUploadRowRecorded(db, 'pid-A'), isFalse);
    expect(await AppController.pendingUploadRowRecorded(db, 'pid-B'), isTrue);
    // Нет базы — считаем записанным: лишний повтор дал бы второе сообщение.
    expect(await AppController.pendingUploadRowRecorded(null, 'pid-A'), isTrue);
  });

  // Аудит 27.11.2026, п. 4: голосовое при сбое сети пропадало сразу. Теперь
  // пузырь остаётся, отправка повторяется сама, ошибка не показывается,
  // пока повторы не кончились; отмена — без повтора.
  test('🔴 голосовое при сбое сети остаётся и повторяется само', () async {
    final dir = Directory.systemTemp.createTempSync('voice_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File(p.join(dir.path, 'v.ogg'))..writeAsBytesSync([1, 2, 3]);
    final controller = AppController();
    final errors = <Object>[];
    final sub = controller.attachmentUploadErrors.listen(errors.add);
    addTearDown(sub.cancel);
    final voice = PendingAudioUpload(
      id: 'v1',
      filePath: f.path,
      mime: 'audio/ogg',
      totalBytes: 3,
      isVoice: true,
      convoId: 'CV',
      targetId: 'PEER',
      waveform: const [1, 2, 3],
    );
    controller.enqueueAudioUpload(voice);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(controller.pendingAudioUploadsFor('CV'), [voice]);
    expect(voice.autoRetries, 1);
    expect(errors, isEmpty, reason: 'пока идут повторы — без ошибки');

    // Человек отменил, пока ждёт повтор — повтора нет, пузырь уходит.
    voice.cancelToken.cancel();
    controller.removePendingAudioUpload('CV', 'v1');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.pendingAudioUploadsFor('CV'), isEmpty);
  });

  // ТЗ остатка аудита, Т0.1: признаки отправки переживают перезапуск —
  // одноразовое не уходит обычным, «без звука» — со звуком.
  test('🔴 «не отправлено»: одноразовое, спойлер, без звука и качество сохраняются', () {
    final u = PendingPhotoUpload(
      id: 'u10',
      filePath: '/x/v.mp4',
      mime: 'video/mp4',
      caption: '',
      totalBytes: 10,
      convoId: 'C',
      targetId: 'PEER',
      flags: const AttachmentEventFlags(
        spoiler: true,
        viewOnce: true,
        silent: true,
        captionAbove: true,
      ),
      muteVideo: true,
      photoMaxSide: 1280,
      videoMaxSide: 854,
    );
    final back = AppController.failedUploadFromJson(
      AppController.failedUploadToJson(u),
    )!;
    expect(back.flags.spoiler, isTrue);
    expect(back.flags.viewOnce, isTrue);
    expect(back.flags.silent, isTrue);
    expect(back.flags.captionAbove, isTrue);
    expect(back.muteVideo, isTrue);
    expect(back.photoMaxSide, 1280);
    expect(back.videoMaxSide, 854);

    // Запись прежней сборки (без новых ключей) читается как раньше.
    final old = AppController.failedUploadFromJson({
      'id': 'u11',
      'path': '/x/a.jpg',
      'convo': 'C',
      'mime': 'image/jpeg',
    })!;
    expect(old.flags.isNone, isTrue);
    expect(old.muteVideo, isFalse);
    expect(old.photoMaxSide, isNull);
  });
}
