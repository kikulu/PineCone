import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart' show FilePicker, FileType;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' show SharePlus, ShareParams, XFile;

import '../../legal.dart';
import '../../logic/csv.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../startup/startup_pages.dart';
import 'import_page.dart';

/// 設定首頁：分組清單，每一項進入自己的子頁，避免一頁塞滿。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    final prefs = UiPrefsScope.of(context);
    final s = store.settings;
    final tagCount = s.tags.values.fold<int>(0, (n, l) => n + l.length);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 32),
      children: [
        const Text('設定', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        const SectionHeader('操作'),
        _NavGroup(children: [
          _NavTile(
            icon: Icons.palette_outlined,
            title: '主題',
            value: prefs.theme.label,
            page: const ThemePage(),
          ),
          _NavTile(
            icon: Icons.back_hand_outlined,
            title: '單手模式',
            value: prefs.oneHand ? (prefs.hand == Hand.left ? '開啟・左手' : '開啟・右手') : '關閉',
            page: const OneHandPage(),
          ),
          _NavTile(
            icon: Icons.dashboard_customize_outlined,
            title: '首頁區塊',
            value: '顯示 ${prefs.visibleHome.length}／${homeSections.length}',
            page: const HomeLayoutPage(),
          ),
        ]),
        const SectionHeader('記錄'),
        _NavGroup(children: [
          _NavTile(icon: Icons.account_balance_wallet_outlined, title: '帳戶與目標', value: '${s.accounts.length} 個', page: const AccountsPage()),
          _NavTile(icon: Icons.monitor_weight_outlined, title: '身體狀態指標', value: '${s.metrics.length} 個', page: const MetricsPage()),
          _NavTile(icon: Icons.sell_outlined, title: '標籤', value: '$tagCount 個', page: const TagsPage()),
          _NavTile(icon: Icons.star_border, title: '常用範本', value: '${s.templates.length} 個', page: const TemplatesPage()),
        ]),
        const SectionHeader('資料'),
        const _NavGroup(children: [
          _NavTile(icon: Icons.cloud_download_outlined, title: '備份、匯入與匯出', page: DataPage()),
        ]),
        const SectionHeader('關於'),
        const _NavGroup(children: [
          _NavTile(icon: Icons.info_outline, title: '關於 $appName', value: 'v$appVersion', page: AboutPageZh()),
          _NavTile(icon: Icons.gavel_outlined, title: '免責聲明', page: DisclaimerPage()),
          _NavTile(icon: Icons.description_outlined, title: '授權條款', value: 'MIT', page: LicensePageZh()),
        ]),
      ],
    );
  }
}

// ---------- 共用元件 ----------

class _NavGroup extends StatelessWidget {
  const _NavGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, indent: 52, color: p.line),
          children[i],
        ],
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.page, this.value, this.leading});
  final IconData icon;
  final String title;
  final String? value;
  final Widget page;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListTile(
      leading: leading ?? Icon(icon, color: p.accentDeep),
      title: Text(title),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (value != null) Text(value!, style: TextStyle(color: p.mute, fontSize: 13)),
        Icon(Icons.chevron_right, color: p.mute),
      ]),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
    );
  }
}

/// 子頁外框：返回鍵、標題、右上動作。
class _SubPage extends StatelessWidget {
  const _SubPage({required this.title, required this.children, this.actions = const []});
  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 32), children: children),
      );
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.child);
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MuteText(label, size: 11),
        const SizedBox(height: 2),
        child,
      ]);
}

Widget _text(String initial, ValueChanged<String> onChanged, {bool number = false}) => TextFormField(
      initialValue: initial,
      onChanged: onChanged,
      keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
      style: const TextStyle(fontSize: 15),
    );

Widget _drop<T>(T value, Map<T, String> items, ValueChanged<T> onChanged) => DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );

String fmtPlain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

