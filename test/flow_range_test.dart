import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/logic/dates.dart';

void main() {
  // 2026-11-30 是週一
  final d = DateTime(2026, 11, 30, 15, 20);

  test('範圍：日、週（週一起算）、月、年', () {
    expect(rangeSpan(FlowRange.day, d).start, DateTime(2026, 11, 30));
    expect(rangeSpan(FlowRange.week, d).start, DateTime(2026, 11, 30));
    expect(rangeSpan(FlowRange.week, DateTime(2026, 12, 6)).start, DateTime(2026, 11, 30), reason: '週日屬於同一週');
    expect(rangeSpan(FlowRange.month, d).end, DateTime(2026, 12));
    expect(rangeSpan(FlowRange.year, d).start, DateTime(2026));
  });

  test('上下週、上下月、跨年', () {
    expect(shiftRange(FlowRange.day, d, 1), DateTime(2026, 12, 1));
    expect(shiftRange(FlowRange.week, d, -1), DateTime(2026, 11, 23));
    expect(shiftRange(FlowRange.week, d, 5), DateTime(2027, 1, 4));
    expect(shiftRange(FlowRange.month, d, 2), DateTime(2027, 1));
    expect(shiftRange(FlowRange.month, DateTime(2026, 1, 31), -1), DateTime(2025, 12));
    expect(shiftRange(FlowRange.year, d, -1), DateTime(2025));
  });

  test('標題：週不在今年時加年份', () {
    final now = DateTime(2026, 11, 30);
    expect(rangeLabel(FlowRange.week, d, now: now), '11/30 - 12/6');
    expect(rangeLabel(FlowRange.week, DateTime(2026, 12, 30), now: now), contains('2026'), reason: '跨到 2027 的週');
    expect(rangeLabel(FlowRange.month, d, now: now), '2026年11月');
    expect(rangeLabel(FlowRange.year, d, now: now), '2026年');
    expect(rangeLabel(FlowRange.day, d, now: now), startsWith('今天'));
  });
}
