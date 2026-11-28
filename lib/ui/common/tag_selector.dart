import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import 'widgets.dart';

/// 依使用次數與新近程度排名的標籤（只看 [tabId] 分頁的紀錄）。
/// 分數 = Σ 1 / (1 + 距今天數 / 30)：最近常用的排前面，很久以前用過的慢慢往後。
List<String> rankedTags(LedgerStore store, String tabId, {int limit = 12}) {
  final now = DateTime.now();
  final score = <String, double>{};
  for (final m in store.data.months.values) {
    for (final e in m.events) {
      if (tabOfEvent(e).id != tabId) continue;
      final w = 1 / (1 + now.difference(e.time).inDays.abs() / 30);
      for (final t in e.effectiveTags) {
        score[t] = (score[t] ?? 0) + w;
      }
    }
  }
  final out = score.keys.toList()..sort((a, b) => score[b]!.compareTo(score[a]!));
  return out.take(limit).toList();
}

/// 搜尋標籤（所有分頁）：完全相同 → 開頭相符 → 包含；也比對大類名稱（打「交通」找得到捷運、公車）。
List<TagDef> searchTags(LedgerStore store, String query, {int limit = 12}) {
  final k = query.trim().toLowerCase();
  if (k.isEmpty) return const [];
  final seen = <String>{};
  final hits = <(int, TagDef)>[];
  for (final list in store.settings.tags.values) {
    for (final t in list) {
      if (!seen.add(t.name)) continue;
      final n = t.name.toLowerCase();
      final rank = n == k
          ? 0
          : n.startsWith(k)
              ? 1
              : n.contains(k)
                  ? 2
                  : (t.group.isNotEmpty && tagGroupName(t.group).toLowerCase().contains(k))
                      ? 3
                      : -1;
      if (rank >= 0) hits.add((rank, t));
    }
  }
  hits.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.name.length.compareTo(b.$2.name.length));
  return [for (final h in hits.take(limit)) h.$2];
}

/// 標籤選擇器：記一筆的標籤面板與編輯紀錄共用。
///
/// 由上而下：已選（可 × 取消）→ 性質 → 搜尋（逐字建議，可直接新增）→ 常用（依使用次數與新近程度）
/// → 「全部標籤」（預設收合，展開後各大類也可再收合）。標籤多的時候畫面只會看到常用的那一排。
class TagSelector extends StatefulWidget {
  const TagSelector({
    super.key,
    required this.tabId,
    required this.selected,
    required this.onToggle,
    this.need,
    this.onNeed,
    this.color,
    this.expand = false,
    this.onManage,
  });

  /// 用哪個分頁的標籤與常用排名。
  final String tabId;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  /// 性質；[onNeed] 為 null 時不顯示性質（例如收入）。
  final Need? need;
  final ValueChanged<Need?>? onNeed;
  final Color? color;

  /// true：放在固定高度的面板裡，內容自己捲動；false：跟著外層頁面捲動（編輯紀錄）。
  final bool expand;

  /// 「管理標籤」的動作（開啟設定的標籤頁）；null 時不顯示。
  final VoidCallback? onManage;

