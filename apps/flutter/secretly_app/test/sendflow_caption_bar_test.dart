// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Владелец 01.12.2026: подпись в окне скрепки — строка над клавиатурой,
/// нажатие мимо поля прячет клавиатуру, поле без заливки и рамок темы.
void main() {
  final src = File('lib/ui/chat_attachment_picker_sheet.dart').readAsStringSync();

  test('строка подписи поднимается над клавиатурой', () {
    expect(src.contains('MediaQuery.viewInsetsOf(context).bottom'), isTrue);
    expect(src.contains('bottom: captionBarBottom'), isTrue);
    expect(src.contains('controller: _sheetSizeController'), isTrue);
  });

  test('нажатие мимо поля прячет клавиатуру', () {
    expect(
      src.contains('onTapOutside: (_) => _sheetCaptionFocus.unfocus()'),
      isTrue,
    );
  });

  test('поле внутри островка без заливки и рамок темы', () {
    final i = src.indexOf("ValueKey('sendflow:sheet-caption')");
    expect(i, greaterThan(0));
    final field = src.substring(i, i + 2000);
    expect(field.contains('filled: false'), isTrue);
    expect(field.contains('enabledBorder: InputBorder.none'), isTrue);
    expect(field.contains('focusedBorder: InputBorder.none'), isTrue);
  });
}
