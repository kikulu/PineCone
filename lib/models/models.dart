/// PineCone 的資料模型。JSON 格式與網頁原型相同，見 docs/02-資料模型.md。
library;

import '../l10n/l10n.dart';

enum Measure { inflow, outflow, net }

enum GoalKind { max, min }

enum Period { day, month }

/// 支出性質（參考隨手記的「項目」）：必要、非必要、可降低。
enum Need {
  essential('essential', '必要', '✅'),
  optional('optional', '非必要', '🎈'),
  reducible('reducible', '可降低', '📉');

  const Need(this.id, this.zh, this.icon);
  final String id;

  /// 繁中名稱：CSV 匯出入使用，保持固定不翻譯。
  final String zh;
  final String icon;

  /// 介面顯示名稱（依目前語言）。
  String get label => switch (this) {
        Need.essential => tr.needEssential,
        Need.optional => tr.needOptional,
        Need.reducible => tr.needReducible,
      };

  static Need? fromId(Object? v) {
    for (final n in Need.values) {
      if (n.id == v || n.zh == v || (v is String && v.toLowerCase() == n.id) || n.label == v) return n;
    }
    return null;
  }
}

double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int _dir(Object? v) => (v is num && v < 0) ? -1 : 1;
String _s(Object? v, [String fallback = '']) => v == null ? fallback : '$v';

class Goal {
  Measure measure;
  GoalKind kind;
  double value;
  Period period;

  Goal({
    this.measure = Measure.inflow,
    this.kind = GoalKind.min,
    this.value = 0,
    this.period = Period.day,
  });

  factory Goal.fromJson(Map<String, dynamic>? j) {
    if (j == null) return Goal();
    return Goal(
      measure: switch (j['measure']) {
        'out' => Measure.outflow,
        'net' => Measure.net,
        _ => Measure.inflow,
      },
      kind: j['kind'] == 'max' ? GoalKind.max : GoalKind.min,
      value: _d(j['value']),
      period: j['period'] == 'month' ? Period.month : Period.day,
    );
  }

  Map<String, dynamic> toJson() => {
        'measure': switch (measure) {
          Measure.inflow => 'in',
          Measure.outflow => 'out',
          Measure.net => 'net',
        },
        'kind': kind == GoalKind.max ? 'max' : 'min',
        'value': value,
        'period': period == Period.month ? 'month' : 'day',
      };

  bool get hasTarget => value > 0;
}

/// 帳戶：一種資源，例如金錢、熱量、喝水。
class Account {
  final String id;
  String name;
  String unit;
  String icon;
  String inLabel;
  String outLabel;

  /// 快速記帳的預設方向：1 流入、-1 流出。
  int defaultDir;

  /// 每日基礎流出（熱量的基礎代謝）。
  double base;
  Goal goal;

  Account({
    required this.id,
    required this.name,
    required this.unit,
    required this.icon,
    this.inLabel = '流入',
    this.outLabel = '流出',
    this.defaultDir = 1,
    this.base = 0,
    Goal? goal,
  }) : goal = goal ?? Goal();

  factory Account.fromJson(Map<String, dynamic> j) => Account(
        id: _s(j['id']),
        name: _s(j['name']),
        unit: _s(j['unit']),
        icon: _s(j['icon'], '•'),
        inLabel: _s(j['inL'], '流入'),
        outLabel: _s(j['outL'], '流出'),
        defaultDir: _dir(j['dq']),
        base: _d(j['base']),
        goal: Goal.fromJson((j['goal'] as Map?)?.cast<String, dynamic>()),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
        'icon': icon,
        'inL': inLabel,
        'outL': outLabel,
        'dq': defaultDir,
        'base': base,
        'goal': goal.toJson(),
      };

  /// 依目標的 measure 回傳卡片用語，例如「支出」「攝取」。
  String measureLabel() => switch (goal.measure) {
        Measure.inflow => inLabel,
        Measure.outflow => outLabel,
        Measure.net => tr.net,
      };
}

/// 分錄：事件對某帳戶的影響。
class LedgerLine {
  String acc;
  int dir;
  double amt;
  String cat;

  LedgerLine({required this.acc, required this.dir, required this.amt, this.cat = ''});

  factory LedgerLine.fromJson(Map<String, dynamic> j) => LedgerLine(
        acc: _s(j['acc']),
        dir: _dir(j['dir']),
        amt: _d(j['amt']).abs(),
        cat: _s(j['cat']),
      );

  Map<String, dynamic> toJson() => {'acc': acc, 'dir': dir, 'amt': amt, 'cat': cat};

  LedgerLine copy() => LedgerLine(acc: acc, dir: dir, amt: amt, cat: cat);
}

