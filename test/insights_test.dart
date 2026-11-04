import 'package:flutter_test/flutter_test.dart';
import 'package:life_ledger/data/defaults.dart';
import 'package:life_ledger/logic/insights.dart';
import 'package:life_ledger/models/models.dart';

LedgerEvent ev(int i, List<String> tags, List<LedgerLine> lines) =>
    LedgerEvent(id: '$i', time: DateTime(2026, 11, 1, 8 + i), title: 'e$i', tags: tags, lines: lines);

void main() {
  final events = [
    ev(1, ['餐飲', '午餐'], [
      LedgerLine(acc: 'money', dir: -1, amt: 150),
      LedgerLine(acc: 'kcal', dir: 1, amt: 650),
    ]),
    ev(2, ['餐飲', '晚餐'], [
      LedgerLine(acc: 'money', dir: -1, amt: 200),
      LedgerLine(acc: 'kcal', dir: 1, amt: 800),
    ]),
    ev(3, ['重訓'], [
      LedgerLine(acc: 'exercise', dir: -1, amt: 60),
      LedgerLine(acc: 'kcal', dir: -1, amt: 400),
      LedgerLine(acc: 'money', dir: -1, amt: 100),
    ]),
    ev(4, [], [LedgerLine(acc: 'money', dir: -1, amt: 50)]),
  ];

  test('依標籤加總，多標籤分別計入、無標籤歸「未加標籤」', () {
    final m = sumByTag(events, 'money', -1);
    expect(m['餐飲'], 350);
    expect(m['午餐'], 150);
    expect(m['重訓'], 100);
    expect(m['未加標籤'], 50);
    expect(sumByTag(events, 'kcal', 1)['餐飲'], 1450);
    expect(sumByTag(events, 'kcal', 1).containsKey('重訓'), isFalse);
  });

  test('圓餅圖切片合併其他', () {
    final s = topSlices({'a': 5, 'b': 4, 'c': 3, 'd': 2}, maxSlices: 3);
    expect(s.map((e) => e.$1).toList(), ['a', 'b', '其他']);
    expect(s.last.$2, 5);
  });

  test('生活關聯圖：帳戶與標籤、標籤與標籤的共同出現次數', () {
    final g = buildRelationGraph(events, defaultSettings().accounts);
    expect(g.node(accountNodeId('money'))!.count, 4);
    expect(g.node(tagNodeId('餐飲'))!.count, 2);
    int w(String a, String b) => g.edges.firstWhere((e) => {e.a, e.b}.containsAll({a, b})).weight;
    expect(w(accountNodeId('kcal'), tagNodeId('餐飲')), 2);
    expect(w(tagNodeId('餐飲'), tagNodeId('午餐')), 1);
    expect(g.edgesOf(tagNodeId('重訓')).length, 3); // 運動、熱量、金錢
    expect(g.node(accountNodeId('sleep')), isNull); // 沒出現的帳戶不列入
  });

  test('標籤詳情：相關事件的各帳戶收支', () {
    final p = tagProfile(events, '餐飲');
    expect(p['money']!.outflow, 350);
    expect(p['kcal']!.inflow, 1450);
  });

  test('支出依性質加總', () {
    final e = [
      LedgerEvent(id: 'a', time: DateTime(2026, 11, 1), title: 'a', need: Need.essential, lines: [LedgerLine(acc: 'money', dir: -1, amt: 100)]),
      LedgerEvent(id: 'b', time: DateTime(2026, 11, 1), title: 'b', need: Need.reducible, lines: [LedgerLine(acc: 'money', dir: -1, amt: 40)]),
      LedgerEvent(id: 'c', time: DateTime(2026, 11, 1), title: 'c', lines: [LedgerLine(acc: 'money', dir: -1, amt: 10)]),
    ];
    final m = sumByNeed(e);
    expect(m['必要'], 100);
    expect(m['可降低'], 40);
    expect(m['未設定'], 10);
  });
}
