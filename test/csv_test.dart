import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/logic/csv.dart';
import 'package:pinecone/logic/csv_io.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/state/ledger_store.dart';

void main() {
  group('CSV 讀寫', () {
    test('引號、逗號、換行、BOM 往返不失真', () {
      final rows = [
        ['a', 'b,c', 'say "hi"'],
        ['多行\n文字', '', '中文'],
      ];
      final text = encodeCsv(rows);
      expect(text.startsWith('﻿'), isTrue);
      expect(decodeCsv(text), rows);
    });

    test('自動判斷 Tab 分隔、略過空白列', () {
      expect(decodeCsv('日期\t金額\n\n2026-11-03\t265\n'), [
        ['日期', '金額'],
        ['2026-11-03', '265'],
      ]);
    });
  });

  test('日期解析支援多種格式', () {
    expect(parseDateTime('2026-11-03', '23:45'), DateTime(2026, 11, 3, 23, 45));
    expect(parseDateTime('2026/11/3 08:05:30'), DateTime(2026, 11, 3, 8, 5));
    expect(parseDateTime('2026年11月3日'), DateTime(2026, 11, 3, 12));
    expect(parseDateTime('2026-11-03 23:45'), DateTime(2026, 11, 3, 23, 45));
    expect(parseDateTime('2026-11-03T07:30:00'), DateTime(2026, 11, 3, 7, 30));
    expect(parseDateTime('2026年11月3日 08:05'), DateTime(2026, 11, 3, 8, 5));
    expect(parseDateTime('11/03'), isNull);
  });

  test('原生格式：匯出再匯入，多筆分錄、標籤、性質、快照都保留', () {
    final s = defaultSettings();
    final data = LedgerData(settings: s, months: {
      '2026-11': MonthBook(
        events: [
          LedgerEvent(
            id: 'e1',
            time: DateTime(2026, 11, 3, 12, 30),
            title: '牛肉麵, 大碗',
            tags: ['餐飲', '午餐'],
            need: Need.reducible,
            photos: ['p1.jpg', 'p2.jpg'],
            place: '永康街',
            lines: [
              LedgerLine(acc: 'money', dir: -1, amt: 150, cat: '餐飲'),
              LedgerLine(acc: 'kcal', dir: 1, amt: 650),
            ],
          ),
        ],
        snaps: [Snapshot(id: 's1', time: DateTime(2026, 11, 3, 7), metric: 'weight', value: 68.5)],
      ),
    });
    final rows = decodeCsv(exportNativeCsv(data));
    expect(isNativeCsv(rows), isTrue);
    final r = importNativeCsv(rows, s);
    final e = r.events.single;
    expect(e.title, '牛肉麵, 大碗');
    expect(e.lines.length, 2);
    expect(e.lines.first.amt, 150);
    expect(e.lines.first.dir, -1);
    expect(e.tags, ['餐飲', '午餐']);
    expect(e.need, Need.reducible);
    expect(e.photos, ['p1.jpg', 'p2.jpg']);
    expect(e.place, '永康街');
    expect(r.snaps.single.value, 68.5);
    expect(r.newAccounts, isEmpty);
  });

  test('原生格式：不存在的帳戶會建立', () {
    final rows = [
      nativeHeader,
      ['紀錄', 'x', '2026-11-01', '09:00', '咖啡', '', '', '', '', 'caffeine', '咖啡因', '流入', '120', 'mg', ''],
    ];
    final r = importNativeCsv(rows, defaultSettings());
    expect(r.newAccounts.single.name, '咖啡因');
    expect(r.newAccounts.single.unit, 'mg');
  });

  group('通用匯入（其他記帳 App）', () {
    test('隨手記式欄位：自動對應、分類轉標籤、項目轉性質、略過轉帳', () {
      final rows = [
        ['交易类型', '日期', '分类', '子分类', '账户1', '金额', '成员', '商家', '项目', '备注'],
        ['支出', '2026-11-03 23:45', '食品酒水', '晚餐', '现金(TWD)', '265.00', '', '', '可降低', '鹹酥雞'],
        ['收入', '2026-11-05 09:00', '职业收入', '工资收入', '银行卡', '40000', '', '', '', ''],
        ['转账', '2026-11-05 10:00', '', '', '银行卡', '1000', '', '', '', ''],
      ];
      final m = autoDetectMapping(rows.first);
      expect(m[ImportField.type], 0);
      expect(m[ImportField.date], 1);
      expect(m[ImportField.category], 2);
      expect(m[ImportField.subcategory], 3);
      expect(m[ImportField.amount], 5);
      expect(m[ImportField.project], 8);
      expect(m[ImportField.note], 9);
      expect(m[ImportField.merchant], 7);

      final r = importGenericCsv(rows, m);
      expect(r.events.length, 2);
      expect(r.skipped['轉帳或餘額調整'], 1);
      final dinner = r.events.first;
      expect(dinner.title, '鹹酥雞');
      expect(dinner.time, DateTime(2026, 11, 3, 23, 45));
      expect(dinner.tags, ['食品酒水', '晚餐']);
      expect(dinner.need, Need.reducible);
      expect(dinner.lines.single.dir, -1);
      expect(dinner.lines.single.amt, 265);
      expect(r.events.last.lines.single.dir, 1);
      expect(r.events.last.title, '工资收入');
    });

    test('沒有類型欄時以正負號判斷收支', () {
      final rows = [
        ['Date', 'Category', 'Amount', 'Note'],
        ['2026/11/01', 'Food', '-85', 'Coffee'],
        ['2026/11/02', 'Salary', '1,000', ''],
      ];
      final r = importGenericCsv(rows, autoDetectMapping(rows.first));
      expect(r.events.first.lines.single.dir, -1);
      expect(r.events.first.lines.single.amt, 85);
      expect(r.events.last.lines.single.dir, 1);
      expect(r.events.last.lines.single.amt, 1000);
    });

    test('重複判斷', () {
      final t = DateTime(2026, 11, 3, 12);
      LedgerEvent ev(String id) =>
          LedgerEvent(id: id, time: t, title: '午餐', lines: [LedgerLine(acc: 'money', dir: -1, amt: 100)]);
      expect(looksDuplicate(ev('a'), ev('b')), isTrue);
      final other = ev('c')..title = '晚餐';
      expect(looksDuplicate(ev('a'), other), isFalse);
    });
  });

  group('隨手記轉換檔（tool/kbf2csv.py）', () {
    const csvText = '類型,事件ID,日期,時間,標題,分頁,標籤,性質,圖片,帳戶ID,帳戶,方向,數量,單位,分類,地點\n'
        '紀錄,ssj-1,2024-01-02,12:30,午餐,out,午餐|非常態,可降低,,money,金錢,流出,120,,午餐,全家超商\n'
        '紀錄,ssj-2,2024-01-02,12:30,大眾運輸,out,大眾運輸|捷運,,,money,金錢,流出,25,,大眾運輸,\n'
        '紀錄,ssj-3,2024-01-02,12:30,大眾運輸,out,大眾運輸|捷運,,,money,金錢,流出,25,,大眾運輸,\n'
        '紀錄,ssj-5,2024-01-02,12:32,薪資,in,薪資,,,money,金錢,流入,40000,,薪資,\n';

    test('辨識為原生格式並帶入標籤、性質、地點', () {
      final rows = decodeCsv(csvText);
      expect(isNativeCsv(rows), isTrue);
      final r = importNativeCsv(rows, defaultSettings());
      expect(r.events, hasLength(4));
      expect(r.newAccounts, isEmpty);
      final lunch = r.events.firstWhere((e) => e.id == 'ssj-1');
      expect(lunch.tags, ['午餐', '非常態']);
      expect(lunch.need, Need.reducible);
      expect(lunch.place, '全家超商');
      expect(lunch.tab, 'out');
      expect(r.events.firstWhere((e) => e.id == 'ssj-5').mainLine!.dir, 1);
    });

    test('同一分鐘、同標題、同金額但編號不同的兩趟車都保留；同編號才算重複', () {
      final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
      final r = importNativeCsv(decodeCsv(csvText), store.settings);
      expect(store.mergeImport(r), 4);
      // 再匯入一次同一個檔案：全部是重複
      expect(store.mergeImport(importNativeCsv(decodeCsv(csvText), store.settings)), 0);
    });
  });
}
