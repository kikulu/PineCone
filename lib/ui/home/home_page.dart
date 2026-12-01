import 'package:flutter/material.dart';

import '../../legal.dart';
import '../../logic/dates.dart';
import '../../logic/ledger_math.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../record/event_editor.dart';
import '../shell.dart';
import '../startup/startup_pages.dart';
import '../../l10n/l10n.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

/// 首頁「今日流水」最多顯示的筆數（最新的在前），其餘到流水頁看。
const homeTodayLimit = 3;

/// 今日生活帳戶卡片裡圓環列的高度。
const _ringsHeight = 112.0;

class _HomePageState extends State<HomePage> {
  /// 身體狀態是否展開；預設收合。放在頁面上，區塊捲出畫面再回來仍保持原狀。
  bool _metricsOpen = false;

  Widget _todayBlock(LedgerStore store, DateTime now) => Column(children: [
        SectionHeader(tr.todayRecords,
            trailing: GestureDetector(
              // 帶到本月、不套篩選，確保首頁沒列出的今天紀錄看得到
              onTap: () => NavScope.read(context).openFlow(),
              child: MuteText(tr.allRecords),
            )),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Builder(builder: (context) {
            final events = store.eventsOnDay(now).take(homeTodayLimit).toList();
            if (events.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: MuteText(tr.todayEmpty, size: 13, align: TextAlign.center),
              );
            }
            return Column(children: [
              for (final e in events) FlowTile(event: e, onTap: () => openEventEditor(context, event: e)),
            ]);
          }),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    final prefs = UiPrefsScope.of(context);
    final now = DateTime.now();
    final money = store.account('money');

    // 依「設定 › 首頁版面」的順序與顯示設定組裝區塊
    final blocks = <Widget>[];
    for (final id in prefs.visibleHome) {
      switch (id) {
        case 'hero':
          if (money != null) blocks.addAll([const SizedBox(height: 12), _Hero(money: money)]);
        case 'rings':
          blocks.add(const _Rings());
        case 'period':
          if (money != null) blocks.add(const _PeriodGrid());
        case 'metrics':
          blocks.add(_Metrics(open: _metricsOpen, onToggle: () => setState(() => _metricsOpen = !_metricsOpen)));
        case 'today':
          blocks.add(_todayBlock(store, now));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        Row(children: [
          const AppLogo(size: 28, shadow: false),
          const SizedBox(width: 8),
          const Text(appName, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          const Spacer(),
          MuteText(tr.monthDayWeekday(now.month, now.day, weekdayNames[now.weekday - 1])),
        ]),
        ...blocks,
        if (blocks.isEmpty)
          Padding(padding: const EdgeInsets.all(32), child: Center(child: MuteText(tr.allSectionsHidden, size: 13))),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.money});
  final Account money;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final monthEvents = store.eventsIn(monthSpan(DateTime.now()));
    final m = sumAccount('money', monthEvents);
    final reducible = sumAccount('money', monthEvents.where((e) => e.need == Need.reducible)).outflow;
    final budget = money.goal.period == Period.month && money.goal.measure == Measure.outflow ? money.goal.value : 0.0;
    final used = budget > 0 ? m.outflow / budget : 0.0;
    final small = TextStyle(fontSize: 12, color: p.mute);

    return Container(
      key: const ValueKey('home-hero'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(gradient: p.heroGradient, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // 支出、收入、餘額排成一列
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 5,
            child: _HeroStat(
                label: tr.monthExpenseTitle(money.unit),
                value: fmt(m.outflow),
                color: p.accentDeep,
                weight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Expanded(flex: 4, child: _HeroStat(label: tr.monthIncome, value: fmt(m.inflow), color: p.ink)),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: _HeroStat(
                label: budget > 0 ? tr.budgetLeft : tr.monthBalance,
                value: fmt(budget > 0 ? budget - m.outflow : m.net),
                color: p.ink),
          ),
        ]),
        if (reducible > 0) ...[
          const SizedBox(height: 6),
          Text(tr.reducibleHint(fmt(reducible), money.unit), style: small),
        ],
        if (budget > 0) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              height: 6,
              color: Colors.white.withValues(alpha: .7),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: used.clamp(0, 1).toDouble(),
                child: Container(decoration: BoxDecoration(gradient: p.actionGradient)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Text(tr.monthBudget(fmt(budget)), style: small),
            const Spacer(),
            Text(tr.usedPercent((used * 100).round()), style: small),
          ]),
        ],
      ]),
    );
  }
}

