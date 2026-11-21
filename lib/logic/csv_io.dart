/// PineCone CSV 格式的匯出／匯入，以及其他記帳 App（隨手記、CWMoney 等）CSV 的通用匯入。
library;

import '../models/models.dart';
import 'csv.dart';
import '../l10n/l10n.dart';

// ---------------------------------------------------------------------------
// PineCone 原生格式：一列一筆分錄，同一事件的分錄共用「事件ID」
// ---------------------------------------------------------------------------

const nativeHeader = ['類型', '事件ID', '日期', '時間', '標題', '分頁', '標籤', '性質', '圖片', '帳戶ID', '帳戶', '方向', '數量', '單位', '分類', '地點'];

String _p2(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${d.year}-${_p2(d.month)}-${_p2(d.day)}';
String _time(DateTime d) => '${_p2(d.hour)}:${_p2(d.minute)}';
String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

/// 匯出全部紀錄與快照（不含設定；完整備份請用 JSON）。
String exportNativeCsv(LedgerData data) {
  final accById = {for (final a in data.settings.accounts) a.id: a};
  final metById = {for (final m in data.settings.metrics) m.id: m};
  final events = [for (final m in data.months.values) ...m.events]..sort((a, b) => a.time.compareTo(b.time));
  final snaps = [for (final m in data.months.values) ...m.snaps]..sort((a, b) => a.time.compareTo(b.time));
  final rows = <List<Object?>>[nativeHeader];
  for (final e in events) {
    for (final l in e.lines) {
      final a = accById[l.acc];
      rows.add([
        '紀錄', e.id, _date(e.time), _time(e.time), e.title, e.tab ?? '', e.effectiveTags.join('|'),
        e.need?.zh ?? '', e.photos.join('|'), l.acc, a?.name ?? l.acc, l.dir > 0 ? '流入' : '流出',
        _num(l.amt), a?.unit ?? '', l.cat, e.place ?? '',
      ]);
    }
  }
  for (final s in snaps) {
    final m = metById[s.metric];
    rows.add(['快照', s.id, _date(s.time), _time(s.time), m?.name ?? s.metric, '', '', '', '', s.metric, m?.name ?? s.metric, '', _num(s.value), m?.unit ?? '', '', '']);
  }
  return encodeCsv(rows);
}

bool isNativeCsv(List<List<String>> rows) =>
    rows.isNotEmpty && rows.first.length >= 13 && rows.first.take(4).join(',') == nativeHeader.take(4).join(',');

/// 匯入結果：要新增的事件、快照，以及資料中出現但目前不存在的帳戶與指標。
class ImportResult {
  final List<LedgerEvent> events;
  final List<Snapshot> snaps;
  final List<Account> newAccounts;
  final List<Metric> newMetrics;

  /// 略過的列數（例如轉帳、格式錯誤）與原因。
  final Map<String, int> skipped;

  const ImportResult({
    required this.events,
    this.snaps = const [],
    this.newAccounts = const [],
    this.newMetrics = const [],
    this.skipped = const {},
  });

  int get skippedCount => skipped.values.fold(0, (a, b) => a + b);
}

ImportResult importNativeCsv(List<List<String>> rows, LedgerSettings settings) {
  final h = rows.first;
  int col(String name) => h.indexOf(name);
  String at(List<String> r, String name) {
    final i = col(name);
    return i >= 0 && i < r.length ? r[i].trim() : '';
  }

  final accIds = {for (final a in settings.accounts) a.id};
  final metIds = {for (final m in settings.metrics) m.id};
  final newAccounts = <String, Account>{};
  final newMetrics = <String, Metric>{};
  final events = <String, LedgerEvent>{};
  final snaps = <Snapshot>[];
  final skipped = <String, int>{};

  for (final r in rows.skip(1)) {
    final time = parseDateTime(at(r, '日期'), at(r, '時間'));
    final amt = double.tryParse(at(r, '數量').replaceAll(',', ''));
    if (time == null || amt == null) {
      skipped[tr.skipReasonBadDateQty] = (skipped[tr.skipReasonBadDateQty] ?? 0) + 1;
      continue;
    }
    final accId = at(r, '帳戶ID').isEmpty ? at(r, '帳戶') : at(r, '帳戶ID');
    if (at(r, '類型') == '快照') {
      if (!metIds.contains(accId) && !newMetrics.containsKey(accId)) {
        newMetrics[accId] = Metric(id: accId, name: at(r, '帳戶').isEmpty ? accId : at(r, '帳戶'), unit: at(r, '單位'));
      }
      snaps.add(Snapshot(id: at(r, '事件ID').isEmpty ? 'csv${snaps.length}' : at(r, '事件ID'), time: time, metric: accId, value: amt));
      continue;
    }
    if (!accIds.contains(accId) && !newAccounts.containsKey(accId)) {
      newAccounts[accId] = Account(id: accId, name: at(r, '帳戶').isEmpty ? accId : at(r, '帳戶'), unit: at(r, '單位'), icon: '⭐');
    }
    final dirText = at(r, '方向');
    final dir = (dirText == '流出' || dirText == '-' || dirText == '支出') ? -1 : 1;
    final id = at(r, '事件ID').isEmpty ? '${time.millisecondsSinceEpoch}-${at(r, '標題')}' : at(r, '事件ID');
    final e = events.putIfAbsent(
      id,
      () => LedgerEvent(
        id: id,
        time: time,
        title: at(r, '標題').isEmpty ? tr.untitled : at(r, '標題'),
        tab: at(r, '分頁').isEmpty ? null : at(r, '分頁'),
        tags: _splitList(at(r, '標籤')),
        need: Need.fromId(at(r, '性質')),
        photos: _splitList(at(r, '圖片')),
        place: at(r, '地點'),
        lines: [],
      ),
    );
    e.lines.add(LedgerLine(acc: accId, dir: dir, amt: amt.abs(), cat: at(r, '分類')));
  }
  return ImportResult(
    events: events.values.toList(),
    snaps: snaps,
    newAccounts: newAccounts.values.toList(),
    newMetrics: newMetrics.values.toList(),
    skipped: skipped,
  );
}

List<String> _splitList(String s) => s.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

// ---------------------------------------------------------------------------
// 日期解析：2026-11-03、2026/11/3、2026.11.03、2026年11月3日，可帶 23:45 或 23:45:12
// ---------------------------------------------------------------------------

DateTime? parseDateTime(String date, [String time = '']) {
  final s = '${date.trim()} ${time.trim()}'.trim();
  // 注意：日與時間之間的空白要放在可選的時間群組內，否則 \s* 會先吃掉空白、時間就被略過
  final m = RegExp(r'(\d{4})\s*[-/.年]\s*(\d{1,2})\s*[-/.月]\s*(\d{1,2})日?(?:\s*T?\s*(\d{1,2}):(\d{2})(?::(\d{2}))?)?').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m.group(1)!), mo = int.parse(m.group(2)!), d = int.parse(m.group(3)!);
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  final hh = int.tryParse(m.group(4) ?? '') ?? 12, mm = int.tryParse(m.group(5) ?? '') ?? 0;
  return DateTime(y, mo, d, hh, mm);
}

