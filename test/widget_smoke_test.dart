import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_ledger/app.dart';
import 'package:life_ledger/data/ledger_repository.dart';
import 'package:life_ledger/legal.dart';
import 'package:life_ledger/logic/dates.dart';
import 'package:life_ledger/state/ledger_store.dart';
import 'package:life_ledger/state/ui_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('記一筆：輸入金額、從標籤面板選標籤、保存後出現在今日流水', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(LifeLedgerApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('生活總帳'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add)); // 底部的 ＋
    await tester.pumpAndSettle();

    // 預設在輸入金額
    for (final k in ['1', '2', '0']) {
      await tester.tap(find.text(k).last);
    }
    await tester.pump();
    // 點「標籤」欄位，下方面板換成標籤選擇器
    await tester.tap(find.text('標籤'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('餐飲'));
    await tester.pump();
    await tester.tap(find.text('✓ 保存'));
    await tester.pumpAndSettle();

    final today = store.eventsOnDay(DateTime.now());
    expect(today.length, 1);
    expect(today.single.lines.single.amt, 120);
    expect(today.single.tags, ['餐飲']);
    expect(store.sum('money', daySpan(DateTime.now())).outflow, 120);

    // 讓提示訊息的計時器跑完
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('記一筆：沒輸入時直接取消；有輸入時確認後放棄，不會存檔', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    await tester.pumpWidget(LifeLedgerApp(store: store, prefs: UiPrefs()..disclaimerAccepted = disclaimerVersion));
    await tester.pumpAndSettle();

    // 沒輸入：直接關閉
    await tester.tap(find.byIcon(Icons.add)); // 底部的 ＋
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('取消'));
    await tester.pumpAndSettle();
    expect(find.text('✓ 保存'), findsNothing);

    // 有輸入：先確認
    await tester.tap(find.byIcon(Icons.add)); // 底部的 ＋
    await tester.pumpAndSettle();
    await tester.tap(find.text('5').last);
    await tester.pump();
    await tester.tap(find.byTooltip('取消'));
    await tester.pumpAndSettle();
    expect(find.text('放棄這筆紀錄？'), findsOneWidget);
    await tester.tap(find.text('放棄'));
    await tester.pumpAndSettle();
    expect(find.text('✓ 保存'), findsNothing);
    expect(store.eventsOnDay(DateTime.now()), isEmpty);
  });

  testWidgets('首次開啟：免責聲明需勾選同意才能進入主畫面', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final prefs = UiPrefs();
    await tester.pumpWidget(LifeLedgerApp(store: LedgerStore(MemoryLedgerRepository()), prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('我已閱讀並同意以上說明'), findsOneWidget);

    // 未勾選時按「開始使用」沒有作用（按鈕被 IgnorePointer 擋住）
    await tester.tap(find.text('開始使用'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('我已閱讀並同意以上說明'), findsOneWidget);

    await tester.tap(find.text('我已閱讀並同意以上說明'));
    await tester.pump();
    await tester.tap(find.text('開始使用'));
    await tester.pumpAndSettle();
    expect(prefs.disclaimerAccepted, disclaimerVersion);
    expect(find.text('生活總帳'), findsOneWidget);
  });
}
