// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т2.5 (п. 4): неотправленные заготовки (снимок, альбом,
// голосовое) переживают перезапуск — в зашифрованной базе, с номером
// сообщения, выданным заранее: уже записанное при восстановлении снимается.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/app/app_controller.dart';
import 'package:secretly_app/app/client2_flags.dart';
import 'package:secretly_app/app/pending_attachment_upload.dart';
import 'package:secretly_app/crypto/dart_crypto_provider.dart';
import 'package:secretly_app/models/e2e_payload_v1.dart';
import 'package:secretly_app/storage/app_db.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('durable_'));
  tearDown(() => dir.deleteSync(recursive: true));

  final crypto = DartCryptoProvider(
    Uint8List.fromList(List<int>.generate(32, (i) => i)),
  );

  AppController controllerOn(AppDb db, {int share = 100}) {
    final c = AppController();
    c.seedRoomRuntimeForTesting(
      db: db,
      profileId: 'me',
      deviceId: 'dev-1',
      crypto: crypto,
    );
    c.client2FlagsForTesting = Client2Flags({
      Client2Feature.durableUploads: share,
    });
    return c;
  }

  String file(String name) {
    final f = File(p.join(dir.path, name))..writeAsBytesSync([1, 2, 3, 4]);
    return f.path;
  }

  test('снимок с подписью и признаками и голосовое — после перезапуска «не отправлено»',
      () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db);
    final photo = PendingPhotoUpload(
      id: 'u1',
      filePath: file('a.jpg'),
      mime: 'image/jpeg',
      caption: 'подпись',
      totalBytes: 4,
      convoId: 'C',
      targetId: 'PEER',
      flags: const AttachmentEventFlags(viewOnce: true),
    );
    a.enqueuePhotoUpload(photo);
    final voice = PendingAudioUpload(
      id: 'v1',
      filePath: file('v.ogg'),
      mime: 'audio/ogg',
      totalBytes: 4,
      isVoice: true,
      convoId: 'C',
      targetId: 'PEER',
      waveform: const [1, 2],
    );
    a.enqueueAudioUpload(voice);
    expect(photo.presetEventId, isNotNull, reason: 'номер выдан заранее');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await a.persistDurableUploadsForTesting('C');
    expect((await db.pendingUploadsAll()).length, 2);

    // «Перезапуск»: новый контроллер на той же базе.
    final b = controllerOn(db, share: 0);
    await b.restoreDurableUploadsForTesting();
    final photos = b.pendingPhotoUploadsFor('C');
    expect(photos, hasLength(1));
    expect(photos.single.failed, isTrue);
    expect(photos.single.caption, 'подпись');
    expect(photos.single.flags.viewOnce, isTrue);
    expect(photos.single.presetEventId, photo.presetEventId);
    final audio = b.pendingAudioUploadsFor('C');
    expect(audio, hasLength(1));
    expect(audio.single.failed, isTrue);
    expect(audio.single.isVoice, isTrue);
    expect(audio.single.waveform, [1, 2]);
    // Прочитанное снимается из таблицы: дальше её ведёт доля.
    expect(await db.pendingUploadsAll(), isEmpty);
    // Описание в базе не открытым текстом.
  });

  // 01.12.2026, ПК: пачка файлов в «не отправлено» переживает перезапуск
  // окна. Очередь пачек — только у ПК.
  test('ПК: пачка файлов в сбое — после перезапуска «не отправлено» с повтором',
      () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db);
    final batch = PendingAttachmentBatchUpload(
      id: 'b1',
      items: [
        PendingPhotoUpload(
          id: 'i1',
          filePath: file('report.pdf'),
          mime: 'application/pdf',
          caption: 'отчёт',
          totalBytes: 4,
          asFile: true,
          filename: 'report.pdf',
        ),
      ],
      hints: const [PendingUploadHints(width: 10, height: 20)],
      convoId: 'C',
      targetId: 'PEER',
    );
    // Пачку, которая «не ушла», ставим прямо: отправка без сети в тесте
    // зависела бы от разбора ошибки транспорта.
    batch.failedError = StateError('offline');
    a.enqueueAttachmentBatchUploadForTesting(batch);
    await a.persistDurableUploadsForTesting('C');
    expect((await db.pendingUploadsAll()).length, 1);

    final b = controllerOn(db);
    await b.restoreDurableUploadsForTesting();
    final restored = b.pendingAttachmentBatchUploadsFor('C');
    expect(restored, hasLength(1));
    expect(restored.single.failed, isTrue);
    expect(restored.single.items.single.caption, 'отчёт');
    expect(restored.single.items.single.asFile, isTrue);
    expect(restored.single.hints.single.height, 20);
  });

  test('уже записанное сообщение и пропавший файл — не возвращаются', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db);
    final gone = PendingPhotoUpload(
      id: 'u2',
      filePath: file('b.jpg'),
      mime: 'image/jpeg',
      caption: '',
      totalBytes: 4,
      convoId: 'C',
      targetId: 'PEER',
    );
    final sent = PendingPhotoUpload(
      id: 'u3',
      filePath: file('c.jpg'),
      mime: 'image/jpeg',
      caption: '',
      totalBytes: 4,
      convoId: 'C',
      targetId: 'PEER',
    );
    a.enqueuePhotoUpload(gone);
    a.enqueuePhotoUpload(sent);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await a.persistDurableUploadsForTesting('C');
    File(gone.filePath).deleteSync();
    // Сообщение «sent» успело записаться до закрытия приложения.
    await db.insertEvent(
      eventId: 'local:${sent.presetEventId}',
      convoId: 'C',
      type: 'att',
      senderDeviceId: 'dev-1',
      ciphertextB64: '',
      createdAtMs: 1,
      localState: 'pending',
      payloadEventId: sent.presetEventId,
    );
    final b = controllerOn(db, share: 0);
    await b.restoreDurableUploadsForTesting();
    expect(b.pendingPhotoUploadsFor('C'), isEmpty);
  });

  test('без доли — ничего не пишется, номер не выдаётся', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db, share: 0);
    final u = PendingPhotoUpload(
      id: 'u4',
      filePath: file('d.jpg'),
      mime: 'image/jpeg',
      caption: '',
      totalBytes: 4,
      convoId: 'C',
      targetId: 'PEER',
    );
    a.enqueuePhotoUpload(u);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await a.persistDurableUploadsForTesting('C');
    expect(u.presetEventId, isNull);
    expect(await db.pendingUploadsAll(), isEmpty);
  });

  test('альбом при сетевом сбое — «не отправлено» с повтором (под долей)', () async {
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db);
    final album = PendingPhotoAlbumUpload(
      id: 'al1',
      items: [
        PendingPhotoUpload(
          id: 'i1',
          filePath: file('x.jpg'),
          mime: 'image/jpeg',
          caption: '',
          totalBytes: 4,
          mediaGroupId: 'g1',
        ),
        PendingPhotoUpload(
          id: 'i2',
          filePath: file('y.jpg'),
          mime: 'image/jpeg',
          caption: '',
          totalBytes: 4,
          mediaGroupId: 'g1',
        ),
      ],
      convoId: 'C',
      targetId: 'PEER',
    );
    a.enqueuePhotoAlbumUpload(album);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(a.pendingPhotoAlbumUploadsFor('C'), [album]);
    expect(album.failed, isTrue);
    expect(a.retryPhotoAlbumUpload('C', 'al1'), isTrue);
    expect(album.failed, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(album.failed, isTrue, reason: 'база есть, сети нет — снова не ушёл');
  });

  // Т2.5, голосовые: временная папка iOS чистится — копия в кэше приложения.
  test('голосовое из временной папки переживает её чистку — по копии в кэше',
      () async {
    final tmpDir = Directory(p.join(dir.path, 'tmp'))..createSync();
    final cacheDir = Directory(p.join(dir.path, 'cache'))..createSync();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getTemporaryDirectory') return tmpDir.path;
      if (call.method == 'getApplicationCacheDirectory') return cacheDir.path;
      return dir.path;
    });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    final db = await AppDb.openForTesting();
    addTearDown(db.close);
    final a = controllerOn(db);
    final rec = File(p.join(tmpDir.path, 'voice_1.m4a'))
      ..writeAsBytesSync([9, 9, 9]);
    final voice = PendingAudioUpload(
      id: 'v9',
      filePath: rec.path,
      mime: 'audio/mp4',
      totalBytes: 3,
      isVoice: true,
      convoId: 'C',
      targetId: 'PEER',
    );
    a.enqueueAudioUpload(voice);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await a.persistDurableUploadsForTesting('C');
    final copy = voice.durablePath!;
    expect(p.isWithin(cacheDir.path, copy), isTrue);
    expect(File(copy).readAsBytesSync(), [9, 9, 9]);

    // iOS почистил tmp, приложение перезапустилось.
    rec.deleteSync();
    final b = controllerOn(db, share: 0);
    await b.restoreDurableUploadsForTesting();
    final back = b.pendingAudioUploadsFor('C').single;
    expect(back.filePath, copy);
    expect(back.failed, isTrue);

    // Человек убрал голосовое — копия удаляется.
    b.removePendingAudioUpload('C', 'v9');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(File(copy).existsSync(), isFalse);
  });
}
