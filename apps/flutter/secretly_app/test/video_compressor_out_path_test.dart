// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:secretly_app/media/video_compressor.dart';

void main() {
  // Аудит 27.11.2026, п. 15: два сжатия одного ролика (или двух роликов с
  // одинаковым именем) в разных чатах не должны делить один файл.
  test('каждое сжатие получает свой файл в vsend/', () {
    const dir = '/tmp/vsend';
    final a = VideoCompressor.outputPathIn(dir);
    final b = VideoCompressor.outputPathIn(dir);
    expect(a, isNot(b));
    expect(p.dirname(a), dir);
    expect(a.endsWith('_c.mp4'), isTrue);
  });
}
