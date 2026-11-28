import 'package:flutter/material.dart';

import '../../data/photo_store.dart';
import '../../logic/dates.dart';
import '../../logic/expression.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/photos.dart';
import '../common/widgets.dart';
import 'event_editor.dart';
import '../common/tag_selector.dart';
import '../settings/settings_page.dart' show TagGroupPage;
import 'keypad.dart';
import 'quick_entry.dart';
import '../../l10n/l10n.dart';

/// 開啟「記一筆」。[day] 不是今天時為補記，時間預設為那天的現在時刻。
/// 開啟記一筆。[account] 為帳戶 id 時（例如從流水的帳戶篩選進來），直接切到記錄該帳戶的分頁與項目。
/// [quick] 指定「基本／快速」模式；null 時沿用上次的模式（有指定分頁或帳戶時一律用基本）。
Future<void> openRecordPage(BuildContext context, {String? tab, DateTime? day, String? account, bool? quick}) {
  return Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => RecordPage(initialTab: tab, day: day, initialAccount: account, quick: quick),
  ));
}

/// 「範本」分頁的 id（不是 RecordTab）。
const _tplTab = recordTemplateTabId;

/// 「範本」分頁的 id（設定頁也會用到）。
const recordTemplateTabId = 'tpl';

/// 記一筆：上方分頁、大金額、欄位清單；下方面板依目前欄位切換成鍵盤或選擇器。
class RecordPage extends StatefulWidget {
  const RecordPage({super.key, this.initialTab, this.day, this.initialAccount, this.quick});
  final String? initialTab;

  /// 一開始用快速（一句話）模式；null 表示沿用上次的模式。
  final bool? quick;
  final DateTime? day;

  /// 要記錄的帳戶 id；會選擇對應的分頁（健康分頁則選為記錄項目）。
  final String? initialAccount;

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  late String tabId;
  String? healthAcc;
  final selected = <String>[];
  final photos = <String>[];
  Need? need;
  final vals = <String, String>{'main': ''};

  /// 目前編輯的欄位：main、x0…（附加分錄）、tags、acc；null 表示收起面板。
  String? field = 'main';
  late DateTime time;
  final noteCtl = TextEditingController();
  final noteFocus = FocusNode();
  final placeCtl = TextEditingController();
  final placeFocus = FocusNode();
  final quickCtl = TextEditingController();

  /// 地點是自動帶入的（使用者還沒改過），品名改變時可以再換掉。
  bool _placeAuto = false;

  /// 快速模式：用一句話記帳，取代鍵盤與欄位。
  bool quick = false;
  bool _inited = false;

  @override
  void initState() {
    super.initState();
    noteFocus.addListener(() {
      if (noteFocus.hasFocus && field != null) setState(() => field = null);
    });
    noteCtl.addListener(_autoFillFromHistory);
    placeFocus.addListener(() {
      if (!mounted) return;
      setState(() {
        if (placeFocus.hasFocus) field = null;
      });
    });
  }

  /// 收入、支出（主分錄記到金錢）才有地點／來源欄位。
  bool get _hasPlace => !isTpl && _target().$1?.id == 'money';

  /// 自動帶入的附加欄位（key 為 x0、x1…）與來源名稱；使用者手動改過的欄位不再覆蓋。
  final _autoFilled = <String>{};
  String? _autoFrom;