/// 主卡裡的一欄：標題在上、金額在下；放不下時整行縮小，不換行。
class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.color, this.weight = FontWeight.w500});
  final String label, value;
  final Color color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    Widget fit(String text, TextStyle style) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(text, maxLines: 1, style: style),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      fit(label, TextStyle(fontSize: 12, color: Palette.of(context).mute)),
      fit(value, TextStyle(fontSize: 20, fontWeight: weight, color: color)),
    ]);
  }
}

/// 圓環列下方的熱量淨額說明；沒有熱量帳戶或基礎代謝時為空。
/// 今日生活帳戶與收支概覽都用它決定卡片高度。
List<Widget> _kcalFooter(BuildContext context) {
  final store = LedgerScope.of(context);
  final kcal = store.account('kcal');
  if (kcal == null || kcal.base <= 0) return const [];
  final k = store.sum('kcal', daySpan(DateTime.now()));
  final net = k.net - kcal.base;
  return [
    const SizedBox(height: 6),
    MuteText(
      tr.kcalNetLine('${net > 0 ? '+' : ''}${fmt(net)}', fmt(k.inflow), fmt(k.outflow), fmt(kcal.base)),
      align: TextAlign.center,
    ),
  ];
}

class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final now = DateTime.now();
    final others = store.accounts.where((a) => a.id != 'money').toList();
    if (others.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(tr.lifeAccountsToday, trailing: MuteText(tr.tapRingForDetail)),
      AppCard(
        key: const ValueKey('home-rings'),
        child: Column(children: [
          SizedBox(
            height: _ringsHeight,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final a in others)
                  Builder(builder: (context) {
                    final g = store.progress(a, now);
                    final color = g.over ? p.outflow : g.done ? p.inflow : p.accent2;
                    return InkWell(
                      onTap: () => NavScope.read(context).openFlow(account: a.id),
                      child: SizedBox(
                        width: 76,
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          RingProgress(
                            ratio: g.ratio,
                            color: color,
                            child: Text(a.icon, style: const TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(height: 4),
                          Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                          Text('${fmt(g.value)}${a.goal.hasTarget ? '/${fmt(a.goal.value)}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: p.mute)),
                        ]),
                      ),
                    );
                  }),
              ],
            ),
          ),
          ..._kcalFooter(context),
        ]),
      ),
    ]);
  }
}

/// 收支概覽：2×2 格子（今天、本週／本月、本年），高度和今日生活帳戶卡片相同。
class _PeriodGrid extends StatelessWidget {
  const _PeriodGrid();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final now = DateTime.now();
    final w = weekSpan(now);
    final cells = [
      (FlowRange.day, tr.today, daySpan(now), tr.monthDay(now.month, now.day), p.accent),
      (FlowRange.week, tr.thisWeek, w, '${md(w.start)} - ${md(w.end.subtract(const Duration(days: 1)))}',
          const Color(0xFFF5A524)),
      (FlowRange.month, tr.thisMonth, monthSpan(now), tr.monthOnly(now.month), const Color(0xFF3B9CF0)),
      (FlowRange.year, tr.thisYear, yearSpan(now), tr.yearOnly(now.year), const Color(0xFF9B7CF0)),
    ];

