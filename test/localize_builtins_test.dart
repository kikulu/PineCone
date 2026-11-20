import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/data/localize_builtins.dart';
import 'package:pinecone/l10n/l10n.dart';
import 'package:pinecone/models/models.dart';

void main() {
  const zh = SZhTw(), en = SEn(), ja = SJa();

  LedgerData sample() {
    final s = defaultSettings(zh);
    s.tags['out']!.add(TagDef('我的標籤', '⭐'));
    s.accounts.firstWhere((a) => a.id == 'water').name = '喝水量'; // 使用者改過的名稱
    s.recordDefaults['out'] = TabDefaults(tags: [zh.tagDining]);
    final d = LedgerData(settings: s);
    d.months['2026-11'] = MonthBook(events: [
      LedgerEvent(
        id: 'e1',
        time: DateTime(2026, 11, 3, 12),
        title: zh.tplBeefNoodles,
        tags: [zh.tagDining, zh.tagLunch, '我的標籤'],
        place: '永康街',
        lines: [LedgerLine(acc: 'money', dir: -1, amt: 150, cat: zh.tagDining)],
      ),
    ]);
    return d;
  }

  test('切到英文：內建標籤、範本、帳戶、指標換成英文，自訂的不動', () {
    final d = sample();
    expect(localizeBuiltinNames(d, en), isTrue);
    final e = d.months['2026-11']!.events.single;
    expect(e.tags, [en.tagDining, en.tagLunch, '我的標籤']);
    expect(e.lines.single.cat, en.tagDining);
    expect(e.title, zh.tplBeefNoodles, reason: '紀錄標題是使用者的資料，不翻譯');
    expect(e.place, '永康街');

    final s = d.settings;
    expect(s.tags['out']!.map((t) => t.name), containsAll([en.tagDining, en.tagRent, '我的標籤']));
    expect(s.tags['food']!.first.name, en.tagBreakfast);
    expect(s.templates.first.name, en.tplBeefNoodles);
    expect(s.templates.first.tags, [en.tagDining, en.tagLunch]);
    expect(s.accounts.firstWhere((a) => a.id == 'money').name, en.dMoney);
    expect(s.accounts.firstWhere((a) => a.id == 'money').unit, zh.dMoneyUnit, reason: '幣別單位不換');
    expect(s.accounts.firstWhere((a) => a.id == 'water').name, '喝水量');
    expect(s.metrics.firstWhere((m) => m.id == 'weight').name, en.dWeight);
    expect(s.recordDefaults['out']!.tags, [en.tagDining]);
  });

  test('可重複呼叫；再切回中文、切到日文都正確', () {
    final d = sample();
    localizeBuiltinNames(d, en);
    expect(localizeBuiltinNames(d, en), isFalse);
    localizeBuiltinNames(d, zh);
    expect(d.months['2026-11']!.events.single.tags, [zh.tagDining, zh.tagLunch, '我的標籤']);
    localizeBuiltinNames(d, ja);
    expect(d.settings.tags['sport']!.map((t) => t.name), contains(ja.tagRun));
  });

  test('換名後同一分頁重複的標籤只留一個', () {
    final d = sample();
    d.settings.tags['out']!.add(TagDef(en.tagLunch)); // 已有英文的 Lunch，同時也有中文的午餐
    localizeBuiltinNames(d, en);
    final names = d.settings.tags['out']!.map((t) => t.name).toList();
    expect(names.where((n) => n == en.tagLunch), hasLength(1));
  });

  test('四種語言的內建標籤名稱沒有互相衝突', () {
    final n = BuiltinNames.to(en);
    for (final s in const <S>[zh, en, SKo(), ja]) {
      for (final t in defaultSettings(s).tags.values.expand((l) => l)) {
        expect(n.tags.containsKey(t.name), isTrue, reason: '${t.name} 對照不到');
      }
    }
  });
}
