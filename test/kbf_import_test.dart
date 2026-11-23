import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/logic/kbf_import.dart';
import 'package:pinecone/logic/sqlite_reader.dart';
import 'package:pinecone/logic/zip_reader.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/state/ledger_store.dart';

/// test/fixtures/sample.kbf 由 tool/make_kbf_fixture.py 產生（合成資料）。
const t0 = 1704169800000;

Uint8List fixture() => File('test/fixtures/sample.kbf').readAsBytesSync();

Uint8List fixtureDb() {
  final zip = ZipReader(fixture());
  final db = zip.read(zip.find((n) => n == 'mymoney.sqlite')!);
  const magic = 'SQLite format 3\u0000';
  for (var i = 0; i < 16; i++) {
    db[i] = magic.codeUnitAt(i);
  }
  return db;
}

void main() {
  group('ZipReader', () {
    test('列出檔案、解壓 deflate 與 stored', () {
      final zip = ZipReader(fixture());
      expect(zip.entries.map((e) => e.name), ['mymoney.sqlite', 'backup_info', '123/a.jpg', '123/b.jpg']);
      expect(String.fromCharCodes(zip.read(zip.find((n) => n == 'backup_info')!)), '{}');
      expect(String.fromCharCodes(zip.read(zip.find((n) => n.endsWith('.jpg'))!)), 'jpg');
      // 隨手記改過的檔頭：13 個 0 加 46 FF 00
      final db = zip.read(zip.find((n) => n == 'mymoney.sqlite')!);
      expect(db.sublist(0, 16), [...List.filled(13, 0), 0x46, 0xff, 0x00]);
    });

    test('不是 ZIP', () {
      expect(ZipReader.looksLikeZip(Uint8List.fromList('hello world'.codeUnits)), isFalse);
      expect(() => ZipReader(Uint8List.fromList(List.filled(100, 1))), throwsA(isA<ZipFormatException>()));
    });
  });

  group('SqliteReader', () {
    late SqliteReader s;
    setUpAll(() => s = SqliteReader(fixtureDb()));

    test('頁大小與資料表', () {
      expect(s.pageSize, 1024);
      expect(s.tableNames, containsAll(['t_transaction', 't_category', 't_tradingEntity', 't_profile']));
      expect(s.hasTable('t_nope'), isFalse);
      expect(s.columnsOf('t_category'), ['categoryPOID', 'name', 'parentCategoryPOID', 'depth', 'hidden']);
    });

    test('多層 B-tree：609 筆依 rowid 順序', () {
      final rows = s.rows('t_transaction').toList();
      expect(rows, hasLength(609));
      expect(rows.first['transactionPOID'], 1);
      expect(rows.first['tradeTime'], t0 + 60000);
      expect(rows[599]['transactionPOID'], 600);
      expect(rows.last['transactionPOID'], 1008);
    });

    test('溢位頁：3000 字的備註完整讀出', () {
      final r = s.rows('t_transaction').firstWhere((r) => r['transactionPOID'] == 7);
      expect(r['memo'], '長備註' * 1000);
    });

    test('負整數、小數、ALTER TABLE 預設值、INTEGER PRIMARY KEY', () {
      final root = s.rows('t_category').first;
      expect(root['categoryPOID'], -1);
      expect(root['name'], 'root');
      expect(root['hidden'], 0, reason: '加欄位前的舊紀錄用 DEFAULT 0');
      expect(s.rows('t_tradingEntity').single, {'tradingEntityPOID': 500, 'name': '全家超商'});
      final bus = s.rows('t_transaction').firstWhere((r) => r['transactionPOID'] == 1006);
      expect(bus['buyerMoney'], 12.5);
      final balance = s.rows('t_transaction').firstWhere((r) => r['transactionPOID'] == 1004);
      expect(balance['buyerMoney'], -30);
      expect(s.rows('t_exchange').single['rate'], 4.5);
    });

    test('欄位定義解析', () {
      final cols = SqliteReader.parseColumns(
          "CREATE TABLE x (id INTEGER PRIMARY KEY, \"name\" text DEFAULT 'a,b', n real DEFAULT -1.5, "
          'k long default 3, PRIMARY KEY (id), CHECK (n > 0))');
      expect(cols.map((c) => c.name), ['id', 'name', 'n', 'k']);
      expect(cols.map((c) => c.rowidAlias), [true, false, false, false]);
      expect(cols.map((c) => c.defaultValue), [null, 'a,b', -1.5, 3]);
    });

    test('不是 SQLite', () {
      expect(() => SqliteReader(Uint8List(200)), throwsA(isA<SqliteFormatException>()));
    });
  });

  group('大型備份：直接從檔案讀取', () {
    test('parseKbfFile 與 parseKbf 結果相同', () {
      final a = parseKbfFile('test/fixtures/sample.kbf');
      final b = parseKbf(fixture());
      expect(a.transactions.length, b.transactions.length);
      expect(a.bookName, b.bookName);
      expect(a.transactions.map((t) => t.id), b.transactions.map((t) => t.id));
      expect(a.bundledPhotos, 2);
    });

    test('ZIP64 額外欄位（本地檔頭）', () {
      final a = parseKbfFile('test/fixtures/sample_zip64.kbf');
      expect(a.transactions, hasLength(609));
      final raf = File('test/fixtures/sample_zip64.kbf').openSync();
      try {
        final zip = ZipReader.file(raf);
        expect(zip.entries.map((e) => e.name), ['mymoney.sqlite', 'backup_info', '123/a.jpg', '123/b.jpg']);
        expect(String.fromCharCodes(zip.read(zip.find((n) => n.endsWith('b.jpg'))!)), 'bjpg');
      } finally {
        raf.closeSync();
      }
    });

    test('分段解壓：每次只讀 1 KB 也得到同樣的資料庫', () {
      final zip = ZipReader(fixture());
      final e = zip.find((n) => n == 'mymoney.sqlite')!;
      expect(zip.read(e, chunk: 1024), zip.read(e));
      expect(e.size, 41984);
    });

    test('不是 ZIP 的檔案', () {
      final dir = Directory.systemTemp.createTempSync('kbf');
      try {
        final f = File('${dir.path}/x.kbf')..writeAsStringSync('hello');
        expect(() => parseKbfFile(f.path),
            throwsA(isA<KbfException>().having((e) => e.error, 'error', KbfError.notZip)));
      } finally {
        dir.deleteSync(recursive: true);
      }
    });
  });

  group('parseKbf', () {
    test('讀出帳本資料', () {
      final b = parseKbf(fixture());
      expect(b.bookName, '測試帳本');
      expect(b.baseCurrency, 'TWD');
      expect(b.rates, {'TWD': 1.0, 'CNY': 4.5});
      expect(b.transactions, hasLength(609));
      expect(b.transactions.first.id, 1002, reason: '依交易時間排序，同時間再依編號');
      expect(b.deletedCount, 1);
      expect(b.bundledPhotos, 2);
      expect(b.categories[11], ('午餐', '食品酒水'));
      expect(b.merchants, {500: '全家超商'});
      expect(b.transactionTags[1], [100, 101, 102]);
    });

    test('不是隨手記備份', () {
      expect(() => parseKbf(Uint8List.fromList('not a zip'.codeUnits)),
          throwsA(isA<KbfException>().having((e) => e.error, 'error', KbfError.notZip)));
    });
  });

  group('importKbf', () {
    late KbfBook book;
    setUpAll(() => book = parseKbf(fixture()));
    const zh = SZhTw();

    LedgerEvent ev(List<LedgerEvent> l, int id) => l.firstWhere((e) => e.id == 'ssj-$id');

    test('預設選項：支出、收入、略過原因與統計', () {
      final (r, st) = importKbf(book, const KbfOptions(), zh);
      expect(r.events, hasLength(604));
      expect(r.skipped, {
        zh.kbfSkipTransfer: 2,
        zh.kbfSkipBalance: 1,
        zh.kbfSkipZero: 1,
        zh.kbfSkipNoRate('JPY'): 1,
      });
      expect(st.photoRecords, 2);
      expect(st.photoRecordsAvailable, 2);
      expect(st.photoFiles, 2);
      expect(st.photoBytes, 7);
      expect(st.foreign, {'CNY': 1});
      expect(st.sameMinute, 1);

      final lunch = ev(r.events, 1);
      expect(lunch.time, DateTime.fromMillisecondsSinceEpoch(t0 + 60000));
      expect(lunch.title, zh.tagLunch);
      expect(lunch.tags, [zh.tagLunch, '非常態']);
      expect(lunch.need, Need.reducible);
      expect(lunch.place, '全家超商');
      expect(lunch.tab, 'out');
      expect(lunch.lines.single.acc, 'money');
      expect(lunch.lines.single.dir, -1);
      expect(lunch.lines.single.amt, 15);
      expect(lunch.photos, isEmpty);

      expect(ev(r.events, 2).tags, [zh.tagTransit, '捷運']);
      expect(ev(r.events, 7).title, '長備註' * 1000);

      final hotpot = ev(r.events, 1000);
      expect((hotpot.title, hotpot.lines.single.amt), ('火鍋', 450.0));
      expect(hotpot.tags, ['自訂分類']);

      final salary = ev(r.events, 1001);
      expect((salary.tab, salary.lines.single.dir), ('in', 1));
      expect(salary.tags, [zh.tagSalary]);
      expect(salary.title, zh.tagSalary);
    });

    test('選項：保留 0 元、成員、帳戶轉標籤或加在標題', () {
      final (a, _) = importKbf(book, const KbfOptions(keepZero: true, members: true, account: KbfAccountMode.tag), zh);
      expect(a.events, hasLength(605));
      expect(ev(a.events, 1).tags, [zh.tagLunch, '非常態', '老婆', '現金']);
      expect(ev(a.events, 1005).lines.single.amt, 0);

      final (b, _) = importKbf(book, const KbfOptions(account: KbfAccountMode.title), zh);
      expect(ev(b.events, 2).title, '${zh.tagTransit}（現金）');
    });

    test('英文介面：分類對應到英文的內建標籤', () {
      const en = SEn();
      final (r, _) = importKbf(book, const KbfOptions(), en);
      expect(ev(r.events, 1).tags, [en.tagLunch, '非常態']);
      expect(ev(r.events, 1001).tags, [en.tagSalary]);
      expect(r.skipped.keys, contains(en.kbfSkipTransfer));
    });

    test('匯入帳本：同分鐘兩趟車都保留；再匯入一次全部視為重複', () {
      final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
      final (r, _) = importKbf(book, const KbfOptions());
      expect(store.mergeImport(r), 604);
      final buses = [
        for (final m in store.data.months.values)
          for (final e in m.events)
            if (e.id == 'ssj-1006' || e.id == 'ssj-1007') e,
      ];
      expect(buses, hasLength(2));
      expect(store.mergeImport(importKbf(book, const KbfOptions()).$1), 0);
    });
  });

  group('照片另外匯入', () {
    late KbfBook book;
    setUpAll(() => book = parseKbf(fixture()));

    test('照片檔名：逗號分隔、只有附在備份裡的才列入工作', () {
      final x2 = book.transactions.firstWhere((t) => t.id == 2);
      expect(x2.photos, ['b.jpg', 'group4_M00_cloud.jpg']);
      expect(book.photoEntries, {'a.jpg': ('123/a.jpg', 3), 'b.jpg': ('123/b.jpg', 4)});

      final (r, _) = importKbf(book, const KbfOptions(), const SZhTw());
      final jobs = kbfPhotoJobs(book, r.events);
      expect(jobs.map((j) => j.eventId), ['ssj-1', 'ssj-2']);
      expect(jobs.last.files, [('123/b.jpg', 'ssj_b.jpg')]);
      expect(kbfPhotoFileName('a b/c.jpg'), 'ssj_a_b_c.jpg');
    });

    test('取出照片寫到資料夾，已存在就略過；掛到紀錄上不重複', () {
      final dir = Directory.systemTemp.createTempSync('kbfphotos');
      try {
        final (r, _) = importKbf(book, const KbfOptions());
        final jobs = kbfPhotoJobs(book, r.events);
        final got = extractKbfPhotos('test/fixtures/sample.kbf', dir.path, jobs);
        expect(got, {
          'ssj-1': ['ssj_a.jpg'],
          'ssj-2': ['ssj_b.jpg'],
        });
        expect(File('${dir.path}/ssj_a.jpg').readAsStringSync(), 'jpg');
        expect(File('${dir.path}/ssj_b.jpg').readAsStringSync(), 'bjpg');
        expect(dir.listSync().where((f) => f.path.endsWith('.part')), isEmpty);
        // 第二次：檔案已存在，直接視為成功
        expect(extractKbfPhotos('test/fixtures/sample.kbf', dir.path, jobs), got);

        final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
        store.mergeImport(r);
        expect(store.attachPhotos(got), 2);
        expect(store.attachPhotos(got), 0, reason: '已經有的照片不重複加');
        final e1 = store.data.months.values.expand((m) => m.events).firstWhere((e) => e.id == 'ssj-1');
        expect(e1.photos, ['ssj_a.jpg']);
      } finally {
        dir.deleteSync(recursive: true);
      }
    });
  });
}
