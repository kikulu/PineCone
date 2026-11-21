import 'dart:convert' show utf8;
import 'dart:typed_data';

/// 讀不懂的 SQLite 檔（檔頭不對、頁面損毀、不支援的格式）。
class SqliteFormatException implements Exception {
  SqliteFormatException(this.message);
  final String message;
  @override
  String toString() => 'SqliteFormatException: $message';
}

/// 資料表的一個欄位。
class SqliteColumn {
  const SqliteColumn(this.name, this.rowidAlias, this.defaultValue);
  final String name;

  /// INTEGER PRIMARY KEY：值不存在紀錄裡，就是 rowid。
  final bool rowidAlias;

  /// ALTER TABLE ADD COLUMN … DEFAULT x：舊紀錄沒存這欄時用的值。
  final Object? defaultValue;
}

/// 唯讀的 SQLite 檔案解析器（純 Dart，不需要原生 sqlite 函式庫）。
///
/// 只支援整張資料表依 rowid 順序讀出（隨手記匯入用得到的就這些），不支援索引查詢、
/// WITHOUT ROWID 資料表與 WAL 檔。格式依 https://www.sqlite.org/fileformat2.html：
/// - 檔頭 100 位元組：頁大小（offset 16）、每頁保留位元組（20）、文字編碼（56）
/// - 資料表是 B-tree：內部頁 0x05（左子頁＋rowid，最右子頁在頁首），葉頁 0x0D（payload 長度、rowid、payload）
/// - payload 太長時尾端接溢位頁鏈
/// - 紀錄：標頭長度、各欄 serial type，接著各欄的值
class SqliteReader {
  SqliteReader(this.b) : _bd = ByteData.sublistView(b) {
    if (b.length < 100 || String.fromCharCodes(b, 0, 15) != 'SQLite format 3') {
      throw SqliteFormatException('not an SQLite database');
    }
    final ps = _bd.getUint16(16);
    pageSize = ps == 1 ? 65536 : ps;
    if (pageSize < 512 || pageSize & (pageSize - 1) != 0) throw SqliteFormatException('bad page size $ps');
    _usable = pageSize - b[20];
    _encoding = _bd.getUint32(56) == 0 ? 1 : _bd.getUint32(56);
    _pageCount = b.length ~/ pageSize;
    for (final r in _scan(1)) {
      final v = r.$2;
      if (v.length >= 5 && v[0] == 'table' && v[1] is String && v[3] is int && v[4] is String) {
        _tables[v[1] as String] = (v[3] as int, v[4] as String);
      }
    }
  }

  final Uint8List b;
  final ByteData _bd;
  late final int pageSize;
  late final int _usable, _encoding, _pageCount;
  final _tables = <String, (int, String)>{};

  Iterable<String> get tableNames => _tables.keys;
  bool hasTable(String name) => _tables.containsKey(name);

  /// 資料表的欄位名稱（依 CREATE TABLE 的順序）。
  List<String> columnsOf(String table) => [for (final c in _columns(table)) c.name];

  /// 整張資料表，每列是「欄位名稱 → 值」（int、double、String、Uint8List 或 null）。
  Iterable<Map<String, Object?>> rows(String table) sync* {
    final t = _tables[table];
    if (t == null) throw SqliteFormatException('no table $table');
    final cols = _columns(table);
    for (final (rowid, vals) in _scan(t.$1)) {
      final m = <String, Object?>{};
      for (var k = 0; k < cols.length; k++) {
        final c = cols[k];
        final v = k < vals.length ? vals[k] : c.defaultValue;
        m[c.name] = (c.rowidAlias && v == null) ? rowid : v;
      }
      yield m;
    }
  }

  // ── B-tree ─────────────────────────────────────────────

  int _pageOffset(int page) {
    if (page < 1 || page > _pageCount) throw SqliteFormatException('page $page out of range');
    return (page - 1) * pageSize;
  }

  Iterable<(int, List<Object?>)> _scan(int root) sync* {
    final stack = <int>[root];
    var visited = 0;
    while (stack.isNotEmpty) {
      if (++visited > _pageCount) throw SqliteFormatException('b-tree loop');
      final pg = stack.removeLast();
      final base = _pageOffset(pg);
      final h = base + (pg == 1 ? 100 : 0);
      final kind = b[h];
      final cells = _bd.getUint16(h + 3);
      final hdr = (kind == 2 || kind == 5) ? 12 : 8;
      if (kind == 5) {
        // 內部頁：依序走訪子頁（堆疊所以反向放入）
        final kids = <int>[
          for (var i = 0; i < cells; i++) _bd.getUint32(base + _bd.getUint16(h + hdr + 2 * i)),
          _bd.getUint32(h + 8),
        ];
        stack.addAll(kids.reversed);
      } else if (kind == 13) {
        for (var i = 0; i < cells; i++) {
          var o = base + _bd.getUint16(h + hdr + 2 * i);
          final (size, o1) = _varint(o);
          final (rowid, o2) = _varint(o1);
          o = o2;
          yield (rowid, _record(_payload(o, size)));
        }
      } else {
        throw SqliteFormatException('unexpected page type $kind on page $pg');
      }
    }
  }

