// 上架截圖：用示範資料跑過主要畫面並擷取。
//
// 在模擬器或實機上執行（每種語言跑一次）：
//   fvm flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/screenshots_test.dart -d <裝置> --dart-define=SHOT_LANG=zh_TW
// SHOT_LANG 可用 zh_TW、en、ko、ja。圖片存到 screenshots/raw/<語言>/。
// 之後用 tool/frame_screenshots.py 加上標語並裁成 1080 × 1920。
//
// 資料只放在記憶體，不會寫入裝置上的帳本；語言、主題也只在這次執行中生效。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pinecone/app.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/legal.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/state/ledger_store.dart';
import 'package:pinecone/state/ui_prefs.dart';
import 'package:pinecone/theme/app_theme.dart';

const _langId = String.fromEnvironment('SHOT_LANG', defaultValue: 'zh_TW');

/// 各語言的金額倍率，讓示範金額看起來像當地物價（以新台幣為基準）。
double _scale(AppLanguage l) => switch (l) {
      AppLanguage.en => 1 / 30,
      AppLanguage.ko => 40,
      AppLanguage.ja => 5,
      _ => 1,
    };

double _money(AppLanguage l, double twd) {
  final v = twd * _scale(l);
  if (v >= 1000) return (v / 100).roundToDouble() * 100;
  if (v >= 100) return (v / 10).roundToDouble() * 10;
  if (v >= 10) return v.roundToDouble();
  return (v * 2).roundToDouble() / 2;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('上架截圖', (tester) async {
    final lang = AppLanguage.fromId(_langId) == AppLanguage.system ? AppLanguage.zhTW : AppLanguage.fromId(_langId);
    // 預設帳戶、標籤依語言建立，所以要在建立 store 之前切語言
    L10n.current = lang.strings;

    final store = LedgerStore(MemoryLedgerRepository(), saveDelay: const Duration(days: 1));
    _seed(store, lang);
    final prefs = UiPrefs()
      ..language = lang
      ..theme = AppTheme.pineconeLight
      ..disclaimerAccepted = disclaimerVersion;

    await tester.pumpWidget(PineConeApp(store: store, prefs: prefs));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    var n = 0;
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      n++;
      await binding.takeScreenshot('$_langId/${n.toString().padLeft(2, '0')}_$name');
    }

    Future<void> tapIfAny(Finder f) async {
      if (f.evaluate().isEmpty) return;
      await tester.tap(f.last);
      await tester.pumpAndSettle();
    }

    Future<void> go(int i) async {
      await tester.tap(find.byKey(ValueKey('nav$i')));
      await tester.pumpAndSettle();
    }

    // 1. 首頁
    await shot('home');

    // 2. 記一筆：金額、標籤、性質都有值
    await tester.tap(find.byKey(const ValueKey('fab')));
    await tester.pumpAndSettle();
    final amount = _money(lang, 150).toStringAsFixed(lang == AppLanguage.en ? 1 : 0).replaceAll('.0', '');
    for (final ch in amount.split('')) {
      await tester.tap(find.text(ch).last);
      await tester.pump();
    }
    await tapIfAny(find.text(tr.tags));
    await tapIfAny(find.textContaining(Need.essential.label));
    await tapIfAny(find.textContaining(tr.tagDining));
    await tapIfAny(find.textContaining(tr.tagLunch));
    await shot('record');
    await tester.tap(find.text(tr.saveCheck));
    await tester.pumpAndSettle();
    // 讓「已保存／復原」提示消失
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    // 3. 記一筆的快速模式：輸入到 # 後出現標籤提示
    await tester.tap(find.byKey(const ValueKey('fab')));
    await tester.pumpAndSettle();
    await tapIfAny(find.text(tr.recModeQuick));
    final quick = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == tr.quickHint);
    if (quick.evaluate().isNotEmpty) {
      await tester.enterText(quick, '${tr.tplBeefNoodles} $amount #${tr.tagLunch.characters.first}');
      await shot('quick_entry');
      await tester.enterText(quick, '');
    }
    await tapIfAny(find.text(tr.recModeBasic)); // 還原成基本模式
    await tester.tap(find.byTooltip(tr.cancel));
    await tester.pumpAndSettle();

    // 4–5. 流水：河道、日曆
    await go(1);
    await tapIfAny(find.byTooltip(tr.modeTimeline));
    await shot('flow_timeline');
    await tapIfAny(find.byTooltip(tr.modeCalendar));
    await shot('flow_calendar');
    await tapIfAny(find.byTooltip(tr.modeList));

    // 6–7. 報表：性質圓餅、生活關聯圖
    await go(2);
    await tapIfAny(find.text(tr.pieNeed));
    await shot('report_need');
    final graph = find.text(tr.relationGraph);
    final scroll = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    if (scroll.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(graph, 300, scrollable: scroll.first, maxScrolls: 30);
      // 讓圖卡停在畫面上方
      await tester.drag(scroll.first, const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await shot('report_graph');

    // 8. 設定：主題
    await go(3);
    await tester.tap(find.text(tr.theme).first);
    await tester.pumpAndSettle();
    await shot('settings_theme');
  });
}

