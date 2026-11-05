/// 舊資料升級。每個函式都可重複呼叫：已升級的資料不會再改。
library;

import '../models/models.dart';

/// 運動改成「累加」：舊版把運動時間記為流出（−30 分），新版記為流入（+30 分），
/// 目標也改看流入。只在運動帳戶仍是舊設定（預設方向為流出、目標看流出）時處理。
/// 回傳是否有變更。
bool migrateExerciseToInflow(LedgerData d) {
  final a = d.settings.accounts.where((x) => x.id == 'exercise').firstOrNull;
  if (a == null || a.defaultDir > 0 || a.goal.measure != Measure.outflow) return false;

  // 用語對調：原本「流出」的稱呼（例如「運動」）改成流入的稱呼
  if (a.inLabel == '—' || a.inLabel.isEmpty) {
    a.inLabel = a.outLabel;
    a.outLabel = '—';
  }
  a.defaultDir = 1;
  a.goal.measure = Measure.inflow;

  for (final m in d.months.values) {
    for (final e in m.events) {
      flipExerciseLines(e.lines);
    }
  }
  for (final t in d.settings.templates) {
    flipExerciseLines(t.lines);
  }
  return true;
}

/// 把運動帳戶的流出分錄改為流入（匯入舊版匯出的資料時使用）。
void flipExerciseLines(List<LedgerLine> lines) {
  for (final l in lines) {
    if (l.acc == 'exercise' && l.dir < 0) l.dir = 1;
  }
}
