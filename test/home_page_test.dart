import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/app.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/legal.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/state/ledger_store.dart';
import 'package:pinecone/state/ui_prefs.dart';
import 'package:pinecone/ui/common/widgets.dart';
import 'package:pinecone/ui/home/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  /// 畫面拉高，讓首頁所有區塊都建立出來。
  Future<LedgerStore> pumpHome(WidgetTester tester, {void Function(LedgerStore)? seed}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 2000 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    seed?.call(store);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();
    return store;
  }

  /// 今天 00:0i 的一筆支出，i 越大越新。
  void addExpense(LedgerStore store, int i, {double amount = 100}) {
    final now = DateTime.now();
    store.addEvent(LedgerEvent(
      id: newId(),
      time: DateTime(now.year, now.month, now.day, 0, i),
      title: '品項$i',
      tab: 'out',
      lines: [LedgerLine(acc: 'money', dir: -1, amt: amount)],
    ));
  }

  double heightOf(WidgetTester tester, String key) => tester.getSize(find.byKey(ValueKey(key))).height;

  testWidgets('收支概覽是 2×2，高度和今日生活帳戶卡片相同', (tester) async {
    await pumpHome(tester, seed: (s) => addExpense(s, 1, amount: 123456789));

    expect(heightOf(tester, 'home-period'), heightOf(tester, 'home-rings'));

    Offset at(int i) => tester.getTopLeft(find.byKey(ValueKey('period-$i')));
    expect(at(0).dy, at(1).dy, reason: '今天、本週同一列');
    expect(at(2).dy, at(3).dy, reason: '本月、本年同一列');
    expect(at(2).dy, greaterThan(at(0).dy));
    expect(at(0).dx, at(2).dx);
    expect(at(1).dx, greaterThan(at(0).dx));
  });

  testWidgets('沒有基礎代謝（不顯示熱量淨額）時兩張卡片仍同高', (tester) async {
    await pumpHome(tester, seed: (s) => s.account('kcal')!.base = 0);

    expect(heightOf(tester, 'home-period'), heightOf(tester, 'home-rings'));
  });

  testWidgets('首頁不再有「調整首頁區塊」按鈕', (tester) async {
    await pumpHome(tester);

    expect(find.byIcon(Icons.dashboard_customize_outlined), findsNothing);
    expect(find.text('調整首頁區塊'), findsNothing);
  });

  testWidgets('本月收支：支出、收入、餘額排成一列', (tester) async {
    final store = await pumpHome(tester);

    final money = store.account('money')!;
    final budget = money.goal.period == Period.month && money.goal.measure == Measure.outflow && money.goal.value > 0;
    final labels = [tr.monthExpenseTitle(money.unit), tr.monthIncome, budget ? tr.budgetLeft : tr.monthBalance];
    final inHero = find.byKey(const ValueKey('home-hero'));
    final tops = [
      for (final l in labels) tester.getTopLeft(find.descendant(of: inHero, matching: find.text(l))),
    ];
    expect(tops[1].dy, tops[0].dy);
    expect(tops[2].dy, tops[0].dy);
    expect(tops[1].dx, greaterThan(tops[0].dx));
    expect(tops[2].dx, greaterThan(tops[1].dx));
  });

  testWidgets('身體狀態預設收合，點標題展開、再點收合', (tester) async {
    await pumpHome(tester);

    final toggle = find.byKey(const ValueKey('metrics-toggle'));
    expect(toggle, findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget, reason: '預設指標裡只有體重是數值輸入');
    expect(find.text('😄'), findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('今日流水只列最新 3 筆，「全部流水」看得到其餘', (tester) async {
    await pumpHome(tester, seed: (s) {
      for (var i = 1; i <= 5; i++) {
        addExpense(s, i);
      }
    });

    expect(find.byType(FlowTile), findsNWidgets(homeTodayLimit));
    for (final i in [5, 4, 3]) {
      expect(find.text('品項$i'), findsOneWidget);
    }
    expect(find.text('品項2'), findsNothing);
    expect(find.text('品項1'), findsNothing);

    await tester.tap(find.text(tr.allRecords));
    await tester.pumpAndSettle();
    for (var i = 1; i <= 5; i++) {
      expect(find.text('品項$i'), findsOneWidget);
    }
  });
}