// ---------------------------------------------------------------------------
// 通用匯入：欄位對應
// ---------------------------------------------------------------------------

/// 可對應的欄位。
enum ImportField {
  date('日期', true),
  time('時間', false),
  type('收支類型', false),
  amount('金額', true),
  category('分類', false),
  subcategory('子分類', false),
  note('備註／名稱', false),
  project('項目（必要／非必要／可降低）', false),
  merchant('商家', false),
  account('付款帳戶', false);

  const ImportField(this.zh, this.required);

  /// 繁中名稱（固定）。
  final String zh;
  final bool required;

  /// 介面顯示名稱（依目前語言）。
  String get label => switch (this) {
        ImportField.date => tr.fieldDate,
        ImportField.time => tr.fieldTime,
        ImportField.type => tr.fieldType,
        ImportField.amount => tr.fieldAmount,
        ImportField.category => tr.fieldCategory,
        ImportField.subcategory => tr.fieldSubcategory,
        ImportField.note => tr.fieldNote,
        ImportField.project => tr.fieldProject,
        ImportField.merchant => tr.fieldMerchant,
        ImportField.account => tr.fieldAccount,
      };
}

/// 每個欄位對應到哪一欄（欄索引），未對應為 null。
typedef ColumnMapping = Map<ImportField, int?>;