  /// 支出：備註（品名）和範本或過去的紀錄同名時，帶入當時的熱量、蛋白質等附加分錄。
  void _autoFillFromHistory() {
    if (!mounted || isTpl || tab.id != 'out') return;
    final title = noteCtl.text.trim();
    final s = store;
    final tpl = title.isEmpty ? null : s.settings.templates.where((t) => t.name == title).firstOrNull;
    final recent = title.isEmpty || tpl != null ? null : s.recentByTitle(title);
    final src = tpl?.lines ?? recent?.lines;
    // 地點：沒填過或還是自動帶入的才換
    final place = tpl?.place ?? recent?.place;
    if (placeCtl.text.trim().isEmpty || _placeAuto) {
      final v = place ?? '';
      if (placeCtl.text != v) {
        placeCtl.text = v;
        _placeAuto = v.isNotEmpty;
      }
    }
    final (acc, _) = _target();
    final xs = _extras(acc?.id);
    var changed = false;
    String? from;
    for (var i = 0; i < xs.length; i++) {
      final key = 'x$i';
      final own = (vals[key] ?? '').isNotEmpty && !_autoFilled.contains(key);
      if (own) continue; // 使用者自己輸入的不動
      final line = src?.where((l) => l.acc == xs[i].acc && l.dir == xs[i].dir).firstOrNull;
      if (line != null && line.amt > 0) {
        vals[key] = line.amt == line.amt.roundToDouble() ? line.amt.toStringAsFixed(0) : '${line.amt}';
        _autoFilled.add(key);
        from = title;
        changed = true;
      } else if (_autoFilled.remove(key)) {
        vals.remove(key);
        changed = true;
      }
    }
    if (changed || from != _autoFrom) setState(() => _autoFrom = from);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inited) return;
    _inited = true;
    final tabs = _liveTabs();
    final ha = _healthAccounts();
    final settings = store.settings;
    final acc = widget.initialAccount;
    final accTab = acc == null ? null : tabs.where((t) => t.acc == acc).firstOrNull?.id;
    final accIsHealth = acc != null && ha.any((a) => a.id == acc);
    final start = settings.startTab;
    if (tabs.any((t) => t.id == widget.initialTab)) {
      tabId = widget.initialTab!;
    } else if (accTab != null) {
      tabId = accTab;
    } else if (accIsHealth && tabs.any((t) => t.id == 'health')) {
      tabId = 'health';
    } else if (start == _tplTab || tabs.any((t) => t.id == start)) {
      tabId = start;
    } else {
      tabId = tabs.first.id;
    }
    final defHealth = settings.recordDefaults['health']?.account;
    healthAcc = accIsHealth
        ? acc
        : (ha.any((a) => a.id == defHealth) ? defHealth : null) ?? _lastHealthAccount(ha) ?? (ha.isEmpty ? null : ha.first.id);
    if (tabId == _tplTab) field = null;
    _applyDefaults();
    final now = DateTime.now();
    final d = widget.day;
    time = (d == null || sameDay(d, now)) ? now : DateTime(d.year, d.month, d.day, now.hour, now.minute);
    final targeted = widget.initialTab != null || widget.initialAccount != null;
    quick = widget.quick ?? (!targeted && UiPrefsScope.read(context).recordQuick);
    if (quick) field = null;
  }

  void _setQuick(bool v) {
    if (v == quick) return;
    FocusScope.of(context).unfocus();
    setState(() {
      quick = v;
      field = v ? null : (isTpl ? null : 'main');
    });
    UiPrefsScope.read(context).setRecordQuick(v);
  }

  /// 快速模式送出：解析一句話後存檔並關閉；沒有數字時改開進階編輯。
  void _saveQuick() {
    final s = store;
    final d = widget.day;
    final q = buildQuickEvent(s, quickCtl.text, at: (d == null || sameDay(d, DateTime.now())) ? null : time);
    if (q == null) {
      showToast(context, tr.quickPreviewNone);
      return;
    }
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final e = q.event;
    quickCtl.clear();
    nav.pop();
    if (e == null) {
      openEventEditor(nav.context, title: q.r.title, place: q.r.place);
      return;
    }
    s.addEvent(e);
    showToastOn(messenger, tr.recordedToast(e.title, lineSummary(s, e.lines)),
        actionLabel: tr.undo, onAction: () => s.removeEvent(e.id));
  }

  @override
  void dispose() {
    noteCtl.dispose();
    noteFocus.dispose();
    placeCtl.dispose();
    placeFocus.dispose();
    quickCtl.dispose();
    super.dispose();
  }

  LedgerStore get store => LedgerScope.read(context);
  bool get isTpl => tabId == _tplTab;
  RecordTab get tab => tabById(isTpl ? 'out' : tabId);

  /// 健康分頁上次記錄的項目（例如上次記睡眠，這次預設還是睡眠）。
  String? _lastHealthAccount(List<Account> ha) {
    final ids = {for (final a in ha) a.id};
    LedgerEvent? last;
    for (final m in LedgerScope.read(context).data.months.values) {
      for (final e in m.events) {
        if (e.tab != 'health' || e.lines.isEmpty || !ids.contains(e.lines.first.acc)) continue;
        if (last == null || e.time.isAfter(last.time)) last = e;
      }
    }
    return last?.lines.first.acc;
  }

  List<Account> _healthAccounts() =>
      LedgerScope.read(context).accounts.where((a) => !coreAccountIds.contains(a.id)).toList();

  List<RecordTab> _liveTabs() {
    final s = LedgerScope.read(context);
    final tabs = recordTabs.where((t) => t.acc == null ? _healthAccounts().isNotEmpty : s.account(t.acc!) != null).toList();
    return tabs.isEmpty ? [recordTabs.first] : tabs;
  }

  /// 分頁列：範本 + 各記錄分頁。
  List<(String, String)> _tabItems() => [(_tplTab, tr.templates), for (final t in _liveTabs()) (t.id, t.name)];

  (Account?, int) _target() {
    if (tab.acc != null) return (store.account(tab.acc!), tab.dir);
    final ha = _healthAccounts();
    final a = store.account(healthAcc ?? '') ?? (ha.isEmpty ? null : ha.first);
    return (a, a?.defaultDir ?? 1);
  }

  List<ExtraLine> _extras(String? mainAcc) {
    final hidden = store.settings.recordDefaults[tab.id]?.hiddenExtras ?? const <String>[];
    return tab.extras.where((x) => store.account(x.acc) != null && x.acc != mainAcc && !hidden.contains(x.acc)).toList();
  }

  /// 套用目前分頁的預設標籤與性質（設定 › 記一筆預設）。
  void _applyDefaults() {
    final d = isTpl ? null : store.settings.recordDefaults[tab.id];
    _defTags = List.of(d?.tags ?? const <String>[]);
    _defNeed = tab.id == 'in' ? null : d?.need;
    selected
      ..clear()
      ..addAll(_defTags);
    need = _defNeed;
  }

  /// 目前分頁套用的預設值；和預設相同時不算「已輸入」。
  List<String> _defTags = const [];
  Need? _defNeed;

  void _switchTab(String id) => setState(() {
        tabId = id;
        _applyDefaults();
        vals.removeWhere((k, _) => k != 'main');
        _autoFilled.clear();
        _autoFrom = null;
        field = id == _tplTab ? null : 'main';
      });

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    final items = _tabItems();
    final i = items.indexWhere((t) => t.$1 == tabId) + (v < 0 ? 1 : -1);
    if (i >= 0 && i < items.length) _switchTab(items[i].$1);
  }

  void _focus(String? f) {
    noteFocus.unfocus();
    setState(() => field = f);
  }

  void _onKey(String k) {
    if (k == '完成') {
      _save(again: false);
    } else if (k == '再記') {
      _save(again: true);
    } else {
      final f = field ?? 'main';
      _autoFilled.remove(f); // 手動改過就不再自動覆蓋
      setState(() => vals[f] = applyKey(vals[f] ?? '', k));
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
      need: need,
      photos: List.of(photos),
      place: _hasPlace ? placeCtl.text : null,
      lines: lines,
    );
  }

  Future<void> _addPhotos(bool camera) async {
    _focus(field);
    final names = await pickPhotos(context, camera: camera);
    if (names.isNotEmpty && mounted) setState(() => photos.addAll(names));
  }

  void _save({required bool again}) {
    if (isTpl) {
      showToast(context, tr.pickTemplateOrTab);
      return;
    }
    final e = _build();
    if (e == null) {
      setState(() => field = 'main');
      showToast(context, tr.enterAmountFirst);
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
        field = 'main';
        noteCtl.clear();
        placeCtl.clear();
        _placeAuto = false;
        photos.clear();
        need = null;
      });
      showToast(context, tr.recordedToast(e.title, summary), actionLabel: tr.undo, onAction: () => s.removeEvent(e.id));
    } else {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      showToastOn(messenger, tr.recordedToast(e.title, summary), actionLabel: tr.undo, onAction: () => s.removeEvent(e.id));
    }
  }

  void _saveTemplate() {
    final e = _build();
    if (e == null) {
      showToast(context, tr.enterAmountBeforeTemplate);
      return;
    }
    store.addTemplate(Template(
      id: newId(),
      name: e.title,
      icon: e.icon ?? '',
      tab: tab.id,
      tags: e.tags ?? [],
      need: e.need,
      place: e.place,
      lines: e.lines,
    ));
    showToast(context, tr.savedAsTemplate(e.title));
  }

  void _useTemplate(Template t) {
    final s = store;
    final e = s.addFromTemplate(t, at: time);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showToastOn(messenger, tr.recordedToast(t.name, lineSummary(s, e.lines)),
        actionLabel: tr.undo, onAction: () => s.removeEvent(e.id));
  }

  Future<void> _pickTime() async {
    _focus(null);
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

  /// 是否已經輸入內容（取消時要確認）。
  static bool _sameTags(List<String> a, List<String> b) => a.length == b.length && a.toSet().containsAll(b);

  bool get _dirty =>
      quickCtl.text.trim().isNotEmpty ||
      vals.values.any((v) => v.isNotEmpty) ||
      !_sameTags(selected, _defTags) ||
      photos.isNotEmpty ||
      need != _defNeed ||
      (placeCtl.text.trim().isNotEmpty && !_placeAuto) ||
      noteCtl.text.trim().isNotEmpty;

  /// 取消：沒有輸入直接關閉；有輸入先確認要不要放棄。
  Future<void> _cancel() async {
    final nav = Navigator.of(context);
    if (!_dirty) {
      nav.pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr.discardTitle),
        content: Text(tr.discardBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.keepEditing)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.discard)),
        ],
      ),
    );
    if (discard == true && mounted) {
      vals
        ..clear()
        ..['main'] = '';
      selected.clear();
      noteCtl.clear();
      placeCtl.clear();
      quickCtl.clear();
      PhotoStore.delete(List.of(photos)); // 放棄的紀錄不留圖片
      photos.clear();
      nav.pop();
    }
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
    ], place: _hasPlace ? placeCtl.text : null);
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    LedgerScope.of(context); // 資料變動時重繪
    final prefs = UiPrefsScope.of(context);
    final oneHand = prefs.oneHand;

    final tabsBar = _TabsBar(
      items: _tabItems(),
      current: tabId,
      colorOf: (id) => id == _tplTab ? p.accentDeep : tabById(id).color,
      onTap: _switchTab,
      bottomBorder: !oneHand,
    );

    final body = quick
        ? QuickEntryView(controller: quickCtl, onSubmit: _saveQuick)
        : GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: _onSwipe,
            child: isTpl ? _templateList(p) : _form(p, oneHand),
          );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
      backgroundColor: p.card,
      body: SafeArea(
        child: Column(children: [
          _TopBar(
            onBack: _cancel,
            onSave: quick ? _saveQuick : () => _save(again: false),
            title: _ModeSwitch(quick: quick, onChanged: _setQuick),
          ),
          if (!oneHand && !quick) tabsBar,
          Expanded(child: body),
          if (oneHand && !quick) tabsBar,
          if (!isTpl && !quick) _panel(p, prefs),
        ]),
      ),
    ),
    );
  }

  /// 地點／來源欄位；輸入時下方列出最近用過的，點一下填入。
  /// 選了一個地點：填入名稱；是常用地點時一併加上它的預設標籤。
  void _usePlace(String name) => setState(() {
        placeCtl.value = TextEditingValue(text: name, selection: TextSelection.collapsed(offset: name.length));
        _placeAuto = false;
        for (final t in store.settings.placeNamed(name)?.tags ?? const <String>[]) {
          if (!selected.contains(t)) selected.add(t);
        }
      });

  /// 把目前的地點加入常用（連同目前選的標籤，之後選這個地點會自動帶入）。
  void _savePlace() {
    final name = placeCtl.text.trim();
    if (name.isEmpty) return;
    store.savePlace(name, tags: List.of(selected));
    setState(() {});
    showToast(context, tr.placeSaved(name));
  }

  /// 地點／來源欄位；取得焦點時下方列出常用地點（★）與最近用過的，點一下填入。
  List<Widget> _placeRows(Palette p, int dir) {
    final inflow = dir > 0;
    final text = placeCtl.text.trim();
    final saved = store.settings.placeNamed(text) != null;
    final suggestions =
        placeFocus.hasFocus ? store.placeSuggestions(query: text, dir: dir) : const <(String, bool)>[];
    return [
      _FieldRow(
        icon: inflow ? Icons.business_outlined : Icons.place_outlined,
        iconColor: const Color(0xFF16A37A),
        label: inflow ? tr.placeIn : tr.placeOut,
        active: placeFocus.hasFocus,
        onClear: placeCtl.text.isEmpty
            ? null
            : () => setState(() {
                  placeCtl.clear();
                  _placeAuto = false;
                }),
        actions: [
          if (text.isNotEmpty)
            IconButton(
              tooltip: saved ? tr.placeIsSaved : tr.savePlace,
              visualDensity: VisualDensity.compact,
              onPressed: saved ? null : _savePlace,
              icon: Icon(saved ? Icons.star : Icons.star_border, size: 20, color: saved ? p.accent : p.mute),
            ),
        ],
        input: TextField(
          controller: placeCtl,
          focusNode: placeFocus,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _placeAuto = false),
          onSubmitted: (v) {
            // 打的剛好是常用地點：帶入它的標籤
            if (store.settings.placeNamed(v) != null) _usePlace(store.settings.placeNamed(v)!.name);
          },
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: inflow ? tr.placeHintIn : tr.placeHintOut,
            filled: false,
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
      if (suggestions.isNotEmpty)
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(52, 0, 12, 6),
            children: [
              for (final (name, isSaved) in suggestions)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(isSaved ? Icons.star : Icons.history, size: 16, color: isSaved ? p.accent : p.mute),
                    label: Text(name, style: const TextStyle(fontSize: 13)),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _usePlace(name),
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  Widget _form(Palette p, bool oneHand) {
    final (acc, dir) = _target();
    final xs = _extras(acc?.id);
    final expr = vals['main'] ?? '';
    final color = tab.color;
    final now = DateTime.now();
    // 性質放在標籤欄位最前面（標籤面板的優先項）
    final tagParts = [
      if (need != null && tab.id != 'in') '${need!.icon} ${need!.label}',
      for (final t in selected) store.tagIcon(t) == null ? '#$t' : '${store.tagIcon(t)} $t',
    ];
    final tagText = tagParts.isEmpty ? null : tagParts.join('  ');

    final rows = <Widget>[
      // 金額
      InkWell(
        onTap: () => _focus('main'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 14, 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${acc?.icon ?? ''} ${tab.acc != null ? (dir > 0 ? acc?.inLabel : acc?.outLabel) ?? '' : acc?.name ?? ''}'
                    .trim(), style: TextStyle(fontSize: 12, color: p.mute)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                      text: expr.isEmpty ? '0.00' : expr.replaceAll('-', '−'),
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.w500,
                        color: expr.isEmpty ? color.withValues(alpha: .35) : color,
                        height: 1.1,
                      ),
                    ),
                    if (hasOperator(expr))
                      TextSpan(text: '  = ${fmt(evalExpression(expr))}', style: TextStyle(fontSize: 16, color: p.mute)),
                    TextSpan(text: '  ${acc?.unit ?? ''}', style: TextStyle(fontSize: 15, color: p.mute)),
                  ])),
                ),
              ]),
            ),
            _SquareButton(icon: Icons.list_alt, label: tr.multiLines, onTap: _advanced),
          ]),
        ),
      ),
      Container(
        height: field == 'main' ? 2 : 1,
        margin: const EdgeInsets.only(left: 20),
        color: color.withValues(alpha: field == 'main' ? .7 : .25),
      ),
      const SizedBox(height: 8),
      if (!sameDay(time, now))
        Container(
          margin: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: p.hero1, borderRadius: BorderRadius.circular(10)),
          child: Text(tr.backfillDay(dayLabel(time)), style: const TextStyle(fontSize: 13)),
        ),
      _FieldRow(
        icon: Icons.sell_outlined,
        iconColor: const Color(0xFFF0694F),
        label: tr.tags,
        value: tagText,
        placeholder: tr.pickTags,
        active: field == 'tags',
        onTap: () => _focus(field == 'tags' ? null : 'tags'),
        onClear: tagParts.isEmpty
            ? null
            : () => setState(() {
                  selected.clear();
                  need = null;
                }),
      ),
      if (tab.acc == null)
        _FieldRow(
          icon: Icons.category_outlined,
          iconColor: const Color(0xFF9B7CF0),
          label: tr.item,
          value: acc == null ? null : '${acc.icon} ${acc.name}',
          placeholder: tr.pickItem,
          active: field == 'acc',
          onTap: () => _focus(field == 'acc' ? null : 'acc'),
        ),
      _FieldRow(
        icon: Icons.schedule,
        iconColor: const Color(0xFFF5A524),
        label: tr.time,
        value: '${dayLabel(time)} ${hm(time)}',
        active: false,
        onTap: _pickTime,
        onClear: sameDay(time, now) ? null : () => setState(() => time = DateTime.now()),
      ),
      for (var i = 0; i < xs.length; i++)
        Builder(builder: (_) {
          final xa = store.account(xs[i].acc)!;
          final v = vals['x$i'] ?? '';
          return _FieldRow(
            emoji: xa.icon,
            label: xs[i].label,
            value: v.isEmpty
                ? null
                : '${xs[i].dir > 0 ? '+' : '−'}${hasOperator(v) ? fmt(evalExpression(v)) : v.replaceAll('-', '−')} ${xa.unit}',
            placeholder: tr.alsoRecord(xa.name),
            active: field == 'x$i',
            onTap: () => _focus('x$i'),
            onClear: v.isEmpty
                ? null
                : () => setState(() {
                      vals.remove('x$i');
                      _autoFilled.remove('x$i');
                    }),
          );
        }),
      if (_autoFrom != null && _autoFilled.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: MuteText(tr.autoFilledFrom(_autoFrom!), size: 12),
        ),
      if (_hasPlace) ..._placeRows(p, dir),
      _FieldRow(
        icon: Icons.photo_library_outlined,
        iconColor: const Color(0xFFF0694F),
        label: tr.photos,
        value: photos.isEmpty ? null : tr.photosCount(photos.length),
        placeholder: PhotoStore.cameraSupported ? tr.photoPlaceholderCamera : tr.photoPlaceholderFile,
        active: false,
        onTap: () => _addPhotos(false),
        actions: [
          if (PhotoStore.cameraSupported)
            IconButton(tooltip: tr.takePhoto, onPressed: () => _addPhotos(true), icon: Icon(Icons.photo_camera_outlined, color: p.accentDeep)),
          IconButton(tooltip: tr.gallery, onPressed: () => _addPhotos(false), icon: Icon(Icons.add_photo_alternate_outlined, color: p.accentDeep)),
        ],
      ),
      if (photos.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: PhotoStrip(
            photos: photos,
            onRemove: (n) => setState(() {
              photos.remove(n);
              PhotoStore.delete([n]);
            }),
          ),
        ),
      _FieldRow(
        icon: Icons.bookmark_border,
        iconColor: const Color(0xFF3B9CF0),
        label: tr.note,
        active: noteFocus.hasFocus,
        input: TextField(
          controller: noteCtl,
          focusNode: noteFocus,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: tr.noteHint,
            filled: false,
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _saveTemplate,
            icon: const Icon(Icons.star_border, size: 18),
            label: Text(tr.saveAsTemplate),
          ),
        ),
      ),
    ];

    if (!oneHand) return ListView(padding: EdgeInsets.zero, children: rows);
    // 單手模式：欄位靠下，貼近拇指
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: rows),
        ),
      ),
    );
  }

  Widget _templateList(Palette p) {
    final s = LedgerScope.of(context);
    final templates = s.settings.templates;
    if (templates.isEmpty) {
      return Center(child: MuteText(tr.noTemplatesYet, size: 13, align: TextAlign.center));
    }
    final groups = <String, List<Template>>{};
    for (final t in templates) {
      groups.putIfAbsent(t.tab.isEmpty ? 'out' : t.tab, () => []).add(t);
    }
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
        child: MuteText(sameDay(time, DateTime.now()) ? tr.tapToRecord : tr.tapToRecordOn(dayLabel(time))),
      ),
      for (final rt in recordTabs)
        if (groups[rt.id] case final list?) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Text(rt.name, style: TextStyle(fontSize: 12, color: rt.color, fontWeight: FontWeight.w600)),
          ),
          for (final t in list)
            InkWell(
              onTap: () => _useTemplate(t),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(children: [
                  EmojiCircle(t.icon.isEmpty ? rt.icon : t.icon, color: rt.color, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      MuteText(lineSummary(s, t.lines)),
                    ]),
                  ),
                  Icon(Icons.chevron_right, color: p.mute),
                ]),
              ),
            ),
        ],
    ]);
  }

  Widget _panel(Palette p, UiPrefs prefs) {
    final f = field;
    if (f == null) {
      return Container(
        decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line))),
        child: Row(children: [
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => _focus('main'),
            icon: const Icon(Icons.dialpad, size: 18),
            label: Text(tr.numberPad),
          ),
          const Spacer(),
          FilledButton(onPressed: () => _save(again: false), child: Text(tr.done)),
          const SizedBox(width: 12),
        ]),
      );
    }

    final String title;
    final Widget content;
    if (f == 'tags') {
      title = tr.tags;
      content = SizedBox(
        height: 360,
        child: TagSelector(
          tabId: tab.id,
          selected: selected,
          onToggle: (t) => setState(() {
            if (!selected.remove(t)) selected.add(t);
          }),
          need: tab.id == 'in' ? null : need,
          onNeed: tab.id == 'in' ? null : (n) => setState(() => need = n),
          color: tab.color,
          expand: true,
          onManage: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TagGroupPage(tabId: tab.id))),
        ),
      );
    } else if (f == 'acc') {
      title = tr.recordItems;
      content = _accPicker(p);
    } else {
      final (acc, _) = _target();
      final xs = _extras(acc?.id);
      final i = f.startsWith('x') ? int.tryParse(f.substring(1)) : null;
      title = i != null && i < xs.length ? tr.inputOf(xs[i].label, store.account(xs[i].acc)?.unit ?? '') : tr.inputAmount;
      content = Keypad(onKey: _onKey, oneHand: prefs.oneHand, leftHand: prefs.leftHanded);
    }

    return Container(
      decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 42,
          child: Row(children: [
            const SizedBox(width: 16),
            Text(title, style: TextStyle(fontSize: 13, color: p.mute)),
            const Spacer(),
            IconButton(
              tooltip: tr.collapse,
              onPressed: () => _focus(null),
              icon: Icon(Icons.keyboard_arrow_down, color: p.ink),
            ),
          ]),
        ),
        content,
      ]),
    );
  }

  Widget _accPicker(Palette p) {
    final (acc, _) = _target();
    return SizedBox(
      height: 220,
      child: ListView(children: [
        for (final a in _healthAccounts())
          InkWell(
            onTap: () => setState(() {
              healthAcc = a.id;
              vals.removeWhere((k, _) => k != 'main');
              field = 'main';
            }),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Text(a.icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text('${a.name}（${a.unit}）', style: const TextStyle(fontSize: 16))),
                if (a.id == acc?.id) Icon(Icons.check, color: tab.color, size: 20),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// 頂列：返回、標題、保存。
///
/// 之前用 Stack 置中標題，Stack 的大小只等於標題文字寬，
/// 左右兩側的按鈕落在 Stack 範圍外，畫面被裁掉也點不到（無法取消、保存）。
/// 改成 Row，三個部分都在可點擊範圍內。
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onSave, required this.title});
  final VoidCallback onBack, onSave;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Row(children: [
        const SizedBox(width: 4),
        IconButton(
          tooltip: tr.cancel,
          onPressed: onBack,
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: p.ink),
        ),
        Expanded(child: Center(child: title)),
        TextButton(
          onPressed: onSave,
          child: Text(tr.saveCheck, style: TextStyle(fontSize: 16, color: p.accentDeep, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
      ]),
    );
  }
}

/// 標題列中間的「基本｜快速」切換。
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.quick, required this.onChanged});
  final bool quick;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget seg(bool v, IconData icon, String label) {
      final on = quick == v;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(v),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? p.card : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              boxShadow: on ? [BoxShadow(color: p.ink.withValues(alpha: .08), blurRadius: 4, offset: const Offset(0, 1))] : null,
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 16, color: on ? p.accentDeep : p.mute),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: on ? p.accentDeep : p.mute,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
            ]),
          ),
        ),
      );
    }

    return Semantics(
      label: tr.recordTitle,
      child: Container(
        width: 210,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          seg(false, Icons.dialpad, tr.recModeBasic),
          seg(true, Icons.bolt, tr.recModeQuick),
        ]),
      ),
    );
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar({
    required this.items,
    required this.current,
    required this.colorOf,
    required this.onTap,
    required this.bottomBorder,
  });
  final List<(String, String)> items;
  final String current;
  final Color Function(String) colorOf;
  final ValueChanged<String> onTap;
  final bool bottomBorder;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: p.card,
        border: Border(
          bottom: bottomBorder ? BorderSide(color: p.line) : BorderSide.none,
          top: bottomBorder ? BorderSide.none : BorderSide(color: p.line),
        ),
      ),
      child: Row(children: [
        for (final (id, name) in items)
          Expanded(
            child: InkWell(
              onTap: () => onTap(id),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(name,
                    style: TextStyle(
                      fontSize: 16,
                      color: id == current ? colorOf(id) : p.mute,
                      fontWeight: id == current ? FontWeight.w600 : FontWeight.w400,
                    )),
                const SizedBox(height: 4),
                Container(
                  width: 18,
                  height: 3,
                  decoration: BoxDecoration(
                    color: id == current ? colorOf(id) : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// 欄位列：圖示、名稱、值（或輸入框）、清除鈕；目前編輯中的欄位底色加深。
class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.active,
    this.icon,
    this.iconColor,
    this.emoji,
    this.value,
    this.placeholder = '',
    this.onTap,
    this.onClear,
    this.input,
    this.actions = const [],
  });
  final IconData? icon;
  final Color? iconColor;
  final String? emoji;
  final String label;
  final String? value;
  final String placeholder;
  final bool active;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final Widget? input;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: active ? p.soft : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
          child: SizedBox(
            height: 52,
            child: Row(children: [
              SizedBox(
                width: 26,
                child: emoji != null
                    ? Text(emoji!, style: const TextStyle(fontSize: 18))
                    : Icon(icon, size: 22, color: iconColor ?? p.mute),
              ),
              const SizedBox(width: 8),
              SizedBox(width: 56, child: Text(label, style: TextStyle(fontSize: 15, color: p.mute))),
              Expanded(
                child: input ??
                    Text(
                      value ?? placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, color: value == null ? p.mute.withValues(alpha: .7) : p.ink),
                    ),
              ),
              ...actions,
              if (onClear != null)
                IconButton(onPressed: onClear, icon: Icon(Icons.close, size: 18, color: p.mute))
              else if (actions.isEmpty)
                const SizedBox(width: 12),
            ]),
          ),
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: p.card,
      elevation: 1.5,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: p.outflow, size: 26),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: p.mute)),
          ]),
        ),
      ),
    );
  }
}
