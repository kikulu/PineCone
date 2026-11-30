import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/app.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/legal.dart';
import 'package:pinecone/logic/dates.dart';
import 'package:pinecone/state/ledger_store.dart';
import 'package:pinecone/state/ui_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('載入頁的漸層背景填滿整個畫面', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final loading = Completer<void>();
    await tester.pumpWidget(PineConeApp(
      store: LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero),
      prefs: UiPrefs(),
      loading: loading.future,
    ));
    await tester.pump();
    expect(tester.getSize(find.byKey(const ValueKey('splash-bg'))), const Size(390, 844));

    loading.complete();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('記一筆：輸入金額、從標籤面板選標籤、保存後出現在今日流水', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('PineCone'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add)); // 底部的 ＋
    await tester.pumpAndSettle();

    // 預設在輸入金額
    for (final k in ['1', '2', '0']) {
      await tester.tap(find.text(k).last);
    }
    await tester.pump();
    // 點「標籤」欄位，下方面板換成標籤選擇器；常用列看得到「餐飲」，全部標籤預設收合
    await tester.tap(find.text('標籤'));
    await tester.pumpAndSettle();
    expect(find.text('全部標籤'), findsOneWidget);
    // 逐字建議：打一個「餐」就出現「餐飲」
    final search = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == tr.searchOrAddTag);
    await tester.enterText(search, '餐');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilterChip, '${store.tagIcon('餐飲') ?? '#'} 餐飲').first);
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

  testWidgets('記一筆：支出填地點，下次聚焦時列出最近用過的地點', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();

    Finder placeField() => find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == '店家、地點（選填）');

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    for (final k in ['8', '5']) {
      await tester.tap(find.text(k).last);
    }
    await tester.pump();
    await tester.ensureVisible(placeField());
    await tester.enterText(placeField(), '星巴克');
    await tester.pump();
    await tester.tap(find.text('✓ 保存'));
    await tester.pumpAndSettle();
    expect(store.eventsOnDay(DateTime.now()).single.place, '星巴克');
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    // 再記一筆：地點欄位取得焦點時出現最近用過的「星巴克」，點一下填入
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.ensureVisible(placeField());
    await tester.tap(placeField());
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, '星巴克'));
    await tester.pump();
    expect(tester.widget<TextField>(placeField()).controller!.text, '星巴克');
    await tester.tap(find.byTooltip('取消'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('放棄'));
    await tester.pumpAndSettle();
  });

  testWidgets('記一筆快速模式：一句話送出後記下，首頁不再有一句話卡片', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('例如：牛肉麵150 #午餐'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('快速'));
    await tester.pumpAndSettle();
    expect(prefs.recordQuick, isTrue);

    await tester.enterText(find.byType(TextField), '牛肉麵150 #午餐');
    await tester.pump();
    expect(find.text('將記下'), findsOneWidget);
    await tester.tap(find.text('✓ 保存'));
    await tester.pumpAndSettle();

    final today = store.eventsOnDay(DateTime.now());
    expect(today.length, 1);
    expect(today.single.title, '牛肉麵');
    expect(today.single.tags, contains('午餐'));
    expect(store.sum('money', daySpan(DateTime.now())).outflow, 150);

    // 下次打開沿用快速模式
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('例如：牛肉麵150 #午餐'), findsOneWidget);
    await tester.tap(find.byTooltip('取消'));
    await tester.pumpAndSettle();
  });

  testWidgets('記一筆：沒輸入時直接取消；有輸入時確認後放棄，不會存檔', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    await tester.pumpWidget(PineConeApp(store: store, prefs: UiPrefs()..disclaimerAccepted = disclaimerVersion));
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

  testWidgets('首頁收支概覽：點本週進流水的週範圍，可切到上一週', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);
    final prefs = UiPrefs()..disclaimerAccepted = disclaimerVersion;
    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('period-1'));
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(row);
    await tester.pumpAndSettle();

    final now = DateTime.now();
    expect(find.text(rangeLabel(FlowRange.week, now)), findsOneWidget);
    await tester.tap(find.byTooltip(tr.prevPeriod).first);
    await tester.pumpAndSettle();
    expect(find.text(rangeLabel(FlowRange.week, shiftRange(FlowRange.week, now, -1))), findsOneWidget);

    // 切到「月」：標題變成年月
    await tester.tap(find.text(tr.rangeMonth));
    await tester.pumpAndSettle();
    expect(find.text(tr.rangeMonth), findsOneWidget);
    expect(find.textContaining('年'), findsWidgets);
  });

  testWidgets('首次開啟：免責聲明需勾選同意才能進入主畫面', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final prefs = UiPrefs();
    await tester.pumpWidget(PineConeApp(store: LedgerStore(MemoryLedgerRepository()), prefs: prefs));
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
    expect(find.text('PineCone'), findsOneWidget);
  });
}