/// 欄名關鍵字（繁簡中文與英文）。愈前面的愈優先。
const _keywords = <ImportField, List<String>>{
  ImportField.date: ['日期', '時間日期', '交易日期', '记账日期', 'date', '날짜', '日付'],
  ImportField.time: ['時間', '时间', 'time', '시간', '時刻'],
  ImportField.type: ['交易類型', '交易类型', '收支', '類型', '类型', 'type', '유형', '種類'],
  ImportField.amount: ['金額', '金额', '數額', 'amount', '價格', 'price', '금액'],
  ImportField.category: ['分類', '分类', '大類', '一级分类', 'category', '분류', 'カテゴリ'],
  ImportField.subcategory: ['子分類', '子分类', '小類', '二级分类', 'subcategory'],
  ImportField.note: ['備註', '备注', '說明', '名稱', '品名', '內容', 'note', 'memo', 'description', '메모', 'メモ'],
  ImportField.project: ['項目', '项目', 'project'],
  ImportField.merchant: ['商家', '店家', '地點', '來源', '商户', '地点', 'merchant', 'payee', 'place', 'location', 'store', '가게', '장소', '店舗', '場所', '支払先'],
  ImportField.account: ['帳戶', '账户', '付款方式', 'account'],
};

/// 依表頭自動猜測欄位對應。
ColumnMapping autoDetectMapping(List<String> header) {
  final norm = [for (final h in header) h.trim().toLowerCase()];
  final used = <int>{};
  final map = <ImportField, int?>{for (final f in ImportField.values) f: null};

  int? find(String kw) {
    for (var j = 0; j < norm.length; j++) {
      if (!used.contains(j) && norm[j] == kw) return j; // 完全相符優先
    }
    for (var j = 0; j < norm.length; j++) {
      if (!used.contains(j) && norm[j].contains(kw)) return j;
    }
    return null;
  }

  // 子分類先於分類、帳戶先於備註，避免「分類」「名稱」這類短關鍵字搶錯欄
  const order = [
    ImportField.subcategory,
    ImportField.date,
    ImportField.time,
    ImportField.type,
    ImportField.amount,
    ImportField.category,
    ImportField.account,
    ImportField.project,
    ImportField.merchant,
    ImportField.note,
  ];
  for (final f in order) {
    for (final kw in _keywords[f]!) {
      final i = find(kw);
      if (i != null) {
        map[f] = i;
        used.add(i);
        break;
      }
    }
  }
  // 「時間」欄若和日期是同一欄（例如「日期時間」）就不用
  if (map[ImportField.time] != null && map[ImportField.time] == map[ImportField.date]) map[ImportField.time] = null;
  return map;
}

class GenericImportOptions {
  /// 略過轉帳類型的列。
  final bool skipTransfers;

  /// 分類、子分類也加入為標籤。
  final bool categoriesAsTags;
  const GenericImportOptions({this.skipTransfers = true, this.categoriesAsTags = true});
}

final _incomeWords = RegExp(r'收入|收|入帳|income|credit|수입|入金|収入', caseSensitive: false);
final _expenseWords = RegExp(r'支出|支|花費|expense|debit|지출|出金', caseSensitive: false);
final _transferWords = RegExp(r'轉帳|转账|轉賬|transfer|借|還款|还款|余额|餘額|이체|振替|残高', caseSensitive: false);

