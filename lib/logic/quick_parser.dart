import '../models/models.dart';

/// 一句話記帳的解析結果。
class QuickResult {
  final String title;
  final List<LedgerLine> lines;
  final List<String> tags;
  final String? icon;
  final String? tab;

  /// 地點／來源：「@永康街」，沒寫時沿用範本或過去同名紀錄的地點。
  final String? place;

  /// 只有名稱沒有數字、又找不到範本時為 true，應開啟編輯器讓使用者補上。
  final bool needsEditor;

  const QuickResult({
    required this.title,
    required this.lines,
    this.tags = const [],
    this.icon,
    this.tab,
    this.place,
    this.needsEditor = false,
  });
}

/// 同義單位歸成同一個代號，讓「分鐘」「min」「분」都對到運動的「分」或「min」帳戶。
const _unitGroups = <String, List<String>>{
  'min': ['分', '分鐘', '分钟', 'min', 'mins', 'minute', 'minutes', '분', '分間'],
  'hour': ['小時', '小时', 'h', 'hr', 'hrs', 'hour', 'hours', '시간', '時間'],
  'money': ['元', '塊', r'$', 'nt', 'ntd', 'twd', 'usd', 'dollar', 'dollars', '원', '₩', '円', '¥'],
  'kcal': ['kcal', '卡', '大卡', 'cal', '칼로리', 'キロカロリー'],
  'ml': ['ml', 'cc', '毫升', '밀리리터', 'ミリリットル'],
  'g': ['g', '克', '公克', '그램', 'グラム'],
};

/// 沒寫單位時，用名稱判斷要記到哪個內建帳戶（例如「睡覺 7」記到睡眠，而不是記成花了 7 元）。
const _accountWords = <String, List<String>>{
  'sleep': ['睡覺', '睡眠', '睡了', '午睡', '小睡', 'sleep', 'slept', '수면', '낮잠', '昼寝'],
  'water': ['喝水', '飲水', 'drink water', 'drank water', '물 마심', '水分', '水を飲'],
};

Account? _accountByName(String name, List<Account> accounts) {
  final n = name.trim().toLowerCase();
  if (n.isEmpty) return null;
  // 帳戶名稱完全相同（含自訂帳戶，例如「步數 8000」）
  final exact = accounts.where((a) => a.name.toLowerCase() == n).firstOrNull;
  if (exact != null) return exact;
  for (final e in _accountWords.entries) {
    if (e.value.any((w) => n.contains(w))) {
      final a = accounts.where((a) => a.id == e.key).firstOrNull;
      if (a != null) return a;
    }
  }
  return null;
}

/// 單位代號；不認得的單位原樣回傳（小寫）。
String canonUnit(String unit) {
  final u = unit.trim().toLowerCase();
  for (final e in _unitGroups.entries) {
    if (e.value.contains(u)) return e.key;
  }
  return u;
}

final _incomeWords = RegExp('薪|收入|獎金|退款|利息|紅包|入帳|salary|income|bonus|refund|interest|월급|급여|수입|보너스|환불|給料|給与|収入|ボーナス|返金', caseSensitive: false);

