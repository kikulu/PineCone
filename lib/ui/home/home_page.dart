import 'package:flutter/material.dart';

import '../../legal.dart';
import '../../logic/dates.dart';
import '../../logic/ledger_math.dart';
import '../../logic/quick_parser.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../record/event_editor.dart';
import '../settings/settings_page.dart';
import '../shell.dart';
import '../startup/startup_pages.dart';
import '../../l10n/l10n.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final quickCtl = TextEditingController();

  @override
  void dispose() {
    quickCtl.dispose();
    super.dispose();
  }

  void _quick() {
    final store = LedgerScope.read(context);
    final text = quickCtl.text;
    final r = parseQuick(text, settings: store.settings, recentByTitle: store.recentByTitle);
    if (r == null) return;
    quickCtl.clear();
    FocusScope.of(context).unfocus();
    if (r.needsEditor) {
      openEventEditor(context, title: r.title);
      return;
    }
    // 「#必要」「#非必要」「#可降低」當作性質，不當標籤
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
    final e = LedgerEvent(
      id: newId(),
      time: DateTime.now(),
      need: need,
      title: r.title,
      icon: r.icon ?? (tags.isEmpty ? null : store.tagIcon(tags.first)),
      tab: r.tab,
      tags: tags.isEmpty ? null : tags,
      lines: r.lines,
    );
    store.addEvent(e);
    showToast(context, tr.recordedToast(e.title, lineSummary(store, e.lines)),
        actionLabel: tr.undo, onAction: () => store.removeEvent(e.id));
  }

  /// 游標前正在輸入的「#…」；沒有時回傳 null。
  String? _tagQuery() {
    final m = RegExp(r'#(\S*)$').firstMatch(quickCtl.text);
    return m?.group(1);
  }

  /// 標籤補全：(要填入的名稱, 顯示文字)。性質排最前，再來是開頭相符、包含的標籤。
  List<(String, String)> _tagSuggestions(String q) {
    final store = LedgerScope.read(context);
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
    ]..sort((a, b) => (a.name.toLowerCase().startsWith(k) ? 0 : 1).compareTo(b.name.toLowerCase().startsWith(k) ? 0 : 1));
    for (final t in tags.take(12)) {
      out.add((t.name, t.icon.isEmpty ? '#${t.name}' : '${t.icon} ${t.name}'));
    }
    return out;
  }

  void _completeTag(String name) {
    final text = quickCtl.text.replaceFirst(RegExp(r'#\S*$'), '#$name ');
    quickCtl.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    setState(() {});
  }

  /// 一句話記帳卡片（記一筆請用底部的 ＋）。
  static List<String> get _examples => tr.quickExamples.split('|');

  Widget _recordBlock(Palette p) => Container(
        // 漸層外框，讓卡片在首頁上一眼就看得到
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(gradient: p.actionGradient, borderRadius: BorderRadius.circular(20)),
        child: Material(
          color: p.card,
          borderRadius: BorderRadius.circular(18.5),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(gradient: p.actionGradient, borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.bolt, color: p.onAccent, size: 18),
                ),
                const SizedBox(width: 8),
                Text(tr.quickTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(child: MuteText(tr.quickSubtitle, size: 12)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: quickCtl,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _quick(),
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: tr.quickHint,
                      fillColor: p.soft,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      prefixIcon: Icon(Icons.edit_note, color: p.accentDeep),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: p.accent, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: Ink(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(gradient: p.actionGradient, borderRadius: BorderRadius.circular(14)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _quick,
                      child: Tooltip(
                        message: tr.quickSend,
                        child: Icon(Icons.arrow_upward_rounded, color: p.onAccent, size: 26),
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              // 正在輸入「#…」時顯示標籤補全（性質排最前）；否則顯示範例
              if (_tagQuery() != null)
                SizedBox(
                  height: 34,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final s in _tagSuggestions(_tagQuery()!))
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(s.$2, style: TextStyle(fontSize: 13, color: p.accentDeep)),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _completeTag(s.$1),
                        ),
                      ),
                  ]),
                )
              else
              SizedBox(
                height: 30,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final ex in _examples)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          quickCtl.text = ex;
                          quickCtl.selection = TextSelection.collapsed(offset: ex.length);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.hero1,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(ex, style: TextStyle(fontSize: 12, color: p.accentDeep)),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      );

  Widget _todayBlock(LedgerStore store, DateTime now) => Column(children: [
        SectionHeader(tr.todayRecords,
            trailing: GestureDetector(
              onTap: () => NavScope.read(context).go(1),
              child: MuteText(tr.allRecords),
            )),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Builder(builder: (context) {
            final events = store.eventsOnDay(now);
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
    final p = Palette.of(context);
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
        case 'record':
          blocks.addAll([const SizedBox(height: 14), _recordBlock(p)]);
        case 'rings':
          blocks.add(const _Rings());
        case 'period':
          if (money != null) blocks.add(const _PeriodRows());
        case 'metrics':
          blocks.add(const _Metrics());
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
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HomeLayoutPage())),
            icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
            label: Text(tr.editHomeSections),
          ),
        ),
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
    final mid = TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(gradient: p.heroGradient, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr.monthExpenseTitle(money.unit), style: TextStyle(fontSize: 13, color: p.mute)),
        const SizedBox(height: 2),
        Text(fmt(m.outflow), style: TextStyle(fontSize: 36, fontWeight: FontWeight.w500, color: p.accentDeep)),
        const SizedBox(height: 8),
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr.monthIncome, style: small),
            Text(fmt(m.inflow), style: mid),
          ]),
          const SizedBox(width: 28),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(budget > 0 ? tr.budgetLeft : tr.monthBalance, style: small),
            Text(fmt(budget > 0 ? budget - m.outflow : m.net), style: mid),
          ]),
        ]),
        if (reducible > 0) ...[
          const SizedBox(height: 8),
          Text(tr.reducibleHint(fmt(reducible), money.unit),
              style: TextStyle(fontSize: 12, color: p.mute)),
        ],
        if (budget > 0) ...[
          const SizedBox(height: 12),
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
          const SizedBox(height: 5),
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

class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final now = DateTime.now();
    final others = store.accounts.where((a) => a.id != 'money').toList();
    if (others.isEmpty) return const SizedBox.shrink();
    final kcal = store.account('kcal');
    final k = store.sum('kcal', daySpan(now));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(tr.lifeAccountsToday, trailing: MuteText(tr.tapRingForDetail)),
      AppCard(
        child: Column(children: [
          SizedBox(
            height: 112,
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
          if (kcal != null && kcal.base > 0) ...[
            const SizedBox(height: 6),
            MuteText(
              tr.kcalNetLine('${k.net - kcal.base > 0 ? '+' : ''}${fmt(k.net - kcal.base)}', fmt(k.inflow), fmt(k.outflow),
                  fmt(kcal.base)),
              align: TextAlign.center,
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _PeriodRows extends StatelessWidget {
  const _PeriodRows();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final now = DateTime.now();
    final w = weekSpan(now);
    final rows = [
      (tr.today, daySpan(now), tr.monthDay(now.month, now.day), '${now.day}', p.accent),
      (tr.thisWeek, w, '${md(w.start)} - ${md(w.end.subtract(const Duration(days: 1)))}', tr.weekShort, const Color(0xFFF5A524)),
      (tr.thisMonth, monthSpan(now), tr.monthOnly(now.month), '${now.month}', const Color(0xFF3B9CF0)),
      (tr.thisYear, yearSpan(now), tr.yearOnly(now.year), tr.yearShort, const Color(0xFF9B7CF0)),
    ];
    return Column(children: [
      SectionHeader(tr.periodOverview),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(children: [
          for (final (i, r) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: i < rows.length - 1 ? Border(bottom: BorderSide(color: p.line)) : null,
              ),
              child: Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: r.$5.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
                  child: Text(r.$4, style: TextStyle(color: r.$5, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w500)),
                    MuteText(r.$3),
                  ]),
                ),
                Builder(builder: (_) {
                  final s = store.sum('money', r.$2);
                  return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(tr.incomeAmount(fmt(s.inflow)), style: TextStyle(fontSize: 12, color: p.inflow)),
                    Text(tr.expenseAmount(fmt(s.outflow)), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ]);
                }),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics();

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    final metrics = store.settings.metrics;
    if (metrics.isEmpty) return const SizedBox.shrink();
    return Column(children: [
      SectionHeader(tr.bodyStatus, trailing: MuteText(tr.snapshotNoSum)),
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
    final last = store.lastSnapshotBefore(m.id, now);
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
              decoration: InputDecoration(hintText: today != null ? fmt(today.value) : last != null ? fmt(last.value) : ''),
            ),
          ),
          const SizedBox(width: 6),
          MuteText(m.unit),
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