/// 依欄位對應把其他 App 的 CSV 轉成事件（都記到「金錢」帳戶）。
ImportResult importGenericCsv(
  List<List<String>> rows,
  ColumnMapping mapping, {
  GenericImportOptions options = const GenericImportOptions(),
  String moneyAccountId = 'money',
}) {
  String at(List<String> r, ImportField f) {
    final i = mapping[f];
    return i != null && i < r.length ? r[i].trim() : '';
  }

  final events = <LedgerEvent>[];
  final skipped = <String, int>{};
  void skip(String why) => skipped[why] = (skipped[why] ?? 0) + 1;

  var n = 0;
  for (final r in rows.skip(1)) {
    n++;
    final type = at(r, ImportField.type);
    if (options.skipTransfers && type.isNotEmpty && _transferWords.hasMatch(type)) {
      skip(tr.skipReasonTransfer);
      continue;
    }
    final time = parseDateTime(at(r, ImportField.date), at(r, ImportField.time));
    final rawAmt = at(r, ImportField.amount).replaceAll(RegExp(r'[,\s¥￥$元NT원₩円]'), '');
    final amt = double.tryParse(rawAmt);
    if (time == null || amt == null || amt == 0) {
      skip(tr.skipReasonBadDateAmount);
      continue;
    }
    // 方向：類型欄優先；沒有類型欄時，負數為支出、正數為收入
    int dir;
    if (type.isNotEmpty && _incomeWords.hasMatch(type) && !_expenseWords.hasMatch(type)) {
      dir = 1;
    } else if (type.isNotEmpty && _expenseWords.hasMatch(type)) {
      dir = -1;
    } else {
      dir = amt < 0 ? -1 : (mapping[ImportField.type] == null ? 1 : -1);
    }
    final cat = at(r, ImportField.category), sub = at(r, ImportField.subcategory);
    final tags = <String>[
      if (options.categoriesAsTags && cat.isNotEmpty) cat,
      if (options.categoriesAsTags && sub.isNotEmpty && sub != cat) sub,
    ];
    final note = at(r, ImportField.note), merchant = at(r, ImportField.merchant);
    final title = note.isNotEmpty ? note : (sub.isNotEmpty ? sub : (cat.isNotEmpty ? cat : (merchant.isNotEmpty ? merchant : tr.importedTitle)));
    events.add(LedgerEvent(
      id: 'imp${time.millisecondsSinceEpoch}-$n',
      time: time,
      title: title,
      tab: dir > 0 ? 'in' : 'out',
      tags: tags.isEmpty ? null : tags,
      need: Need.fromId(at(r, ImportField.project)),
      place: merchant,
      lines: [LedgerLine(acc: moneyAccountId, dir: dir, amt: amt.abs(), cat: tags.isEmpty ? '' : tags.first)],
    ));
  }
  return ImportResult(events: events, skipped: skipped);
}

/// 判斷兩筆事件是否可能重複（同一分鐘、同標題、同主分錄）。
/// 轉換工具產生的事件 ID 前綴（tool/kbf2csv.py 用 ssj-<交易編號>）。
const importIdPrefixes = ['ssj-'];

String? _sourcePrefix(String id) {
  for (final p in importIdPrefixes) {
    if (id.startsWith(p)) return p;
  }
  return null;
}

bool looksDuplicate(LedgerEvent a, LedgerEvent b) {
  if (a.id == b.id) return true;
  // 從其他 App 備份轉來、帶原始編號的紀錄（例如隨手記 ssj-）：編號不同就是不同筆，
  // 例如同一分鐘連續搭兩次車
  if (_sourcePrefix(a.id) != null && _sourcePrefix(a.id) == _sourcePrefix(b.id)) return false;
  if (a.title != b.title) return false;
  if (a.time.difference(b.time).inMinutes.abs() > 0) return false;
  final x = a.mainLine, y = b.mainLine;
  if (x == null || y == null) return false;
  return x.acc == y.acc && x.dir == y.dir && (x.amt - y.amt).abs() < 0.001;
}
