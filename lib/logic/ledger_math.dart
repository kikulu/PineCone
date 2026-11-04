import '../l10n/l10n.dart';
import '../models/models.dart';

/// 某帳戶在一組事件中的流入、流出。
class FlowSum {
  final double inflow;
  final double outflow;
  const FlowSum(this.inflow, this.outflow);
  static const zero = FlowSum(0, 0);

  double get net => inflow - outflow;

  double measure(Measure m) => switch (m) {
        Measure.inflow => inflow,
        Measure.outflow => outflow,
        Measure.net => net,
      };
}

FlowSum sumAccount(String accId, Iterable<LedgerEvent> events) {
  double i = 0, o = 0;
  for (final e in events) {
    for (final l in e.lines) {
      if (l.acc != accId) continue;
      if (l.dir > 0) {
        i += l.amt;
      } else {
        o += l.amt;
      }
    }
  }
  return FlowSum(i, o);
}

/// 目標進度。
class GoalProgress {
  final double value;
  final Goal goal;
  const GoalProgress(this.value, this.goal);

  double get ratio => goal.hasTarget ? (value / goal.value).clamp(0, 1).toDouble() : 0;
  bool get over => goal.kind == GoalKind.max && goal.hasTarget && value > goal.value;
  bool get done => goal.kind == GoalKind.min && goal.hasTarget && value >= goal.value;

  /// 「剩 1,350」「超出 200」「已達標 ✓」「還差 70」
  String hint(String Function(double) fmt) {
    if (!goal.hasTarget) return '';
    if (goal.kind == GoalKind.max) {
      return over ? tr.goalOver(fmt(value - goal.value)) : tr.goalLeft(fmt(goal.value - value));
    }
    return done ? tr.goalDone : tr.goalShort(fmt(goal.value - value));
  }
}

/// 標籤統計（一筆有多個標籤時分別計入）。
Map<String, double> moneyOutByTag(Iterable<LedgerEvent> events, {String? untagged}) {
  final out = <String, double>{};
  for (final e in events) {
    final tags = e.effectiveTags.isEmpty ? [untagged ?? tr.untagged] : e.effectiveTags;
    for (final l in e.lines) {
      if (l.acc != 'money' || l.dir > 0) continue;
      for (final t in tags) {
        out[t] = (out[t] ?? 0) + l.amt;
      }
    }
  }
  return out;
}