/// 示範資料：最近 35 天的飲食、運動、睡眠、喝水、日常開銷與體重。
void _seed(LedgerStore s, AppLanguage lang) {
  final t = tr;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  double m(double twd) => _money(lang, twd);

  void ev(DateTime day, int h, int min, String title, String icon, String tab, List<LedgerLine> lines,
      {List<String>? tags, Need? need}) {
    final time = DateTime(day.year, day.month, day.day, h, min);
    if (time.isAfter(now)) return;
    s.addEvent(LedgerEvent(
      id: newId(),
      time: time,
      title: title,
      icon: icon,
      tab: tab,
      tags: tags,
      need: need,
      lines: lines,
    ));
  }

  LedgerLine out(double twd, [String cat = '']) => LedgerLine(acc: 'money', dir: -1, amt: m(twd), cat: cat);
  LedgerLine inc(String acc, double v, [String cat = '']) => LedgerLine(acc: acc, dir: 1, amt: v, cat: cat);
  LedgerLine burn(double v, [String cat = '']) => LedgerLine(acc: 'kcal', dir: -1, amt: v, cat: cat);

  for (var i = 34; i >= 0; i--) {
    final d = today.subtract(Duration(days: i));
    final wd = d.weekday;

    ev(d, 7, 10, t.tplSleep, '😴', 'health', [inc('sleep', [7.0, 6.5, 7.5, 8.0, 6.0][i % 5])]);
    ev(d, 8, 5, t.tplBreakfast, '🥐', 'out',
        [out(79, t.tagDining), inc('kcal', 450, t.tagDining), inc('protein', 15, t.tagDining)],
        tags: [t.tagDining, t.tagBreakfast], need: Need.essential);
    ev(d, 8, 40, t.tagTransit, '🚇', 'out', [out(35, t.tagTransit)], tags: [t.tagTransit], need: Need.essential);
    ev(d, 10, 30, t.tplWater, '💧', 'health', [inc('water', 500)]);

    if (i % 3 == 0) {
      ev(d, 12, 20, t.tplBeefNoodles, '🍜', 'out',
          [out(150, t.tagDining), inc('kcal', 650, t.tagDining), inc('protein', 30, t.tagDining)],
          tags: [t.tagDining, t.tagLunch], need: Need.essential);
    } else {
      ev(d, 12, 15, t.tagLunch, '🍱', 'out',
          [out(i % 2 == 0 ? 120 : 100, t.tagDining), inc('kcal', 700, t.tagDining), inc('protein', 25, t.tagDining)],
          tags: [t.tagDining, t.tagLunch], need: Need.essential);
    }
    if (i % 2 == 1) {
      ev(d, 15, 30, t.tagDrink, '🧋', 'out', [out(65, t.tagDrink), inc('kcal', 300, t.tagDrink)],
          tags: [t.tagDrink, t.tagSnack], need: Need.reducible);
    }
    ev(d, 15, 50, t.tplWater, '💧', 'health', [inc('water', 600)]);

    if (wd == DateTime.monday || wd == DateTime.thursday) {
      ev(d, 19, 0, t.tplGym, '🏋️', 'sport',
          [inc('exercise', 60, t.tagWeights), burn(400, t.tagWeights), out(100, t.tagWeights)],
          tags: [t.tagWeights, t.tagFitness], need: Need.essential);
    } else if (wd == DateTime.tuesday || wd == DateTime.saturday) {
      ev(d, 6, 30, t.tplJog, '🏃', 'sport', [inc('exercise', 30, t.tagRun), burn(300, t.tagRun)], tags: [t.tagRun]);
    } else if (wd == DateTime.sunday) {
      ev(d, 17, 0, t.tagWalk, '🚶', 'sport', [inc('exercise', 45, t.tagWalk), burn(180, t.tagWalk)], tags: [t.tagWalk]);
    }

    if (wd == DateTime.saturday) {
      ev(d, 10, 0, t.tagGroceries, '🛒', 'out', [out(820, t.tagGroceries)],
          tags: [t.tagGroceries, t.tagDaily], need: Need.essential);
      ev(d, 20, 0, t.tagMovies, '🎬', 'out', [out(320, t.tagMovies)], tags: [t.tagMovies, t.tagFun], need: Need.optional);
    }
    if (wd == DateTime.friday) {
      ev(d, 19, 30, t.tagEatOut, '🍣', 'out',
          [out(680, t.tagEatOut), inc('kcal', 1100, t.tagEatOut), inc('protein', 45, t.tagEatOut)],
          tags: [t.tagDining, t.tagEatOut, t.tagSocial], need: Need.optional);
    } else {
      ev(d, 19, 10, t.tagDinner, '🍛', 'out',
          [out(130, t.tagDining), inc('kcal', 750, t.tagDining), inc('protein', 28, t.tagDining)],
          tags: [t.tagDining, t.tagDinner], need: Need.essential);
    }
    if (i % 9 == 4) {
      ev(d, 22, 30, t.tagDelivery, '🛵', 'out', [out(260, t.tagDelivery), inc('kcal', 900, t.tagDelivery)],
          tags: [t.tagDining, t.tagDelivery, t.tagLateNight], need: Need.reducible);
    }
    ev(d, 21, 0, t.tplWater, '💧', 'health', [inc('water', 400)]);

    if (d.day == 1) {
      ev(d, 9, 0, t.tagRent, '🏠', 'out', [out(12000, t.tagRent)], tags: [t.tagRent, t.tagHome], need: Need.essential);
      ev(d, 9, 5, t.tagSubscription, '📺', 'out', [out(390, t.tagSubscription)],
          tags: [t.tagSubscription, t.tagFun], need: Need.reducible);
    }
    if (d.day == 5) {
      ev(d, 10, 0, t.tplSalary, '💼', 'in', [LedgerLine(acc: 'money', dir: 1, amt: m(48000), cat: t.tagSalary)],
          tags: [t.tagSalary]);
    }
    if (d.day == 10) {
      ev(d, 18, 0, t.tagUtilities, '💡', 'out', [out(1450, t.tagUtilities)],
          tags: [t.tagUtilities, t.tagHome], need: Need.essential);
    }

    // 體重慢慢往下，心情有起伏
    s.setSnapshot('weight', double.parse((68.4 - (34 - i) * 0.05 + (i % 3) * 0.1).toStringAsFixed(1)), day: d);
    s.setSnapshot('mood', [4.0, 3.0, 4.0, 5.0, 3.0, 4.0, 2.0][i % 7], day: d);
  }
}
