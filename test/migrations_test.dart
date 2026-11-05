import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/logic/migrations.dart';
import 'package:pinecone/models/models.dart';

void main() {
  test('舊版運動帳戶（流出）升級為累加（流入），可重複呼叫', () {
    final s = defaultSettings();
    final ex = s.accounts.firstWhere((a) => a.id == 'exercise')
      ..inLabel = '—'
      ..outLabel = '運動'
      ..defaultDir = -1
      ..goal.measure = Measure.outflow;
    s.templates.first.lines.add(LedgerLine(acc: 'exercise', dir: -1, amt: 20));
    final d = LedgerData(settings: s);
    d.months['2026-11'] = MonthBook(events: [
      LedgerEvent(id: 'e1', time: DateTime(2026, 11, 5), title: '跑步', lines: [
        LedgerLine(acc: 'exercise', dir: -1, amt: 30),
        LedgerLine(acc: 'kcal', dir: -1, amt: 300),
      ]),
    ]);

    expect(migrateExerciseToInflow(d), isTrue);
    expect(ex.defaultDir, 1);
    expect(ex.goal.measure, Measure.inflow);
    expect(ex.inLabel, '運動');
    expect(ex.outLabel, '—');
    final lines = d.months['2026-11']!.events.single.lines;
    expect(lines.firstWhere((l) => l.acc == 'exercise').dir, 1);
    expect(lines.firstWhere((l) => l.acc == 'kcal').dir, -1, reason: '消耗的熱量仍是流出');
    expect(s.templates.first.lines.last.dir, 1);

    expect(migrateExerciseToInflow(d), isFalse, reason: '已升級的不再處理');
  });

  test('新的預設資料不需要升級', () {
    expect(migrateExerciseToInflow(LedgerData(settings: defaultSettings())), isFalse);
  });

  test('記一筆預設：JSON 往返；空的分頁設定不寫出', () {
    final s = defaultSettings()
      ..startTab = 'health'
      ..recordDefaults['out'] = TabDefaults(tags: ['餐飲'], need: Need.reducible, hiddenExtras: ['protein'])
      ..recordDefaults['food'] = TabDefaults();
    s.defaultsOf('health').account = 'sleep';
    final j = s.toJson();
    expect((j['recDef'] as Map)['tabs'], isNot(contains('food')));

    final back = LedgerSettings.fromJson(j, defaultSettings());
    expect(back.startTab, 'health');
    expect(back.recordDefaults['out']!.tags, ['餐飲']);
    expect(back.recordDefaults['out']!.need, Need.reducible);
    expect(back.recordDefaults['out']!.hiddenExtras, ['protein']);
    expect(back.recordDefaults['health']!.account, 'sleep');

    // 舊資料沒有 recDef 也能讀
    final old = Map<String, dynamic>.from(j)..remove('recDef');
    expect(LedgerSettings.fromJson(old, defaultSettings()).recordDefaults, isEmpty);
  });
}
