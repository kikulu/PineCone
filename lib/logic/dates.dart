/// 日期工具。所有區間皆為 [start, end)，以本地時間的「日」為單位。
library;

import '../models/models.dart';
import '../l10n/l10n.dart';

/// 星期名稱（週一起），依目前語言。
List<String> get weekdayNames => tr.weekdaysMonFirst.split(',');

String _p(int n) => n.toString().padLeft(2, '0');

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 2026-11-02
String dayKey(DateTime d) => '${d.year}-${_p(d.month)}-${_p(d.day)}';

/// 2026-11
String monthKey(DateTime d) => '${d.year}-${_p(d.month)}';

DateTime parseMonthKey(String ym) {
  final p = ym.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]));
}

class DateSpan {
  final DateTime start;
  final DateTime end;
  const DateSpan(this.start, this.end);

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  /// 區間涵蓋的月份鍵。
  Iterable<String> get monthKeys sync* {
    var m = DateTime(start.year, start.month);
    final last = end.subtract(const Duration(milliseconds: 1));
    while (!m.isAfter(last)) {
      yield monthKey(m);
      m = DateTime(m.year, m.month + 1);
    }
  }
}

DateSpan daySpan(DateTime d) {
  final s = dateOnly(d);
  return DateSpan(s, DateTime(s.year, s.month, s.day + 1));
}

DateSpan monthSpan(DateTime d) => DateSpan(DateTime(d.year, d.month), DateTime(d.year, d.month + 1));

/// 週一起算。
DateSpan weekSpan(DateTime d) {
  final s = dateOnly(d).subtract(Duration(days: d.weekday - 1));
  return DateSpan(s, DateTime(s.year, s.month, s.day + 7));
}

DateSpan yearSpan(DateTime d) => DateSpan(DateTime(d.year), DateTime(d.year + 1));

DateSpan periodSpan(Period p, DateTime d) => p == Period.month ? monthSpan(d) : daySpan(d);

/// 流水頁的時間範圍：一天、一週（週一起算）、一個月、一年。
enum FlowRange { day, week, month, year }

/// [d] 所在的那個範圍。
DateSpan rangeSpan(FlowRange r, DateTime d) => switch (r) {
      FlowRange.day => daySpan(d),
      FlowRange.week => weekSpan(d),
      FlowRange.month => monthSpan(d),
      FlowRange.year => yearSpan(d),
    };

/// 往前（負）或往後（正）移 [n] 個範圍，回傳新範圍的起點。
DateTime shiftRange(FlowRange r, DateTime d, int n) {
  final s = rangeSpan(r, d).start;
  return switch (r) {
    FlowRange.day => DateTime(s.year, s.month, s.day + n),
    FlowRange.week => DateTime(s.year, s.month, s.day + 7 * n),
    FlowRange.month => DateTime(s.year, s.month + n),
    FlowRange.year => DateTime(s.year + n),
  };
}

/// 範圍的標題：「今天 11月30日 週一」「11/24 - 11/30」「2026年11月」「2026年」。
/// 週跨年或不在今年時，週的標題加上年份。
String rangeLabel(FlowRange r, DateTime d, {DateTime? now}) {
  final sp = rangeSpan(r, d);
  final n = now ?? DateTime.now();
  switch (r) {
    case FlowRange.day:
      return dayLabel(sp.start, now: n);
    case FlowRange.week:
      final last = DateTime(sp.end.year, sp.end.month, sp.end.day - 1);
      final label = '${md(sp.start)} - ${md(last)}';
      return (sp.start.year != n.year || last.year != n.year) ? '${tr.yearOnly(sp.start.year)} $label' : label;
    case FlowRange.month:
      return tr.yearMonth(sp.start.year, sp.start.month);
    case FlowRange.year:
      return tr.yearOnly(sp.start.year);
  }
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// 「今天 11月2日 週一」
String dayLabel(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final prefix = sameDay(d, n)
      ? '${tr.today} '
      : sameDay(d, n.subtract(const Duration(days: 1)))
          ? '${tr.yesterday} '
          : '';
  return '$prefix${tr.monthDayWeekday(d.month, d.day, weekdayNames[d.weekday - 1])}';
}

String hm(DateTime d) => '${_p(d.hour)}:${_p(d.minute)}';

String md(DateTime d) => '${d.month}/${d.day}';
