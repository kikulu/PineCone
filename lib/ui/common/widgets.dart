import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// 1234.56 → 1,234.6
String fmt(num v) {
  final r = (v * 10).round() / 10;
  final neg = r < 0;
  final abs = r.abs();
  final intPart = abs.truncate();
  final dec = ((abs - intPart) * 10).round();
  final s = intPart.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${neg ? '-' : ''}$s${dec > 0 ? '.$dec' : ''}';
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    // 用 Material 當卡片底色，裡面的 ListTile 漣漪效果才看得到（DecoratedBox 底色會蓋住）。
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x0A1E2A32), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Material(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Row(children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (trailing != null) trailing!,
        ]),
      );
}

class MuteText extends StatelessWidget {
  const MuteText(this.text, {super.key, this.size = 12, this.align});
  final String text;
  final double size;
  final TextAlign? align;
  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: align, style: TextStyle(fontSize: size, color: Palette.of(context).mute, height: 1.5));
}

/// 漸層主按鈕。
class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onTap, this.icon, this.height = 50});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: Colors.transparent,
      child: Ink(
        height: height,
        decoration: BoxDecoration(
          gradient: p.actionGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: p.accent.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) Icon(icon, color: p.onAccent, size: 22),
              if (icon != null) const SizedBox(width: 6),
              Text(label, style: TextStyle(color: p.onAccent, fontSize: 16, fontWeight: FontWeight.w500)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 圓形底色圖示（表情符號）。
class EmojiCircle extends StatelessWidget {
  const EmojiCircle(this.emoji, {super.key, required this.color, this.size = 40, this.filled = false});
  final String emoji;
  final Color color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: .13),
          shape: BoxShape.circle,
        ),
        child: Text(emoji, style: TextStyle(fontSize: size * .48)),
      );
}

/// 進度圓環。
class RingProgress extends StatelessWidget {
  const RingProgress({super.key, required this.ratio, required this.color, required this.child, this.size = 56});
  final double ratio;
  final Color color;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(ratio, color, Palette.of(context).soft),
          child: Center(child: child),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.ratio, this.color, this.track);
  final double ratio;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final bg = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, bg);
    if (ratio <= 0) return;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * ratio.clamp(0, 1), false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.ratio != ratio || old.color != color || old.track != track;
}

/// 流水列：圓形圖示、標題、時間與標籤、主分錄數量、其他分錄。
class FlowTile extends StatelessWidget {
  const FlowTile({super.key, required this.event, this.onTap});
  final LedgerEvent event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final tab = tabOfEvent(event);
    final main = event.mainLine;
    final acc = main == null ? null : store.account(main.acc);
    final tags = event.effectiveTags.where((t) => t != event.title).toList();
    final icon = event.icon ?? acc?.icon ?? '•';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          EmojiCircle(icon, color: tab.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text.rich(TextSpan(children: [
                TextSpan(text: hm(event.time), style: TextStyle(color: p.mute)),
                if (event.place != null) TextSpan(text: '  📍${event.place}', style: TextStyle(color: p.mute)),
                for (final t in tags) TextSpan(text: '  #$t', style: TextStyle(color: p.accentDeep)),
                if (event.need != null) TextSpan(text: '  ${event.need!.label}', style: TextStyle(color: needColor(event.need!))),
                if (event.photos.isNotEmpty) TextSpan(text: '  📷${event.photos.length}', style: TextStyle(color: p.mute)),
              ]), style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (event.lines.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Wrap(spacing: 4, runSpacing: 4, children: [
                    for (final l in event.lines.skip(1))
                      if (store.account(l.acc) case final a?) _MiniPill('${a.icon} ${l.dir > 0 ? '+' : '−'}${fmt(l.amt)}${a.unit}'),
                  ]),
                ),
            ]),
          ),
          if (main != null && acc != null)
            Text.rich(TextSpan(children: [
              TextSpan(
                text: '${main.dir > 0 ? '+' : '−'}${fmt(main.amt)}',
                style: TextStyle(color: main.dir > 0 ? p.inflow : p.ink, fontWeight: FontWeight.w500, fontSize: 15),
              ),
              if (acc.id != 'money') TextSpan(text: ' ${acc.unit}', style: TextStyle(color: p.mute, fontSize: 11)),
            ])),
        ]),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(fontSize: 11, color: p.mute)),
    );
  }
}

/// 支出性質的代表色。
Color needColor(Need n) => switch (n) {
      Need.essential => const Color(0xFF16A37A),
      Need.optional => const Color(0xFFF5A524),
      Need.reducible => const Color(0xFFF0694F),
    };

/// 依事件的 tab 或主分錄推斷所屬分頁（決定顏色）。
RecordTab tabOfEvent(LedgerEvent e) {
  if (e.tab != null && recordTabs.any((t) => t.id == e.tab)) return tabById(e.tab);
  final l = e.mainLine;
  if (l == null) return recordTabs.last;
  if (l.acc == 'money') return tabById(l.dir > 0 ? 'in' : 'out');
  if (l.acc == 'kcal') return tabById('food');
  if (l.acc == 'exercise') return tabById('sport');
  return tabById('health');
}

