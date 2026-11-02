import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../logic/ledger_math.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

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
        if (store.account('money') != null) _TagRanking(events: store.eventsIn(monthSpan(today))),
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

class _TagRanking extends StatelessWidget {
  const _TagRanking({required this.events});
  final List<LedgerEvent> events;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final byTag = moneyOutByTag(events);
    final total = sumAccount('money', events).outflow;
    final list = byTag.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final mx = list.isEmpty ? 1.0 : list.first.value;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('本月支出標籤', style: TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          MuteText('合計 ${fmt(total)} 元'),
        ]),
        const SizedBox(height: 6),
        if (list.isEmpty)
          const Padding(padding: EdgeInsets.all(14), child: Center(child: MuteText('本月還沒有支出', size: 13)))
        else ...[
          for (final e in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                SizedBox(
                  width: 82,
                  child: Text('${store.tagIcon(e.key) ?? '#'} ${e.key}',
                      style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.value / mx,
                      minHeight: 8,
                      backgroundColor: p.soft,
                      valueColor: AlwaysStoppedAnimation(p.accent),
                    ),
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: Text('${fmt(e.value)} · ${total > 0 ? (e.value / total * 100).round() : 0}%',
                      textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
                ),
              ]),
            ),
          const MuteText('一筆支出有多個標籤時，會分別計入每個標籤。'),
        ],
      ]),
    );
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
