import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../logic/ledger_math.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/photos.dart';
import '../common/widgets.dart';
import '../record/event_editor.dart';
import '../shell.dart';
import '../../l10n/l10n.dart';

enum FlowMode { list, timeline, calendar }

class FlowPage extends StatefulWidget {
  const FlowPage({super.key});
  @override
  State<FlowPage> createState() => _FlowPageState();
}

class _FlowPageState extends State<FlowPage> {
  /// 目前的時間範圍與它的起點；日曆模式一律以月為範圍。
  FlowRange range = FlowRange.month;
  DateTime anchor = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime get month => DateTime(anchor.year, anchor.month);
  DateSpan get span => rangeSpan(range, anchor);
  DateTime selectedDay = dateOnly(DateTime.now());
  FlowMode mode = FlowMode.list;
  String? filterAcc;
  String? filterTag;
  Need? filterNeed;
  int _seenRequest = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nav = NavScope.of(context);
    if (nav.flowRequest != _seenRequest) {
      _seenRequest = nav.flowRequest;
      filterAcc = nav.flowAccount;
      filterTag = null;
      final now = DateTime.now();
      range = nav.flowRange ?? FlowRange.month;
      anchor = rangeSpan(range, nav.flowAnchor ?? now).start;
      if (range != FlowRange.month && mode == FlowMode.calendar) mode = FlowMode.list;
      _syncSelectedDay();
    }
  }

  /// 日曆選取的日期：今天在範圍內就選今天，否則選範圍的第一天。
  void _syncSelectedDay() {
    final today = dateOnly(DateTime.now());
    selectedDay = span.contains(today) ? today : span.start;
  }

  /// 上一個／下一個範圍（上下週、上下月…）。
  void _shift(int d) => setState(() {
        anchor = shiftRange(range, anchor, d);
        _syncSelectedDay();
      });

  /// 切換日／週／月／年：以今天（若在目前範圍內）或目前範圍的起點為準。
  void _setRange(FlowRange r) => setState(() {
        final today = dateOnly(DateTime.now());
        final ref = span.contains(today) ? today : anchor;
        range = r;
        anchor = rangeSpan(r, ref).start;
        if (r != FlowRange.month && mode == FlowMode.calendar) mode = FlowMode.list;
        _syncSelectedDay();
      });

  void _setMode(FlowMode m) => setState(() {
        mode = m;
        // 日曆一次看一個月
        if (m == FlowMode.calendar && range != FlowRange.month) {
          range = FlowRange.month;
          anchor = month;
          _syncSelectedDay();
        }
      });

  void _jumpTo(DateTime m) => setState(() {
        range = FlowRange.month;
        anchor = DateTime(m.year, m.month);
        _syncSelectedDay();
      });

  /// 點範圍標題：日、週用日期選擇器，月、年用年月選擇。
  Future<void> _pick() async {
    if (range == FlowRange.month || range == FlowRange.year) return _pickMonth();
    final picked = await showDatePicker(
      context: context,
      initialDate: span.start,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        anchor = rangeSpan(range, picked).start;
        _syncSelectedDay();
      });
    }
  }

  /// 點年月：跳出年月選擇，直接到指定年的指定月。
  Future<void> _pickMonth() async {
    final store = LedgerScope.read(context);
    final withData = {
      for (final e in store.data.months.entries)
        if (e.value.events.isNotEmpty) e.key,
    };
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      builder: (_) => MonthPickerSheet(initial: month, withData: withData),
    );
    if (picked == null || !mounted) return;
    if (range == FlowRange.year) {
      setState(() {
        anchor = DateTime(picked.year);
        _syncSelectedDay();
      });
    } else {
      _jumpTo(picked);
    }
  }

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() >= 300) _shift(v < 0 ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final prefs = UiPrefsScope.of(context);
    // 告訴底部 ＋：在流水頁新增時帶入目前篩選的帳戶，日曆模式再帶入選取的日期
    NavScope.read(context)
      ..flowFilterAccount = filterAcc
      ..flowRecordDay = mode == FlowMode.calendar ? selectedDay : null;
    final all = store.eventsIn(span);
    final m = sumAccount('money', all);
    var events = all;
    if (filterAcc != null) events = events.where((e) => e.lines.any((l) => l.acc == filterAcc)).toList();
    if (filterTag != null) events = events.where((e) => e.effectiveTags.contains(filterTag)).toList();
    if (filterNeed != null) events = events.where((e) => e.need == filterNeed).toList();

    final tagCount = <String, int>{};
    for (final e in all) {
      for (final t in e.effectiveTags) {
        tagCount[t] = (tagCount[t] ?? 0) + 1;
      }
    }
    final usedTags = tagCount.keys.toList()..sort((a, b) => tagCount[b]!.compareTo(tagCount[a]!));

    // 固定在上方、不隨紀錄捲動的區塊
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(tr.flowTitle, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          const Spacer(),
          SizedBox(width: 144, child: _Segmented(value: mode, onChanged: _setMode)),
        ]),
        const SizedBox(height: 10),
        _MonthHero(
          range: range,
          label: rangeLabel(range, anchor),
          sum: m,
          onShift: _shift,
          onPick: _pick,
          onRange: _setRange,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            _Chip(label: tr.all, on: filterAcc == null, onTap: () => setState(() => filterAcc = null)),
            for (final a in store.accounts)
              _Chip(label: '${a.icon} ${a.name}', on: filterAcc == a.id, onTap: () => setState(() => filterAcc = a.id)),
          ]),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 34,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final n in Need.values)
              _Chip(
                label: '${n.icon} ${n.label}',
                on: filterNeed == n,
                onTap: () => setState(() => filterNeed = filterNeed == n ? null : n),
              ),
            if (usedTags.isNotEmpty) Center(child: Container(width: 1, height: 18, margin: const EdgeInsets.only(right: 6), color: p.line)),
            for (final t in usedTags)
              _Chip(
                label: '#$t ${tagCount[t]}',
                on: filterTag == t,
                onTap: () => setState(() => filterTag = filterTag == t ? null : t),
              ),
          ]),
        ),
        if (filterAcc != null && store.account(filterAcc!) != null)
          _AccSummary(acc: store.account(filterAcc!)!, sum: sumAccount(filterAcc!, events), tag: filterTag)
        else if (filterTag != null || filterNeed != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                '${[if (filterNeed != null) filterNeed!.label, if (filterTag != null) '#$filterTag'].join(' ')}'
                '　${tr.flowRangeSummary(events.length, '${fmt(sumAccount('money', events).outflow)} ${store.account('money')?.unit ?? ''}')}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        const SizedBox(height: 4),
      ]),
    );

    // 只有這一塊會捲動
    final Widget body;
    if (mode == FlowMode.calendar) {
      body = _calendar(context, events);
    } else if (events.isEmpty) {
      body = Center(child: MuteText(tr.noMatchInRange, size: 13));
    } else if (mode == FlowMode.timeline) {
      body = _timeline(context, events);
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 90),
        children: _dayGroups(context, events),
      );
    }

    return Stack(children: [
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _onSwipe,
        child: Column(children: [header, Expanded(child: body)]),
      ),
      if (prefs.oneHand)
        Positioned(
          bottom: 16,
          right: prefs.hand == Hand.right ? 14 : null,
          left: prefs.hand == Hand.left ? 14 : null,
          child: Material(
            elevation: 4,
            color: p.card,
            shape: const StadiumBorder(),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  tooltip: tr.prevPeriod,
                  onPressed: () => _shift(-1),
                  icon: Icon(Icons.chevron_left, color: p.accentDeep)),
              InkWell(
                onTap: _pick,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Text(rangeLabel(range, anchor), style: const TextStyle(fontSize: 13)),
                ),
              ),
              IconButton(
                  tooltip: tr.nextPeriod,
                  onPressed: () => _shift(1),
                  icon: Icon(Icons.chevron_right, color: p.accentDeep)),
            ]),
          ),
        ),
    ]);
  }

  List<Widget> _dayGroups(BuildContext context, List<LedgerEvent> events) {
    final by = <String, List<LedgerEvent>>{};
    for (final e in events) {
      by.putIfAbsent(dayKey(e.time), () => []).add(e);
    }
    final keys = by.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final k in keys) ..._day(context, by[k]!..sort((a, b) => b.time.compareTo(a.time))),
    ];
  }

  List<Widget> _day(BuildContext context, List<LedgerEvent> list) {
    final m = sumAccount('money', list);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
        child: Row(children: [
          MuteText(dayLabel(list.first.time)),
          const Spacer(),
          MuteText('${m.inflow > 0 ? '${tr.inShort(fmt(m.inflow))}　' : ''}${m.outflow > 0 ? tr.outShort(fmt(m.outflow)) : ''}'),
        ]),
      ),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Column(children: [
          for (final e in list) FlowTile(event: e, onTap: () => openEventEditor(context, event: e)),
        ]),
      ),
    ];
  }

  /// 河道（時間軸）：中間一條時間線，收入／流入在左、支出／流出在右，依日期由新到舊。
  Widget _timeline(BuildContext context, List<LedgerEvent> events) {
    final p = Palette.of(context);
    final by = <String, List<LedgerEvent>>{};
    for (final e in events) {
      by.putIfAbsent(dayKey(e.time), () => []).add(e);
    }
    final keys = by.keys.toList()..sort((a, b) => b.compareTo(a));

    Widget lineBehind(Widget child) => Stack(alignment: Alignment.center, children: [
          Positioned.fill(child: Center(child: Container(width: 2, color: p.line))),
          child,
        ]);

    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
        child: Row(children: [
          MuteText(tr.timelineLeft, size: 11),
          const Spacer(),
          MuteText(tr.timelineRight, size: 11),
        ]),
      ),
    ];
    for (final k in keys) {
      final list = by[k]!..sort((a, b) => b.time.compareTo(a.time));
      final m = sumAccount('money', list);
      children.add(lineBehind(Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: p.hero1,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: p.accent.withValues(alpha: .4)),
          ),
          child: Text(
            '${dayLabel(list.first.time)}'
            '${m.outflow > 0 ? '　${tr.outShort(fmt(m.outflow))}' : ''}${m.inflow > 0 ? '　${tr.inShort(fmt(m.inflow))}' : ''}',
            style: TextStyle(fontSize: 12, color: p.accentDeep, fontWeight: FontWeight.w500),
          ),
        ),
      )));
      for (final e in list) {
        final inflow = (e.mainLine?.dir ?? -1) > 0;
        final card = _TimelineCard(event: e, alignEnd: inflow, onTap: () => openEventEditor(context, event: e));
        final tab = tabOfEvent(e);
        children.add(IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: inflow ? card : const SizedBox()),
            SizedBox(
              width: 44,
              child: lineBehind(Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: tab.color, width: 2),
                ),
                child: Text(e.icon ?? store(context).account(e.mainLine?.acc ?? '')?.icon ?? '•', style: const TextStyle(fontSize: 14)),
              )),
            ),
            Expanded(child: inflow ? const SizedBox() : card),
          ]),
        ));
      }
    }
    return ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 90), children: children);
  }

  LedgerStore store(BuildContext context) => LedgerScope.read(context);

  /// 日曆模式：日曆固定，下方選定那天的紀錄可捲動。
  Widget _calendar(BuildContext context, List<LedgerEvent> events) {
    final p = Palette.of(context);
    final by = <String, List<LedgerEvent>>{};
    for (final e in events) {
      by.putIfAbsent(dayKey(e.time), () => []).add(e);
    }
    final first = DateTime(month.year, month.month);
    final start = first.subtract(Duration(days: first.weekday % 7)); // 週日起
    final today = dateOnly(DateTime.now());
    final cells = <DateTime>[];
    for (var i = 0; i < 42; i++) {
      final d = DateTime(start.year, start.month, start.day + i);
      if (i >= 35 && d.month != month.month) break;
      cells.add(d);
    }
    final dayEvents = (by[dayKey(selectedDay)] ?? [])..sort((a, b) => b.time.compareTo(a.time));
    final dayMoney = sumAccount('money', dayEvents);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Column(children: [
            Row(children: [
              for (final w in tr.weekdaysSunFirstShort.split(','))
                Expanded(child: Center(child: MuteText(w, size: 11))),
            ]),
            const SizedBox(height: 2),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.15,
              children: [
                for (final d in cells)
                  Builder(builder: (_) {
                    final list = by[dayKey(d)] ?? const <LedgerEvent>[];
                    final out = sumAccount('money', list).outflow;
                    final sel = sameDay(d, selectedDay);
                    final isToday = sameDay(d, today);
                    return GestureDetector(
                      onTap: () => setState(() => selectedDay = d),
                      child: Opacity(
                        opacity: d.month == month.month ? 1 : .25,
                        child: Container(
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(color: sel ? p.hero1 : null, borderRadius: BorderRadius.circular(10)),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: sel ? p.accent : null, shape: BoxShape.circle),
                              child: Text('${d.day}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: sel ? p.onAccent : isToday ? p.accentDeep : p.ink,
                                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                                  )),
                            ),
                            const SizedBox(height: 1),
                            if (out > 0)
                              Text('−${fmt(out)}', style: TextStyle(fontSize: 9, color: p.outflow), maxLines: 1)
                            else if (list.isNotEmpty)
                              Container(width: 4, height: 4, decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle))
                            else
                              const SizedBox(height: 4),
                          ]),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
        child: Row(children: [
          MuteText(dayLabel(selectedDay)),
          const Spacer(),
          MuteText('${tr.recordsCount(dayEvents.length)}${dayMoney.outflow > 0 ? '・${tr.outShort(fmt(dayMoney.outflow))}' : ''}'
              '${dayMoney.inflow > 0 ? '・${tr.inShort(fmt(dayMoney.inflow))}' : ''}'),
        ]),
      ),
      Expanded(
        child: dayEvents.isEmpty
            ? Center(child: MuteText(tr.noRecordsThisDay, size: 13))
            : ListView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 90),
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    child: Column(children: [
                      for (final e in dayEvents) FlowTile(event: e, onTap: () => openEventEditor(context, event: e)),
                    ]),
                  ),
                ],
              ),
      ),
    ]);
  }
}

