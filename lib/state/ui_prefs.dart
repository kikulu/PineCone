import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

enum Hand { left, right }

/// 首頁可配置的區塊。
class HomeSection {
  final String id;
  final String _zh;
  final String _zhHint;
  const HomeSection(this.id, this._zh, this._zhHint);

  /// 介面顯示名稱（依目前語言）。
  String get name => switch (id) {
        'hero' => tr.secHero,
        'rings' => tr.secRings,
        'period' => tr.secPeriod,
        'metrics' => tr.secMetrics,
        'today' => tr.secToday,
        _ => _zh,
      };

  String get hint => switch (id) {
        'hero' => tr.secHeroHint,
        'rings' => tr.secRingsHint,
        'period' => tr.secPeriodHint,
        'metrics' => tr.secMetricsHint,
        'today' => tr.secTodayHint,
        _ => _zhHint,
      };
}

const homeSections = <HomeSection>[
  HomeSection('hero', '本月收支', '本月支出、收入、預算餘額'),
  HomeSection('rings', '今日生活帳戶', '熱量、喝水、運動等進度圓環'),
  HomeSection('period', '收支概覽', '今天／本週／本月／本年'),
  HomeSection('metrics', '身體狀態', '體重、心情等快照'),
  HomeSection('today', '今日流水', '今天的紀錄'),
];

/// 報表可配置的區塊；[charts] 為可選的圖表類型（第一個為預設），空的表示只有一種。
class ReportSection {
  final String id;
  final List<String> charts;
  const ReportSection(this.id, [this.charts = const []]);

  String get name => switch (id) {
        'pie' => tr.rsPie,
        'cross' => tr.rsCross,
        'graph' => tr.rsGraph,
        'accounts' => tr.rsAccounts,
        'metrics' => tr.rsMetrics,
        _ => id,
      };

  String get hint => switch (id) {
        'pie' => tr.rsPieHint,
        'cross' => tr.rsCrossHint,
        'graph' => tr.rsGraphHint,
        'accounts' => tr.rsAccountsHint,
        'metrics' => tr.rsMetricsHint,
        _ => '',
      };
}

/// 圖表類型的顯示名稱。
String chartTypeName(String c) => switch (c) {
      'donut' => tr.chartDonut,
      'rank' => tr.chartRank,
      'bar' => tr.chartBar,
      'line' => tr.chartLine,
      _ => c,
    };

const reportSections = <ReportSection>[
  ReportSection('pie', ['donut', 'rank']),
  ReportSection('cross'),
  ReportSection('graph'),
  ReportSection('accounts', ['bar', 'line']),
  ReportSection('metrics', ['line', 'bar']),
];

/// 只跟這台裝置有關的偏好（不同步）：單手模式、慣用手、首頁版面。
class UiPrefs extends ChangeNotifier {
  static const _kOn = 'onehand_on';
  static const _kRecQuick = 'record_quick';
  static const _kRecEntry = 'record_entry';
  static const _kSide = 'onehand_side';
  static const _kOrder = 'home_order';
  static const _kHidden = 'home_hidden';
  static const _kDisclaimer = 'disclaimer_version';
  static const _kTheme = 'app_theme';
  static const _kLang = 'app_language';
  static const _kRepOrder = 'report_order';
  static const _kRepHidden = 'report_hidden';
  static const _kRepCharts = 'report_charts';

  /// 報表區塊順序、隱藏的區塊、各區塊的圖表類型（`id:類型`）。
  List<String> reportOrder = [for (final s in reportSections) s.id];
  Set<String> reportHidden = {};
  Map<String, String> reportCharts = {};

  /// 介面語言，預設跟隨系統。
  AppLanguage language = AppLanguage.system;

  /// 目前主題，預設跟隨系統（松果淺色／深色）。
  AppTheme theme = AppTheme.fallback;

  bool oneHand = false;

  /// 記一筆上次用的模式：false 為詳細（鍵盤與欄位），true 為快速（一句話）。
  bool recordQuick = false;

  /// 按底部 ＋ 時開啟：last 上次用的模式、quick 快速、detail 詳細、ask 每次詢問。
  String recordEntry = 'last';
  static const recordEntryModes = ['last', 'quick', 'detail', 'ask'];
  Hand hand = Hand.right;

  /// 首頁區塊順序（id）。
  List<String> homeOrder = [for (final s in homeSections) s.id];

  /// 隱藏的首頁區塊。
  Set<String> homeHidden = {};

