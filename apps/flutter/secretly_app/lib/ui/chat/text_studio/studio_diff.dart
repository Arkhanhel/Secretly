// SPDX-License-Identifier: AGPL-3.0-only
// SPDX-FileCopyrightText: 2025-2026 Yurii Arkhanhelskyi
// Additional permission under AGPL-3.0 section 7: see LICENSE-EXCEPTION.

/// «Студия текста»: сравнение «было/стало» по словам — для показа умных
/// правок (вставки подчёркнуты, удаления зачёркнуты). 29.11.2026.
library;

enum DiffOp { same, insert, delete }

class DiffPiece {
  const DiffPiece(this.op, this.text);
  final DiffOp op;
  final String text;
}

/// Слова вместе с пробелами после них — склеиваются обратно без потерь.
List<String> _tokens(String s) =>
    RegExp(r'\S+\s*|\s+').allMatches(s).map((m) => m.group(0)!).toList();

/// Разница по словам (LCS). Длиннее [maxTokens] слов с каждой стороны —
/// одна замена целиком (квадратичная таблица на длинном тексте дорога).
List<DiffPiece> wordDiff(String before, String after, {int maxTokens = 1500}) {
  final a = _tokens(before);
  final b = _tokens(after);
  if (a.length > maxTokens || b.length > maxTokens) {
    return <DiffPiece>[
      if (before.isNotEmpty) DiffPiece(DiffOp.delete, before),
      if (after.isNotEmpty) DiffPiece(DiffOp.insert, after),
    ];
  }
  String norm(String t) => t.trimRight();
  final n = a.length, m = b.length;
  final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = norm(a[i]) == norm(b[j])
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final out = <DiffPiece>[];
  void push(DiffOp op, String t) {
    if (out.isNotEmpty && out.last.op == op) {
      out[out.length - 1] = DiffPiece(op, out.last.text + t);
    } else {
      out.add(DiffPiece(op, t));
    }
  }

  var i = 0, j = 0;
  while (i < n && j < m) {
    if (norm(a[i]) == norm(b[j])) {
      push(DiffOp.same, b[j]);
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      push(DiffOp.delete, a[i++]);
    } else {
      push(DiffOp.insert, b[j++]);
    }
  }
  while (i < n) {
    push(DiffOp.delete, a[i++]);
  }
  while (j < m) {
    push(DiffOp.insert, b[j++]);
  }
  return out;
}