String goalSummary(Account a) {
  final g = a.goal;
  if (!g.hasTarget) return '未設目標';
  return '${g.period == Period.month ? '每月' : '每日'}${a.measureLabel()}'
      '${g.kind == GoalKind.max ? '上限' : '至少'} ${fmt(g.value)} ${a.unit}';
}

Future<bool> _confirm(BuildContext context, String title, String body) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('確定')),
      ],
    ),
  );
  return ok == true;
}

// ---------- 操作 ----------

/// 主題選擇：預設「跟隨系統」，在松果淺色與深色之間自動切換。
class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = UiPrefsScope.of(context);
    final p = Palette.of(context);
    return _SubPage(title: '主題', children: [
      _NavGroup(children: [
        for (final t in AppTheme.values)
          ListTile(
            leading: _ThemeSwatch(theme: t),
            title: Text(t.label),
            subtitle: Text(t.hint, style: const TextStyle(fontSize: 12)),
            trailing: prefs.theme == t
                ? Icon(Icons.check_circle, color: p.accentDeep)
                : Icon(Icons.circle_outlined, color: p.line),
            selected: prefs.theme == t,
            selectedColor: p.ink,
            onTap: () => prefs.setTheme(t),
          ),
      ]),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: MuteText('預設為「跟隨系統」：手機切到深色模式時自動換成松果深色。這個設定只存在這台裝置。'),
      ),
    ]);
  }
}

/// 主題縮圖：底色上放主色、次色、流入、流出四個色點；跟隨系統則左右各半。
class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.theme});
  final AppTheme theme;

  Widget _half(Palette p) => Expanded(
        child: Container(
          color: p.bg,
          alignment: Alignment.center,
          child: Wrap(spacing: 2, runSpacing: 2, children: [
            for (final c in [p.accent, p.accentDeep, p.inflow, p.outflow])
              Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dark = theme.darkPalette;
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Palette.of(context).line),
      ),
      child: Row(children: [
        _half(theme.palette),
        if (dark != null) _half(dark),
      ]),
    );
  }
}

class OneHandPage extends StatelessWidget {
  const OneHandPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = UiPrefsScope.of(context);
    return _SubPage(title: '單手模式', children: [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.oneHand,
            onChanged: prefs.setOneHand,
            title: const Text('單手模式'),
            subtitle: const Text('記一筆的分頁與欄位移到拇指附近，鍵盤靠向慣用手；＋ 按鈕移到角落', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 4),
          Row(children: [
            const Text('慣用手'),
            const Spacer(),
            SegmentedButton<Hand>(
              segments: const [
                ButtonSegment(value: Hand.left, label: Text('左手')),
                ButtonSegment(value: Hand.right, label: Text('右手')),
              ],
              selected: {prefs.hand},
              showSelectedIcon: false,
              onSelectionChanged: (s) => prefs.setHand(s.first),
            ),
          ]),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: MuteText('👆 左右滑動：首頁／報表切換頁面、流水切換月份、記一筆切換分頁。這個設定只存在這台裝置。'),
      ),
    ]);
  }
}

