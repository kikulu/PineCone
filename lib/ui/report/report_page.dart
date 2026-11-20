import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../logic/insights.dart';
import '../../logic/ledger_math.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../settings/settings_page.dart';
import 'charts.dart';
import '../../l10n/l10n.dart';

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

    final prefs = UiPrefsScope.of(context);
    final accChart = prefs.reportChart('accounts');
    final metricChart = prefs.reportChart('metrics');

    Widget daysChips() => Row(children: [
          for (final n in const [7, 30])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(tr.lastDays(n)),
                selected: days == n,
                onSelected: (_) => setState(() => days = n),
                selectedColor: p.accent,
                labelStyle: TextStyle(color: days == n ? p.onAccent : p.ink),
                showCheckmark: false,
              ),
            ),
        ]);

    List<Widget> accountCards() => [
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
                      Expanded(
                        child: Text('${a.icon} ${_label(a)}',
                            overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      MuteText(tr.totalAndDaily(fmt(total), fmt(total / days), a.unit)),
                    ]),
                    const SizedBox(height: 6),
                    if (accChart == 'line')
                      LineChartView(points: [for (var i = 0; i < vals.length; i++) (i, vals[i])], days: dayList)
                    else ...[
                      BarChart(values: vals, labels: labels, goal: goal, kind: a.goal.kind),
                      MuteText(
                          a.goal.period == Period.day ? tr.dashedDailyGoal(fmt(goal)) : tr.dashedBudgetDaily(fmt(goal))),
                    ],
                  ]),
                );
              }),
            ),
        ];

    List<Widget> metricCards() => [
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
                      if (pts.isNotEmpty) MuteText(tr.latestValue(fmt(pts.last.$2), m.unit)),
                    ]),
                    if (metricChart == 'bar' && pts.isNotEmpty)
                      BarChart(
                        values: [
                          for (var i = 0; i < dayList.length; i++) pts.where((x) => x.$1 == i).firstOrNull?.$2 ?? 0,
                        ],
                        labels: labels,
                      )
                    else
                      LineChartView(points: pts, days: dayList),
                  ]),
                );
              }),
            ),
        ];

    // 依設定的順序排列區塊；近 7／30 天的切換放在第一個需要它的區塊前
    final children = <Widget>[];
    var chipsShown = false;
    for (final id in prefs.visibleReport) {
      if (id != 'pie' && !chipsShown) {
        children
          ..add(const SizedBox(height: 14))
          ..add(daysChips());
        chipsShown = true;
      }
      switch (id) {
        case 'pie':
          children
            ..add(const SizedBox(height: 10))
            ..add(_PieCard(events: store.eventsIn(monthSpan(today)), chart: prefs.reportChart('pie')));
        case 'cross':
          if (store.account('exercise') != null) {
            children
              ..add(const SizedBox(height: 10))
              ..add(_CrossAnalysis(dayList: dayList, byDay: byDay));
          }
        case 'graph':
          children
            ..add(const SizedBox(height: 12))
            ..add(_GraphCard(events: [for (final d in dayList) ...byDay[dayKey(d)]!], days: days));
        case 'accounts':
          children.addAll(accountCards());
        case 'metrics':
          children.addAll(metricCards());
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        Row(children: [
          Text(tr.reportTitle, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          const Spacer(),
          IconButton(
            tooltip: tr.reportLayout,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportLayoutPage())),
            icon: Icon(Icons.tune, color: p.accentDeep),
          ),
        ]),
        ...children,
        if (prefs.visibleReport.isEmpty)
          Padding(padding: const EdgeInsets.all(32), child: Center(child: MuteText(tr.noReportSections, size: 13))),
      ],
    );
  }

  /// 「熱量攝取」；用語與名稱相同或為「—」時只顯示名稱。
  static String _label(Account a) {
    final l = a.measureLabel();
    return (l.isEmpty || l == a.name || l == '—') ? a.name : joinWords(a.name, l);
  }
}

/// 本月圓餅圖：可切換「支出／熱量攝取／運動時間」，依標籤分組。
class _PieCard extends StatefulWidget {
  const _PieCard({required this.events, this.chart = 'donut'});
  final List<LedgerEvent> events;

  /// donut：環狀圓餅圖；rank：排行條。
  final String chart;
  @override
  State<_PieCard> createState() => _PieCardState();
}

