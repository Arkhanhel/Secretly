// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Аудит 27.11.2026, п. 11 и п. 5.
//
// п. 11: у формата v1 нет метки последнего куска — шифротекст, обрезанный
// ровно по границе куска, расшифровывается без ошибки, только короче (вплоть
// до пустого файла). Отказ решает размер от отправителя.
// п. 5: ошибка ДАННЫХ из изолята не повторяется на главном потоке.
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/attachments/attachment_service.dart';
import 'package:secretly_app/transport/blob_client.dart';

void main() {
  final svc = AttachmentService(
    blobClient: BlobClient(baseUrl: Uri.parse('http://127.0.0.1:1')),
  );
  const chunk = 64 * 1024;
  const frame = 4 + 16 + chunk; // длина, метка, шифротекст куска
  const header = 5 + 1 + 4 + 16;

  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('trunc_'));
  tearDown(() async => tmp.delete(recursive: true));

  Future<AttachmentEncryptedFileBundle> encrypt(int size) async {
    final src = File('${tmp.path}/plain.bin');
    await src.writeAsBytes(List<int>.generate(size, (i) => (i * 13) % 251));
    return svc.encryptFileForUpload(src, tempDir: tmp);
  }

  Future<File> cut(File ct, int length) async {
    final bytes = await ct.readAsBytes();
    final out = File('${tmp.path}/cut_$length.bin');
    await out.writeAsBytes(bytes.sublist(0, length));
    return out;
  }

  test('обрезка по границе куска: расшифровка молчит — отказ по размеру',
      () async {
    const size = 3 * chunk + 1000;
    final bundle = await encrypt(size);
    expect(
      await AttachmentService.v1ChunkSizeOfFile(bundle.ciphertextFile),
      chunk,
    );

    for (final keep in [3, 0]) {
      final ct = await cut(bundle.ciphertextFile, header + keep * frame);
      final out = await svc.decryptDownloadedFileToFile(
        ct,
        fileKeyB64: bundle.fileKeyB64,
        outputFile: File('${tmp.path}/out_$keep.bin'),
      );
      // Свойство формата: ошибки нет, файл короче (или пуст).
      final actual = await out.length();
      expect(actual, keep * chunk);
      expect(
        AttachmentService.looksTruncatedAtChunkBoundary(
          expected: size,
          actual: actual,
          chunkSize: chunk,
        ),
        isTrue,
        reason: 'обрезка до $keep кусков обязана давать отказ',
      );
    }

    // Буферный путь — то же.
    final ct = await cut(bundle.ciphertextFile, header + 2 * frame);
    final bytes = await ct.readAsBytes();
    final plain = await svc.decryptDownloaded(
      bytes,
      fileKeyB64: bundle.fileKeyB64,
    );
    expect(AttachmentService.v1ChunkSizeOf(bytes), chunk);
    expect(
      AttachmentService.looksTruncatedAtChunkBoundary(
        expected: size,
        actual: plain.length,
        chunkSize: chunk,
      ),
      isTrue,
    );
  });

  test('настоящие файлы и старые расхождения размера — без отказа', () {
    bool t(int expected, int actual, int? cs) =>
        AttachmentService.looksTruncatedAtChunkBoundary(
          expected: expected,
          actual: actual,
          chunkSize: cs,
        );
    expect(t(3 * chunk, 3 * chunk, chunk), isFalse); // ровно кратный файл цел
    expect(t(3 * chunk + 1000, 3 * chunk + 1000, chunk), isFalse);
    // Старая сборка объявила размер до очистки метаданных.
    expect(t(3 * chunk + 1000, 3 * chunk + 200, chunk), isFalse);
    expect(t(3 * chunk, 3 * chunk + 5, chunk), isFalse); // длиннее — не обрезка
    expect(t(0, 0, chunk), isFalse); // размер не объявлен
    expect(t(5000, 0, null), isFalse); // v0: обрезка невозможна, не трогаем
    expect(AttachmentService.v1ChunkSizeOf([1, 2, 3]), isNull);
  });

  test('п. 5: ошибка данных не повторяется на главном потоке', () {
    expect(
      AttachmentService.isDataDecryptFailure(SecretBoxAuthenticationError()),
      isTrue,
    );
    expect(
      AttachmentService.isDataDecryptFailure(
        StateError('truncated attachment'),
      ),
      isTrue,
    );
    expect(
      AttachmentService.isDataDecryptFailure(
        StateError('unsupported attachment version: 2'),
      ),
      isTrue,
    );
    // Сбой самого изолята — повтор на месте остаётся.
    expect(
      AttachmentService.isDataDecryptFailure(StateError('isolate gone')),
      isFalse,
    );
    expect(AttachmentService.isDataDecryptFailure(ArgumentError()), isFalse);
  });

  test('п. 5: испорченный кусок большого файла — та же ошибка, что раньше',
      () async {
    final bundle = await encrypt(3 * chunk + 1000);
    final bytes = Uint8List.fromList(
      await bundle.ciphertextFile.readAsBytes(),
    );
    bytes[header + frame + 30] ^= 0x01; // внутри второго куска
    final bad = File('${tmp.path}/bad.bin');
    await bad.writeAsBytes(bytes);
    await expectLater(
      svc.decryptDownloadedFileToFile(
        bad,
        fileKeyB64: bundle.fileKeyB64,
        outputFile: File('${tmp.path}/bad_out.bin'),
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
    expect(File('${tmp.path}/bad_out.bin').existsSync(), isFalse);
    await expectLater(
      svc.decryptDownloaded(bytes, fileKeyB64: bundle.fileKeyB64),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });
}
