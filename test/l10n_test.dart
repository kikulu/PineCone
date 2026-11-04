import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/logic/dates.dart';
import 'package:pinecone/logic/quick_parser.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/models/record_tab.dart';

void main() {
  tearDown(() => L10n.current = const SZhTw());

  test('四種語言的字串表都能取用，語系正確', () {
    const all = <S>[SZhTw(), SEn(), SKo(), SJa()];
    expect(all.map((s) => s.locale.languageCode), ['zh', 'en', 'ko', 'ja']);
    for (final s in all) {
      expect(s.save, isNotEmpty);
      expect(s.recordsCount(3), contains('3'));
      expect(s.monthDay(11, 4), contains('4'));
      expect(s.weekdaysMonFirst.split(','), hasLength(7));
      expect(s.weekdaysSunFirstShort.split(','), hasLength(7));
      expect(s.monthsShort.split(','), hasLength(12));
      expect(s.quickExamples.split('|'), hasLength(5));
    }
    expect(const SEn().monthDay(11, 4), 'Nov 4');
    expect(const SEn().dMoneyUnit, r'$');
  });

  test('跟隨系統：依裝置語言，不支援的用英文', () {
    expect(AppLanguage.system.resolve(const Locale('zh', 'TW')), AppLanguage.zhTW);
    expect(AppLanguage.system.resolve(const Locale('ko')), AppLanguage.ko);
    expect(AppLanguage.system.resolve(const Locale('ja', 'JP')), AppLanguage.ja);
    expect(AppLanguage.system.resolve(const Locale('fr')), AppLanguage.en);
    expect(AppLanguage.ja.resolve(const Locale('fr')), AppLanguage.ja);
    expect(AppLanguage.fromId('ko'), AppLanguage.ko);
    expect(AppLanguage.fromId('xx'), AppLanguage.system);
  });

  test('介面名稱跟著語言變，CSV 用的繁中名稱固定', () {
    L10n.current = const SEn();
    expect(Need.reducible.label, 'Reducible');
    expect(Need.reducible.zh, '可降低');
    expect(Need.fromId('Reducible'), Need.reducible);
    expect(Need.fromId('可降低'), Need.reducible);
    expect(recordTabs.first.name, 'Expense');
    expect(recordTabs.first.zh, '支出');
    expect(dayLabel(DateTime(2026, 11, 4), now: DateTime(2026, 11, 4)), 'Today Wed, Nov 4');
  });

  test('英文預設資料：一句話記帳的單位對得到帳戶', () {
    L10n.current = const SEn();
    final s = defaultSettings();
    expect(s.accounts.firstWhere((a) => a.id == 'exercise').unit, 'min');
    final r = parseQuick('Running 40min', settings: s)!;
    expect(r.lines.single.acc, 'exercise');
    expect(r.lines.single.amt, 40);
    final income = parseQuick('Bonus 300', settings: s)!;
    expect(income.lines.single.dir, 1);
  });

  test('同義單位', () {
    expect(canonUnit('分鐘'), canonUnit('min'));
    expect(canonUnit('분'), canonUnit('分'));
    expect(canonUnit('時間'), canonUnit('小時'));
    expect(canonUnit('円'), canonUnit('元'));
    expect(canonUnit('xyz'), 'xyz');
  });
}
