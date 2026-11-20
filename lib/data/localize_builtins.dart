import '../l10n/l10n.dart';
import '../models/models.dart';
import 'defaults.dart';

/// 四種語言的字串，用來辨認「這是哪個內建名稱」。
const List<S> _allStrings = [SZhTw(), SEn(), SKo(), SJa()];

/// 內建名稱對照：任何語言的內建名稱 → [to] 語言的名稱。
class BuiltinNames {
  BuiltinNames._(this.tags, this.accounts, this.metrics, this.templates);

  /// 標籤名稱（各分頁共用一張表；同一個字在不同語言對到不同標籤時不收，避免誤換）。
  final Map<String, String> tags;

  /// 帳戶 id → (舊名稱 → 新名稱)，含流入／流出稱呼。
  final Map<String, Map<String, String>> accounts;

  /// 指標 id → (舊名稱 → 新名稱)。
  final Map<String, Map<String, String>> metrics;

  /// 範本 id → (舊名稱 → 新名稱)。
  final Map<String, Map<String, String>> templates;

  factory BuiltinNames.to(S to) {
    final target = defaultSettings(to);
    final tags = <String, String>{};
    final ambiguous = <String>{};
    void putTag(String from, String toName) {
      if (ambiguous.contains(from)) return;
      final old = tags[from];
      if (old != null && old != toName) {
        tags.remove(from);
        ambiguous.add(from);
      } else {
        tags[from] = toName;
      }
    }

    final accounts = <String, Map<String, String>>{};
    final metrics = <String, Map<String, String>>{};
    final templates = <String, Map<String, String>>{};
    for (final s in _allStrings) {
      final src = defaultSettings(s);
      target.tags.forEach((tab, list) {
        final from = src.tags[tab] ?? const <TagDef>[];
        for (var i = 0; i < list.length && i < from.length; i++) {
          putTag(from[i].name, list[i].name);
        }
      });
      for (final a in target.accounts) {
        final o = src.accounts.where((x) => x.id == a.id).firstOrNull;
        if (o == null) continue;
        final m = accounts.putIfAbsent(a.id, () => {});
        m[o.name] = a.name;
        m[o.inLabel] = a.inLabel;
        m[o.outLabel] = a.outLabel;
      }
      for (final x in target.metrics) {
        final o = src.metrics.where((y) => y.id == x.id).firstOrNull;
        if (o != null) metrics.putIfAbsent(x.id, () => {})[o.name] = x.name;
      }
      for (final x in target.templates) {
        final o = src.templates.where((y) => y.id == x.id).firstOrNull;
        if (o != null) templates.putIfAbsent(x.id, () => {})[o.name] = x.name;
      }
    }
    return BuiltinNames._(tags, accounts, metrics, templates);
  }

  String tag(String name) => tags[name] ?? name;
}

/// 把 [d] 裡的內建名稱換成 [to] 語言。只換「和某個語言的內建名稱完全相同」的，
/// 使用者自訂或改過的名稱不動；紀錄標題、單位（幣別）不換。回傳是否有變動。
bool localizeBuiltinNames(LedgerData d, S to) {
  final n = BuiltinNames.to(to);
  var changed = false;

  String tag(String name) {
    final v = n.tag(name);
    if (v != name) changed = true;
    return v;
  }

  List<String> tagList(List<String> l) {
    final out = <String>[];
    for (final t in l) {
      final v = tag(t);
      if (!out.contains(v)) out.add(v);
    }
    return out;
  }

  String byId(Map<String, Map<String, String>> m, String id, String name) {
    final v = m[id]?[name];
    if (v == null || v == name) return name;
    changed = true;
    return v;
  }

  final st = d.settings;

  // 標籤清單：換名後同一分頁重複的只留第一個
  for (final tab in List.of(st.tags.keys)) {
    final list = st.tags[tab]!;
    final seen = <String>{};
    final out = <TagDef>[];
    for (final t in list) {
      t.name = tag(t.name);
      if (seen.add(t.name)) out.add(t);
    }
    if (out.length != list.length) {
      changed = true;
      st.tags[tab] = out;
    }
  }

  for (final a in st.accounts) {
    a.name = byId(n.accounts, a.id, a.name);
    a.inLabel = byId(n.accounts, a.id, a.inLabel);
    a.outLabel = byId(n.accounts, a.id, a.outLabel);
  }
  for (final m in st.metrics) {
    m.name = byId(n.metrics, m.id, m.name);
  }
  for (final t in st.templates) {
    t.name = byId(n.templates, t.id, t.name);
    t.tags = tagList(t.tags);
    for (final l in t.lines) {
      l.cat = tag(l.cat);
    }
  }
  for (final def in st.recordDefaults.values) {
    def.tags = tagList(def.tags);
  }

  for (final book in d.months.values) {
    for (final e in book.events) {
      if (e.tags != null) e.tags = tagList(e.tags!);
      for (final l in e.lines) {
        l.cat = tag(l.cat);
      }
    }
  }
  return changed;
}