class HomeLayoutPage extends StatelessWidget {
  const HomeLayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final prefs = UiPrefsScope.of(context);
    final byId = {for (final s in homeSections) s.id: s};
    return Scaffold(
      appBar: AppBar(title: const Text('首頁區塊'), actions: [
        TextButton(onPressed: prefs.resetHome, child: const Text('還原預設')),
      ]),
      body: Column(children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 4, 18, 8),
          child: MuteText('按住右側把手拖曳調整順序，開關決定是否顯示。這個設定只存在這台裝置。'),
        ),
        Expanded(
          child: ReorderableListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            buildDefaultDragHandles: false,
            onReorderItem: prefs.reorderHome,
            children: [
              for (final (i, id) in prefs.homeOrder.indexed)
                Padding(
                  key: ValueKey(id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: p.card,
                    borderRadius: BorderRadius.circular(14),
                    child: ListTile(
                    leading: Switch(
                      value: !prefs.homeHidden.contains(id),
                      onChanged: (v) => prefs.setHomeVisible(id, v),
                    ),
                    title: Text(byId[id]?.name ?? id),
                    subtitle: Text(byId[id]?.hint ?? '', style: const TextStyle(fontSize: 12)),
                    trailing: ReorderableDragStartListener(index: i, child: Icon(Icons.drag_handle, color: p.mute)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}

// ---------- 帳戶 ----------

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    return _SubPage(
      title: '帳戶與目標',
      actions: [
        IconButton(
          tooltip: '新增帳戶',
          icon: const Icon(Icons.add),
          onPressed: () {
            store.addAccount();
            final a = store.accounts.last;
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => AccountDetailPage(account: a)));
          },
        ),
      ],
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: MuteText('每種資源一個帳戶。新增的帳戶會出現在「記一筆 › 健康 › 項目」。'),
        ),
        _NavGroup(children: [
          for (final a in store.accounts)
            ListTile(
              leading: Text(a.icon, style: const TextStyle(fontSize: 22)),
              title: Text('${a.name}（${a.unit}）'),
              subtitle: Text(goalSummary(a), style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AccountDetailPage(account: a))),
            ),
        ]),
      ],
    );
  }
}

class AccountDetailPage extends StatelessWidget {
  const AccountDetailPage({super.key, required this.account});
  final Account account;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final a = account;
    void changed() => store.settingsChanged();
    double toNum(String v) => double.tryParse(v) ?? 0;
    Widget gap() => const SizedBox(height: 12);

    return _SubPage(title: '${a.icon} ${a.name}', children: [
      const SectionHeader('基本資料'),
      AppCard(
        child: Column(children: [
          Row(children: [
            SizedBox(width: 72, child: _Field('圖示', _text(a.icon, (v) {
              a.icon = v;
              changed();
            }))),
            const SizedBox(width: 8),
            Expanded(child: _Field('名稱', _text(a.name, (v) {
              a.name = v;
              changed();
            }))),
            const SizedBox(width: 8),
            SizedBox(width: 88, child: _Field('單位', _text(a.unit, (v) {
              a.unit = v;
              changed();
            }))),
          ]),
          gap(),
          Row(children: [
            Expanded(child: _Field('流入的稱呼', _text(a.inLabel, (v) {
              a.inLabel = v;
              changed();
            }))),
            const SizedBox(width: 8),
            Expanded(child: _Field('流出的稱呼', _text(a.outLabel, (v) {
              a.outLabel = v;
              changed();
            }))),
          ]),
          gap(),
          Row(children: [
            Expanded(
              child: _Field('一句話記帳的預設方向', _drop<int>(a.defaultDir, {1: '流入 +', -1: '流出 −'}, (v) {
                a.defaultDir = v;
                changed();
              })),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field('每日基礎流出', _text(fmtPlain(a.base), (v) {
                a.base = toNum(v);
                changed();
              }, number: true)),
            ),
          ]),
          const SizedBox(height: 6),
          const Align(alignment: Alignment.centerLeft, child: MuteText('每日基礎流出用於熱量的基礎代謝，會算進熱量淨額。', size: 11)),
        ]),
      ),
      const SectionHeader('目標'),
      AppCard(
        child: Column(children: [
          Row(children: [
            Expanded(
              child: _Field('看哪個數字', _drop<Measure>(a.goal.measure, {Measure.inflow: '流入', Measure.outflow: '流出', Measure.net: '淨額'}, (v) {
                a.goal.measure = v;
                changed();
              })),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field('類型', _drop<GoalKind>(a.goal.kind, {GoalKind.max: '上限', GoalKind.min: '至少'}, (v) {
                a.goal.kind = v;
                changed();
              })),
            ),
          ]),
          gap(),
          Row(children: [
            Expanded(
              child: _Field('數值（0 表示不設）', _text(fmtPlain(a.goal.value), (v) {
                a.goal.value = toNum(v);
                changed();
              }, number: true)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field('週期', _drop<Period>(a.goal.period, {Period.day: '每日', Period.month: '每月'}, (v) {
                a.goal.period = v;
                changed();
              })),
            ),
          ]),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: MuteText('目前：${goalSummary(a)}', size: 12)),
        ]),
      ),
      const SizedBox(height: 24),
      OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: p.outflow, minimumSize: const Size.fromHeight(46)),
        onPressed: () async {
          final ok = await _confirm(context, '刪除「${a.name}」帳戶？', '已記錄的分錄會保留，但不再顯示這個帳戶。');
          if (!ok || !context.mounted) return;
          store.removeAccount(a);
          Navigator.of(context).pop();
        },
        child: const Text('刪除這個帳戶'),
      ),
    ]);
  }
}