  /// 已同意的免責聲明版本（0 表示尚未同意）。
  int disclaimerAccepted = 0;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    oneHand = p.getBool(_kOn) ?? false;
    recordQuick = p.getBool(_kRecQuick) ?? false;
    final entry = p.getString(_kRecEntry);
    recordEntry = recordEntryModes.contains(entry) ? entry! : 'last';
    hand = p.getString(_kSide) == 'left' ? Hand.left : Hand.right;
    homeOrder = _normalizeOrder(p.getStringList(_kOrder));
    homeHidden = (p.getStringList(_kHidden) ?? const []).toSet();
    disclaimerAccepted = p.getInt(_kDisclaimer) ?? 0;
    theme = AppTheme.fromId(p.getString(_kTheme));
    language = AppLanguage.fromId(p.getString(_kLang));
    L10n.current = language.strings;
    reportOrder = _normalize(p.getStringList(_kRepOrder), [for (final s in reportSections) s.id]);
    reportHidden = (p.getStringList(_kRepHidden) ?? const []).toSet();
    reportCharts = {
      for (final kv in p.getStringList(_kRepCharts) ?? const <String>[])
        if (kv.contains(':')) kv.substring(0, kv.indexOf(':')): kv.substring(kv.indexOf(':') + 1),
    };
    notifyListeners();
  }

  /// 補上新增的區塊、移除不存在的區塊。
  static List<String> _normalizeOrder(List<String>? saved) => _normalize(saved, [for (final s in homeSections) s.id]);

  static List<String> _normalize(List<String>? saved, List<String> ids) {
    final out = [for (final id in saved ?? const <String>[]) if (ids.contains(id)) id];
    for (final id in ids) {
      if (!out.contains(id)) out.add(id);
    }
    return out;
  }

  Future<void> setOneHand(bool v) async {
    oneHand = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool(_kOn, v);
  }

  Future<void> setRecordEntry(String v) async {
    if (!recordEntryModes.contains(v) || recordEntry == v) return;
    recordEntry = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString(_kRecEntry, v);
  }

  static String recordEntryName(String v) => switch (v) {
        'quick' => tr.entryQuick,
        'detail' => tr.entryDetail,
        'ask' => tr.entryAsk,
        _ => tr.entryLast,
      };

  Future<void> setRecordQuick(bool v) async {
    if (recordQuick == v) return;
    recordQuick = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool(_kRecQuick, v);
  }

  Future<void> setHand(Hand h) async {
    hand = h;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString(_kSide, h == Hand.left ? 'left' : 'right');
  }

  Future<void> setTheme(AppTheme t) async {
    theme = t;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString(_kTheme, t.id);
  }

  Future<void> setLanguage(AppLanguage l) async {
    language = l;
    L10n.current = l.strings;
    notifyListeners();
    L10n.rebuildAll();
    (await SharedPreferences.getInstance()).setString(_kLang, l.id);
  }

  /// 裝置語言改變時（只在跟隨系統時有影響）。
  void systemLocaleChanged() {
    if (language != AppLanguage.system) return;
    L10n.current = language.strings;
    notifyListeners();
    L10n.rebuildAll();
  }

  bool get leftHanded => oneHand && hand == Hand.left;

  Future<void> acceptDisclaimer(int version) async {
    disclaimerAccepted = version;
    notifyListeners();
    (await SharedPreferences.getInstance()).setInt(_kDisclaimer, version);
  }

  /// 首頁實際顯示的區塊（依順序、排除隱藏）。
  List<String> get visibleHome => [for (final id in homeOrder) if (!homeHidden.contains(id)) id];

  /// [newIndex] 為移除舊位置後的目標位置（ReorderableListView.onReorderItem 的規格）。
  void reorderHome(int oldIndex, int newIndex) {
    final id = homeOrder.removeAt(oldIndex);
    homeOrder.insert(newIndex, id);
    _saveHome();
  }

  void setHomeVisible(String id, bool visible) {
    visible ? homeHidden.remove(id) : homeHidden.add(id);
    _saveHome();
  }

  void resetHome() {
    homeOrder = _normalizeOrder(null);
    homeHidden = {};
    _saveHome();
  }

  /// 報表實際顯示的區塊（依順序、排除隱藏）。
  List<String> get visibleReport => [for (final id in reportOrder) if (!reportHidden.contains(id)) id];

  /// 區塊目前的圖表類型；沒設定或已不支援時用第一個。
  String reportChart(String id) {
    final s = reportSections.where((x) => x.id == id).firstOrNull;
    if (s == null || s.charts.isEmpty) return '';
    final c = reportCharts[id];
    return s.charts.contains(c) ? c! : s.charts.first;
  }

  void reorderReport(int oldIndex, int newIndex) {
    final id = reportOrder.removeAt(oldIndex);
    reportOrder.insert(newIndex, id);
    _saveReport();
  }

  void setReportVisible(String id, bool visible) {
    visible ? reportHidden.remove(id) : reportHidden.add(id);
    _saveReport();
  }

  void setReportChart(String id, String chart) {
    reportCharts[id] = chart;
    _saveReport();
  }

  void resetReport() {
    reportOrder = [for (final s in reportSections) s.id];
    reportHidden = {};
    reportCharts = {};
    _saveReport();
  }

  Future<void> _saveReport() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kRepOrder, reportOrder);
    await p.setStringList(_kRepHidden, reportHidden.toList());
    await p.setStringList(_kRepCharts, [for (final e in reportCharts.entries) '${e.key}:${e.value}']);
  }

  Future<void> _saveHome() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_kOrder, homeOrder);
    await p.setStringList(_kHidden, homeHidden.toList());
  }
}

class UiPrefsScope extends InheritedNotifier<UiPrefs> {
  const UiPrefsScope({super.key, required UiPrefs prefs, required super.child}) : super(notifier: prefs);

  static UiPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiPrefsScope>()!.notifier!;

  static UiPrefs read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UiPrefsScope>()!.notifier!;
}
