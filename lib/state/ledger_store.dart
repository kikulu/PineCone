import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/defaults.dart';
import '../data/ledger_repository.dart';
import '../data/localize_builtins.dart';
import '../logic/csv_io.dart';
import '../logic/dates.dart';
import '../logic/ledger_math.dart';
import '../models/models.dart';
import '../l10n/l10n.dart';
import '../logic/migrations.dart';

String newId() {
  final r = Random();
  return DateTime.now().microsecondsSinceEpoch.toRadixString(36) + r.nextInt(1 << 30).toRadixString(36);
}

/// App 的資料中心：查詢、增刪改、存檔。UI 只透過這裡改資料。
class LedgerStore extends ChangeNotifier {
  LedgerStore(this._repo, {Duration saveDelay = const Duration(milliseconds: 400)}) : _saveDelay = saveDelay;

  final LedgerRepository _repo;
  final Duration _saveDelay;
  Timer? _saveTimer;
  bool loaded = false;

  LedgerData data = LedgerData(settings: defaultSettings());

  LedgerSettings get settings => data.settings;
  List<Account> get accounts => settings.accounts;

  Future<void> load() async {
    final d = await _repo.load();
    if (d != null) data = d;
    loaded = true;
    final migrated = migrateExerciseToInflow(data);
    if (localizeBuiltinNames(data, L10n.current) || migrated) {
      _changed();
    } else {
      notifyListeners();
    }
  }

  // ---------- 存檔 ----------
  /// 每次資料變動就加一，讓畫面上的統計（例如常用標籤排名）知道何時要重算。
  int revision = 0;

