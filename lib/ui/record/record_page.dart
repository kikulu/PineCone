import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../logic/expression.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import 'event_editor.dart';
import 'keypad.dart';

/// 開啟「記一筆」。[day] 不是今天時為補記，時間預設為那天的現在時刻。
Future<void> openRecordPage(BuildContext context, {String? tab, DateTime? day}) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => RecordPage(initialTab: tab, day: day),
  ));
}

class RecordPage extends StatefulWidget {
  const RecordPage({super.key, this.initialTab, this.day});
  final String? initialTab;
  final DateTime? day;

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  late RecordTab tab;
  String? healthAcc;
  final selected = <String>[];
  final vals = <String, String>{'main': ''};
  String active = 'main';
  late DateTime time;
  bool manage = false;
  bool adding = false;
  final noteCtl = TextEditingController();
  final tagCtl = TextEditingController();
  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    final tabs = _liveTabs();
    tab = tabs.firstWhere((t) => t.id == widget.initialTab, orElse: () => tabs.first);
    final ha = _healthAccounts();
    healthAcc = ha.isEmpty ? null : ha.first.id;
    final now = DateTime.now();
    final d = widget.day;
    time = (d == null || sameDay(d, now)) ? now : DateTime(d.year, d.month, d.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    noteCtl.dispose();
    tagCtl.dispose();
    super.dispose();
  }

  LedgerStore get store => LedgerScope.read(context);

  List<Account> _healthAccounts() =>
      LedgerScope.read(context).accounts.where((a) => !coreAccountIds.contains(a.id)).toList();

  List<RecordTab> _liveTabs() {
    final s = LedgerScope.read(context);
    final tabs = recordTabs.where((t) => t.acc == null ? _healthAccounts().isNotEmpty : s.account(t.acc!) != null).toList();
    return tabs.isEmpty ? [recordTabs.first] : tabs;
  }

  /// 主分錄的帳戶與方向。
  (Account?, int) _target() {
    if (tab.acc != null) return (store.account(tab.acc!), tab.dir);
    final a = store.account(healthAcc ?? '') ?? (_healthAccounts().isEmpty ? null : _healthAccounts().first);
    return (a, a?.defaultDir ?? 1);
  }

  List<ExtraLine> _extras(String? mainAcc) =>
      tab.extras.where((x) => store.account(x.acc) != null && x.acc != mainAcc).toList();

