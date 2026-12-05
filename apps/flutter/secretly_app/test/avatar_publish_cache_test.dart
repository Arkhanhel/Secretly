// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
// Кэш готового PNG фото профиля для публикации (03.12.2026, нагрев iPhone).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:secretly_app/app/app_controller.dart';

Uint8List _photo(int seed) {
  final image = img.Image(width: 300, height: 200);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      image.setPixelRgba(x, y, (x * seed) & 0xff, (y * 3 + seed) & 0xff,
          (x ^ y) & 0xff, 255);
    }
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('av_cache'));
  tearDown(() => dir.delete(recursive: true));

  List<String> cacheFiles() =>
      dir.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

  test('кэш отдаёт ровно те же байты, что и кодер', () {
    final src = _photo(7);
    final plain = AppController.encodeProfileMetaAvatarPngForTesting(src)!;
    final first = encodeProfileMetaAvatarPngCached(src, 512000, dir.path)!;
    expect(first, plain);
    expect(cacheFiles(), [avatarPublishCacheFileName(src, 512000)]);

    final second = encodeProfileMetaAvatarPngCached(src, 512000, dir.path)!;
    expect(second, plain);
  });

  test('второй раз кодер не зовётся: читается файл кэша', () {
    final src = _photo(7);
    encodeProfileMetaAvatarPngCached(src, 512000, dir.path);
    // Подменяем файл кэша другим полным PNG — его и должны вернуть.
    final marker = Uint8List.fromList(
      img.encodePng(img.Image(width: 4, height: 4)),
    );
    File('${dir.path}/${avatarPublishCacheFileName(src, 512000)}')
        .writeAsBytesSync(marker);
    expect(encodeProfileMetaAvatarPngCached(src, 512000, dir.path), marker);
  });

  test('испорченный или обрезанный кэш игнорируется и переписывается', () {
    final src = _photo(9);
    final plain = AppController.encodeProfileMetaAvatarPngForTesting(src)!;
    final f = File('${dir.path}/${avatarPublishCacheFileName(src, 512000)}');
    f.writeAsBytesSync(plain.sublist(0, plain.length ~/ 2));
    expect(encodeProfileMetaAvatarPngCached(src, 512000, dir.path), plain);
    expect(f.readAsBytesSync(), plain);
  });

  test('новое фото вытесняет старое; пределы хранятся раздельно', () {
    final a = _photo(3);
    final b = _photo(5);
    encodeProfileMetaAvatarPngCached(a, 512000, dir.path);
    encodeProfileMetaAvatarPngCached(a, 120000, dir.path);
    encodeProfileMetaAvatarPngCached(b, 512000, dir.path);
    expect(
      cacheFiles(),
      ([
        avatarPublishCacheFileName(a, 120000),
        avatarPublishCacheFileName(b, 512000),
      ]..sort()),
    );
  });

  test('без папки кэша — как раньше', () {
    final src = _photo(11);
    expect(
      encodeProfileMetaAvatarPngCached(src, 512000, null),
      AppController.encodeProfileMetaAvatarPngForTesting(src),
    );
    // Папки ещё нет (Windows/Linux) — создаётся при первой записи.
    expect(
      encodeProfileMetaAvatarPngCached(src, 512000, '${dir.path}/нет/такой'),
      AppController.encodeProfileMetaAvatarPngForTesting(src),
    );
    expect(Directory('${dir.path}/нет/такой').listSync(), hasLength(1));
  });

  test('выключатель включён, публикация идёт через кэш', () {
    expect(kAvatarPublishCache, isTrue);
    final src = File('lib/app/app_controller.dart').readAsStringSync();
    expect(src, contains('(bytes, avatarCacheDirPath),'));
    expect(src, contains('(avatarSourceBytes, avatarCacheDirPath),'));
  });
}
