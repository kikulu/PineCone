/// 記一筆鍵盤的簡易算式：只支援加減，例如「120+30-10」。
library;

double evalExpression(String s) {
  if (s.isEmpty) return 0;
  double total = 0;
  for (final m in RegExp(r'[+-]?[^+-]+').allMatches(s)) {
    total += double.tryParse(m.group(0)!) ?? 0;
  }
  return total;
}

bool hasOperator(String s) => RegExp(r'\d[+-]').hasMatch(s);

/// 依按鍵更新算式字串。
String applyKey(String s, String key) {
  final last = s.split(RegExp(r'[+-]')).last;
  switch (key) {
    case '⌫':
      return s.isEmpty ? s : s.substring(0, s.length - 1);
    case '+':
    case '-':
      if (s.isEmpty || RegExp(r'[+-]$').hasMatch(s)) return s;
      return s + key;
    case '.':
      if (last.contains('.')) return s;
      return s + (last.isEmpty ? '0.' : '.');
    default:
      if (!RegExp(r'^\d$').hasMatch(key)) return s;
      if (last.replaceAll('.', '').length >= 9) return s;
      if (last == '0') return s.substring(0, s.length - 1) + key;
      return s + key;
  }
}