  void _switchTab(RecordTab t) => setState(() {
        tab = t;
        selected.clear();
        vals.removeWhere((k, _) => k != 'main');
        active = 'main';
        manage = false;
        adding = false;
      });

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    final tabs = _liveTabs();
    final i = tabs.indexWhere((t) => t.id == tab.id) + (v < 0 ? 1 : -1);
    if (i >= 0 && i < tabs.length) _switchTab(tabs[i]);
  }

  void _onKey(String k) {
    if (k == '完成') {
      _save(again: false);
    } else if (k == '再記') {
      _save(again: true);
    } else {
      setState(() => vals[active] = applyKey(vals[active] ?? '', k));
    }
  }

  LedgerEvent? _build() {
    final (acc, dir) = _target();
    final main = evalExpression(vals['main'] ?? '');
    if (acc == null || main <= 0) return null;
    final cat = selected.isEmpty ? '' : selected.first;
    final lines = [LedgerLine(acc: acc.id, dir: dir, amt: main, cat: cat)];
    final xs = _extras(acc.id);
    for (var i = 0; i < xs.length; i++) {
      final v = evalExpression(vals['x$i'] ?? '');
      if (v > 0) lines.add(LedgerLine(acc: xs[i].acc, dir: xs[i].dir, amt: v, cat: cat));
    }
    final icon = (selected.isEmpty ? null : store.tagIcon(selected.first)) ?? (tab.acc != null ? tab.icon : acc.icon);
    final note = noteCtl.text.trim();
    final title = note.isNotEmpty ? note : selected.isNotEmpty ? selected.first : (tab.acc != null ? tab.name : acc.name);
    return LedgerEvent(
      id: newId(),
      time: time,
      title: title,
      icon: icon,
      tab: tab.id,
      tags: selected.isEmpty ? null : List.of(selected),
      lines: lines,
    );
  }

  void _save({required bool again}) {
    final e = _build();
    if (e == null) {
      showToast(context, '請先輸入金額或數量');
      return;
    }
    final s = store;
    s.addEvent(e);
    final summary = lineSummary(s, e.lines);
    if (again) {
      setState(() {
        vals
          ..clear()
          ..['main'] = '';
        active = 'main';
        noteCtl.clear();
      });
      showToast(context, '已記「${e.title}」：$summary', actionLabel: '復原', onAction: () => s.removeEvent(e.id));
    } else {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      showToastOn(messenger, '已記「${e.title}」：$summary', actionLabel: '復原', onAction: () => s.removeEvent(e.id));
    }
  }

  void _saveTemplate() {
    final e = _build();
    if (e == null) {
      showToast(context, '先輸入數量，再存成範本');
      return;
    }
    store.addTemplate(Template(
      id: newId(),
      name: e.title,
      icon: e.icon ?? '',
      tab: tab.id,
      tags: e.tags ?? [],
      lines: e.lines,
    ));
    showToast(context, '已存成範本「${e.title}」');
    setState(() {});
  }

  void _useTemplate(Template t) {
    final s = store;
    final e = s.addFromTemplate(t, at: time);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showToastOn(messenger, '已記「${t.name}」：${lineSummary(s, e.lines)}', actionLabel: '復原', onAction: () => s.removeEvent(e.id));
  }

  Future<void> _pickTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: time,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(time));
    if (!mounted) return;
    setState(() => time = DateTime(d.year, d.month, d.day, t?.hour ?? time.hour, t?.minute ?? time.minute));
  }

  void _addTag() {
    final t = TagDef.parse(tagCtl.text);
    if (t == null) return;
    store.addTag(tab.id, t);
    setState(() {
      if (!selected.contains(t.name)) selected.add(t.name);
      adding = false;
      tagCtl.clear();
    });
  }

  void _deleteTag(TagDef t) {
    final s = store;
    final tabId = tab.id;
    final i = s.removeTag(tabId, t);
    setState(() => selected.remove(t.name));
    showToast(context, '已刪除標籤「${t.name}」（舊紀錄不受影響）', actionLabel: '復原', onAction: () {
      s.restoreTag(tabId, i, t);
      if (mounted) setState(() {});
    });
  }

  void _advanced() {
    final (acc, dir) = _target();
    final v = evalExpression(vals['main'] ?? '');
    final title = noteCtl.text.trim().isNotEmpty ? noteCtl.text.trim() : selected.isNotEmpty ? selected.first : tab.name;
    final nav = Navigator.of(context);
    final ctx = nav.context;
    nav.pop();
    openEventEditor(ctx, title: title, lines: [
      if (acc != null) LedgerLine(acc: acc.id, dir: dir, amt: v, cat: selected.isEmpty ? '' : selected.first),
    ]);
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = LedgerScope.of(context);
    final prefs = UiPrefsScope.of(context);
    final oneHand = prefs.oneHand;
    final left = prefs.leftHanded;

    final header = _Header(
      tabs: _liveTabs(),
      current: tab,
      leftHand: left,
      oneHand: oneHand,
      onTab: _switchTab,
      onClose: () => Navigator.of(context).pop(),
      onAdvanced: _advanced,
      onToggleOneHand: () => prefs.setOneHand(!prefs.oneHand),
    );

    final body = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _onSwipe,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (box.maxHeight - 22).clamp(0.0, double.infinity)),
            child: Column(
              mainAxisAlignment: oneHand ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _bodyChildren(s, p),
            ),
          ),
        ),
      ),
    );

    final panel = _panel(s, p, oneHand, left);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: oneHand ? [Expanded(child: body), header, panel] : [header, Expanded(child: body), panel],
        ),
      ),
    );
  }

  List<Widget> _bodyChildren(LedgerStore s, Palette p) {
    final now = DateTime.now();
    final templates = s.settings.templates.where((t) => (t.tab.isEmpty ? 'out' : t.tab) == tab.id).toList();
    final tags = s.tagsOf(tab.id);
    final (acc, _) = _target();
    return [
      if (!sameDay(time, now))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            color: p.hero1,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text('📅 補記：${dayLabel(time)}', style: const TextStyle(fontSize: 13)),
          ),
        ),
      if (templates.isNotEmpty) ...[
        const MuteText('常用（點一下直接記）'),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in templates)
            ActionChip(
              label: Text('${t.icon} ${t.name}'.trim()),
              onPressed: () => _useTemplate(t),
              backgroundColor: p.card,
            ),
        ]),
        const SizedBox(height: 14),
      ],
      if (tab.acc == null) ...[
        const MuteText('記錄項目'),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final a in _healthAccounts())
            _TagPill(
              label: '${a.icon} ${a.name}',
              on: a.id == acc?.id,
              color: tab.color,
              big: UiPrefsScope.of(context).oneHand,
              onTap: () => setState(() {
                healthAcc = a.id;
                vals.removeWhere((k, _) => k != 'main');
                active = 'main';
              }),
            ),
        ]),
        const SizedBox(height: 14),
      ],
      Row(children: [
        const MuteText('標籤（可多選）'),
        const Spacer(),
        GestureDetector(
          onTap: () => setState(() {
            manage = !manage;
            adding = false;
          }),
          child: Text(manage ? '完成' : '管理標籤', style: TextStyle(fontSize: 12, color: p.accentDeep)),
        ),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in List.of(tags))
          _TagPill(
            label: t.display,
            on: !manage && selected.contains(t.name),
            color: tab.color,
            big: UiPrefsScope.of(context).oneHand,
            trailing: manage ? Text(' ×', style: TextStyle(color: p.outflow, fontWeight: FontWeight.w700)) : null,
            onTap: () => manage
                ? _deleteTag(t)
                : setState(() {
                    if (!selected.remove(t.name)) selected.add(t.name);
                  }),
          ),
        if (!manage)
          _TagPill(
            label: '＋ 新標籤',
            on: false,
            color: tab.color,
            dashed: true,
            big: UiPrefsScope.of(context).oneHand,
            onTap: () => setState(() => adding = !adding),
          ),
      ]),
      if (adding)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: tagCtl,
                autofocus: true,
                maxLength: 20,
                decoration: const InputDecoration(hintText: '標籤名稱，可在前面放表情，如「🍣 壽司」', counterText: ''),
                onSubmitted: (_) => _addTag(),
              ),
            ),
            const SizedBox(width: 6),
            FilledButton(onPressed: _addTag, child: const Text('加入')),
          ]),
        ),
    ];
  }

  Widget _panel(LedgerStore s, Palette p, bool oneHand, bool left) {
    final (acc, dir) = _target();
    final xs = _extras(acc?.id);
    final icon = (selected.isEmpty ? null : s.tagIcon(selected.first)) ?? (tab.acc != null ? tab.icon : acc?.icon ?? '•');
    final title = selected.isEmpty ? (tab.acc != null ? tab.name : acc?.name ?? '') : selected.map((e) => '#$e').join(' ');
    final expr = vals['main'] ?? '';
    final shown = expr.isEmpty ? '0' : expr.replaceAll('-', '−');
    final mainActive = active == 'main';

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: oneHand ? null : const BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: oneHand ? null : const [BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        InkWell(
          onTap: () => setState(() => active = 'main'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(children: [
              EmojiCircle(icon, color: tab.color, size: 36),
              const SizedBox(width: 10),
              Flexible(
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: hasOperator(expr) ? shown : '${dir > 0 ? '' : '−'}$shown',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500, color: mainActive ? p.accentDeep : p.ink),
                    ),
                    if (hasOperator(expr))
                      TextSpan(text: ' = ${fmt(evalExpression(expr))}', style: TextStyle(fontSize: 13, color: p.mute)),
                    TextSpan(text: ' ${acc?.unit ?? ''}', style: TextStyle(fontSize: 13, color: p.mute)),
                  ]),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: noteCtl,
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(hintText: '✎ 備註／品名'),
              ),
            ),
            const SizedBox(width: 6),
            _Capsule(text: '🕐 ${md(time)} ${hm(time)}', onTap: _pickTime),
          ]),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
            children: [
              for (var i = 0; i < xs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _Capsule(
                    active: active == 'x$i',
                    text: () {
                      final xa = s.account(xs[i].acc)!;
                      final v = vals['x$i'] ?? '';
                      return '${xa.icon} ${xs[i].label} ${v.isEmpty ? '＋' : '${xs[i].dir > 0 ? '+' : '−'}${v.replaceAll('-', '−')} ${xa.unit}'}';
                    }(),
                    onTap: () => setState(() => active = 'x$i'),
                  ),
                ),
              _Capsule(text: '☆ 存範本', onTap: _saveTemplate),
            ],
          ),
        ),
        Keypad(onKey: _onKey, oneHand: oneHand, leftHand: left),
      ]),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.tabs,
    required this.current,
    required this.leftHand,
    required this.oneHand,
    required this.onTab,
    required this.onClose,
    required this.onAdvanced,
    required this.onToggleOneHand,
  });
  final List<RecordTab> tabs;
  final RecordTab current;
  final bool leftHand, oneHand;
  final ValueChanged<RecordTab> onTab;
  final VoidCallback onClose, onAdvanced, onToggleOneHand;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final seg = Expanded(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          for (final t in tabs)
            Expanded(
              child: GestureDetector(
                onTap: () => onTab(t),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: oneHand ? 9 : 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.id == current.id ? p.card : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(t.name,
                      style: TextStyle(
                        fontSize: 14,
                        color: t.id == current.id ? p.ink : p.mute,
                        fontWeight: t.id == current.id ? FontWeight.w600 : FontWeight.w400,
                      )),
                ),
              ),
            ),
        ]),
      ),
    );
    final close = IconButton(onPressed: onClose, icon: Icon(Icons.close, color: p.mute));
    final tools = Row(mainAxisSize: MainAxisSize.min, children: [
      TextButton(onPressed: onAdvanced, child: const Text('多筆', style: TextStyle(fontSize: 12))),
      IconButton(
        tooltip: '單手模式',
        onPressed: onToggleOneHand,
        icon: Opacity(opacity: oneHand ? 1 : .45, child: const Text('✋', style: TextStyle(fontSize: 18))),
      ),
    ]);
    final children = [close, seg, tools];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: p.card,
        border: oneHand ? Border(top: BorderSide(color: p.line)) : null,
      ),
      child: Row(children: leftHand ? children.reversed.toList() : children),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.on,
    required this.color,
    required this.onTap,
    this.trailing,
    this.dashed = false,
    this.big = false,
  });
  final String label;
  final bool on, dashed, big;
  final Color color;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: big ? 14 : 12, vertical: big ? 9 : 7),
        decoration: BoxDecoration(
          color: on ? color : p.card,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: dashed ? p.accent : Colors.transparent, width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label,
              style: TextStyle(
                fontSize: 14,
                color: on ? Colors.white : dashed ? p.accentDeep : p.ink,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
              )),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({required this.text, required this.onTap, this.active = false});
  final String text;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? p.card : p.soft,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: active ? p.accent : Colors.transparent, width: 1.5),
        ),
        child: Text(text, style: TextStyle(fontSize: 13, color: active ? p.accentDeep : p.ink)),
      ),
    );
  }
}