  /// 讀出 payload，太長時接上溢位頁。
  Uint8List _payload(int off, int size) {
    final u = _usable;
    final x = u - 35;
    if (size <= x) return Uint8List.sublistView(b, off, off + size);
    final m = ((u - 12) * 32 ~/ 255) - 23;
    final k = m + ((size - m) % (u - 4));
    final local = k <= x ? k : m;
    final out = BytesBuilder(copy: false)..add(Uint8List.sublistView(b, off, off + local));
    var next = _bd.getUint32(off + local);
    var guard = 0;
    while (next != 0 && out.length < size) {
      if (++guard > _pageCount) throw SqliteFormatException('overflow loop');
      final po = _pageOffset(next);
      next = _bd.getUint32(po);
      final take = (size - out.length) < (u - 4) ? size - out.length : u - 4;
      out.add(Uint8List.sublistView(b, po + 4, po + 4 + take));
    }
    if (out.length != size) throw SqliteFormatException('truncated overflow chain');
    return out.takeBytes();
  }

  (int, int) _varint(int i, [Uint8List? src]) {
    final s = src ?? b;
    var v = 0;
    for (var k = 0; k < 8; k++) {
      final c = s[i + k];
      v = (v << 7) | (c & 0x7f);
      if (c < 0x80) return (v, i + k + 1);
    }
    // 第 9 個位元組 8 個位元全用；Dart int 是 64 位元，溢位即為負數（與 SQLite 相同）
    v = (v << 8) | s[i + 8];
    return (v, i + 9);
  }

  // ── 紀錄 ───────────────────────────────────────────────

  List<Object?> _record(Uint8List r) {
    final rd = ByteData.sublistView(r);
    final (hsize, h0) = _varint(0, r);
    final types = <int>[];
    var i = h0;
    while (i < hsize) {
      final (t, n) = _varint(i, r);
      types.add(t);
      i = n;
    }
    var o = hsize;
    final out = <Object?>[];
    for (final t in types) {
      if (t == 0) {
        out.add(null);
      } else if (t >= 1 && t <= 6) {
        const sizes = [0, 1, 2, 3, 4, 6, 8];
        final n = sizes[t];
        var v = 0;
        for (var k = 0; k < n; k++) {
          v = (v << 8) | r[o + k];
        }
        // 補上號：n 位元組的最高位元為 1 時是負數
        if (n < 8 && (r[o] & 0x80) != 0) v -= 1 << (8 * n);
        out.add(v);
        o += n;
      } else if (t == 7) {
        out.add(rd.getFloat64(o));
        o += 8;
      } else if (t == 8 || t == 9) {
        out.add(t - 8);
      } else if (t >= 12 && t.isEven) {
        final n = (t - 12) ~/ 2;
        out.add(Uint8List.fromList(Uint8List.sublistView(r, o, o + n)));
        o += n;
      } else if (t >= 13) {
        final n = (t - 13) ~/ 2;
        out.add(_text(Uint8List.sublistView(r, o, o + n)));
        o += n;
      } else {
        throw SqliteFormatException('bad serial type $t');
      }
    }
    return out;
  }

  String _text(Uint8List s) {
    if (_encoding == 1) return utf8.decode(s, allowMalformed: true);
    final le = _encoding == 2;
    final units = <int>[
      for (var k = 0; k + 1 < s.length; k += 2) le ? s[k] | (s[k + 1] << 8) : (s[k] << 8) | s[k + 1],
    ];
    return String.fromCharCodes(units);
  }

  // ── 結構 ───────────────────────────────────────────────

  final _colCache = <String, List<SqliteColumn>>{};

  List<SqliteColumn> _columns(String table) => _colCache.putIfAbsent(table, () => parseColumns(_tables[table]!.$2));

  static const _constraintWords = {'PRIMARY', 'UNIQUE', 'CHECK', 'FOREIGN', 'CONSTRAINT'};

  /// 從 CREATE TABLE 取出欄位定義（公開給測試用）。
  static List<SqliteColumn> parseColumns(String sql) {
    final open = sql.indexOf('('), close = sql.lastIndexOf(')');
    if (open < 0 || close <= open) throw SqliteFormatException('bad CREATE TABLE');
    final body = sql.substring(open + 1, close);
    final parts = <String>[];
    var depth = 0;
    var quote = '';
    final cur = StringBuffer();
    for (final ch in body.split('')) {
      if (quote.isNotEmpty) {
        if (ch == quote) quote = '';
      } else if (ch == "'" || ch == '"' || ch == '`') {
        quote = ch;
      } else if (ch == '(') {
        depth++;
      } else if (ch == ')') {
        depth--;
      } else if (ch == ',' && depth == 0) {
        parts.add(cur.toString());
        cur.clear();
        continue;
      }
      cur.write(ch);
    }
    parts.add(cur.toString());

    final cols = <SqliteColumn>[];
    for (final p in parts) {
      final toks = p.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
      if (toks.isEmpty) continue;
      final name = toks.first.replaceAll(RegExp('^["`\\[\']|["`\\]\']\$'), '');
      if (_constraintWords.contains(name.toUpperCase())) continue;
      final up = p.toUpperCase();
      final alias = toks.length > 1 && toks[1].toUpperCase().startsWith('INTEGER') && up.contains('PRIMARY KEY');
      cols.add(SqliteColumn(name, alias, _default(p)));
    }
    return cols;
  }

  static Object? _default(String defn) {
    final m = RegExp(r"\bDEFAULT\s+('(?:[^']|'')*'|-?\d+(?:\.\d+)?|NULL)", caseSensitive: false).firstMatch(defn);
    if (m == null) return null;
    final v = m.group(1)!;
    if (v.toUpperCase() == 'NULL') return null;
    if (v.startsWith("'")) return v.substring(1, v.length - 1).replaceAll("''", "'");
    return v.contains('.') ? double.parse(v) : int.parse(v);
  }
}