/// 「金錢−150、熱量+650」
String lineSummary(LedgerStore s, List<LedgerLine> lines) => lines
    .map((l) {
      final a = s.account(l.acc);
      return a == null ? null : '${a.name}${l.dir > 0 ? '+' : '−'}${fmt(l.amt)}';
    })
    .whereType<String>()
    .join('、');

void showToast(BuildContext context, String msg, {String? actionLabel, VoidCallback? onAction}) =>
    showToastOn(ScaffoldMessenger.of(context), msg, actionLabel: actionLabel, onAction: onAction);

/// 關閉頁面前先取得 messenger，關閉後仍可顯示提示。
void showToastOn(ScaffoldMessengerState m, String msg, {String? actionLabel, VoidCallback? onAction}) {
  final duration = Duration(seconds: actionLabel == null ? 2 : 4);
  m.hideCurrentSnackBar();
  final c = m.showSnackBar(SnackBar(
    content: Text(msg),
    duration: duration,
    dismissDirection: DismissDirection.horizontal,
    action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
  ));
  // 系統開啟無障礙服務時（部分手機的系統工具也會觸發），含按鈕的提示不會自動消失，
  // 這裡自己計時關閉。已被新提示取代或手動關閉的就不再處理，避免關到別的提示。
  var closed = false;
  c.closed.whenComplete(() => closed = true);
  Timer(duration, () {
    if (!closed && m.mounted) c.close();
  });
}

/// 每日長條圖，含目標虛線。
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.values, required this.labels, this.goal = 0, this.kind = GoalKind.min});
  final List<double> values;
  final List<String> labels;
  final double goal;
  final GoalKind kind;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 120,
        width: double.infinity,
        child: CustomPaint(painter: _BarPainter(values, labels, goal, kind, Palette.of(context))),
      );
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.values, this.labels, this.goal, this.kind, this.p);
  final List<double> values;
  final List<String> labels;
  final double goal;
  final GoalKind kind;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const top = 8.0;
    final bottom = size.height - 18;
    final n = values.length;
    final bw = size.width / n;
    final maxV = [goal, ...values, 1.0].reduce(math.max) * 1.12;
    for (var i = 0; i < n; i++) {
      final v = values[i];
      final h = v <= 0 ? 0.0 : math.max(2.0, v / maxV * (bottom - top));
      final over = kind == GoalKind.max && goal > 0 && v > goal;
      final ok = kind == GoalKind.min && goal > 0 && v >= goal;
      final paint = Paint()..color = over ? p.outflow : ok ? p.inflow : p.accent;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * bw + bw * .2, bottom - h, bw * .6, h), const Radius.circular(3)),
        paint,
      );
    }
    if (goal > 0) {
      final y = bottom - goal / maxV * (bottom - top);
      final dash = Paint()
        ..color = p.mute
        ..strokeWidth = 1;
      for (double x = 0; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width), y), dash);
      }
    }
    final step = (n / 7).ceil();
    for (var i = 0; i < n; i++) {
      if (i % step != 0 && i != n - 1) continue;
      final tp = TextPainter(
        text: TextSpan(text: labels[i], style: TextStyle(fontSize: 9, color: p.mute)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(i * bw + bw / 2 - tp.width / 2, size.height - 13));
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}

/// 指標折線圖（點在對應日期位置）。
class LineChartView extends StatelessWidget {
  const LineChartView({super.key, required this.points, required this.days});

  /// (日期索引, 數值)
  final List<(int, double)> points;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(child: MuteText(tr.trendNeedsTwoDays, size: 13)),
      );
    }
    return SizedBox(
      height: 120,
      width: double.infinity,
      child: CustomPaint(painter: _LinePainter(points, days, Palette.of(context))),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.points, this.days, this.p);
  final List<(int, double)> points;
  final List<DateTime> days;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 14.0;
    final bottom = size.height - 22;
    final vs = points.map((e) => e.$2);
    final mn = vs.reduce(math.min), mx = vs.reduce(math.max);
    final rg = (mx - mn) == 0 ? 1 : mx - mn;
    final n = days.length;
    double x(int i) => (i + .5) * size.width / n;
    double y(double v) => bottom - (v - mn) / rg * (bottom - top);
    final path = Path();
    for (var k = 0; k < points.length; k++) {
      final o = Offset(x(points[k].$1), y(points[k].$2));
      if (k == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = p.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    for (final pt in points) {
      canvas.drawCircle(Offset(x(pt.$1), y(pt.$2)), 2.5, Paint()..color = p.accent);
    }
    void label(String s, Offset o) {
      final tp = TextPainter(
          text: TextSpan(text: s, style: TextStyle(fontSize: 9, color: p.mute)), textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(canvas, o.translate(-tp.width / 2, 0));
    }

    label(fmt(mx), Offset(14, y(mx) - 13));
    label(fmt(mn), Offset(14, y(mn) + 3));
    final step = (n / 7).ceil();
    for (var i = 0; i < n; i++) {
      if (i % step == 0 || i == n - 1) label(md(days[i]), Offset(x(i), size.height - 13));
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}