/// 流水頁上方的範圍卡：‹ 範圍標題 ›、日／週／月／年切換、收入／支出／結餘。
class _MonthHero extends StatelessWidget {
  const _MonthHero({
    required this.range,
    required this.label,
    required this.sum,
    required this.onShift,
    required this.onPick,
    required this.onRange,
  });
  final FlowRange range;
  final String label;
  final FlowSum sum;
  final ValueChanged<int> onShift;
  final VoidCallback onPick;
  final ValueChanged<FlowRange> onRange;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget cell(String label, double v) => Expanded(
          child: Column(children: [
            MuteText(label),
            Text(fmt(v), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink)),
          ]),
        );
    Widget arrow(IconData i, int d) => Tooltip(
          message: d < 0 ? tr.prevPeriod : tr.nextPeriod,
          child: Material(
            color: p.card,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onShift(d),
              child: Padding(padding: const EdgeInsets.all(6), child: Icon(i, size: 20, color: p.ink)),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(gradient: p.heroGradient, borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        Row(children: [
          arrow(Icons.chevron_left, -1),
          Expanded(
            child: Center(
              child: Tooltip(
                message: tr.pickPeriod,
                child: InkWell(
                  onTap: onPick,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Icon(Icons.arrow_drop_down, color: p.accentDeep),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          arrow(Icons.chevron_right, 1),
        ]),
        const SizedBox(height: 8),
        // 日／週／月／年
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final (r, name) in [
            (FlowRange.day, tr.rangeDay),
            (FlowRange.week, tr.rangeWeek),
            (FlowRange.month, tr.rangeMonth),
            (FlowRange.year, tr.rangeYear),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                button: true,
                selected: range == r,
                child: GestureDetector(
                  onTap: () => onRange(r),
                  child: Container(
                    width: 52,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: range == r ? p.card : p.card.withValues(alpha: .35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: range == r ? FontWeight.w600 : FontWeight.w400,
                          color: range == r ? p.accentDeep : p.ink,
                        )),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [cell(tr.income, sum.inflow), cell(tr.expense, sum.outflow), cell(tr.balance, sum.net)]),
      ]),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.onChanged});
  final FlowMode value;
  final ValueChanged<FlowMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget b(FlowMode m, IconData icon, String label) => Expanded(
          child: Tooltip(
            message: label,
            child: Semantics(
              button: true,
              selected: value == m,
              label: label,
              child: GestureDetector(
                onTap: () => onChanged(m),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: value == m ? p.hero1 : null, borderRadius: BorderRadius.circular(9)),
                  child: Icon(icon, size: 22, color: value == m ? p.accentDeep : p.mute),
                ),
              ),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        b(FlowMode.list, Icons.view_agenda_outlined, tr.modeList),
        b(FlowMode.timeline, Icons.timeline, tr.modeTimeline),
        b(FlowMode.calendar, Icons.calendar_month_outlined, tr.modeCalendar),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: on ? p.accent : p.card, borderRadius: BorderRadius.circular(99)),
          child: Text(label, style: TextStyle(fontSize: 13, color: on ? p.onAccent : p.ink)),
        ),
      ),
    );
  }
}

