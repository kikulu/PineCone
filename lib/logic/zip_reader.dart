import 'dart:convert' show utf8;
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

/// 不是 ZIP，或 ZIP 結構損毀／使用不支援的壓縮方式。
class ZipFormatException implements Exception {
  ZipFormatException(this.message);
  final String message;
  @override
  String toString() => 'ZipFormatException: $message';
}

/// ZIP 內的一個檔案（只記位置，用到時才解壓）。
class ZipEntry {
  ZipEntry(this.name, this._method, this._compressedSize, this._localOffset);
  final String name;
  final int _method, _compressedSize, _localOffset;
}

/// 極簡 ZIP 讀取：只讀中央目錄與 stored（0）／deflate（8）兩種壓縮，不支援加密與 ZIP64。
/// 不加套件，解壓用 dart:io 內建的 raw deflate。
class ZipReader {
  ZipReader(this.data) : _bd = ByteData.sublistView(data) {
    entries = _readCentralDirectory();
  }

  final Uint8List data;
  final ByteData _bd;
  late final List<ZipEntry> entries;

  static const _eocdSig = 0x06054b50, _cdSig = 0x02014b50, _localSig = 0x04034b50;

  /// 檔頭是否為 ZIP（PK\x03\x04）。
  static bool looksLikeZip(Uint8List b) => b.length > 4 && b[0] == 0x50 && b[1] == 0x4b && b[2] == 3 && b[3] == 4;

  int _u16(int o) => _bd.getUint16(o, Endian.little);
  int _u32(int o) => _bd.getUint32(o, Endian.little);

  List<ZipEntry> _readCentralDirectory() {
    // End of central directory 在檔尾，後面最多接 65535 位元組的註解
    final stop = data.length - 22 - 65535 < 0 ? 0 : data.length - 22 - 65535;
    var eocd = -1;
    for (var i = data.length - 22; i >= stop; i--) {
      if (i >= 0 && _u32(i) == _eocdSig) {
        eocd = i;
        break;
      }
    }
    if (eocd < 0) throw ZipFormatException('end of central directory not found');
    final count = _u16(eocd + 10);
    var p = _u32(eocd + 16);
    final out = <ZipEntry>[];
    for (var k = 0; k < count; k++) {
      if (p + 46 > data.length || _u32(p) != _cdSig) throw ZipFormatException('bad central directory');
      final method = _u16(p + 10);
      final csize = _u32(p + 20);
      final nlen = _u16(p + 28), xlen = _u16(p + 30), clen = _u16(p + 32);
      final local = _u32(p + 42);
      final name = utf8.decode(Uint8List.sublistView(data, p + 46, p + 46 + nlen), allowMalformed: true);
      out.add(ZipEntry(name, method, csize, local));
      p += 46 + nlen + xlen + clen;
    }
    return out;
  }

  /// 第一個符合 [match] 的檔案（比對完整路徑）。
  ZipEntry? find(bool Function(String name) match) {
    for (final e in entries) {
      if (match(e.name)) return e;
    }
    return null;
  }

  /// 解壓 [e] 的內容。
  Uint8List read(ZipEntry e) {
    final l = e._localOffset;
    if (l + 30 > data.length || _u32(l) != _localSig) throw ZipFormatException('bad local header');
    final start = l + 30 + _u16(l + 26) + _u16(l + 28);
    final end = start + e._compressedSize;
    if (end > data.length) throw ZipFormatException('truncated entry');
    final raw = Uint8List.sublistView(data, start, end);
    switch (e._method) {
      case 0:
        return Uint8List.fromList(raw);
      case 8:
        return Uint8List.fromList(ZLibDecoder(raw: true).convert(raw));
      default:
        throw ZipFormatException('unsupported compression ${e._method}');
    }
  }
}
