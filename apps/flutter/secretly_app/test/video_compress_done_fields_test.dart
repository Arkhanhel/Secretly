// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

// Замер сжатия (Т3.1, 27.11.2026): в журнал — только длительности, корзины
// размеров и доля результата; ни путей, ни точных байтов.
import 'package:flutter_test/flutter_test.dart';
import 'package:secretly_app/media/video_compressor.dart';

void main() {
  test('поля строки video_compress_done', () {
    final f = VideoCompressor.compressDoneFields(
      result: 'ok',
      elapsedMs: 41234,
      videoMs: 95000,
      srcBytes: 60 * 1024 * 1024,
      outBytes: 15 * 1024 * 1024,
      side: 1920,
    );
    expect(f, <String, Object?>{
      'result': 'ok',
      'ms': 41234,
      'video_ms': 95000,
      'src': '24-100M',
      'out_pct': 25,
      'side': 1920,
    });
  });

  test('без результата — без доли; корзины размеров', () {
    final f = VideoCompressor.compressDoneFields(
      result: 'failed',
      elapsedMs: 10,
      videoMs: 0,
      srcBytes: 0,
      side: 854,
    );
    expect(f.containsKey('out_pct'), isFalse);
    expect(VideoCompressor.sizeBucket(500 * 1024), '<1M');
    expect(VideoCompressor.sizeBucket(5 * 1024 * 1024), '1-8M');
    expect(VideoCompressor.sizeBucket(20 * 1024 * 1024), '8-24M');
    expect(VideoCompressor.sizeBucket(200 * 1024 * 1024), '>100M');
  });
}
