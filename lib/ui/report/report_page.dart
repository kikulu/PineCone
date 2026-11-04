import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../logic/insights.dart';
import '../../logic/ledger_math.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'charts.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  int days = 7;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final today = dateOnly(DateTime.now());
    final dayList = [for (var i = days - 1; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
    final byDay = {for (final d in dayList) dayKey(d): store.eventsIn(daySpan(d))};
    final labels = dayList.map(md).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        const Text('報表', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        _PieCard(events: store.eventsIn(monthSpan(today))),
        const SizedBox(height: 14),
        Row(children: [
          for (final n in const [7, 30])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text('近 $n 天'),
                selected: days == n,
                onSelected: (_) => setState(() => days = n),
                selectedColor: p.accent,
                labelStyle: TextStyle(color: days == n ? Colors.white : p.ink),
                showCheckmark: false,
              ),
            ),
        ]),
        const SizedBox(height: 10),
        if (store.account('exercise') != null) _CrossAnalysis(dayList: dayList, byDay: byDay),
        const SizedBox(height: 12),
        _GraphCard(events: [for (final d in dayList) ...byDay[dayKey(d)]!], days: days),
        for (final a in store.accounts)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Builder(builder: (_) {
              final vals = [for (final d in dayList) sumAccount(a.id, byDay[dayKey(d)]!).measure(a.goal.measure)];
              final goal = a.goal.period == Period.day ? a.goal.value : a.goal.value / 30;
              final total = vals.fold<double>(0, (s, v) => s + v);
              return AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('${a.icon} ${_label(a)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    MuteText('合計 ${fmt(total)} · 日均 ${fmt(total / days)} ${a.unit}'),
                  ]),
                  const SizedBox(height: 6),
                  BarChart(values: vals, labels: labels, goal: goal, kind: a.goal.kind),
                  MuteText('虛線：${a.goal.period == Period.day ? '每日目標' : '月預算換算日均'} ${fmt(goal)}'),
                ]),
              );
            }),
          ),
        for (final m in store.settings.metrics)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Builder(builder: (_) {
              final pts = <(int, double)>[];
              for (var i = 0; i < dayList.length; i++) {
                final s = store.snapshotOn(m.id, dayList[i]);
                if (s != null) pts.add((i, s.value));
              }
              return AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    if (pts.isNotEmpty) MuteText('最新 ${fmt(pts.last.$2)} ${m.unit}'),
                  ]),
                  LineChartView(points: pts, days: dayList),
                ]),
              );
            }),
          ),
      ],
    );
  }

  /// 「熱量攝取」；用語與名稱相同或為「—」時只顯示名稱。
  static String _label(Account a) {
    final l = a.measureLabel();
    return (l.isEmpty || l == a.name || l == '—') ? a.name : '${a.name}$l';
  }
}

/// 本月圓餅圖：可切換「支出／熱量攝取／運動時間」，依標籤分組。
class _PieCard extends StatefulWidget {
  const _PieCard({required this.events});
  final List<LedgerEvent> events;
  @override
  State<_PieCard> createState() => _PieCardState();
}

class _PieCardState extends State<_PieCard> {
  static const _modes = [('money', -1, '支出'), ('need', -1, '支出性質'), ('kcal', 1, '熱量攝取'), ('exercise', -1, '運動時間')];
  int mode = 0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final modes = _modes.where((m) => store.account(m.$1 == 'need' ? 'money' : m.$1) != null).toList();
    if (modes.isEmpty) return const SizedBox.shrink();
    final m = modes[mode.clamp(0, modes.length - 1)];
    final isNeed = m.$1 == 'need';
    final acc = store.account(isNeed ? 'money' : m.$1)!;
    final slices = topSlices(isNeed ? sumByNeed(widget.events) : sumByTag(widget.events, m.$1, m.$2));
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isNeed ? '本月支出依性質' : '本月依標籤', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (i, x) in modes.indexed)
            GestureDetector(
              onTap: () => setState(() => mode = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: x == m ? p.accent : p.soft, borderRadius: BorderRadius.circular(99)),
                child: Text(x.$3, style: TextStyle(fontSize: 12, color: x == m ? Colors.white : p.ink)),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        if (slices.isEmpty)
          const Padding(padding: EdgeInsets.all(18), child: Center(child: MuteText('本月還沒有資料', size: 13)))
        else
          DonutChart(key: ValueKey(m.$1), slices: slices, unit: acc.unit, centerLabel: '本月${m.$3}'),
        const SizedBox(height: 8),
        MuteText(isNeed ? '點切片或圖例可凸顯；「可降低」就是最容易省下來的部分。' : '點切片或圖例可凸顯；一筆有多個標籤時會分別計入，所以比例加總可能超過 100%。'),
      ]),
    );
  }
}

