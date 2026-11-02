import '../models/models.dart';

/// 預設設定。每次呼叫都回傳新物件，避免共用可變狀態。
LedgerSettings defaultSettings() {
  List<TagDef> tags(List<List<String>> l) => l.map((e) => TagDef(e[0], e[1])).toList();
  LedgerLine ln(String acc, int dir, double amt, [String cat = '']) =>
      LedgerLine(acc: acc, dir: dir, amt: amt, cat: cat);

  return LedgerSettings(
    accounts: [
      Account(
          id: 'money', name: '金錢', unit: '元', icon: '💰', inLabel: '收入', outLabel: '支出', defaultDir: -1,
          goal: Goal(measure: Measure.outflow, kind: GoalKind.max, value: 20000, period: Period.month)),
      Account(
          id: 'kcal', name: '熱量', unit: 'kcal', icon: '🔥', inLabel: '攝取', outLabel: '消耗', base: 1500,
          goal: Goal(measure: Measure.inflow, kind: GoalKind.max, value: 2000)),
      Account(
          id: 'protein', name: '蛋白質', unit: 'g', icon: '🥚', inLabel: '攝取', outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 100)),
      Account(
          id: 'water', name: '喝水', unit: 'ml', icon: '💧', inLabel: '喝水', outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 2000)),
      Account(
          id: 'exercise', name: '運動', unit: '分', icon: '🏃', inLabel: '—', outLabel: '運動', defaultDir: -1,
          goal: Goal(measure: Measure.outflow, kind: GoalKind.min, value: 30)),
      Account(
          id: 'sleep', name: '睡眠', unit: '小時', icon: '😴', inLabel: '睡眠', outLabel: '—',
          goal: Goal(measure: Measure.inflow, kind: GoalKind.min, value: 7)),
    ],
    metrics: [
      Metric(id: 'weight', name: '體重', unit: 'kg'),
      Metric(id: 'mood', name: '心情', scale: 5),
    ],
    templates: [
      Template(id: 't1', name: '牛肉麵', icon: '🍜', tab: 'out', tags: ['餐飲', '午餐'], lines: [
        ln('money', -1, 150, '餐飲'), ln('kcal', 1, 650, '餐飲'), ln('protein', 1, 30, '餐飲')]),
      Template(id: 't2', name: '超商早餐', icon: '🥐', tab: 'out', tags: ['餐飲', '早餐'], lines: [
        ln('money', -1, 79, '餐飲'), ln('kcal', 1, 450, '餐飲'), ln('protein', 1, 15, '餐飲')]),
      Template(id: 't3', name: '喝水500', icon: '💧', tab: 'health', lines: [ln('water', 1, 500)]),
      Template(id: 't4', name: '健身房1小時', icon: '🏋️', tab: 'sport', tags: ['重訓'], lines: [
        ln('exercise', -1, 60, '重訓'), ln('kcal', -1, 400, '重訓'), ln('money', -1, 100, '重訓')]),
      Template(id: 't5', name: '慢跑30分', icon: '🏃', tab: 'sport', tags: ['跑步'], lines: [
        ln('exercise', -1, 30, '跑步'), ln('kcal', -1, 300, '跑步')]),
      Template(id: 't6', name: '睡覺7小時', icon: '😴', tab: 'health', lines: [ln('sleep', 1, 7)]),
      Template(id: 't7', name: '薪水', icon: '💼', tab: 'in', tags: ['薪資'], lines: [ln('money', 1, 40000, '薪資')]),
    ],
    tags: {
      'out': tags([['餐飲', '🍜'], ['交通', '🚇'], ['購物', '🛍️'], ['日用', '🧻'], ['居家', '🏠'], ['娛樂', '🎮'], ['醫療', '💊'], ['學習', '📚'], ['社交', '🎉'], ['訂閱', '📱']]),
      'in': tags([['薪資', '💼'], ['獎金', '🎁'], ['投資', '📈'], ['兼職', '🧑‍💻'], ['退款', '↩️'], ['紅包', '🧧']]),
      'food': tags([['早餐', '🥐'], ['午餐', '🍱'], ['晚餐', '🍲'], ['點心', '🍰'], ['飲料', '🧋'], ['宵夜', '🌙'], ['外食', '🍽️'], ['自煮', '🍳']]),
      'sport': tags([['跑步', '🏃'], ['重訓', '🏋️'], ['游泳', '🏊'], ['單車', '🚴'], ['瑜伽', '🧘'], ['走路', '🚶'], ['球類', '⚽']]),
      'health': tags([['起床', '🌅'], ['睡前', '🌙'], ['保健品', '💊'], ['補記', '📝']]),
    },
  );
}