  void _changed() {
    revision++;
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, flush);
  }

  /// 立即寫入（App 進背景時呼叫）。
  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    await _repo.save(data);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  // ---------- 查詢 ----------
  Account? account(String id) => accounts.where((a) => a.id == id).firstOrNull;

  MonthBook _month(String ym) => data.months.putIfAbsent(ym, MonthBook.new);

  List<LedgerEvent> eventsIn(DateSpan span) {
    final out = <LedgerEvent>[];
    for (final ym in span.monthKeys) {
      final m = data.months[ym];
      if (m == null) continue;
      out.addAll(m.events.where((e) => span.contains(e.time)));
    }
    return out;
  }

  List<LedgerEvent> eventsOnDay(DateTime d) => eventsIn(daySpan(d))..sort((a, b) => b.time.compareTo(a.time));

  FlowSum sum(String accId, DateSpan span) => sumAccount(accId, eventsIn(span));

  /// 依帳戶目標計算某天所在週期的進度。
  GoalProgress progress(Account a, DateTime day) {
    final f = sum(a.id, periodSpan(a.goal.period, day));
    return GoalProgress(f.measure(a.goal.measure), a.goal);
  }

  LedgerEvent? recentByTitle(String title) {
    LedgerEvent? best;
    for (final m in data.months.values) {
      for (final e in m.events) {
        if (e.title == title && (best == null || e.time.isAfter(best.time))) best = e;
      }
    }
    return best;
  }

  /// 最近用過的地點／來源（新的在前，不重複）。[dir] 為 -1 只看支出、1 只看收入、null 全部。
  List<String> recentPlaces({int? dir, int limit = 12}) {
    final events = [
      for (final m in data.months.values)
        for (final e in m.events)
          if (e.place != null && (dir == null || e.mainLine?.dir == dir)) e,
    ]..sort((a, b) => b.time.compareTo(a.time));
    final out = <String>[];
    for (final e in events) {
      if (!out.contains(e.place)) out.add(e.place!);
      if (out.length >= limit) break;
    }
    return out;
  }

  /// 把內建的標籤、範本、帳戶、指標名稱換成目前語言（使用者改過或自建的不動）。
  /// 讀取資料、還原備份、切換語言時呼叫；有變動才存檔。
  bool localizeBuiltins() {
    final changed = localizeBuiltinNames(data, L10n.current);
    if (changed) _changed();
    return changed;
  }

  String? tagIcon(String name) {
    for (final list in settings.tags.values) {
      for (final t in list) {
        if (t.name == name && t.icon.isNotEmpty) return t.icon;
      }
    }
    return null;
  }

  List<TagDef> tagsOf(String tab) => settings.tags.putIfAbsent(tab, () => []);

  Snapshot? snapshotOn(String metricId, DateTime day) =>
      data.months[monthKey(day)]?.snaps.where((s) => s.metric == metricId && sameDay(s.time, day)).firstOrNull;

  List<Snapshot> snapshots(String metricId) {
    final out = <Snapshot>[];
    for (final m in data.months.values) {
      out.addAll(m.snaps.where((s) => s.metric == metricId));
    }
    return out..sort((a, b) => a.time.compareTo(b.time));
  }

  Snapshot? lastSnapshotBefore(String metricId, DateTime day) {
    final end = daySpan(day).end;
    return snapshots(metricId).where((s) => s.time.isBefore(end)).lastOrNull;
  }

  // ---------- 事件 ----------
  void addEvent(LedgerEvent e) {
    _month(monthKey(e.time)).events.add(e);
    _changed();
  }

  /// 移除並回傳被移除的事件，供「復原」使用。
  LedgerEvent? removeEvent(String id) {
    for (final m in data.months.values) {
      final i = m.events.indexWhere((e) => e.id == id);
      if (i >= 0) {
        final e = m.events.removeAt(i);
        _changed();
        return e;
      }
    }
    return null;
  }

  /// 把照片加到既有的紀錄（隨手記照片匯入用）。已經有的檔名不重複加，回傳有變動的紀錄數。
  int attachPhotos(Map<String, List<String>> byEventId) {
    if (byEventId.isEmpty) return 0;
    var n = 0;
    for (final m in data.months.values) {
      for (final e in m.events) {
        final add = byEventId[e.id];
        if (add == null) continue;
        final before = e.photos.length;
        for (final p in add) {
          if (!e.photos.contains(p)) e.photos.add(p);
        }
        if (e.photos.length != before) n++;
      }
    }
    if (n > 0) _changed();
    return n;
  }

  void replaceEvent(LedgerEvent e) {
    removeEvent(e.id);
    addEvent(e);
  }

  LedgerEvent addFromTemplate(Template t, {DateTime? at}) {
    final e = LedgerEvent(
      id: newId(),
      time: at ?? DateTime.now(),
      title: t.name,
      icon: t.icon.isEmpty ? null : t.icon,
      tab: t.tab.isEmpty ? null : t.tab,
      tags: t.tags.isEmpty ? null : List.of(t.tags),
      need: t.need,
      place: t.place,
      lines: t.lines.map((l) => l.copy()).toList(),
    );
    addEvent(e);
    return e;
  }

  // ---------- 快照 ----------
  /// 同一指標同一天只保留一筆；value 為 null 表示清除。
  void setSnapshot(String metricId, double? value, {DateTime? day}) {
    final d = day ?? DateTime.now();
    final m = _month(monthKey(d));
    m.snaps.removeWhere((s) => s.metric == metricId && sameDay(s.time, d));
    if (value != null) {
      final t = sameDay(d, DateTime.now()) ? DateTime.now() : DateTime(d.year, d.month, d.day, 12);
      m.snaps.add(Snapshot(id: newId(), time: t, metric: metricId, value: value));
    }
    _changed();
  }

  // ---------- 設定 ----------
  /// 在設定頁直接修改物件欄位後呼叫。
  void settingsChanged() => _changed();

  // ── 常用地點 ─────────────────────────────────────────

  /// 加入常用地點；名稱已存在時更新它的標籤，回傳該地點。
  PlaceDef savePlace(String name, {List<String> tags = const []}) {
    final existing = settings.placeNamed(name);
    if (existing != null) {
      if (tags.isNotEmpty) existing.tags = [...tags];
      _changed();
      return existing;
    }
    final p = PlaceDef(name, tags: [...tags]);
    settings.places.add(p);
    _changed();
    return p;
  }

  /// 移除常用地點，回傳原本的位置（給復原用）。紀錄上的地點不受影響。
  int removePlace(PlaceDef p) {
    final i = settings.places.indexOf(p);
    if (i >= 0) {
      settings.places.removeAt(i);
      _changed();
    }
    return i;
  }

  void restorePlace(int index, PlaceDef p) {
    settings.places.insert(index.clamp(0, settings.places.length), p);
    _changed();
  }

  /// [to] 為移除舊位置後的目標位置（ReorderableListView.onReorderItem 的規格）。
  void reorderPlaces(int from, int to) {
    final p = settings.places.removeAt(from);
    settings.places.insert(to.clamp(0, settings.places.length), p);
    _changed();
  }

  /// 紀錄裡最常出現、還沒加入常用的地點（給「從紀錄加入」）：(名稱, 次數)。
  List<(String, int)> frequentUnsavedPlaces({int limit = 10}) {
    final count = <String, int>{};
    for (final m in data.months.values) {
      for (final e in m.events) {
        final pl = e.place;
        if (pl != null && settings.placeNamed(pl) == null) count[pl] = (count[pl] ?? 0) + 1;
      }
    }
    final out = count.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in out.take(limit)) (e.key, e.value)];
  }

  /// 地點建議：常用地點在前（符合 [query] 的），再接最近用過、還沒加入常用的。
  List<(String, bool)> placeSuggestions({String query = '', int? dir, int limit = 12}) {
    final k = query.trim().toLowerCase();
    bool hit(String n) => k.isEmpty || (n.toLowerCase().contains(k) && n.toLowerCase() != k);
    final out = <(String, bool)>[
      for (final p in settings.places)
        if (hit(p.name)) (p.name, true),
    ];
    for (final r in recentPlaces(dir: dir, limit: limit * 2)) {
      if (out.length >= limit) break;
      if (hit(r) && settings.placeNamed(r) == null) out.add((r, false));
    }
    return out.take(limit).toList();
  }

  void addAccount() {
    accounts.add(Account(id: 'a${newId()}', name: tr.dNewAccount, unit: tr.dTimesUnit, icon: '⭐'));
    _changed();
  }

  void removeAccount(Account a) {
    accounts.remove(a);
    _changed();
  }

  void addMetric() {
    settings.metrics.add(Metric(id: 'm${newId()}', name: tr.dNewMetric));
    _changed();
  }

  void removeMetric(Metric m) {
    settings.metrics.remove(m);
    _changed();
  }

  void addTemplate(Template t) {
    settings.templates.add(t);
    _changed();
  }

  void removeTemplate(Template t) {
    settings.templates.remove(t);
    _changed();
  }

  /// 新增標籤；同名則不重複。回傳標籤名稱。
  String addTag(String tab, TagDef tag) {
    final list = tagsOf(tab);
    if (!list.any((t) => t.name == tag.name)) list.add(tag);
    _changed();
    return tag.name;
  }

  /// 刪除標籤（舊紀錄不受影響），回傳 index 供復原。
  int removeTag(String tab, TagDef tag) {
    final list = tagsOf(tab);
    final i = list.indexOf(tag);
    if (i >= 0) list.removeAt(i);
    _changed();
    return i;
  }

  /// 補上預設標籤裡還沒有的（依名稱比對），並替同名的舊標籤補上大類與圖示。回傳新增數量。
  int addSuggestedTags(String tab) {
    final list = tagsOf(tab);
    var added = 0;
    for (final d in defaultSettings().tags[tab] ?? const <TagDef>[]) {
      final old = list.where((t) => t.name == d.name).firstOrNull;
      if (old == null) {
        list.add(d);
        added++;
      } else {
        if (old.group.isEmpty) old.group = d.group;
        if (old.icon.isEmpty) old.icon = d.icon;
      }
    }
    _changed();
    return added;
  }

  void restoreTag(String tab, int index, TagDef tag) {
    final list = tagsOf(tab);
    list.insert(index.clamp(0, list.length), tag);
    _changed();
  }

  // ---------- 匯入匯出 ----------
  /// CSV 匯出（紀錄與快照）。
  String exportCsv() => exportNativeCsv(data);

  /// 合併匯入結果，回傳實際新增的紀錄數。[skipDuplicates] 為 true 時略過看起來重複的紀錄。
  int mergeImport(ImportResult r, {bool skipDuplicates = true}) {
    for (final a in r.newAccounts) {
      if (account(a.id) == null) accounts.add(a);
    }
    for (final m in r.newMetrics) {
      if (!settings.metrics.any((x) => x.id == m.id)) settings.metrics.add(m);
    }
    var added = 0;
    final exerciseIsInflow = (account('exercise')?.defaultDir ?? 1) > 0;
    for (final e in r.events) {
      if (e.lines.isEmpty) continue;
      // 舊版匯出的運動時間是流出，匯入時轉成目前的累加方式
      if (exerciseIsInflow) flipExerciseLines(e.lines);
      final month = _month(monthKey(e.time));
      if (skipDuplicates && month.events.any((x) => looksDuplicate(x, e))) continue;
      month.events.add(e);
      added++;
    }
    for (final sn in r.snaps) {
      final month = _month(monthKey(sn.time));
      month.snaps.removeWhere((x) => x.metric == sn.metric && sameDay(x.time, sn.time));
      month.snaps.add(sn);
    }
    _changed();
    return added;
  }

  /// 所有紀錄用到的圖片檔名。
  Set<String> get usedPhotos => {
        for (final m in data.months.values)
          for (final e in m.events) ...e.photos,
      };

  String exportJson() => jsonEncode(data.toJson());

  /// 匯入網頁原型或本 App 匯出的 JSON；格式錯誤時丟出 [FormatException]。
  void importJson(String raw) {
    final j = jsonDecode(raw);
    if (j is! Map || j['settings'] is! Map || j['months'] is! Map) {
      throw const FormatException('缺少 settings 或 months');
    }
    data = LedgerData.fromJson(j.cast<String, dynamic>(), defaultSettings());
    migrateExerciseToInflow(data);
    localizeBuiltinNames(data, L10n.current);
    _changed();
  }

  void clearAll() {
    data = LedgerData(settings: defaultSettings());
    _changed();
  }
}

/// 讓子元件以 LedgerScope.of(context) 取得 store，並在變更時重繪。
class LedgerScope extends InheritedNotifier<LedgerStore> {
  const LedgerScope({super.key, required LedgerStore store, required super.child}) : super(notifier: store);

  static LedgerStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerScope>()!.notifier!;

  /// 只取用、不訂閱（用於事件處理）。
  static LedgerStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerScope>()!.notifier!;
}
