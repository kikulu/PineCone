import 'package:flutter_test/flutter_test.dart';
import 'package:pinecone/data/defaults.dart';
import 'package:pinecone/data/ledger_repository.dart';
import 'package:pinecone/models/models.dart';
import 'package:pinecone/state/ledger_store.dart';
import 'package:pinecone/ui/common/tag_selector.dart';
import 'package:pinecone/ui/record/quick_entry.dart';

LedgerStore newStore() => LedgerStore(MemoryLedgerRepository(), saveDelay: Duration.zero);

LedgerEvent spend(String id, DateTime t, List<String> tags, {String? place}) => LedgerEvent(
      id: id,
      time: t,
      title: tags.first,
      tab: 'out',
      tags: tags,
      place: place,
      lines: [LedgerLine(acc: 'money', dir: -1, amt: 100, cat: tags.first)],
    );

void main() {
  group('常用標籤排名', () {
    test('次數多、時間近的排前面；只看同一分頁', () {
      final s = newStore();
      final now = DateTime.now();
      // 「咖啡」很久以前用了 5 次；「午餐」最近用了 3 次；「晚餐」最近 1 次
      for (var i = 0; i < 5; i++) {
        s.addEvent(spend('old$i', now.subtract(Duration(days: 400 + i)), ['咖啡']));
      }
      for (var i = 0; i < 3; i++) {
        s.addEvent(spend('new$i', now.subtract(Duration(days: i)), ['午餐']));
      }
      s.addEvent(spend('d', now, ['晚餐']));
      s.addEvent(LedgerEvent(
        id: 'sport',
        time: now,
        title: 'run',
        tab: 'sport',
        tags: ['跑步'],
        lines: [LedgerLine(acc: 'exercise', dir: 1, amt: 30)],
      ));
      final r = rankedTags(s, 'out');
      expect(r.first, '午餐');
      expect(r.indexOf('晚餐'), lessThan(r.indexOf('咖啡')), reason: '400 天前的 5 次比不上今天的 1 次');
      expect(r, isNot(contains('跑步')));
      expect(rankedTags(s, 'sport'), ['跑步']);
    });
  });

  group('逐字搜尋標籤', () {
    test('完全相同 → 開頭 → 包含 → 大類名稱', () {
      final s = newStore();
      s.addTag('out', TagDef('早午餐'));
      final r = searchTags(s, '午餐');
      expect(r.first.name, '午餐');
      expect(r.map((t) => t.name), contains('早午餐'));
      expect(searchTags(s, ''), isEmpty);
      // 打大類名稱（繁中「行」）也找得到這一類的標籤
      final transport = searchTags(s, '行', limit: 100);
      expect(transport.where((t) => t.group == 'transport'), isNotEmpty);
    });

    test('每多打一個字，結果只會更少或相同', () {
      final s = newStore();
      final a = searchTags(s, '餐', limit: 100).length;
      final b = searchTags(s, '餐飲', limit: 100).length;
      expect(b, lessThanOrEqualTo(a));
    });
  });

  group('常用地點', () {
    test('JSON 往返', () {
      final st = defaultSettings();
      st.places.add(PlaceDef(' 全家 ', tags: ['便利商店'], icon: '🏪'));
      final back = LedgerSettings.fromJson(st.toJson(), defaultSettings());
      expect(back.places.single.name, '全家');
      expect(back.places.single.tags, ['便利商店']);
      expect(back.places.single.icon, '🏪');
      expect(back.placeNamed('全家')?.name, '全家');
      expect(LedgerSettings.fromJson(defaultSettings().toJson(), defaultSettings()).places, isEmpty);
    });

    test('加入、同名更新標籤、移除與復原、排序', () {
      final s = newStore();
      s.savePlace('全家', tags: ['便利商店']);
      s.savePlace('星巴克');
      s.savePlace('全家', tags: ['早餐']);
      expect(s.settings.places.map((p) => p.name), ['全家', '星巴克']);
      expect(s.settings.placeNamed('全家')!.tags, ['早餐']);
      s.reorderPlaces(1, 0);
      expect(s.settings.places.first.name, '星巴克');
      // onReorderItem 的 to 已扣掉移除的那一格：把第一個移到最後 = (0, 1)
      s.reorderPlaces(0, 1);
      expect(s.settings.places.map((p) => p.name), ['全家', '星巴克']);
      s.reorderPlaces(1, 0);
      final p = s.settings.places.first;
      final at = s.removePlace(p);
      expect(s.settings.places.map((p) => p.name), ['全家']);
      s.restorePlace(at, p);
      expect(s.settings.places.first.name, '星巴克');
    });

    test('建議：常用地點在前，再接最近用過、還沒加入的；紀錄常出現的可一鍵加入', () {
      final s = newStore();
      final now = DateTime.now();
      s.addEvent(spend('1', now.subtract(const Duration(days: 2)), ['午餐'], place: '麥當勞'));
      s.addEvent(spend('2', now.subtract(const Duration(days: 1)), ['午餐'], place: '麥當勞'));
      s.addEvent(spend('3', now, ['咖啡'], place: '星巴克'));
      s.savePlace('全家');
      expect(s.placeSuggestions(), [('全家', true), ('星巴克', false), ('麥當勞', false)]);
      expect(s.placeSuggestions(query: '麥'), [('麥當勞', false)]);
      expect(s.frequentUnsavedPlaces().first, ('麥當勞', 2));
      s.savePlace('麥當勞');
      expect(s.frequentUnsavedPlaces().map((e) => e.$1), ['星巴克']);
    });

    test('一句話記帳 @常用地點 會帶入它的預設標籤', () {
      final s = newStore();
      s.savePlace('全家', tags: ['便利商店']);
      final e = buildQuickEvent(s, '飯糰 45 @全家 #早餐')!.event!;
      expect(e.place, '全家');
      expect(e.tags, containsAll(['早餐', '便利商店']));
    });
  });
}