/// 事件：生活中的一件事，包含一或多筆分錄。第一筆為主分錄。
class LedgerEvent {
  final String id;
  DateTime time;
  String title;
  String? icon;
  String? tab;
  List<String>? tags;
  List<LedgerLine> lines;

  /// 支出性質；null 表示未設定。
  Need? need;

  /// 圖片檔名（存在 App 文件資料夾的 photos/ 下）。
  List<String> photos;

  /// 地點／來源：支出是在哪裡花的（店家、地點），收入是從哪裡來的（公司、付款人）。null 表示未設定。
  String? place;

  LedgerEvent({
    required this.id,
    required this.time,
    required this.title,
    required this.lines,
    this.icon,
    this.tab,
    this.tags,
    this.need,
    List<String>? photos,
    String? place,
  })  : photos = photos ?? [],
        place = (place == null || place.trim().isEmpty) ? null : place.trim();

  factory LedgerEvent.fromJson(Map<String, dynamic> j) => LedgerEvent(
        id: _s(j['id']),
        time: DateTime.fromMillisecondsSinceEpoch(_d(j['t']).round()),
        title: _s(j['title'], tr.untitled),
        icon: j['icon'] as String?,
        tab: j['tab'] as String?,
        tags: (j['tags'] as List?)?.map((e) => '$e').toList(),
        need: Need.fromId(j['need']),
        photos: (j['photos'] as List?)?.map((e) => '$e').toList(),
        place: j['pl'] as String?,
        lines: ((j['lines'] as List?) ?? const [])
            .map((e) => LedgerLine.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        't': time.millisecondsSinceEpoch,
        'title': title,
        if (icon != null && icon!.isNotEmpty) 'icon': icon,
        if (tab != null && tab!.isNotEmpty) 'tab': tab,
        if (tags != null && tags!.isNotEmpty) 'tags': tags,
        if (need != null) 'need': need!.id,
        if (photos.isNotEmpty) 'photos': photos,
        if (place != null) 'pl': place,
        'lines': lines.map((l) => l.toJson()).toList(),
      };

  /// 舊資料沒有 tags 時，以主分錄的 cat 當作標籤。
  List<String> get effectiveTags {
    if (tags != null) return tags!;
    final c = lines.isEmpty ? '' : lines.first.cat;
    return c.isEmpty ? const [] : [c];
  }

  LedgerLine? get mainLine => lines.isEmpty ? null : lines.first;
}

class TagDef {
  String name;
  String icon;

  /// 所屬大類（例如支出的「食」「衣」「住」「行」…）；空字串表示不分類。
  String group;
  TagDef(this.name, [this.icon = '', this.group = '']);

  factory TagDef.fromJson(Map<String, dynamic> j) => TagDef(_s(j['name']), _s(j['icon']), _s(j['g']));
  Map<String, dynamic> toJson() => {'name': name, 'icon': icon, if (group.isNotEmpty) 'g': group};

  String get display => icon.isEmpty ? '#$name' : '$icon $name';

  /// 解析「🍣 壽司」「🍣壽司」或「#壽司」之類的輸入：開頭的表情符號當圖示，其餘當名稱。
  static TagDef? parse(String input) {
    var v = input.trim();
    if (v.startsWith('#')) v = v.substring(1).trim();
    if (v.isEmpty) return null;
    final runes = v.runes.toList();
    var i = 0;
    while (i < runes.length && runes[i] >= 0x2000 && runes[i] != 0x3000 && !_isWordRune(runes[i])) {
      i++;
    }
    if (i == 0 || i == runes.length) return TagDef(v);
    final name = String.fromCharCodes(runes.sublist(i)).trim();
    if (name.isEmpty) return TagDef(v);
    return TagDef(name, String.fromCharCodes(runes.sublist(0, i)));
  }

  /// 文字（英數、中日韓文字）而非符號。
  static bool _isWordRune(int r) =>
      (r >= 0x30 && r <= 0x39) ||
      (r >= 0x41 && r <= 0x5A) ||
      (r >= 0x61 && r <= 0x7A) ||
      (r >= 0xC0 && r <= 0x24F) ||
      (r >= 0x3040 && r <= 0x30FF) ||
      (r >= 0x3400 && r <= 0x9FFF) ||
      (r >= 0xAC00 && r <= 0xD7AF) ||
      (r >= 0xF900 && r <= 0xFAFF);
}

class Metric {
  final String id;
  String name;
  String unit;

  /// 大於 0 表示評分制（例如 1–5），0 表示數值。
  int scale;

  Metric({required this.id, required this.name, this.unit = '', this.scale = 0});

