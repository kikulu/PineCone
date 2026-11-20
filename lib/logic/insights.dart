/// 報表用的分析：依標籤加總（圓餅圖）與生活關聯圖（知識圖譜）。
library;

import '../models/models.dart';
import 'ledger_math.dart';
import '../l10n/l10n.dart';

/// 某帳戶某方向（例如金錢支出 dir=-1、熱量攝取 dir=1）依標籤加總。
/// 一筆事件有多個標籤時分別計入每個標籤。
Map<String, double> sumByTag(Iterable<LedgerEvent> events, String accId, int dir, {String? untagged}) {
  final out = <String, double>{};
  for (final e in events) {
    double amt = 0;
    for (final l in e.lines) {
      if (l.acc == accId && (l.dir > 0) == (dir > 0)) amt += l.amt;
    }
    if (amt <= 0) continue;
    final tags = e.effectiveTags.isEmpty ? [untagged ?? tr.untagged] : e.effectiveTags;
    for (final t in tags) {
      out[t] = (out[t] ?? 0) + amt;
    }
  }
  return out;
}

/// 金錢支出依性質（必要／非必要／可降低／未設定）加總。
Map<String, double> sumByNeed(Iterable<LedgerEvent> events, {String? unset}) {
  final out = <String, double>{};
  for (final e in events) {
    for (final l in e.lines) {
      if (l.acc != 'money' || l.dir > 0) continue;
      final k = e.need?.label ?? unset ?? tr.unset;
      out[k] = (out[k] ?? 0) + l.amt;
    }
  }
  return out;
}

/// 金錢支出依地點加總；沒填地點的歸到 [unset]。
Map<String, double> sumByPlace(Iterable<LedgerEvent> events, {String? unset}) {
  final out = <String, double>{};
  for (final e in events) {
    for (final l in e.lines) {
      if (l.acc != 'money' || l.dir > 0) continue;
      final k = e.place ?? unset ?? tr.placeUnset;
      out[k] = (out[k] ?? 0) + l.amt;
    }
  }
  return out;
}

/// 圓餅圖切片：保留前 [maxSlices] 名，其餘合併為「其他」。
List<(String, double)> topSlices(Map<String, double> data, {int maxSlices = 6, String? other}) {
  final list = data.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
  if (list.length <= maxSlices) return [for (final e in list) (e.key, e.value)];
  final head = list.take(maxSlices - 1).toList();
  final rest = list.skip(maxSlices - 1).fold<double>(0, (s, e) => s + e.value);
  return [for (final e in head) (e.key, e.value), (other ?? tr.other, rest)];
}

enum NodeKind { account, tag }

class GraphNode {
  final String id;
  final NodeKind kind;
  final String key; // 帳戶 id 或標籤名稱
  final String label;
  final String icon;

  /// 出現在幾筆事件中。
  final int count;
  const GraphNode({
    required this.id,
    required this.kind,
    required this.key,
    required this.label,
    required this.icon,
    required this.count,
  });
}

class GraphEdge {
  final String a;
  final String b;

  /// 兩者同時出現在幾筆事件中。
  final int weight;
  const GraphEdge(this.a, this.b, this.weight);
}

class RelationGraph {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  const RelationGraph(this.nodes, this.edges);

  bool get isEmpty => nodes.isEmpty;

  GraphNode? node(String id) => nodes.where((n) => n.id == id).firstOrNull;

  /// 與某節點相連的邊（權重大到小）。
  List<GraphEdge> edgesOf(String id) =>
      edges.where((e) => e.a == id || e.b == id).toList()..sort((x, y) => y.weight.compareTo(x.weight));

  String other(GraphEdge e, String id) => e.a == id ? e.b : e.a;
}

String accountNodeId(String accId) => 'a:$accId';
String tagNodeId(String tag) => 't:$tag';

/// 建立生活關聯圖：節點為帳戶與最常用的標籤，邊為「同一筆事件中同時出現」的次數。
/// 帳戶—標籤的邊說明某類事情影響哪些資源；標籤—標籤的邊說明哪些情境常一起發生。
RelationGraph buildRelationGraph(
  Iterable<LedgerEvent> events,
  List<Account> accounts, {
  int maxTags = 12,
  String? Function(String tag)? tagIcon,
}) {
  final accById = {for (final a in accounts) a.id: a};
  final tagCount = <String, int>{};
  final accCount = <String, int>{};
  for (final e in events) {
    for (final t in e.effectiveTags.toSet()) {
      tagCount[t] = (tagCount[t] ?? 0) + 1;
    }
    for (final a in e.lines.map((l) => l.acc).toSet()) {
      if (accById.containsKey(a)) accCount[a] = (accCount[a] ?? 0) + 1;
    }
  }
  final topTags = (tagCount.keys.toList()..sort((a, b) => tagCount[b]!.compareTo(tagCount[a]!))).take(maxTags).toSet();

  final edgeW = <String, int>{};
  void link(String x, String y) {
    final k = x.compareTo(y) < 0 ? '$x|$y' : '$y|$x';
    edgeW[k] = (edgeW[k] ?? 0) + 1;
  }

  for (final e in events) {
    final tags = e.effectiveTags.where(topTags.contains).toSet().toList()..sort();
    final accs = e.lines.map((l) => l.acc).where(accById.containsKey).toSet();
    for (final t in tags) {
      for (final a in accs) {
        link(accountNodeId(a), tagNodeId(t));
      }
    }
    for (var i = 0; i < tags.length; i++) {
      for (var j = i + 1; j < tags.length; j++) {
        link(tagNodeId(tags[i]), tagNodeId(tags[j]));
      }
    }
  }

  final nodes = <GraphNode>[
    for (final a in accounts)
      if ((accCount[a.id] ?? 0) > 0)
        GraphNode(id: accountNodeId(a.id), kind: NodeKind.account, key: a.id, label: a.name, icon: a.icon, count: accCount[a.id]!),
    for (final t in topTags)
      GraphNode(id: tagNodeId(t), kind: NodeKind.tag, key: t, label: t, icon: tagIcon?.call(t) ?? '', count: tagCount[t]!),
  ];
  final edges = [
    for (final e in edgeW.entries) GraphEdge(e.key.split('|')[0], e.key.split('|')[1], e.value),
  ];
  return RelationGraph(nodes, edges);
}

/// 某標籤相關事件中，各帳戶的流入／流出（關聯圖節點詳情）。
Map<String, FlowSum> tagProfile(Iterable<LedgerEvent> events, String tag) {
  final related = events.where((e) => e.effectiveTags.contains(tag)).toList();
  final ids = {for (final e in related) for (final l in e.lines) l.acc};
  return {for (final id in ids) id: sumAccount(id, related)};
}
