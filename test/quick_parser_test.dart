import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/logic/quick_parser.dart';

void main() {
  final s = defaultSettings();
  QuickResult? p(String t) => parseQuick(t, settings: s);

  test('範本名稱 + 金額：一次產生多筆分錄', () {
    final r = p('牛肉麵180')!;
    expect(r.title, '牛肉麵');
    expect(r.lines.length, 3);
    expect(r.lines.firstWhere((l) => l.acc == 'money').amt, 180);
    expect(r.lines.firstWhere((l) => l.acc == 'kcal').amt, 650);
    expect(r.tags, containsAll(['餐飲', '午餐']));
  });

  test('沒有範本：記成金錢支出並帶入 #標籤', () {
    final r = p('咖啡 85 #飲料')!;
    expect(r.title, '咖啡');
    expect(r.lines.single.acc, 'money');
    expect(r.lines.single.dir, -1);
    expect(r.lines.single.amt, 85);
    expect(r.tags, ['飲料']);
  });

  test('收入關鍵字', () {
    final r = p('年終獎金 50000')!;
    expect(r.lines.single.dir, 1);
    expect(r.tab, 'in');
  });

  test('單位對應帳戶', () {
    final r = p('游泳 40分鐘')!;
    expect(r.lines.single.acc, 'exercise');
    expect(r.lines.single.dir, 1); // 運動時間是累加
    expect(r.lines.single.amt, 40);
  });

  test('只有名稱時需要編輯器', () {
    expect(p('不知道是什麼')!.needsEditor, isTrue);
    expect(p('   '), isNull);
  });

  test('沒寫單位：依名稱記到睡眠、喝水，不會記成花錢', () {
    final sleep = p('睡眠 7.5')!;
    expect(sleep.lines.single.acc, 'sleep');
    expect(sleep.lines.single.dir, 1);
    expect(sleep.lines.single.amt, 7.5);
    expect(p('午睡 1')!.lines.single.acc, 'sleep');
    expect(p('喝水 300')!.lines.single.acc, 'water');
    // 不相干的名稱仍然是金錢支出
    expect(p('睡衣 500')!.lines.single.acc, 'money');
  });

  group('地點 @', () {
    test('「咖啡 85 @星巴克 #可降低」：地點、金額、性質', () {
      final r = p('咖啡 85 @星巴克 #可降低')!;
      expect(r.title, '咖啡');
      expect(r.place, '星巴克');
      expect(r.lines.single.amt, 85);
      expect(r.tags, contains('可降低'));
    });

    test('@ 緊接在數字或 # 前後也認得', () {
      final r = p('咖啡85@星巴克#可降低')!;
      expect(r.place, '星巴克');
      expect(r.lines.single.amt, 85);
      expect(r.tags, ['可降低']);
    });

    test('收入的來源', () {
      final r = p('薪水 40000 @公司')!;
      expect(r.place, '公司');
      expect(r.lines.first.dir, 1);
    });

    test('沒寫 @ 時沿用範本的地點；email 不當地點', () {
      final settings = defaultSettings();
      settings.templates.first.place = '老王牛肉麵';
      final r = parseQuick('${settings.templates.first.name} 160', settings: settings)!;
      expect(r.place, '老王牛肉麵');
      expect(p('a@b.com 100')?.place, isNull);
    });
  });
}
