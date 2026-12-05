// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// ТЗ остатка аудита, Т1.3 (п. 29): скачивание ждёт записи каждого куска —
// ход и потоковая расшифровка не обгоняют файл, докачка дописывает.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:secretly_app/transport/blob_client.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('raf_dl_'));
  tearDown(() async => dir.delete(recursive: true));

  List<List<int>> chunks(int n, int size) => [
    for (var i = 0; i < n; i++) List<int>.filled(size, i % 251),
  ];

  test('ход никогда не обгоняет файл; содержимое целое', () async {
    final parts = chunks(200, 4096);
    final mock = MockClient.streaming((req, _) async {
      return http.StreamedResponse(
        Stream<List<int>>.fromIterable(parts),
        200,
        contentLength: 200 * 4096,
      );
    });
    final c = BlobClient(baseUrl: Uri.parse('https://e.test'), httpClient: mock);
    final out = File('${dir.path}/c.bin');
    var ahead = 0;
    await c.downloadCiphertextToFile(
      'b1',
      outputFile: out,
      awaitWrites: true,
      onProgress: (received, total) {
        if (out.lengthSync() < received) ahead++;
      },
    );
    expect(ahead, 0);
    final bytes = await out.readAsBytes();
    expect(bytes.length, 200 * 4096);
    expect(bytes[4096 * 7], 7);
  });

  test('докачка дописывает к имеющемуся куску', () async {
    final out = File('${dir.path}/p.bin');
    await out.writeAsBytes(Uint8List.fromList(List<int>.filled(10, 1)));
    final mock = MockClient.streaming((req, _) async {
      expect(req.headers['range'], 'bytes=10-');
      return http.StreamedResponse(
        Stream<List<int>>.fromIterable([List<int>.filled(5, 2)]),
        206,
        contentLength: 5,
        headers: {'content-range': 'bytes 10-14/15'},
      );
    });
    final c = BlobClient(baseUrl: Uri.parse('https://e.test'), httpClient: mock);
    await c.downloadCiphertextToFile(
      'b2',
      outputFile: out,
      resume: true,
      awaitWrites: true,
    );
    expect(await out.readAsBytes(), [...List.filled(10, 1), ...List.filled(5, 2)]);
  });

  test('обрыв посреди: без докачки кусок удалён, с докачкой — остаётся', () async {
    http.StreamedResponse broken() => http.StreamedResponse(
      Stream<List<int>>.multi((c) {
        c.add(List<int>.filled(100, 3));
        c.addError(const SocketException('reset'));
        c.close();
      }),
      200,
    );
    final c1 = BlobClient(
      baseUrl: Uri.parse('https://e.test'),
      httpClient: MockClient.streaming((_, _) async => broken()),
    );
    final f1 = File('${dir.path}/a.bin');
    await expectLater(
      c1.downloadCiphertextToFile('b3', outputFile: f1, awaitWrites: true),
      throwsA(isA<SocketException>()),
    );
    expect(f1.existsSync(), isFalse);
    final f2 = File('${dir.path}/b.bin');
    await expectLater(
      c1.downloadCiphertextToFile(
        'b4',
        outputFile: f2,
        resume: true,
        awaitWrites: true,
      ),
      throwsA(isA<SocketException>()),
    );
    expect(f2.lengthSync(), 100);
  });
}