class _PieCardState extends State<_PieCard> {
  static const _modes = [('money', -1), ('need', -1), ('place', -1), ('kcal', 1), ('exercise', 1)];

  static String _modeLabel(String id) => switch (id) {
        'money' => tr.pieExpense,
        'need' => tr.pieNeed,
        'place' => tr.piePlace,
        'kcal' => tr.pieKcal,
        _ => tr.pieExercise,
      };
  int mode = 0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    String accOf(String id) => (id == 'need' || id == 'place') ? 'money' : id;
    final modes = _modes.where((m) => store.account(accOf(m.$1)) != null).toList();
    if (modes.isEmpty) return const SizedBox.shrink();
    final m = modes[mode.clamp(0, modes.length - 1)];
    final isNeed = m.$1 == 'need', isPlace = m.$1 == 'place';
    final acc = store.account(accOf(m.$1))!;
    final slices = topSlices(isNeed
        ? sumByNeed(widget.events)
        : isPlace
            ? sumByPlace(widget.events)
            : sumByTag(widget.events, m.$1, m.$2));
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isNeed ? tr.monthByNeed : isPlace ? tr.monthByPlace : tr.monthByTag,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (i, x) in modes.indexed)
            GestureDetector(
              onTap: () => setState(() => mode = i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: x == m ? p.accent : p.soft, borderRadius: BorderRadius.circular(99)),
                child: Text(_modeLabel(x.$1), style: TextStyle(fontSize: 12, color: x == m ? p.onAccent : p.ink)),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        if (slices.isEmpty)
          Padding(padding: const EdgeInsets.all(18), child: Center(child: MuteText(tr.noDataThisMonth, size: 13)))
        else if (widget.chart == 'rank')
          RankBars(key: ValueKey(m.$1), slices: slices, unit: acc.unit)
        else
          DonutChart(key: ValueKey(m.$1), slices: slices, unit: acc.unit, centerLabel: tr.thisMonthOf(_modeLabel(m.$1))),
        const SizedBox(height: 8),
        MuteText(isNeed ? tr.pieNeedNote : isPlace ? tr.piePlaceNote : tr.pieTagNote),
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
          Text(tr.relationGraph, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          MuteText(tr.lastDays(widget.days)),
        ]),
        const SizedBox(height: 2),
        MuteText(tr.graphNote),
        const SizedBox(height: 6),
        if (g.isEmpty || g.edges.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Center(child: MuteText(tr.graphEmpty, size: 13)))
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
      Text(tr.nodeCount('${n.icon.isEmpty ? '#' : n.icon} ${n.label}', n.count), style: const TextStyle(fontWeight: FontWeight.w600)),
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
      Text(tr.nodeCount('${n.icon} ${n.label}', n.count), style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(
        tags.isEmpty
            ? tr.noTagTogether
            : tr.mostWith(tags.map((e) => '#${g.node(g.other(e, n.id))?.label} ${tr.timesCount(e.weight)}').join(tr.listSep)),
        style: const TextStyle(fontSize: 13),
      ),
    ]);
  }
}

class _CrossAnalysis extends StatelessWidget {
  const _CrossAnalysis({required this.dayList, required this.byDay});

  static String _rowLabel(Account a, bool inflow) {
    final l = inflow ? a.inLabel : a.outLabel;
    return '${a.icon} ${l == a.name || l == '—' ? a.name : joinWords(a.name, l)}';
  }
  final List<DateTime> dayList;
  final Map<String, List<LedgerEvent>> byDay;

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    List<LedgerEvent> ev(DateTime d) => byDay[dayKey(d)]!;
    final exDays = dayList.where((d) {
      final f = sumAccount('exercise', ev(d));
      return f.inflow + f.outflow > 0;
    }).toList();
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
        Text(tr.exerciseVsNot, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Table(columnWidths: const {0: FlexColumnWidth(1.4)}, children: [
          row([tr.dailyAverage, tr.exerciseDays(exDays.length), tr.noExerciseDays(noDays.length)], head: true),
          for (final r in rows) row([_rowLabel(store.account(r.$1)!, r.$2), avg(exDays, r.$1, r.$2), avg(noDays, r.$1, r.$2)]),
        ]),
        const SizedBox(height: 6),
        MuteText(tr.crossAccountNote),
      ]),
    );
  }
}