// ---------- 指標 ----------

class MetricsPage extends StatelessWidget {
  const MetricsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    return _SubPage(
      title: '身體狀態指標',
      actions: [IconButton(tooltip: '新增指標', icon: const Icon(Icons.add), onPressed: store.addMetric)],
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: MuteText('快照型資料，每天一筆、不累加，例如體重、血壓、心情。評分制填 5 會顯示表情按鈕。'),
        ),
        for (final m in List.of(store.settings.metrics))
          Padding(
            key: ValueKey(m.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: _Field('名稱', _text(m.name, (v) {
                  m.name = v;
                  store.settingsChanged();
                }))),
                const SizedBox(width: 8),
                SizedBox(width: 72, child: _Field('單位', _text(m.unit, (v) {
                  m.unit = v;
                  store.settingsChanged();
                }))),
                const SizedBox(width: 8),
                SizedBox(width: 84, child: _Field('評分制', _text('${m.scale}', (v) {
                  m.scale = int.tryParse(v) ?? 0;
                  store.settingsChanged();
                }, number: true))),
                IconButton(onPressed: () => store.removeMetric(m), icon: const Icon(Icons.delete_outline)),
              ]),
            ),
          ),
      ],
    );
  }
}

// ---------- 標籤 ----------

class TagsPage extends StatelessWidget {
  const TagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    return _SubPage(title: '標籤', children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText('標籤依「記一筆」的分頁分組。刪除標籤不會影響已經記錄的資料。'),
      ),
      _NavGroup(children: [
        for (final rt in recordTabs)
          _NavTile(
            icon: Icons.sell_outlined,
            leading: CircleAvatar(radius: 14, backgroundColor: rt.color.withValues(alpha: .15), child: Text(rt.icon, style: const TextStyle(fontSize: 14))),
            title: rt.name,
            value: '${store.tagsOf(rt.id).length} 個',
            page: TagGroupPage(tabId: rt.id),
          ),
      ]),
    ]);
  }
}

class TagGroupPage extends StatefulWidget {
  const TagGroupPage({super.key, required this.tabId});
  final String tabId;
  @override
  State<TagGroupPage> createState() => _TagGroupPageState();
}

class _TagGroupPageState extends State<TagGroupPage> {
  final ctl = TextEditingController();

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void _add() {
    final t = TagDef.parse(ctl.text);
    if (t == null) return;
    LedgerScope.read(context).addTag(widget.tabId, t);
    ctl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final rt = tabById(widget.tabId);
    final tags = List.of(store.tagsOf(widget.tabId));
    return _SubPage(title: '${rt.name}標籤', children: [
      AppCard(
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: ctl,
              onSubmitted: (_) => _add(),
              decoration: const InputDecoration(hintText: '新標籤，如「🍣 壽司」'),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _add, child: const Text('新增')),
        ]),
      ),
      const SizedBox(height: 12),
      _NavGroup(children: [
        if (tags.isEmpty) const Padding(padding: EdgeInsets.all(18), child: Center(child: MuteText('沒有標籤'))),
        for (final t in tags)
          ListTile(
            leading: Text(t.icon.isEmpty ? '#' : t.icon, style: const TextStyle(fontSize: 20)),
            title: Text(t.name),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: p.outflow),
              onPressed: () {
                final i = store.removeTag(widget.tabId, t);
                showToast(context, '已刪除標籤「${t.name}」',
                    actionLabel: '復原', onAction: () => store.restoreTag(widget.tabId, i, t));
              },
            ),
          ),
      ]),
    ]);
  }
}

