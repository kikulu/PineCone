/// RFC 4180 CSV 讀寫（不依賴套件）。
library;

/// 把表格轉成 CSV。[bom] 為 true 時加上 UTF-8 BOM，Excel 開啟中文才不會亂碼。
String encodeCsv(List<List<Object?>> rows, {bool bom = true}) {
  String cell(Object? v) {
    final s = v == null ? '' : '$v';
    if (s.contains(RegExp(r'[",\r\n]')) || s.startsWith(' ') || s.endsWith(' ')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  final body = rows.map((r) => r.map(cell).join(',')).join('\r\n');
  return '${bom ? '﻿' : ''}$body\r\n';
}

/// 解析 CSV。自動去除 BOM，自動判斷分隔符號（逗號、Tab、分號），略過完全空白的列。
List<List<String>> decodeCsv(String text) {
  final src = text.startsWith('﻿') ? text.substring(1) : text;
  if (src.isEmpty) return [];
  final firstLine = src.split(RegExp(r'\r?\n')).first;
  final delim = _guessDelimiter(firstLine);

  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var inQuotes = false;
  var i = 0;
  void endCell() {
    row.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    if (!(row.length == 1 && row.first.trim().isEmpty)) rows.add(row);
    row = <String>[];
  }

  while (i < src.length) {
    final c = src[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < src.length && src[i + 1] == '"') {
          cell.write('"');
          i += 2;
          continue;
        }
        inQuotes = false;
      } else {
        cell.write(c);
      }
      i++;
      continue;
    }
    if (c == '"' && cell.isEmpty) {
      inQuotes = true;
    } else if (c == delim) {
      endCell();
    } else if (c == '\r') {
      // 交給 \n 處理；單獨的 \r 也視為換行
      if (i + 1 >= src.length || src[i + 1] != '\n') endRow();
    } else if (c == '\n') {
      endRow();
    } else {
      cell.write(c);
    }
    i++;
  }
  if (cell.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

String _guessDelimiter(String line) {
  int count(String d) => line.split(d).length - 1;
  final candidates = {',': count(','), '\t': count('\t'), ';': count(';')};
  final best = candidates.entries.reduce((a, b) => b.value > a.value ? b : a);
  return best.value == 0 ? ',' : best.key;
}