    // 點一格進流水，範圍就是這一格（今天／本週／本月／本年），在流水可再切上下週、上下月
    Widget cell(int i) {
      final (range, label, span, date, color) = cells[i];
      final s = store.sum('money', span);
      return Expanded(
        child: InkWell(
          key: ValueKey('period-$i'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => NavScope.read(context).openFlow(range: range, anchor: now),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              // 金額很大或系統字級很大時整格縮小，不超出固定高度
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 4,
                      height: 12,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(width: 6),
                    Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Text(date, style: TextStyle(fontSize: 11, color: p.mute)),
                    Icon(Icons.chevron_right, size: 16, color: p.mute),
                  ]),
                  Text(tr.expenseAmount(fmt(s.outflow)),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  Text(tr.incomeAmount(fmt(s.inflow)), style: TextStyle(fontSize: 12, color: p.inflow)),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(int first) => Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            cell(first),
            Container(width: 1, margin: const EdgeInsets.symmetric(vertical: 8), color: p.line),
            cell(first + 1),
          ]),
        );

    return Column(children: [
      SectionHeader(tr.periodOverview),
      AppCard(
        key: const ValueKey('home-period'),
        child: Stack(children: [
          // 看不見的佔位：組成和今日生活帳戶卡片一樣，換行或字級改變時兩張卡片仍同高
          Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Column(children: [
              const SizedBox(width: double.infinity, height: _ringsHeight),
              ..._kcalFooter(context),
            ]),
          ),
          Positioned.fill(
            child: Column(children: [row(0), Container(height: 1, color: p.line), row(2)]),
          ),
        ]),
      ),
    ]);
  }
}

/// 身體狀態：預設只顯示標題，點標題展開或收合。
class _Metrics extends StatelessWidget {
  const _Metrics({required this.open, required this.onToggle});
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final metrics = store.settings.metrics;
    if (metrics.isEmpty) return const SizedBox.shrink();
    return Column(children: [
      InkWell(
        key: const ValueKey('metrics-toggle'),
        borderRadius: BorderRadius.circular(8),
        onTap: onToggle,
        child: SectionHeader(
          tr.bodyStatus,
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (open) MuteText(tr.snapshotNoSum),
            Icon(open ? Icons.expand_less : Icons.expand_more, size: 20, color: p.mute),
          ]),
        ),
      ),
      if (open)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(children: [for (final m in metrics) _MetricRow(metric: m, key: ValueKey(m.id))]),
        ),
    ]);
  }
}

class _MetricRow extends StatefulWidget {
  const _MetricRow({super.key, required this.metric});
  final Metric metric;
  @override
  State<_MetricRow> createState() => _MetricRowState();
}

class _MetricRowState extends State<_MetricRow> {
  final ctl = TextEditingController();

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final m = widget.metric;
    final now = DateTime.now();
    final today = store.snapshotOn(m.id, now);
    const faces = ['😣', '🙁', '😐', '🙂', '😄'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        SizedBox(width: 48, child: Text(m.name)),
        if (m.scale > 0)
          Expanded(
            child: Wrap(spacing: 6, children: [
              for (var i = 1; i <= m.scale; i++)
                GestureDetector(
                  onTap: () => store.setSnapshot(m.id, today?.value == i ? null : i.toDouble()),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: today?.value == i ? p.accent : p.soft,
                    ),
                    child: Text(m.scale == 5 ? faces[i - 1] : '$i',
                        style: TextStyle(fontSize: m.scale == 5 ? 19 : 14, color: today?.value == i ? p.onAccent : p.ink)),
                  ),
                ),
            ]),
          )
        else ...[
          SizedBox(
            width: 96,
            child: TextField(
              controller: ctl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              // 不放提示文字：灰色的上次數值容易被當成已經輸入
              decoration: const InputDecoration(isDense: true),
            ),
          ),
          const SizedBox(width: 6),
          MuteText(today != null ? '${m.unit} · ${tr.todayValue(fmt(today.value))}' : m.unit),
          const Spacer(),
          TextButton(
            onPressed: () {
              final v = double.tryParse(ctl.text.trim());
              if (v == null) {
                showToast(context, tr.enterNumber);
                return;
              }
              store.setSnapshot(m.id, v);
              ctl.clear();
              FocusScope.of(context).unfocus();
              showToast(context, tr.metricRecorded(m.name, fmt(v), m.unit));
            },
            style: TextButton.styleFrom(backgroundColor: p.soft),
            child: Text(today != null ? tr.update : tr.record),
          ),
        ],
      ]),
    );
  }
}
