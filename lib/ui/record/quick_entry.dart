import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../logic/quick_parser.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// 解析一句話；「#必要」「#非必要」「#可降低」當作性質，不當標籤。
/// 回傳 null 表示看不懂；needsEditor 為 true 時沒有事件，要開進階編輯。
({QuickResult r, LedgerEvent? event})? buildQuickEvent(LedgerStore store, String text, {DateTime? at}) {
  final r = parseQuick(text, settings: store.settings, recentByTitle: store.recentByTitle);
  if (r == null) return null;
  if (r.needsEditor) return (r: r, event: null);
  Need? need;
  final tags = <String>[];
  for (final t in r.tags) {
    final n = Need.fromId(t);
    if (n != null) {
      need = n;
    } else {
      tags.add(t);
    }
  }
  // 常用地點的預設標籤（例如 @全家 → 便利商店）
  final place = r.place == null ? null : store.settings.placeNamed(r.place!);
  for (final t in place?.tags ?? const <String>[]) {
    if (!tags.contains(t)) tags.add(t);
  }
  return (
    r: r,
    event: LedgerEvent(
      id: newId(),
      time: at ?? DateTime.now(),
      need: need,
      title: r.title,
      icon: r.icon ?? (tags.isEmpty ? null : store.tagIcon(tags.first)),
      tab: r.tab,
      tags: tags.isEmpty ? null : tags,
      place: r.place,
      lines: r.lines,
    ),
  );
}

/// 記一筆的「快速」模式：輸入一句話，即時預覽會記下什麼；打「#」時補全標籤。
class QuickEntryView extends StatefulWidget {
  const QuickEntryView({super.key, required this.controller, required this.onSubmit});
  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  State<QuickEntryView> createState() => _QuickEntryViewState();
}

class _QuickEntryViewState extends State<QuickEntryView> {
  TextEditingController get ctl => widget.controller;

  static List<String> get _examples => tr.quickExamples.split('|');

  /// 游標前正在輸入的「#…」；沒有時回傳 null。
  String? _tagQuery() => RegExp(r'#(\S*)$').firstMatch(ctl.text)?.group(1);

  /// 游標前正在輸入的「@…」（地點）；沒有時回傳 null。
  String? _placeQuery() => RegExp(r'(?:^|\s)[@＠]([^\s#]*)$').firstMatch(ctl.text)?.group(1);

  /// 標籤補全：(要填入的名稱, 顯示文字)。性質排最前，再來是開頭相符、包含的標籤。
  List<(String, String)> _tagSuggestions(LedgerStore store, String q) {
    final k = q.toLowerCase();
    bool hit(String name) => k.isEmpty || name.toLowerCase().contains(k);
    final out = <(String, String)>[
      for (final n in Need.values)
        if (hit(n.label) || hit(n.id)) (n.label, '${n.icon} ${n.label}'),
    ];
    final seen = <String>{};
    final tags = [
      for (final list in store.settings.tags.values)
        for (final t in list)
          if (seen.add(t.name) && hit(t.name)) t,
    ]..sort((a, b) =>
        (a.name.toLowerCase().startsWith(k) ? 0 : 1).compareTo(b.name.toLowerCase().startsWith(k) ? 0 : 1));
    for (final t in tags.take(12)) {
      out.add((t.name, t.icon.isEmpty ? '#${t.name}' : '${t.icon} ${t.name}'));
    }
    return out;
  }

  void _set(String text) {
    ctl.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    setState(() {});
  }

  Widget _chip(Palette p, String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 6, bottom: 6),
        child: ActionChip(
          label: Text(label, style: TextStyle(fontSize: 13, color: p.accentDeep)),
          backgroundColor: p.hero1,
          side: BorderSide.none,
          visualDensity: VisualDensity.compact,
          onPressed: onTap,
        ),
      );

  Widget _preview(Palette p, LedgerStore store) {
    final text = ctl.text.trim();
    if (text.isEmpty) return const SizedBox.shrink();
    final q = buildQuickEvent(store, text);
    final e = q?.event;
    final String body;
    if (q == null) {
      body = tr.quickPreviewNone;
    } else if (e == null) {
      body = tr.quickPreviewEditor(q.r.title);
    } else {
      final tags = [if (e.need != null) e.need!.label, ...?e.tags].map((t) => '#$t').join(' ');
      body = [e.title, lineSummary(store, e.lines), if (e.place != null) '📍${e.place}', if (tags.isNotEmpty) tags]
          .join('  ·  ');
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e?.icon ?? (q == null ? '🤔' : '📝'), style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MuteText(tr.quickPreview, size: 12),
            const SizedBox(height: 2),
            Text(body, style: const TextStyle(fontSize: 15)),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final q = _tagQuery();
    final pq = q == null ? _placeQuery() : null;
    final places = pq == null ? const <(String, bool)>[] : store.placeSuggestions(query: pq);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      MuteText(tr.quickSubtitle, size: 13),
      const SizedBox(height: 10),
      TextField(
        controller: ctl,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => widget.onSubmit(),
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: tr.quickHint,
          fillColor: p.soft,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          prefixIcon: Icon(Icons.bolt, color: p.accentDeep),
          suffixIcon: ctl.text.isEmpty
              ? null
              : IconButton(
                  tooltip: tr.quickSend,
                  onPressed: widget.onSubmit,
                  icon: Icon(Icons.arrow_upward_rounded, color: p.accentDeep),
                ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.accent, width: 1.5),
          ),
        ),
      ),
      _preview(p, store),
      const SizedBox(height: 14),
      // 正在輸入「#…」時顯示標籤補全（性質排最前）；否則顯示範例
      if (q != null) ...[
        MuteText(tr.tags, size: 12),
        const SizedBox(height: 6),
        Wrap(children: [
          for (final s in _tagSuggestions(store, q))
            _chip(p, s.$2, () => _set(ctl.text.replaceFirst(RegExp(r'#\S*$'), '#${s.$1} '))),
        ]),
      ] else if (pq != null) ...[
        MuteText(tr.placeAny, size: 12),
        const SizedBox(height: 6),
        if (places.isEmpty)
          MuteText(tr.placeHintOut, size: 13)
        else
          Wrap(children: [
            for (final (x, saved) in places)
              _chip(p, '${saved ? '⭐' : '📍'} $x', () => _set(ctl.text.replaceFirst(RegExp(r'[@＠][^\s#]*$'), '@$x '))),
          ]),
      ] else ...[
        MuteText(tr.quickTryExamples, size: 12),
        const SizedBox(height: 6),
        Wrap(children: [for (final ex in _examples) _chip(p, ex, () => _set(ex))]),
      ],
    ]);
  }
}