// ---------- 範本 ----------

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final list = List.of(store.settings.templates);
    return _SubPage(title: '常用範本', children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText('在「記一筆」按「存成範本」新增，之後在範本分頁點一下就能記錄。'),
      ),
      _NavGroup(children: [
        if (list.isEmpty) const Padding(padding: EdgeInsets.all(18), child: Center(child: MuteText('沒有範本'))),
        for (final t in list)
          ListTile(
            leading: EmojiCircle(t.icon.isEmpty ? tabById(t.tab).icon : t.icon, color: tabById(t.tab).color, size: 36),
            title: Text(t.name),
            subtitle: Text(lineSummary(store, t.lines), style: const TextStyle(fontSize: 12)),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: p.outflow),
              onPressed: () {
                final i = store.settings.templates.indexOf(t);
                store.removeTemplate(t);
                showToast(context, '已刪除範本「${t.name}」', actionLabel: '復原', onAction: () {
                  store.settings.templates.insert(i.clamp(0, store.settings.templates.length), t);
                  store.settingsChanged();
                });
              },
            ),
          ),
      ]),
    ]);
  }
}

// ---------- 資料 ----------

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  bool get _desktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  String _stamp() {
    final n = DateTime.now();
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${p2(n.month)}${p2(n.day)}_${p2(n.hour)}${p2(n.minute)}';
  }

  Future<void> _exportCsv(BuildContext context) async {
    final store = LedgerScope.read(context);
    final csv = store.exportCsv();
    final name = 'pinecone_${_stamp()}.csv';
    final bytes = utf8.encode(csv);
    try {
      if (_desktop) {
        final path = await FilePicker.platform.saveFile(
          dialogTitle: '匯出 CSV',
          fileName: name,
          type: FileType.custom,
          allowedExtensions: ['csv'],
          bytes: bytes,
        );
        if (path == null) return;
        // 部分平台 saveFile 只回傳路徑，不寫檔
        final f = File(path);
        if (!await f.exists() || await f.length() == 0) await f.writeAsBytes(bytes, flush: true);
        if (context.mounted) showToast(context, '已匯出到 $path');
      } else {
        final dir = await getTemporaryDirectory();
        final f = File('${dir.path}${Platform.pathSeparator}$name');
        await f.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(ShareParams(
          files: [XFile(f.path, mimeType: 'text/csv')],
          subject: '$appName 匯出 $name',
        ));
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: csv));
      if (context.mounted) showToast(context, '無法儲存檔案，已改為複製 CSV 到剪貼簿');
    }
  }

  Future<void> _importCsvFile(BuildContext context) async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );
      final file = res?.files.single;
      if (file == null) return;
      final bytes = file.bytes ?? (file.path == null ? null : await File(file.path!).readAsBytes());
      if (bytes == null) return;
      if (!context.mounted) return;
      _openImport(context, utf8.decode(bytes, allowMalformed: true), file.name);
    } catch (_) {
      if (context.mounted) showToast(context, '無法開啟檔案');
    }
  }

  Future<void> _importCsvText(BuildContext context) async {
    final text = await _pasteDialog(context, '貼上 CSV', '從 Excel 或其他 App 複製的 CSV 內容');
    if (text != null && context.mounted) _openImport(context, text, '貼上的內容');
  }

  void _openImport(BuildContext context, String text, String name) {
    // 大量替代字元代表不是 UTF-8（例如 Big5、GBK）
    final bad = '�'.allMatches(text).length;
    if (bad > 3) {
      showToast(context, '檔案不是 UTF-8 編碼，請用 Excel 開啟後另存為「CSV UTF-8」再匯入');
      return;
    }
    final rows = decodeCsv(text);
    if (rows.length < 2) {
      showToast(context, '沒有讀到資料列');
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CsvImportPage(rows: rows, fileName: name)));
  }

  Future<String?> _pasteDialog(BuildContext context, String title, String hint) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctl, maxLines: 8, decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('下一步')),
        ],
      ),
    );
    final text = ctl.text;
    ctl.dispose();
    return ok == true && text.trim().isNotEmpty ? text : null;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.read(context);
    return _SubPage(title: '備份、匯入與匯出', children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText('📱 資料存在這台裝置。CSV 可以用 Excel、Google 試算表開啟；圖片不包含在 CSV 內。'),
      ),
      const SectionHeader('CSV'),
      _NavGroup(children: [
        ListTile(
          leading: Icon(Icons.ios_share, color: p.accentDeep),
          title: const Text('匯出 CSV'),
          subtitle: Text(_desktop ? '選擇存檔位置' : '用分享選單存到檔案、雲端硬碟或寄出', style: const TextStyle(fontSize: 12)),
          onTap: () => _exportCsv(context),
        ),
        ListTile(
          leading: Icon(Icons.file_open_outlined, color: p.accentDeep),
          title: const Text('匯入 CSV 檔案'),
          subtitle: const Text('$appName 匯出的檔案，或隨手記、CWMoney 等其他 App 的 CSV', style: TextStyle(fontSize: 12)),
          onTap: () => _importCsvFile(context),
        ),
        ListTile(
          leading: Icon(Icons.content_paste, color: p.accentDeep),
          title: const Text('貼上 CSV 文字匯入'),
          onTap: () => _importCsvText(context),
        ),
      ]),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
        child: MuteText('其他 App 匯出的是 Excel（.xls／.xlsx）時，請先用 Excel 開啟，另存為「CSV UTF-8（逗號分隔）」再匯入。'),
      ),
      const SectionHeader('完整備份（JSON，含設定）'),
      _NavGroup(children: [
        ListTile(
          leading: Icon(Icons.copy_all_outlined, color: p.accentDeep),
          title: const Text('複製完整備份'),
          subtitle: const Text('包含帳戶、標籤、範本等設定，與網頁原型通用', style: TextStyle(fontSize: 12)),
          onTap: () async {
            final json = store.exportJson();
            await Clipboard.setData(ClipboardData(text: json));
            if (context.mounted) showToast(context, '已複製到剪貼簿（${(json.length / 1024).toStringAsFixed(1)} KB）');
          },
        ),
        ListTile(
          leading: Icon(Icons.restore, color: p.accentDeep),
          title: const Text('從完整備份還原'),
          subtitle: const Text('會覆蓋目前所有資料', style: TextStyle(fontSize: 12)),
          onTap: () async {
            final raw = await _pasteDialog(context, '從完整備份還原', '貼上先前複製的 JSON（會覆蓋現有資料）');
            if (raw == null || !context.mounted) return;
            try {
              LedgerScope.read(context).importJson(raw);
              showToast(context, '還原完成');
            } catch (_) {
              showToast(context, '格式不正確');
            }
          },
        ),
      ]),
      const SizedBox(height: 24),
      OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: p.outflow, minimumSize: const Size.fromHeight(46)),
        onPressed: () async {
          if (await _confirm(context, '清除全部資料？', '所有紀錄與設定都會回到預設，無法復原。建議先匯出備份。')) {
            store.clearAll();
            if (context.mounted) showToast(context, '已清除');
          }
        },
        child: const Text('清除全部資料'),
      ),
    ]);
  }
}