  factory Metric.fromJson(Map<String, dynamic> j) =>
      Metric(id: _s(j['id']), name: _s(j['name']), unit: _s(j['unit']), scale: _d(j['scale']).round());
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'unit': unit, 'scale': scale};
}

class Snapshot {
  final String id;
  final DateTime time;
  final String metric;
  final double value;

  Snapshot({required this.id, required this.time, required this.metric, required this.value});

  factory Snapshot.fromJson(Map<String, dynamic> j) => Snapshot(
        id: _s(j['id']),
        time: DateTime.fromMillisecondsSinceEpoch(_d(j['t']).round()),
        metric: _s(j['metric']),
        value: _d(j['value']),
      );
  Map<String, dynamic> toJson() =>
      {'id': id, 't': time.millisecondsSinceEpoch, 'metric': metric, 'value': value};
}

class Template {
  final String id;
  String name;
  String icon;
  String tab;
  List<String> tags;
  List<LedgerLine> lines;
  Need? need;

  /// 地點／來源；null 表示不帶入。
  String? place;

  Template({
    required this.id,
    required this.name,
    required this.lines,
    this.icon = '',
    this.tab = '',
    this.need,
    this.place,
    List<String>? tags,
  }) : tags = tags ?? [];

  factory Template.fromJson(Map<String, dynamic> j) => Template(
        id: _s(j['id']),
        name: _s(j['name']),
        icon: _s(j['icon']),
        tab: _s(j['tab']),
        tags: (j['tags'] as List?)?.map((e) => '$e').toList(),
        need: Need.fromId(j['need']),
        place: j['pl'] as String?,
        lines: ((j['lines'] as List?) ?? const [])
            .map((e) => LedgerLine.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'tab': tab,
        'tags': tags,
        if (need != null) 'need': need!.id,
        if (place != null && place!.isNotEmpty) 'pl': place,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}

/// 記一筆某個分頁的預設欄位（設定 › 記一筆預設）。
class TabDefaults {
  /// 預設勾選的標籤。
  List<String> tags;

  /// 預設性質。
  Need? need;

  /// 健康分頁預設的記錄項目（帳戶 id）；null 表示沿用上次記錄的項目。
  String? account;

  /// 不顯示的附加欄位（帳戶 id），例如支出分頁不需要「蛋白質」。
  List<String> hiddenExtras;

  TabDefaults({List<String>? tags, this.need, this.account, List<String>? hiddenExtras})
      : tags = tags ?? [],
        hiddenExtras = hiddenExtras ?? [];

  bool get isEmpty => tags.isEmpty && need == null && account == null && hiddenExtras.isEmpty;

  static List<String> _strs(Object? v) => v is List ? [for (final e in v) '$e'] : [];

  factory TabDefaults.fromJson(Map<String, dynamic> j) => TabDefaults(
        tags: _strs(j['tags']),
        need: Need.fromId(j['need']),
        account: j['acc'] is String ? j['acc'] as String : null,
        hiddenExtras: _strs(j['hideX']),
      );

  Map<String, dynamic> toJson() => {
        if (tags.isNotEmpty) 'tags': tags,
        if (need != null) 'need': need!.id,
        if (account != null) 'acc': account,
        if (hiddenExtras.isNotEmpty) 'hideX': hiddenExtras,
      };
}

class LedgerSettings {
  List<Account> accounts;
  List<Metric> metrics;
  List<Template> templates;
  Map<String, List<TagDef>> tags;

  /// 開啟「記一筆」時的分頁 id（含 `tpl` 範本）；空字串表示第一個分頁。
  String startTab;

  /// 記一筆各分頁的預設欄位，key 為分頁 id。
  Map<String, TabDefaults> recordDefaults;

  /// 常用地點（依使用者排列的順序）。
  List<PlaceDef> places;

  LedgerSettings({
    required this.accounts,
    required this.metrics,
    required this.templates,
    required this.tags,
    this.startTab = '',
    Map<String, TabDefaults>? recordDefaults,
    List<PlaceDef>? places,
  })  : recordDefaults = recordDefaults ?? {},
        places = places ?? [];

  /// 名稱相同（不分大小寫、去頭尾空白）的常用地點。
  PlaceDef? placeNamed(String name) {
    final k = name.trim().toLowerCase();
    if (k.isEmpty) return null;
    for (final p in places) {
      if (p.name.toLowerCase() == k) return p;
    }
    return null;
  }

  /// 某分頁的預設欄位；沒有設定時建立一份空的（呼叫端修改後要存檔）。
  TabDefaults defaultsOf(String tabId) => recordDefaults.putIfAbsent(tabId, TabDefaults.new);

  /// 缺少的欄位以 [fallback] 補上，確保舊資料也能讀。
  factory LedgerSettings.fromJson(Map<String, dynamic> j, LedgerSettings fallback) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f, List<T> fb) {
      final v = j[key];
      if (v is! List) return fb;
      return v.map((e) => f((e as Map).cast<String, dynamic>())).toList();
    }

    final tags = <String, List<TagDef>>{};
    final rawTags = j['tags'];
    for (final key in fallback.tags.keys) {
      final v = rawTags is Map ? rawTags[key] : null;
      tags[key] = v is List
          ? v.map((e) => TagDef.fromJson((e as Map).cast<String, dynamic>())).toList()
          : fallback.tags[key]!;
    }
    final rec = j['recDef'] is Map ? (j['recDef'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final recTabs = rec['tabs'] is Map ? (rec['tabs'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    return LedgerSettings(
      accounts: list('accounts', Account.fromJson, fallback.accounts),
      metrics: list('metrics', Metric.fromJson, fallback.metrics),
      templates: list('templates', Template.fromJson, fallback.templates),
      tags: tags,
      startTab: rec['start'] is String ? rec['start'] as String : '',
      recordDefaults: {
        for (final e in recTabs.entries)
          if (e.value is Map) e.key: TabDefaults.fromJson((e.value as Map).cast<String, dynamic>()),
      },
      places: [
        if (j['places'] is List)
          for (final e in j['places'] as List)
            if (e is Map) PlaceDef.fromJson(e.cast<String, dynamic>()),
      ].where((p) => p.name.isNotEmpty).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'accounts': accounts.map((e) => e.toJson()).toList(),
        'metrics': metrics.map((e) => e.toJson()).toList(),
        'templates': templates.map((e) => e.toJson()).toList(),
        'tags': tags.map((k, v) => MapEntry(k, v.map((t) => t.toJson()).toList())),
        'recDef': {
          'start': startTab,
          'tabs': {
            for (final e in recordDefaults.entries)
              if (!e.value.isEmpty) e.key: e.value.toJson(),
          },
        },
        if (places.isNotEmpty) 'places': places.map((p) => p.toJson()).toList(),
      };
}

/// 常用地點：選了之後帶入名稱，並加上它的預設標籤（例如「全家」→ 便利商店）。
class PlaceDef {
  PlaceDef(String name, {List<String>? tags, this.icon = ''})
      : name = name.trim(),
        tags = tags ?? [];

  String name;
  List<String> tags;
  String icon;

  factory PlaceDef.fromJson(Map<String, dynamic> j) => PlaceDef(
        '${j['n'] ?? ''}',
        tags: ((j['t'] as List?) ?? const []).map((e) => '$e').where((e) => e.isNotEmpty).toList(),
        icon: '${j['i'] ?? ''}',
      );

  Map<String, dynamic> toJson() => {
        'n': name,
        if (tags.isNotEmpty) 't': tags,
        if (icon.isNotEmpty) 'i': icon,
      };
}

/// 一個月的資料桶。
class MonthBook {
  List<LedgerEvent> events;
  List<Snapshot> snaps;
  MonthBook({List<LedgerEvent>? events, List<Snapshot>? snaps})
      : events = events ?? [],
        snaps = snaps ?? [];

  factory MonthBook.fromJson(Map<String, dynamic> j) => MonthBook(
        events: ((j['events'] as List?) ?? const [])
            .map((e) => LedgerEvent.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        snaps: ((j['snaps'] as List?) ?? const [])
            .map((e) => Snapshot.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'events': events.map((e) => e.toJson()).toList(),
        'snaps': snaps.map((e) => e.toJson()).toList(),
      };
}

class LedgerData {
  LedgerSettings settings;
  Map<String, MonthBook> months;

  LedgerData({required this.settings, Map<String, MonthBook>? months}) : months = months ?? {};

  factory LedgerData.fromJson(Map<String, dynamic> j, LedgerSettings fallback) {
    final rawMonths = j['months'];
    final months = <String, MonthBook>{};
    if (rawMonths is Map) {
      rawMonths.forEach((k, v) {
        if (v is Map) months['$k'] = MonthBook.fromJson(v.cast<String, dynamic>());
      });
    }
    final s = j['settings'];
    return LedgerData(
      settings: s is Map ? LedgerSettings.fromJson(s.cast<String, dynamic>(), fallback) : fallback,
      months: months,
    );
  }

  Map<String, dynamic> toJson() => {
        'settings': settings.toJson(),
        'months': months.map((k, v) => MapEntry(k, v.toJson())),
      };
}

