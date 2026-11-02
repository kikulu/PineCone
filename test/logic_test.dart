import 'package:flutter_test/flutter_test.dart';
import 'package:life_ledger/logic/dates.dart';
import 'package:life_ledger/logic/expression.dart';
import 'package:life_ledger/logic/ledger_math.dart';
import 'package:life_ledger/models/models.dart';

LedgerEvent ev(DateTime t, List<LedgerLine> lines, {List<String>? tags}) =>
    LedgerEvent(id: '${t.millisecondsSinceEpoch}', time: t, title: 'x', lines: lines, tags: tags);

void main() {
  group('expression', () {
    test('加減運算', () {
      expect(evalExpression('120+30-10'), 140);
      expect(evalExpression(''), 0);
      expect(evalExpression('12.5'), 12.5);
    });

    test('按鍵規則', () {
      var s = '';
      for (final k in ['0', '5', '+', '+', '3', '.', '.', '5']) {
        s = applyKey(s, k);
      }
      expect(s, '5+3.5');
      expect(applyKey('', '+'), '');
      expect(applyKey('', '.'), '0.');
      expect(applyKey('12', '⌫'), '1');
      expect(hasOperator('5+3'), isTrue);
      expect(hasOperator('53'), isFalse);
    });
  });

  group('dates', () {
    test('週一起算', () {
      final w = weekSpan(DateTime(2026, 11, 2)); // 週一
      expect(w.start, DateTime(2026, 11, 2));
      expect(w.end, DateTime(2026, 11, 9));
      final w2 = weekSpan(DateTime(2026, 11, 1)); // 週日
      expect(w2.start, DateTime(2026, 10, 26));
    });

    test('跨月區間的月份鍵', () {
      final s = DateSpan(DateTime(2026, 10, 27), DateTime(2026, 11, 3));
      expect(s.monthKeys.toList(), ['2026-10', '2026-11']);
      expect(monthSpan(DateTime(2026, 12, 5)).end, DateTime(2027, 1));
    });
  });

  group('ledger math', () {
    final d = DateTime(2026, 11, 2, 12);
    final events = [
      ev(d, [
        LedgerLine(acc: 'money', dir: -1, amt: 150),
        LedgerLine(acc: 'kcal', dir: 1, amt: 650),
      ], tags: ['餐飲', '午餐']),
      ev(d, [LedgerLine(acc: 'kcal', dir: -1, amt: 300)]),
      ev(d, [LedgerLine(acc: 'money', dir: 1, amt: 1000)]),
    ];

    test('流入流出加總', () {
      final k = sumAccount('kcal', events);
      expect(k.inflow, 650);
      expect(k.outflow, 300);
      expect(k.net, 350);
      expect(sumAccount('money', events).measure(Measure.outflow), 150);
    });

    test('目標進度', () {
      final g = Goal(measure: Measure.inflow, kind: GoalKind.max, value: 600);
      final p = GoalProgress(650, g);
      expect(p.over, isTrue);
      expect(p.ratio, 1);
      expect(p.hint((v) => v.toStringAsFixed(0)), '超出 50');
      final m = GoalProgress(30, Goal(kind: GoalKind.min, value: 30));
      expect(m.done, isTrue);
    });

    test('支出標籤分別計入', () {
      final t = moneyOutByTag(events);
      expect(t['餐飲'], 150);
      expect(t['午餐'], 150);
      expect(t.containsKey('未加標籤'), isFalse);
    });
  });
}
