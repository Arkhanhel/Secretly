// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'package:flutter/foundation.dart' show immutable;

import '../storage/app_db.dart';

/// Э1: конверт «доставлено», поставленный фоновым разбором в исходящие —
/// его отправляет фоновый проход (подписанный `POST /v1/send`).
@immutable
class BackgroundQueuedReceipt {
  const BackgroundQueuedReceipt({
    required this.msgId,
    required this.toDeviceId,
    required this.ciphertextB64,
    required this.ttlSeconds,
    required this.records,
  });

  final String msgId;
  final String toDeviceId;
  final String ciphertextB64;
  final int ttlSeconds;
  final List<PendingReceiptRecord> records;
}