class _AccSummary extends StatelessWidget {
  const _AccSummary({required this.acc, required this.sum, this.tag});
  final Account acc;
  final FlowSum sum;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    TableRow row(List<String> cells, {bool head = false}) => TableRow(children: [
          for (final (i, c) in cells.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: head
                  ? MuteText(c, align: i == 0 ? TextAlign.left : TextAlign.right)
                  : Text(c, textAlign: i == 0 ? TextAlign.left : TextAlign.right, style: const TextStyle(fontSize: 13)),
            ),
        ]);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        child: Table(columnWidths: const {0: FlexColumnWidth(2)}, children: [
          row([tr.accountThisMonth('${acc.icon} ${acc.name}', tag == null ? '' : ' #$tag'), acc.inLabel, acc.outLabel, tr.net], head: true),
          row([acc.unit, fmt(sum.inflow), fmt(sum.outflow), fmt(sum.net)]),
        ]),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.event, required this.alignEnd, required this.onTap});
  final LedgerEvent event;
  final bool alignEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final l = event.mainLine;
    final a = l == null ? null : store.account(l.acc);
    final cross = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final others = event.lines.skip(1).map((x) {
      final xa = store.account(x.acc);
      return xa == null ? '' : '${xa.icon}${x.dir > 0 ? '+' : '−'}${fmt(x.amt)}';
    }).where((t) => t.isNotEmpty).join(' ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onTap: onTap,
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            child: Column(crossAxisAlignment: cross, mainAxisSize: MainAxisSize.min, children: [
              Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
              if (l != null && a != null)
                Text(
                  '${l.dir > 0 ? '+' : '−'}${fmt(l.amt)}${a.id == 'money' ? '' : ' ${a.unit}'}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: l.dir > 0 ? p.inflow : p.ink),
                ),
              Text(
                [
                  hm(event.time),
                  if (event.place != null) '📍${event.place}',
                  ...event.effectiveTags.take(2).map((t) => '#$t'),
                  if (event.need != null) event.need!.label,
                ].join(' '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: p.mute),
              ),
              if (others.isNotEmpty) Text(others, style: TextStyle(fontSize: 11, color: p.mute), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (event.photos.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final ph in event.photos.take(3))
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: PhotoThumb(ph, size: 40, onTap: () => openPhotoViewer(context, event.photos, event.photos.indexOf(ph))),
                    ),
                  if (event.photos.length > 3) MuteText('+${event.photos.length - 3}', size: 11),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// 年月選擇：上方切換年份，下方 12 個月；有紀錄的月份標一個點。
class MonthPickerSheet extends StatefulWidget {
  const MonthPickerSheet({super.key, required this.initial, this.withData = const {}});

  /// 目前顯示的月份。
  final DateTime initial;

  /// 有紀錄的月份（`YYYY-MM`）。
  final Set<String> withData;

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late int year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final now = DateTime.now();
    String key(int m) => '$year-${m.toString().padLeft(2, '0')}';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr.pickMonth, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: [
            IconButton(
              tooltip: tr.prevYear,
              onPressed: () => setState(() => year--),
              icon: Icon(Icons.chevron_left, color: p.accentDeep),
            ),
            Expanded(
              child: Center(
                child: Text(tr.yearOnly(year), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ),
            ),
            IconButton(
              tooltip: tr.nextYear,
              onPressed: () => setState(() => year++),
              icon: Icon(Icons.chevron_right, color: p.accentDeep),
            ),
          ]),
          const SizedBox(height: 8),
          // 固定格子高度：寬螢幕（平板、橫向）時不會因比例撐高而超出面板
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 52,
            ),
            children: [
              for (var m = 1; m <= 12; m++)
                Builder(builder: (_) {
                  final selected = year == widget.initial.year && m == widget.initial.month;
                  final isNow = year == now.year && m == now.month;
                  final hasData = widget.withData.contains(key(m));
                  return Material(
                    color: selected ? p.accent : p.soft,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.of(context).pop(DateTime(year, m)),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: isNow && !selected
                            ? BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.accent, width: 1.5),
                              )
                            : null,
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(
                            tr.monthOnly(m),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                              color: selected ? p.onAccent : p.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: hasData ? (selected ? p.onAccent : p.accentDeep) : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                }),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(DateTime(now.year, now.month)),
              icon: const Icon(Icons.today_outlined, size: 18),
              label: Text(tr.backToThisMonth),
            ),
          ),
        ]),
      ),
    );
  }
}
