// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'app_controller.dart';
import 'pending_attachment_upload.dart';
import 'platform_share_target.dart';

/// ТЗ остатка аудита, Т2.1: присланное через «Поделиться» — в ту же фоновую
/// очередь, что и из скрепки. Снимки и ролики: несколько — одним альбомом,
/// один — как снимок или ролик (сжатие видео — как из скрепки). Остальные
/// файлы — каждый своим пузырём-документом с именем от системы. [caption] —
/// подписью к первому. Возвращает, сколько поставлено (несуществующие
/// файлы пропускаются).
Future<int> enqueueSharedFilesForSend({
  required AppController controller,
  required List<PlatformSharedFile> files,
  required String convoId,
  required String targetId,
  required bool isGroup,
  String caption = '',
}) async {
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final media = <PendingPhotoUpload>[];
  final docs = <PendingPhotoUpload>[];
  var captionLeft = caption.trim();
  for (var i = 0; i < files.length; i++) {
    final f = files[i];
    final file = File(f.path);
    if (!await file.exists()) continue;
    final bytes = await file.length();
    final visual = f.isVisualMedia;
    final cap = captionLeft;
    captionLeft = '';
    final pending = PendingPhotoUpload(
      id: '${stamp}_share_$i',
      filePath: f.path,
      mime: f.resolvedMime,
      caption: cap,
      totalBytes: bytes,
      convoId: convoId,
      targetId: targetId,
      isGroup: isGroup,
      filename: visual ? null : f.name,
      asFile: !visual,
    );
    (visual ? media : docs).add(pending);
  }
  if (media.length > 1) {
    final groupId = '${stamp}_share';
    final items = <PendingPhotoUpload>[
      for (final m in media)
        PendingPhotoUpload(
          id: m.id,
          filePath: m.filePath,
          mime: m.mime,
          caption: m.caption,
          totalBytes: m.totalBytes,
          mediaGroupId: groupId,
        ),
    ];
    controller.enqueuePhotoAlbumUpload(
      PendingPhotoAlbumUpload(
        id: groupId,
        items: items,
        convoId: convoId,
        targetId: targetId,
        isGroup: isGroup,
      ),
    );
  } else if (media.length == 1) {
    controller.enqueuePhotoUpload(media.single);
  }
  if (docs.isNotEmpty) controller.enqueuePhotoUploads(docs);
  return media.length + docs.length;
}
