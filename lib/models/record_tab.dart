import 'dart:ui' show Color;

/// 附加分錄：例如記支出時順便記熱量。
class ExtraLine {
  final String acc;
  final int dir;
  final String label;
  const ExtraLine(this.acc, this.dir, this.label);
}

/// 「記一筆」頁面上的分頁設定。
class RecordTab {
  final String id;
  final String name;

  /// 主分錄的帳戶；null 表示由使用者在「記錄項目」選擇（健康分頁）。
  final String? acc;
  final int dir;
  final Color color;
  final String icon;
  final List<ExtraLine> extras;

  const RecordTab({
    required this.id,
    required this.name,
    required this.acc,
    required this.dir,
    required this.color,
    required this.icon,
    required this.extras,
  });
}

/// 固定帳戶以外的帳戶，會出現在健康分頁的「記錄項目」。
const coreAccountIds = {'money', 'kcal', 'exercise'};

const recordTabs = <RecordTab>[
  RecordTab(
    id: 'out',
    name: '支出',
    acc: 'money',
    dir: -1,
    color: Color(0xFFF0694F),
    icon: '🧾',
    extras: [ExtraLine('kcal', 1, '熱量'), ExtraLine('protein', 1, '蛋白質')],
  ),
  RecordTab(id: 'in', name: '收入', acc: 'money', dir: 1, color: Color(0xFF16A37A), icon: '💰', extras: []),
  RecordTab(
    id: 'food',
    name: '飲食',
    acc: 'kcal',
    dir: 1,
    color: Color(0xFFF5A524),
    icon: '🍽️',
    extras: [ExtraLine('money', -1, '花費'), ExtraLine('protein', 1, '蛋白質'), ExtraLine('water', 1, '水分')],
  ),
  RecordTab(
    id: 'sport',
    name: '運動',
    acc: 'exercise',
    dir: -1,
    color: Color(0xFF3B9CF0),
    icon: '🏃',
    extras: [ExtraLine('kcal', -1, '消耗'), ExtraLine('money', -1, '花費')],
  ),
  RecordTab(
    id: 'health',
    name: '健康',
    acc: null,
    dir: 1,
    color: Color(0xFF9B7CF0),
    icon: '🌿',
    extras: [ExtraLine('money', -1, '花費')],
  ),
];

RecordTab tabById(String? id) => recordTabs.firstWhere((t) => t.id == id, orElse: () => recordTabs.first);