  @override
  State<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<TagSelector> {
  final searchCtl = TextEditingController();
  bool showAll = false;
  final openGroups = <String>{};

  List<String> _ranked = const [];
  (int, String)? _rankedFor;

  @override
  void dispose() {
    searchCtl.dispose();
    super.dispose();
  }

  List<String> _rankedTags(LedgerStore store) {
    final key = (store.revision, widget.tabId);
    if (_rankedFor != key) {
      _ranked = rankedTags(store, widget.tabId);
      _rankedFor = key;
    }
    return _ranked;
  }

  void _pick(String name) {
    if (!widget.selected.contains(name)) widget.onToggle(name);
    setState(searchCtl.clear);
  }

  void _addFromSearch(LedgerStore store, String q) {
    final t = TagDef.parse(q);
    if (t == null) return;
    store.addTag(widget.tabId, t);
    _pick(t.name);
  }

  Widget _chip(Palette p, LedgerStore store, String name, {bool dense = false}) {
    final on = widget.selected.contains(name);
    final color = widget.color ?? p.accent;
    return Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 6),
      child: FilterChip(
        label: Text('${store.tagIcon(name) ?? '#'} $name', style: TextStyle(fontSize: dense ? 13 : 14)),
        selected: on,
        showCheckmark: false,
        selectedColor: color.withValues(alpha: .18),
        side: BorderSide(color: on ? color : p.line),
        visualDensity: VisualDensity.compact,
        onSelected: (_) => widget.onToggle(name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final color = widget.color ?? p.accent;
    final query = searchCtl.text.trim();
    final searching = query.isNotEmpty;
    final suggestions = searching ? searchTags(store, query) : const <TagDef>[];
    final exact = suggestions.any((t) => t.name == (TagDef.parse(query)?.name ?? query));

    var common = _rankedTags(store).where((t) => !widget.selected.contains(t)).toList();
    if (common.length < 8) {
      // 紀錄還不多：用這個分頁的標籤補滿
      for (final t in store.tagsOf(widget.tabId)) {
        if (common.length >= 10) break;
        if (!common.contains(t.name) && !widget.selected.contains(t.name)) common.add(t.name);
      }
    }
    common = common.take(10).toList();

    final children = <Widget>[
      // 已選
      if (widget.selected.isNotEmpty || widget.need != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Padding(padding: const EdgeInsets.only(right: 8, bottom: 6), child: MuteText(tr.selectedLabel, size: 12)),
            if (widget.need != null && widget.onNeed != null)
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: InputChip(
                  label: Text('${widget.need!.icon} ${widget.need!.label}', style: const TextStyle(fontSize: 13)),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: color.withValues(alpha: .12),
                  side: BorderSide.none,
                  onDeleted: () => widget.onNeed!(null),
                ),
              ),
            for (final t in widget.selected)
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: InputChip(
                  label: Text('${store.tagIcon(t) ?? '#'} $t', style: const TextStyle(fontSize: 13)),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: color.withValues(alpha: .12),
                  side: BorderSide.none,
                  onDeleted: () => widget.onToggle(t),
                ),
              ),
          ]),
        ),
      // 性質：單選，再點一次取消
      if (widget.onNeed != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Wrap(children: [
            for (final n in Need.values)
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: ChoiceChip(
                  label: Text('${n.icon} ${n.label}', style: const TextStyle(fontSize: 13)),
                  selected: widget.need == n,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selectedColor: color.withValues(alpha: .18),
                  onSelected: (v) => widget.onNeed!(v ? n : null),
                ),
              ),
          ]),
        ),
      // 搜尋：每打一個字就更新建議
      TextField(
        controller: searchCtl,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.done,
        onSubmitted: (v) {
          if (v.trim().isEmpty) return;
          final r = searchTags(store, v);
          if (r.isNotEmpty && r.first.name.toLowerCase() == v.trim().toLowerCase()) {
            _pick(r.first.name);
          } else if (r.length == 1) {
            _pick(r.first.name);
          } else {
            _addFromSearch(store, v);
          }
        },
        decoration: InputDecoration(
          hintText: tr.searchOrAddTag,
          isDense: true,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(searchCtl.clear)),
        ),
      ),
      const SizedBox(height: 8),
      if (searching) ...[
        Wrap(children: [
          for (final t in suggestions) _chip(p, store, t.name),
          if (!exact)
            Padding(
              padding: const EdgeInsets.only(right: 6, bottom: 6),
              child: ActionChip(
                avatar: Icon(Icons.add, size: 16, color: p.accentDeep),
                label: Text(tr.addTagNamed(query), style: TextStyle(fontSize: 14, color: p.accentDeep)),
                visualDensity: VisualDensity.compact,
                onPressed: () => _addFromSearch(store, query),
              ),
            ),
        ]),
      ] else ...[
        if (common.isNotEmpty) ...[
          MuteText(tr.commonTags, size: 12),
          const SizedBox(height: 6),
          Wrap(children: [for (final t in common) _chip(p, store, t)]),
        ],
        // 全部標籤：預設收合
        InkWell(
          onTap: () => setState(() => showAll = !showAll),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(showAll ? Icons.expand_less : Icons.expand_more, size: 20, color: p.mute),
              const SizedBox(width: 4),
              Text(tr.allTags, style: TextStyle(fontSize: 14, color: p.mute)),
              const Spacer(),
              if (widget.onManage != null)
                TextButton(onPressed: widget.onManage, child: Text(tr.manageTags, style: const TextStyle(fontSize: 13))),
            ]),
          ),
        ),
        if (showAll)
          for (final (g, list) in groupTags(store.tagsOf(widget.tabId).toList())) ...[
            InkWell(
              onTap: () => setState(() => openGroups.contains(g) ? openGroups.remove(g) : openGroups.add(g)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(openGroups.contains(g) ? Icons.arrow_drop_down : Icons.arrow_right, size: 20, color: p.mute),
                  Text(g.isEmpty ? tr.other : tagGroupName(g), style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 6),
                  MuteText('${list.length}', size: 12),
                  // 收合時也看得出這一類有幾個已選
                  if (list.any((t) => widget.selected.contains(t.name))) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.check_circle, size: 14, color: color),
                  ],
                ]),
              ),
            ),
            if (openGroups.contains(g))
              Padding(
                padding: const EdgeInsets.only(left: 20, bottom: 4),
                child: Wrap(children: [for (final t in list) _chip(p, store, t.name, dense: true)]),
              ),
          ],
      ],
    ];

    if (!widget.expand) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children);
    }
    return ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), children: children);
  }
}
