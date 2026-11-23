import 'dart:convert' show utf8;
import 'dart:io' show RandomAccessFile, ZLibDecoder;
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
  ZipEntry(this.name, this.method, this.compressedSize, this.size, this._localOffset);
  final String name;
  final int method, compressedSize;

  /// 解壓後的大小。
  final int size;
  final int _localOffset;
}

/// 讀取來源：整份位元組，或只開檔案隨需讀取（大檔案不必整個載入記憶體）。
abstract class _Source {
  int get length;
  Uint8List read(int offset, int count);
}

class _BytesSource implements _Source {
  _BytesSource(this.b);
  final Uint8List b;
  @override
  int get length => b.length;
  @override
  Uint8List read(int offset, int count) {
    if (offset < 0 || offset + count > b.length) throw ZipFormatException('read past end');
    return Uint8List.sublistView(b, offset, offset + count);
  }
}

class _FileSource implements _Source {
  _FileSource(this.f) : length = f.lengthSync();
  final RandomAccessFile f;
  @override
  final int length;
  @override
  Uint8List read(int offset, int count) {
    if (offset < 0 || offset + count > length) throw ZipFormatException('read past end');
    f.setPositionSync(offset);
    final out = f.readSync(count);
    if (out.length != count) throw ZipFormatException('short read');
    return out;
  }
}

class _Collector implements Sink<List<int>> {
  final b = BytesBuilder(copy: false);
  @override
  void add(List<int> data) => b.add(data);
  @override
  void close() {}
}

/// 極簡 ZIP 讀取：只讀檔尾的中央目錄，需要哪個檔案才去讀那一段並分段解壓。
/// 支援 stored（0）／deflate（8）與 ZIP64（大於 4 GB 或超過 65535 個檔案），不支援加密。
/// 不加套件，解壓用 dart:io 內建的 raw deflate。
///
/// 隨手記備份可能有幾百 MB 的照片；用 [ZipReader.file] 時只會讀到中央目錄與指定的檔案，
/// 照片完全不會進記憶體。
class ZipReader {
  /// 從記憶體中的位元組讀取（小檔案、測試用）。
  ZipReader(Uint8List data) : _src = _BytesSource(data) {
    entries = _readCentralDirectory();
  }

  /// 從已開啟的檔案隨需讀取。呼叫端負責關閉 [file]。
  ZipReader.file(RandomAccessFile file) : _src = _FileSource(file) {
    entries = _readCentralDirectory();
  }

  final _Source _src;
  late final List<ZipEntry> entries;

  static const _eocdSig = 0x06054b50,
      _eocd64LocSig = 0x07064b50,
      _eocd64Sig = 0x06064b50,
      _cdSig = 0x02014b50,
      _localSig = 0x04034b50;

  /// 檔頭是否為 ZIP（PK\x03\x04）。
  static bool looksLikeZip(Uint8List b) => b.length >= 4 && b[0] == 0x50 && b[1] == 0x4b && b[2] == 3 && b[3] == 4;

  static int _u16(ByteData d, int o) => d.getUint16(o, Endian.little);
  static int _u32(ByteData d, int o) => d.getUint32(o, Endian.little);
  static int _u64(ByteData d, int o) => d.getUint64(o, Endian.little);

  List<ZipEntry> _readCentralDirectory() {
    if (_src.length < 22) throw ZipFormatException('too small');
    // End of central directory 在檔尾，後面最多接 65535 位元組的註解
    final tailLen = _src.length < 22 + 65535 ? _src.length : 22 + 65535;
    final tailOff = _src.length - tailLen;
    final tail = ByteData.sublistView(_src.read(tailOff, tailLen));
    var pos = -1;
    for (var k = tailLen - 22; k >= 0; k--) {
      if (_u32(tail, k) == _eocdSig) {
        pos = k;
        break;
      }
    }
    if (pos < 0) throw ZipFormatException('end of central directory not found');
    var count = _u16(tail, pos + 10);
    var cdSize = _u32(tail, pos + 12);
    var cdOff = _u32(tail, pos + 16);

    // ZIP64：欄位放不下時填 0xFFFF／0xFFFFFFFF，真正的值在 ZIP64 EOCD
    if (count == 0xffff || cdSize == 0xffffffff || cdOff == 0xffffffff) {
      final locOff = tailOff + pos - 20;
      if (locOff < 0) throw ZipFormatException('zip64 locator missing');
      final loc = ByteData.sublistView(_src.read(locOff, 20));
      if (_u32(loc, 0) != _eocd64LocSig) throw ZipFormatException('zip64 locator missing');
      final e64 = ByteData.sublistView(_src.read(_u64(loc, 8), 56));
      if (_u32(e64, 0) != _eocd64Sig) throw ZipFormatException('bad zip64 end record');
      count = _u64(e64, 32);
      cdSize = _u64(e64, 40);
      cdOff = _u64(e64, 48);
    }

    final cdBytes = _src.read(cdOff, cdSize);
    final cd = ByteData.sublistView(cdBytes);
    final out = <ZipEntry>[];
    var p = 0;
    for (var k = 0; k < count; k++) {
      if (p + 46 > cdSize || _u32(cd, p) != _cdSig) throw ZipFormatException('bad central directory');
      final method = _u16(cd, p + 10);
      var csize = _u32(cd, p + 20);
      var usize = _u32(cd, p + 24);
      final nlen = _u16(cd, p + 28), xlen = _u16(cd, p + 30), clen = _u16(cd, p + 32);
      var local = _u32(cd, p + 42);
      final name = utf8.decode(Uint8List.sublistView(cdBytes, p + 46, p + 46 + nlen), allowMalformed: true);
      // ZIP64 額外欄位（id 1）：依序是原始大小、壓縮大小、本地檔頭位置，只放 0xFFFFFFFF 的那些
      var x = p + 46 + nlen;
      final xEnd = x + xlen;
      while (x + 4 <= xEnd) {
        final id = _u16(cd, x), len = _u16(cd, x + 2);
        if (id == 1) {
          var q = x + 4;
          if (usize == 0xffffffff) {
            usize = _u64(cd, q);
            q += 8;
          }
          if (csize == 0xffffffff) {
            csize = _u64(cd, q);
            q += 8;
          }
          if (local == 0xffffffff) {
            local = _u64(cd, q);
            q += 8;
          }
        }
        x += 4 + len;
      }
      out.add(ZipEntry(name, method, csize, usize, local));
      p = xEnd + clen;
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

  /// 解壓 [e] 的內容；deflate 每次讀 [chunk] 位元組分段解壓，不會一次讀進整段壓縮資料。
  Uint8List read(ZipEntry e, {int chunk = 1 << 20}) {
    final h = ByteData.sublistView(_src.read(e._localOffset, 30));
    if (_u32(h, 0) != _localSig) throw ZipFormatException('bad local header');
    final start = e._localOffset + 30 + _u16(h, 26) + _u16(h, 28);
    if (start + e.compressedSize > _src.length) throw ZipFormatException('truncated entry');
    switch (e.method) {
      case 0:
        return Uint8List.fromList(_src.read(start, e.compressedSize));
      case 8:
        final sink = _Collector();
        final inflate = ZLibDecoder(raw: true).startChunkedConversion(sink);
        for (var done = 0; done < e.compressedSize;) {
          final n = (e.compressedSize - done) < chunk ? e.compressedSize - done : chunk;
          inflate.add(_src.read(start + done, n));
          done += n;
        }
        inflate.close();
        return sink.b.takeBytes();
      default:
        throw ZipFormatException('unsupported compression ${e.method}');
    }
  }
}
