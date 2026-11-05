import 'dart:ui' show Color;

import '../l10n/l10n.dart';
import 'models.dart';

/// 附加分錄：例如記支出時順便記熱量。
class ExtraLine {
  final String acc;
  final int dir;
  final String _zh;
  const ExtraLine(this.acc, this.dir, this._zh);

  /// 介面顯示名稱（依目前語言）。
  String get label => switch ((acc, dir)) {
        ('kcal', > 0) => tr.xKcal,
        ('kcal', _) => tr.xBurned,
        ('protein', _) => tr.xProtein,
        ('money', _) => tr.xSpend,
        ('water', _) => tr.xWater,
        _ => _zh,
      };
}

/// 「記一筆」頁面上的分頁設定。
class RecordTab {
  final String id;

  /// 繁中名稱（固定，不翻譯）。
  final String zh;

  /// 介面顯示名稱（依目前語言）。
  String get name => switch (id) {
        'out' => tr.tabOut,
        'in' => tr.tabIn,
        'food' => tr.tabFood,
        'sport' => tr.tabSport,
        'health' => tr.tabHealth,
        _ => zh,
      };

  /// 主分錄的帳戶；null 表示由使用者在「記錄項目」選擇（健康分頁）。
  final String? acc;
  final int dir;
  final Color color;
  final String icon;
  final List<ExtraLine> extras;

  const RecordTab({
    required this.id,
    required this.zh,
    required this.acc,
    required this.dir,
    required this.color,
    required this.icon,
    required this.extras,
  });
}

/// 固定帳戶以外的帳戶，會出現在健康分頁的「記錄項目」。
/// 支出標籤的八大類（依顯示順序）。
const tagGroups = ['food', 'clothing', 'housing', 'transport', 'education', 'fun', 'medical', 'other'];

String tagGroupName(String id) => switch (id) {
      'food' => tr.grpFood,
      'clothing' => tr.grpClothing,
      'housing' => tr.grpHousing,
      'transport' => tr.grpTransport,
      'education' => tr.grpEducation,
      'fun' => tr.grpFun,
      'medical' => tr.grpMedical,
      'other' => tr.grpOther,
      _ => id,
    };

/// 依大類分組標籤；沒有大類的放最後一組（key 為空字串）。保留各組內原本的順序。
List<(String, List<TagDef>)> groupTags(List<TagDef> tags) {
  final out = <(String, List<TagDef>)>[];
  final keys = [...tagGroups, for (final t in tags) if (!tagGroups.contains(t.group) && t.group.isNotEmpty) t.group];
  for (final g in {...keys, ''}) {
    final list = tags.where((t) => t.group == g).toList();
    if (list.isNotEmpty) out.add((g, list));
  }
  return out;
}

const coreAccountIds = {'money', 'kcal', 'exercise'};

const recordTabs = <RecordTab>[
  RecordTab(
    id: 'out',
    zh: '支出',
    acc: 'money',
    dir: -1,
    color: Color(0xFFF0694F),
    icon: '🧾',
    extras: [ExtraLine('kcal', 1, '熱量'), ExtraLine('protein', 1, '蛋白質')],
  ),
  RecordTab(id: 'in', zh: '收入', acc: 'money', dir: 1, color: Color(0xFF16A37A), icon: '💰', extras: []),
  RecordTab(
    id: 'food',
    zh: '飲食',
    acc: 'kcal',
    dir: 1,
    color: Color(0xFFF5A524),
    icon: '🍽️',
    // 飲食、運動、健康只放同方向的附加欄位，不放反向（例如花費），避免畫面太複雜
    extras: [ExtraLine('protein', 1, '蛋白質'), ExtraLine('water', 1, '水分')],
  ),
  RecordTab(
    id: 'sport',
    zh: '運動',
    acc: 'exercise',
    dir: 1,
    color: Color(0xFF3B9CF0),
    icon: '🏃',
    extras: [],
  ),
  RecordTab(
    id: 'health',
    zh: '健康',
    acc: null,
    dir: 1,
    color: Color(0xFF9B7CF0),
    icon: '🌿',
    extras: [],
  ),
];

RecordTab tabById(String? id) => recordTabs.firstWhere((t) => t.id == id, orElse: () => recordTabs.first);
