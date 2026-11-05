import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/logic/csv_io.dart';
import 'package:pinecone/logic/dates.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/models/record_tab.dart';
import 'package:pinecone/state/ledger_store.dart';

void main() {
  test('事件新增、移除、存檔', () async {
    final repo = MemoryLedgerRepository();
    final store = LedgerStore(repo, saveDelay: Duration.zero);
    await store.load();
    final day = DateTime(2026, 11, 2, 12);
    final e = store.addFromTemplate(store.settings.templates.first, at: day);
    expect(store.eventsOnDay(day).length, 1);
    expect(store.sum('money', daySpan(day)).outflow, 150);
    await store.flush();
    expect(repo.stored!.months['2026-11']!.events.length, 1);
    expect(store.removeEvent(e.id)?.id, e.id);
    expect(store.eventsOnDay(day), isEmpty);
  });

  test('快照同一天只留一筆', () async {
    final store = LedgerStore(MemoryLedgerRepository());
    final d = DateTime(2026, 11, 1);
    store.setSnapshot('weight', 70, day: d);
    store.setSnapshot('weight', 69.5, day: d);
    expect(store.snapshots('weight').length, 1);
    expect(store.snapshotOn('weight', d)!.value, 69.5);
  });

  test('匯入網頁原型格式（舊資料沒有 tags）', () {
    final store = LedgerStore(MemoryLedgerRepository());
    final raw = jsonEncode({
      'settings': {
        'accounts': defaultSettings().accounts.map((a) => a.toJson()).toList(),
      },
      'months': {
        '2026-11': {
          'events': [
            {
              'id': 'a',
              't': DateTime(2026, 11, 2, 8).millisecondsSinceEpoch,
              'title': '咖啡',
              'lines': [
                {'acc': 'money', 'dir': -1, 'amt': 85, 'cat': '餐飲'}
              ]
            }
          ],
          'snaps': []
        }
      }
    });
    store.importJson(raw);
    final e = store.eventsOnDay(DateTime(2026, 11, 2)).single;
    expect(e.effectiveTags, ['餐飲']);
    expect(store.tagsOf('out'), isNotEmpty); // 缺少的標籤以預設補上
    expect(() => store.importJson('{}'), throwsFormatException);
  });

  test('JSON 往返不失真', () {
    final d = LedgerData(settings: defaultSettings());
    final back = LedgerData.fromJson(jsonDecode(jsonEncode(d.toJson())), defaultSettings());
    expect(back.settings.accounts.length, d.settings.accounts.length);
    expect(back.settings.accounts.first.goal.period, Period.month);
    expect(TagDef.parse('🍣 壽司')!.icon, '🍣');
    expect(TagDef.parse('#宵夜')!.name, '宵夜');
    expect(TagDef.parse('🍣壽司')!.name, '壽司');
    expect(TagDef.parse('午餐')!.icon, '');
  });

  test('合併匯入：略過重複、建立新帳戶', () {
    final store = LedgerStore(MemoryLedgerRepository());
    final t = DateTime(2026, 11, 3, 12);
    LedgerEvent ev(String id) =>
        LedgerEvent(id: id, time: t, title: '午餐', lines: [LedgerLine(acc: 'money', dir: -1, amt: 100)]);
    store.addEvent(ev('a'));
    final added = store.mergeImport(ImportResult(
      events: [ev('b'), LedgerEvent(id: 'c', time: t, title: '咖啡', lines: [LedgerLine(acc: 'caffeine', dir: 1, amt: 80)])],
      newAccounts: [Account(id: 'caffeine', name: '咖啡因', unit: 'mg', icon: '☕')],
    ));
    expect(added, 1);
    expect(store.account('caffeine')?.name, '咖啡因');
    expect(store.eventsOnDay(t).length, 2);
  });

  test('支出標籤依八大類分組；加入建議標籤只補缺少的', () {
    final out = defaultSettings().tags['out']!;
    expect(out.every((t) => t.group.isNotEmpty), isTrue);
    final groups = groupTags(out).map((g) => g.$1).toList();
    expect(groups, tagGroups);

    final store = LedgerStore(MemoryLedgerRepository());
    store.tagsOf('out')
      ..clear()
      ..add(TagDef('房租')); // 舊標籤沒有大類與圖示
    final added = store.addSuggestedTags('out');
    expect(added, out.length - 1);
    final rent = store.tagsOf('out').firstWhere((t) => t.name == '房租');
    expect(rent.group, 'housing');
    expect(rent.icon, isNotEmpty);
    expect(store.addSuggestedTags('out'), 0);
  });
}