/// 解析「牛肉麵150 #午餐」「喝水500」「跑步 40分鐘」「咖啡 85」。
///
/// 規則：
/// 1. 完全符合範本名稱 → 直接用範本。
/// 2. 「名稱 + 數字 + 單位?」：找同名範本、過去同名事件、或名稱相近的範本，
///    把數字套到單位對應的帳戶（沒有單位就套到金錢，否則第一筆）。
/// 3. 沒有範本 → 依單位找帳戶，沒有單位就記成金錢支出（含收入關鍵字則為收入）。
QuickResult? parseQuick(
  String input, {
  required LedgerSettings settings,
  LedgerEvent? Function(String title)? recentByTitle,
}) {
  final tags = <String>[];
  String? place;
  // 「@永康街」為地點；前面是英文字母時當作 email 的一部分不處理
  var text = input.replaceAllMapped(RegExp(r'(?<![A-Za-z._%+\-])[@＠]([^\s#＃@＠]+)'), (m) {
    place = m.group(1)!;
    return ' ';
  }).replaceAllMapped(RegExp(r'#(\S+)'), (m) {
    tags.add(m.group(1)!);
    return '';
  }).replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.isEmpty && tags.isEmpty) return null;
  if (text.isEmpty) text = tags.first;

  final templates = settings.templates;
  final accounts = settings.accounts;
  Account? accById(String id) => accounts.where((a) => a.id == id).firstOrNull;

  QuickResult fromSource(String title, List<LedgerLine> lines, List<String> srcTags, String? icon, String? tab,
      [String? srcPlace]) {
    final all = <String>{...srcTags, ...tags}.toList();
    return QuickResult(
      title: title,
      lines: lines,
      tags: all,
      icon: (icon != null && icon.isNotEmpty) ? icon : null,
      tab: (tab != null && tab.isNotEmpty) ? tab : null,
      place: place ?? srcPlace,
    );
  }

  final exact = templates.where((t) => t.name == text).firstOrNull;
  if (exact != null) {
    return fromSource(
        exact.name, exact.lines.map((l) => l.copy()).toList(), exact.tags, exact.icon, exact.tab, exact.place);
  }

  final m = RegExp(r'^(.*?)\s*(\d+(?:\.\d+)?)\s*([^\d\s]*)$').firstMatch(text);
  var name = text;
  double? num;
  var unit = '';
  if (m != null) {
    name = m.group(1)!.trim().isEmpty ? text : m.group(1)!.trim();
    num = double.tryParse(m.group(2)!);
    unit = m.group(3)!.toLowerCase();
  }
  final unitAcc = unit.isEmpty
      ? null
      : accounts.where((a) => canonUnit(a.unit) == canonUnit(unit) || a.name == unit).firstOrNull;

  // 範本或過去的同名事件
  List<LedgerLine>? srcLines;
  List<String> srcTags = const [];
  String? srcIcon, srcTab, srcPlace;
  final tpl = templates.where((t) => t.name == name).firstOrNull;
  final past = tpl == null ? recentByTitle?.call(name) : null;
  final fuzzy = (tpl == null && past == null && name.length > 1)
      ? templates.where((t) => t.name.contains(name) || name.contains(t.name)).firstOrNull
      : null;
  if (tpl != null) {
    srcLines = tpl.lines;
    srcTags = tpl.tags;
    srcIcon = tpl.icon;
    srcTab = tpl.tab;
    srcPlace = tpl.place;
  } else if (past != null) {
    srcLines = past.lines;
    srcTags = past.effectiveTags;
    srcIcon = past.icon;
    srcTab = past.tab;
    srcPlace = past.place;
  } else if (fuzzy != null) {
    srcLines = fuzzy.lines;
    srcTags = fuzzy.tags;
    srcIcon = fuzzy.icon;
    srcTab = fuzzy.tab;
  }

  if (srcLines != null) {
    final lines = srcLines.map((l) => l.copy()).toList();
    if (num != null) {
      final target = unitAcc != null
          ? lines.where((l) => l.acc == unitAcc.id).firstOrNull
          : (lines.where((l) => l.acc == 'money').firstOrNull ?? lines.firstOrNull);
      if (target != null) {
        target.amt = num;
      } else if (unitAcc != null) {
        lines.add(LedgerLine(acc: unitAcc.id, dir: unitAcc.defaultDir, amt: num));
      }
    }
    return fromSource(name, lines, srcTags, srcIcon, srcTab, srcPlace);
  }

  if (num == null) {
    return QuickResult(title: name, lines: const [], tags: tags, place: place, needsEditor: true);
  }

  final acc = unitAcc ?? _accountByName(name, accounts) ?? accById('money') ?? (accounts.isEmpty ? null : accounts.first);
  if (acc == null) return null;
  var dir = acc.defaultDir;
  if (acc.id == 'money') dir = _incomeWords.hasMatch(name) ? 1 : -1;
  return QuickResult(
    title: name,
    lines: [LedgerLine(acc: acc.id, dir: dir, amt: num, cat: tags.isNotEmpty ? tags.first : '')],
    tags: tags,
    tab: acc.id == 'money' ? (dir > 0 ? 'in' : 'out') : null,
    place: place,
  );
}