/// 生活關聯圖：用知識圖譜的方式呈現「哪些事情影響哪些資源、哪些情境常一起發生」。
class _GraphCard extends StatefulWidget {
  const _GraphCard({required this.events, required this.days});
  final List<LedgerEvent> events;
  final int days;
  @override
  State<_GraphCard> createState() => _GraphCardState();
}

class _GraphCardState extends State<_GraphCard> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final g = buildRelationGraph(widget.events, store.accounts, tagIcon: store.tagIcon);
    final sel = selected == null ? null : g.node(selected!);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('生活關聯圖', style: TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          MuteText('近 ${widget.days} 天'),
        ]),
        const SizedBox(height: 2),
        const MuteText('內圈是帳戶、外圈是標籤；線越粗代表越常在同一筆紀錄裡出現。點節點看關聯。'),
        const SizedBox(height: 6),
        if (g.isEmpty || g.edges.isEmpty)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: MuteText('紀錄加上標籤後，這裡會畫出關聯', size: 13)))
        else
          RelationGraphView(graph: g, selected: sel?.id, onSelect: (id) => setState(() => selected = id)),
        if (sel != null) ...[
          Divider(color: p.line),
          if (sel.kind == NodeKind.tag)
            _tagDetail(store, sel)
          else
            _accountDetail(store, g, sel),
        ],
      ]),
    );
  }

  Widget _tagDetail(LedgerStore store, GraphNode n) {
    final profile = tagProfile(widget.events, n.key);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${n.icon.isEmpty ? '#' : n.icon} ${n.label}・${n.count} 筆', style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      for (final e in profile.entries)
        if (store.account(e.key) case final a?)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '${a.icon} ${a.name}　'
              '${e.value.inflow > 0 ? '${a.inLabel} ${fmt(e.value.inflow)} ' : ''}'
              '${e.value.outflow > 0 ? '${a.outLabel} ${fmt(e.value.outflow)} ' : ''}${a.unit}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
    ]);
  }

  Widget _accountDetail(LedgerStore store, RelationGraph g, GraphNode n) {
    final tags = g.edgesOf(n.id).where((e) => g.other(e, n.id).startsWith('t:')).take(5).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${n.icon} ${n.label}・${n.count} 筆', style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(
        tags.isEmpty
            ? '還沒有和標籤一起出現'
            : '最常一起出現：${tags.map((e) => '#${g.node(g.other(e, n.id))?.label} ${e.weight} 次').join('、')}',
        style: const TextStyle(fontSize: 13),
      ),
    ]);
  }
}

class _CrossAnalysis extends StatelessWidget {
  const _CrossAnalysis({required this.dayList, required this.byDay});

  static String _rowLabel(Account a, bool inflow) {
    final l = inflow ? a.inLabel : a.outLabel;
    return '${a.icon} ${l == a.name || l == '—' ? a.name : '${a.name}$l'}';
  }
  final List<DateTime> dayList;
  final Map<String, List<LedgerEvent>> byDay;

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    List<LedgerEvent> ev(DateTime d) => byDay[dayKey(d)]!;
    final exDays = dayList.where((d) => sumAccount('exercise', ev(d)).outflow > 0).toList();
    final noDays = dayList.where((d) => !exDays.contains(d) && ev(d).isNotEmpty).toList();
    String avg(List<DateTime> ds, String id, bool inflow) {
      if (ds.isEmpty) return '—';
      final t = ds.fold<double>(0, (s, d) {
        final f = sumAccount(id, ev(d));
        return s + (inflow ? f.inflow : f.outflow);
      });
      return fmt(t / ds.length);
    }

    final rows = [('kcal', true), ('money', false), ('sleep', true), ('water', true)]
        .where((r) => store.account(r.$1) != null)
        .toList();
    TableRow row(List<String> c, {bool head = false}) => TableRow(children: [
          for (final (i, s) in c.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: head
                  ? MuteText(s, align: i == 0 ? TextAlign.left : TextAlign.right)
                  : Text(s, textAlign: i == 0 ? TextAlign.left : TextAlign.right, style: const TextStyle(fontSize: 13)),
            ),
        ]);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('運動日 vs 沒運動的日子', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Table(columnWidths: const {0: FlexColumnWidth(1.4)}, children: [
          row(['每日平均', '運動日（${exDays.length}）', '沒運動（${noDays.length}）'], head: true),
          for (final r in rows) row([_rowLabel(store.account(r.$1)!, r.$2), avg(exDays, r.$1, r.$2), avg(noDays, r.$1, r.$2)]),
        ]),
        const SizedBox(height: 6),
        const MuteText('同一筆事件同時記了多種資源，才做得到這種跨帳戶比較。'),
      ]),
    );
  }
}
