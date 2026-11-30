import 'package:flutter/material.dart';

import '../logic/dates.dart';

import '../state/ui_prefs.dart';
import '../theme/app_theme.dart';
import 'common/widgets.dart';
import 'flow/flow_page.dart';
import 'home/home_page.dart';
import 'record/record_page.dart';
import 'report/report_page.dart';
import 'settings/settings_page.dart';
import '../l10n/l10n.dart';

/// 頁面切換與跨頁請求（例如從首頁圓環跳到流水並篩選帳戶）。
class NavController extends ChangeNotifier {
  int index = 0;

  /// 流水頁要套用的帳戶篩選；每次請求遞增 [flowRequest]。
  String? flowAccount;
  int flowRequest = 0;

  /// 流水頁要切到的時間範圍與其中一天（例如首頁「收支概覽」的本週）；null 為本月。
  FlowRange? flowRange;
  DateTime? flowAnchor;

  /// 流水頁目前的帳戶篩選與日曆選取的日期（由流水頁回報，不觸發重繪）。
  /// 在流水頁按 ＋ 時，記一筆會直接帶入這個帳戶與日期。
  String? flowFilterAccount;
  DateTime? flowRecordDay;

  void go(int i) {
    if (i == index) return;
    index = i;
    notifyListeners();
  }

  void openFlow({String? account, FlowRange? range, DateTime? anchor}) {
    flowAccount = account;
    flowRange = range;
    flowAnchor = anchor;
    flowRequest++;
    index = 1;
    notifyListeners();
  }
}

class NavScope extends InheritedNotifier<NavController> {
  const NavScope({super.key, required NavController nav, required super.child}) : super(notifier: nav);
  static NavController of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<NavScope>()!.notifier!;
  static NavController read(BuildContext c) => c.getInheritedWidgetOfExactType<NavScope>()!.notifier!;
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final nav = NavController();

  @override
  void dispose() {
    nav.dispose();
    super.dispose();
  }

  /// 首頁、報表左右滑動切換頁面（流水頁自己處理：切換月份）。
  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    const order = [0, 1, 2];
    final i = order.indexOf(nav.index);
    if (i < 0 || nav.index == 1) return;
    final next = i + (v < 0 ? 1 : -1);
    if (next >= 0 && next < order.length) nav.go(order[next]);
  }

  @override
  Widget build(BuildContext context) {
    return NavScope(
      nav: nav,
      child: ListenableBuilder(
        listenable: nav,
        builder: (context, _) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (nav.index == 0 || nav.index == 2) ? _onSwipe : null,
              child: IndexedStack(
                index: nav.index,
                children: const [HomePage(), FlowPage(), ReportPage(), SettingsPage()],
              ),
            ),
          ),
          bottomNavigationBar: _BottomBar(nav: nav),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.nav});
  final NavController nav;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final prefs = UiPrefsScope.of(context);
    Widget item(int i, IconData icon, String label) {
      final on = nav.index == i;
      final c = on ? p.accentDeep : p.mute;
      return Expanded(
        child: InkWell(
          key: ValueKey('nav$i'),
          onTap: () => nav.go(i),
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: c, size: 23),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 11, color: c, fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
            ]),
          ),
        ),
      );
    }

    final fab = Expanded(
      child: Center(
        child: GestureDetector(
          key: const ValueKey('fab'),
          onTap: () => _onAdd(context, nav),
          // 長按直接進入快速（一句話）模式
          onLongPress: () => openRecordPage(context, quick: true, day: nav.index == 1 ? nav.flowRecordDay : null),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: p.actionGradient,
              shape: BoxShape.circle,
              border: Border.all(color: p.card, width: 4),
              boxShadow: [BoxShadow(color: p.accent.withValues(alpha: .3), blurRadius: 14, offset: const Offset(0, 6))],
            ),
            child: Icon(Icons.add, color: p.onAccent, size: 30),
          ),
        ),
      ),
    );

    final items = <Widget>[
      item(0, Icons.home_outlined, tr.navHome),
      item(1, Icons.receipt_long_outlined, tr.navFlow),
      item(2, Icons.bar_chart_rounded, tr.navReport),
      item(3, Icons.settings_outlined, tr.navSettings),
    ];
    // 單手模式：＋ 移到慣用手側；一般：在中間。
    if (!prefs.oneHand) {
      items.insert(2, fab);
    } else if (prefs.hand == Hand.left) {
      items.insert(0, fab);
    } else {
      items.add(fab);
    }

    return Container(
      decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line))),
      child: SafeArea(top: false, child: SizedBox(height: 62, child: Row(children: items))),
    );
  }
}

/// 底部 ＋：依設定「按 ＋ 開啟」決定快速或詳細；從流水的帳戶篩選進來時一律詳細（要帶入帳戶）。
Future<void> _onAdd(BuildContext context, NavController nav) async {
  final day = nav.index == 1 ? nav.flowRecordDay : null;
  final account = nav.index == 1 ? nav.flowFilterAccount : null;
  if (account != null) return openRecordPage(context, account: account, day: day, quick: false);
  final bool? quick = switch (UiPrefsScope.read(context).recordEntry) {
    'quick' => true,
    'detail' => false,
    'ask' => await chooseRecordMode(context),
    _ => null, // 上次用的模式
  };
  if (!context.mounted) return;
  if (UiPrefsScope.read(context).recordEntry == 'ask' && quick == null) return; // 取消
  return openRecordPage(context, day: day, quick: quick);
}

/// 「每次詢問」時的選單：快速一句話，或詳細記錄。取消時回傳 null。
Future<bool?> chooseRecordMode(BuildContext context) => showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (c) {
        final p = Palette.of(c);
        Widget option(bool quick, IconData icon, String title, String desc) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Material(
                color: p.soft,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(c).pop(quick),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Icon(icon, size: 28, color: p.accentDeep),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          MuteText(desc, size: 13),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            );
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            option(true, Icons.bolt, tr.recModeQuick, tr.quickEntryDesc),
            option(false, Icons.dialpad, tr.recModeBasic, tr.detailEntryDesc),
            const SizedBox(height: 6),
          ]),
        );
      },
    );
