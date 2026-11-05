import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/insights.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../../l10n/l10n.dart';

/// 環狀圓餅圖 + 圖例。點圖例或切片可凸顯。
class DonutChart extends StatefulWidget {
  const DonutChart({super.key, required this.slices, required this.unit, this.centerLabel});
  final List<(String, double)> slices;
  final String unit;
  final String? centerLabel;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> {
  int? focus;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final total = widget.slices.fold<double>(0, (s, e) => s + e.$2);
    final f = focus != null && focus! < widget.slices.length ? focus : null;
    return Row(children: [
      SizedBox(
        width: 150,
        height: 150,
        child: GestureDetector(
          onTapUp: (d) {
            final i = _hitSlice(d.localPosition, const Size(150, 150), total);
            setState(() => focus = i == focus ? null : i);
          },
          child: CustomPaint(
            painter: _DonutPainter(widget.slices, total, f, p.soft, p.chart),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                MuteText(f == null ? (widget.centerLabel ?? tr.total) : widget.slices[f].$1, size: 11),
                Text(fmt(f == null ? total : widget.slices[f].$2),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                MuteText(f == null ? widget.unit : '${(widget.slices[f].$2 / total * 100).round()}%', size: 11),
              ]),
            ),
          ),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(children: [
          for (var i = 0; i < widget.slices.length; i++)
            InkWell(
              onTap: () => setState(() => focus = focus == i ? null : i),
              child: Opacity(
                opacity: f == null || f == i ? 1 : .4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: p.chartColor(i), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.slices[i].$1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                    Text('${(widget.slices[i].$2 / total * 100).round()}%',
                        style: TextStyle(fontSize: 12, color: p.mute)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }

  int? _hitSlice(Offset pos, Size size, double total) {
    if (total <= 0) return null;
    final c = size.center(Offset.zero);
    final v = pos - c;
    final r = v.distance;
    if (r < size.width * .28 || r > size.width / 2) return null;
    var ang = math.atan2(v.dy, v.dx) + math.pi / 2; // 從 12 點鐘方向順時針
    if (ang < 0) ang += math.pi * 2;
    double acc = 0;
    for (var i = 0; i < widget.slices.length; i++) {
      acc += widget.slices[i].$2 / total * math.pi * 2;
      if (ang <= acc) return i;
    }
    return null;
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.total, this.focus, this.track, this.colors);
  final List<(String, double)> slices;
  final double total;
  final int? focus;
  final Color track;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    const thick = 22.0;
    final rect = Rect.fromCircle(center: c, radius: r - thick / 2 - 4);
    if (total <= 0) {
      canvas.drawCircle(c, r - thick / 2 - 4, Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = thick);
      return;
    }
    var start = -math.pi / 2;
    const gap = 0.025;
    for (var i = 0; i < slices.length; i++) {
      final sweep = slices[i].$2 / total * math.pi * 2;
      final on = focus == null || focus == i;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: on ? 1 : .3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = focus == i ? thick + 6 : thick;
      canvas.drawArc(rect, start + (slices.length > 1 ? gap / 2 : 0),
          math.max(0.001, sweep - (slices.length > 1 ? gap : 0)), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.focus != focus || old.total != total || old.slices != slices || old.colors != colors;
}

/// 生活關聯圖（知識圖譜）：內圈是帳戶，外圈是標籤，線越粗代表一起出現越多次。
/// 點節點會凸顯它的關聯，並回呼 [onSelect]。
class RelationGraphView extends StatelessWidget {
  const RelationGraphView({super.key, required this.graph, required this.selected, required this.onSelect});
  final RelationGraph graph;
  final String? selected;
  final ValueChanged<String?> onSelect;

  static const height = 340.0;

  /// 版面：帳戶平均分布在內圈；標籤放在外圈，依「關聯最強的帳戶」的角度排序，讓同類標籤靠在一起。
  static Map<String, Offset> layout(RelationGraph g, Size size) {
    final c = size.center(Offset.zero);
    final r1 = math.min(size.width, size.height) * .2;
    final r2 = math.min(size.width / 2 - 46, size.height / 2 - 24);
    final accs = g.nodes.where((n) => n.kind == NodeKind.account).toList();
    final tags = g.nodes.where((n) => n.kind == NodeKind.tag).toList();
    final pos = <String, Offset>{};
    final accAngle = <String, double>{};
    for (var i = 0; i < accs.length; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / math.max(1, accs.length);
      accAngle[accs[i].id] = a;
      pos[accs[i].id] = accs.length == 1 ? c : c + Offset(math.cos(a), math.sin(a)) * r1;
    }
    double anchor(GraphNode t) {
      final es = g.edgesOf(t.id).where((e) => accAngle.containsKey(g.other(e, t.id)));
      if (es.isEmpty) return 99;
      return accAngle[g.other(es.first, t.id)]!;
    }

    tags.sort((x, y) {
      final d = anchor(x).compareTo(anchor(y));
      return d != 0 ? d : y.count.compareTo(x.count);
    });
    for (var i = 0; i < tags.length; i++) {
      final a = -math.pi / 2 + (i + .5) * 2 * math.pi / math.max(1, tags.length);
      pos[tags[i].id] = c + Offset(math.cos(a), math.sin(a)) * r2;
    }
    return pos;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, height);
      final pos = layout(graph, size);
      return GestureDetector(
        onTapUp: (d) {
          String? hit;
          var best = 30.0;
          pos.forEach((id, o) {
            final dist = (o - d.localPosition).distance;
            if (dist < best) {
              best = dist;
              hit = id;
            }
          });
          onSelect(hit == selected ? null : hit);
        },
        child: SizedBox(
          width: size.width,
          height: height,
          child: CustomPaint(painter: _GraphPainter(graph, pos, selected, p)),
        ),
      );
    });
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.g, this.pos, this.selected, this.p);
  final RelationGraph g;
  final Map<String, Offset> pos;
  final String? selected;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    final maxW = g.edges.fold<int>(1, (m, e) => math.max(m, e.weight));
    final linked = <String>{if (selected != null) selected!};
    if (selected != null) {
      for (final e in g.edgesOf(selected!)) {
        linked.add(g.other(e, selected!));
      }
    }

    // 邊
    for (final e in g.edges) {
      final a = pos[e.a], b = pos[e.b];
      if (a == null || b == null) continue;
      final isAccEdge = e.a.startsWith('a:') || e.b.startsWith('a:');
      final hot = selected != null && (e.a == selected || e.b == selected);
      final dim = selected != null && !hot;
      final t = e.weight / maxW;
      final paint = Paint()
        ..color = (isAccEdge ? p.accent : p.accent2).withValues(alpha: dim ? .06 : (hot ? .85 : .18 + .4 * t))
        ..strokeWidth = 1 + 4 * t
        ..style = PaintingStyle.stroke;
      if (isAccEdge) {
        canvas.drawLine(a, b, paint);
      } else {
        // 標籤之間畫弧線，和帳戶的直線區分
        final mid = (a + b) / 2;
        final ctrl = mid + (size.center(Offset.zero) - mid) * .35;
        canvas.drawPath(Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy), paint);
      }
    }

    // 節點
    final maxCount = g.nodes.fold<int>(1, (m, n) => math.max(m, n.count));
    for (final n in g.nodes) {
      final o = pos[n.id];
      if (o == null) continue;
      final dim = selected != null && !linked.contains(n.id);
      final alpha = dim ? .3 : 1.0;
      if (n.kind == NodeKind.account) {
        final r = 18 + 8 * (n.count / maxCount);
        canvas.drawCircle(o, r, Paint()..color = p.hero1.withValues(alpha: alpha));
        canvas.drawCircle(o, r, Paint()
          ..color = p.accent.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = n.id == selected ? 3 : 1.5);
        _text(canvas, n.icon, o, 16, p.ink.withValues(alpha: alpha), center: true);
        _text(canvas, n.label, o + Offset(0, r + 9), 11, p.ink.withValues(alpha: alpha), center: true, bold: true);
      } else {
        final label = '${n.icon.isEmpty ? '#' : n.icon} ${n.label}';
        final tp = _layout(label, 11.5, p.ink.withValues(alpha: alpha));
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: o, width: tp.width + 16, height: tp.height + 10),
          const Radius.circular(99),
        );
        canvas.drawRRect(rect, Paint()..color = p.card.withValues(alpha: dim ? .6 : 1));
        canvas.drawRRect(rect, Paint()
          ..color = (n.id == selected ? p.accent : p.line).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = n.id == selected ? 2 : 1);
        tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  TextPainter _layout(String s, double size, Color color, {bool bold = false}) => TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
        textDirection: TextDirection.ltr,
      )..layout();

  void _text(Canvas canvas, String s, Offset o, double size, Color color, {bool center = false, bool bold = false}) {
    final tp = _layout(s, size, color, bold: bold);
    tp.paint(canvas, center ? o - Offset(tp.width / 2, tp.height / 2) : o);
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}

/// 排行條：每個分類一列，條長依佔比，顯示數值與百分比（圓餅圖的替代呈現）。
class RankBars extends StatelessWidget {
  const RankBars({super.key, required this.slices, required this.unit});
  final List<(String, double)> slices;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final total = slices.fold<double>(0, (s, e) => s + e.$2);
    final mx = slices.fold<double>(0, (s, e) => math.max(s, e.$2));
    return Column(children: [
      for (var i = 0; i < slices.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(slices[i].$1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
              Text('${fmt(slices[i].$2)} $unit', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              SizedBox(
                width: 44,
                child: Text(
                  total > 0 ? '${(slices[i].$2 / total * 100).round()}%' : '',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: p.mute),
                ),
              ),
            ]),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 8,
                color: p.soft,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: mx > 0 ? (slices[i].$2 / mx).clamp(0.02, 1).toDouble() : 0,
                  child: Container(color: p.chartColor(i)),
                ),
              ),
            ),
          ]),
        ),
    ]);
  }
}
