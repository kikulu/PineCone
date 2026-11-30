import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart' show FilePicker, FilePickerStatus, FileType;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' show SharePlus, ShareParams, XFile;

import '../../legal.dart';
import '../../logic/csv.dart';
import '../../logic/kbf_import.dart';
import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../common/tag_selector.dart';
import '../record/record_page.dart';
import '../startup/startup_pages.dart';
import 'import_page.dart';
import '../../l10n/l10n.dart';
import '../common/icon_picker.dart';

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
        Text(tr.settingsTitle, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        SectionHeader(tr.secOperation),
        _NavGroup(children: [
          _NavTile(
            icon: Icons.translate,
            title: tr.language,
            value: prefs.language.nativeName,
            page: const LanguagePage(),
          ),
          _NavTile(
            icon: Icons.palette_outlined,
            title: tr.theme,
            value: prefs.theme.label,
            page: const ThemePage(),
          ),
          _NavTile(
            icon: Icons.back_hand_outlined,
            title: tr.oneHand,
            value: prefs.oneHand ? (prefs.hand == Hand.left ? tr.onLeft : tr.onRight) : tr.off,
            page: const OneHandPage(),
          ),
          _NavTile(
            icon: Icons.dashboard_customize_outlined,
            title: tr.homeSectionsTitle,
            value: tr.shownOf(prefs.visibleHome.length, homeSections.length),
            page: const HomeLayoutPage(),
          ),
          _NavTile(
            icon: Icons.insert_chart_outlined,
            title: tr.reportLayout,
            value: tr.shownOf(prefs.visibleReport.length, reportSections.length),
            page: const ReportLayoutPage(),
          ),
        ]),
        SectionHeader(tr.secRecords),
        _NavGroup(children: [
          _NavTile(icon: Icons.account_balance_wallet_outlined, title: tr.accountsAndGoals, value: tr.countUnit(s.accounts.length), page: const AccountsPage()),
          _NavTile(icon: Icons.monitor_weight_outlined, title: tr.bodyMetrics, value: tr.countUnit(s.metrics.length), page: const MetricsPage()),
          _NavTile(icon: Icons.sell_outlined, title: tr.tags, value: tr.countUnit(tagCount), page: const TagsPage()),
          _NavTile(icon: Icons.star_border, title: tr.commonTemplates, value: tr.countUnit(s.templates.length), page: const TemplatesPage()),
          _NavTile(icon: Icons.place_outlined, title: tr.commonPlaces, value: tr.countUnit(s.places.length), page: const PlacesPage()),
          _NavTile(icon: Icons.edit_note, title: tr.recordDefaults, page: const RecordDefaultsPage()),
        ]),
        SectionHeader(tr.secData),
        _NavGroup(children: [
          _NavTile(icon: Icons.cloud_download_outlined, title: tr.backupImportExport, page: const DataPage()),
        ]),
        SectionHeader(tr.secAbout),
        _NavGroup(children: [
          _NavTile(icon: Icons.info_outline, title: tr.aboutApp(appName), value: 'v$appVersion', page: const AboutPageZh()),
          _NavTile(icon: Icons.gavel_outlined, title: tr.disclaimer, page: const DisclaimerPage()),
          _NavTile(icon: Icons.description_outlined, title: tr.license, value: 'MIT', page: const LicensePageZh()),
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
  if (!g.hasTarget) return tr.noGoal;
  return tr.goalSummary(g.period == Period.month ? tr.perMonth : tr.perDay, a.measureLabel(),
      g.kind == GoalKind.max ? tr.goalMax : tr.goalMin, fmt(g.value), a.unit);
}

Future<bool> _confirm(BuildContext context, String title, String body) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.ok)),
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
    return _SubPage(title: tr.theme, children: [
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
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: MuteText(tr.themeNote),
      ),
    ]);
  }
}

/// 語言選擇：跟隨系統、繁體中文、English、한국어、日本語。
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = UiPrefsScope.of(context);
    final p = Palette.of(context);
    return _SubPage(title: tr.language, children: [
      _NavGroup(children: [
        for (final l in AppLanguage.values)
          ListTile(
            leading: Icon(l == AppLanguage.system ? Icons.smartphone : Icons.translate, color: p.accentDeep),
            title: Text(l.nativeName),
            subtitle: l == AppLanguage.system
                ? Text(AppLanguage.system.resolve().nativeName, style: const TextStyle(fontSize: 12))
                : null,
            trailing: prefs.language == l
                ? Icon(Icons.check_circle, color: p.accentDeep)
                : Icon(Icons.circle_outlined, color: p.line),
            selected: prefs.language == l,
            selectedColor: p.ink,
            onTap: () => prefs.setLanguage(l),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: MuteText(tr.languageNote),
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
    return _SubPage(title: tr.oneHand, children: [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.oneHand,
            onChanged: prefs.setOneHand,
            title: Text(tr.oneHand),
            subtitle: Text(tr.oneHandSubtitle, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Text(tr.dominantHand),
            const Spacer(),
            SegmentedButton<Hand>(
              segments: [
                ButtonSegment(value: Hand.left, label: Text(tr.leftHand)),
                ButtonSegment(value: Hand.right, label: Text(tr.rightHand)),
              ],
              selected: {prefs.hand},
              showSelectedIcon: false,
              onSelectionChanged: (s) => prefs.setHand(s.first),
            ),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: MuteText(tr.swipeNote),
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
      appBar: AppBar(title: Text(tr.homeSectionsTitle), actions: [
        TextButton(onPressed: prefs.resetHome, child: Text(tr.resetDefault)),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
          child: MuteText(tr.homeSectionsNote),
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

/// 報表區塊：排序、顯示，以及有多種圖表的區塊選擇圖表類型。
class ReportLayoutPage extends StatelessWidget {
  const ReportLayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final prefs = UiPrefsScope.of(context);
    final byId = {for (final s in reportSections) s.id: s};
    return Scaffold(
      appBar: AppBar(title: Text(tr.reportLayout), actions: [
        TextButton(onPressed: prefs.resetReport, child: Text(tr.resetDefault)),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
          child: MuteText(tr.reportLayoutNote),
        ),
        Expanded(
          child: ReorderableListView(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            buildDefaultDragHandles: false,
            onReorderItem: prefs.reorderReport,
            children: [
              for (final (i, id) in prefs.reportOrder.indexed)
                Padding(
                  key: ValueKey(id),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: p.card,
                    borderRadius: BorderRadius.circular(14),
                    child: Column(children: [
                      ListTile(
                        leading: Switch(
                          value: !prefs.reportHidden.contains(id),
                          onChanged: (v) => prefs.setReportVisible(id, v),
                        ),
                        title: Text(byId[id]?.name ?? id),
                        subtitle: Text(byId[id]?.hint ?? '', style: const TextStyle(fontSize: 12)),
                        trailing: ReorderableDragStartListener(index: i, child: Icon(Icons.drag_handle, color: p.mute)),
                      ),
                      if ((byId[id]?.charts.length ?? 0) > 1 && !prefs.reportHidden.contains(id))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Row(children: [
                            MuteText(tr.chartType, size: 12),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SegmentedButton<String>(
                                segments: [
                                  for (final c in byId[id]!.charts)
                                    ButtonSegment(value: c, label: Text(chartTypeName(c)), icon: Icon(_chartIcon(c), size: 18)),
                                ],
                                selected: {prefs.reportChart(id)},
                                showSelectedIcon: false,
                                onSelectionChanged: (s) => prefs.setReportChart(id, s.first),
                              ),
                            ),
                          ]),
                        ),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }

  static IconData _chartIcon(String c) => switch (c) {
        'donut' => Icons.donut_large,
        'rank' => Icons.align_horizontal_left,
        'line' => Icons.show_chart,
        _ => Icons.bar_chart,
      };
}

// ---------- 帳戶 ----------

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    return _SubPage(
      title: tr.accountsAndGoals,
      actions: [
        IconButton(
          tooltip: tr.addAccount,
          icon: const Icon(Icons.add),
          onPressed: () {
            store.addAccount();
            final a = store.accounts.last;
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => AccountDetailPage(account: a)));
          },
        ),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: MuteText(tr.accountsNote),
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
      SectionHeader(tr.basicInfo),
      AppCard(
        child: Column(children: [
          Row(children: [
            SizedBox(width: 72, child: _Field(tr.icon, _text(a.icon, (v) {
              a.icon = v;
              changed();
            }))),
            const SizedBox(width: 8),
            Expanded(child: _Field(tr.name, _text(a.name, (v) {
              a.name = v;
              changed();
            }))),
            const SizedBox(width: 8),
            SizedBox(width: 88, child: _Field(tr.unit, _text(a.unit, (v) {
              a.unit = v;
              changed();
            }))),
          ]),
          gap(),
          Row(children: [
            Expanded(child: _Field(tr.inflowName, _text(a.inLabel, (v) {
              a.inLabel = v;
              changed();
            }))),
            const SizedBox(width: 8),
            Expanded(child: _Field(tr.outflowName, _text(a.outLabel, (v) {
              a.outLabel = v;
              changed();
            }))),
          ]),
          gap(),
          Row(children: [
            Expanded(
              child: _Field(tr.quickDefaultDir, _drop<int>(a.defaultDir, {1: tr.inPlus, -1: tr.outMinus}, (v) {
                a.defaultDir = v;
                changed();
              })),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field(tr.dailyBase, _text(fmtPlain(a.base), (v) {
                a.base = toNum(v);
                changed();
              }, number: true)),
            ),
          ]),
          const SizedBox(height: 6),
          Align(alignment: Alignment.centerLeft, child: MuteText(tr.dailyBaseNote, size: 11)),
        ]),
      ),
      SectionHeader(tr.goal),
      AppCard(
        child: Column(children: [
          Row(children: [
            Expanded(
              child: _Field(tr.whichNumber, _drop<Measure>(a.goal.measure, {Measure.inflow: tr.inflow, Measure.outflow: tr.outflow, Measure.net: tr.net}, (v) {
                a.goal.measure = v;
                changed();
              })),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field(tr.goalType, _drop<GoalKind>(a.goal.kind, {GoalKind.max: tr.goalMax, GoalKind.min: tr.goalMin}, (v) {
                a.goal.kind = v;
                changed();
              })),
            ),
          ]),
          gap(),
          Row(children: [
            Expanded(
              child: _Field(tr.goalValue, _text(fmtPlain(a.goal.value), (v) {
                a.goal.value = toNum(v);
                changed();
              }, number: true)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Field(tr.period, _drop<Period>(a.goal.period, {Period.day: tr.perDay, Period.month: tr.perMonth}, (v) {
                a.goal.period = v;
                changed();
              })),
            ),
          ]),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerLeft, child: MuteText(tr.currentGoal(goalSummary(a)), size: 12)),
        ]),
      ),
      const SizedBox(height: 24),
      OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: p.outflow, minimumSize: const Size.fromHeight(46)),
        onPressed: () async {
          final ok = await _confirm(context, tr.deleteAccountQ(a.name), tr.deleteAccountBody);
          if (!ok || !context.mounted) return;
          store.removeAccount(a);
          Navigator.of(context).pop();
        },
        child: Text(tr.deleteThisAccount),
      ),
    ]);
  }
}

// ---------- 記一筆預設 ----------

/// 記一筆預設：開啟時的分頁，以及各分頁的預設標籤、性質、項目與附加欄位。
class RecordDefaultsPage extends StatelessWidget {
  const RecordDefaultsPage({super.key});

  static String summary(LedgerStore store, String tabId) {
    final d = store.settings.recordDefaults[tabId];
    if (d == null || d.isEmpty) return tr.unset;
    return [
      if (d.account != null) store.account(d.account!)?.name ?? '',
      if (d.tags.isNotEmpty) tr.tagsN(d.tags.length),
      if (d.need != null) d.need!.label,
      if (d.hiddenExtras.isNotEmpty) tr.hiddenFieldsN(d.hiddenExtras.length),
    ].where((x) => x.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    final s = store.settings;
    final tabs = recordTabs.where((t) => t.acc == null || store.account(t.acc!) != null).toList();
    final starts = <String, String>{
      '': tr.firstTab,
      recordTemplateTabId: tr.templates,
      for (final t in tabs) t.id: '${t.icon} ${t.name}',
    };
    return _SubPage(title: tr.recordDefaults, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText(tr.recordDefaultsNote),
      ),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Field(
            tr.plusOpens,
            _drop<String>(
              UiPrefsScope.of(context).recordEntry,
              {for (final m in UiPrefs.recordEntryModes) m: UiPrefs.recordEntryName(m)},
              (v) => UiPrefsScope.read(context).setRecordEntry(v),
            ),
          ),
          const SizedBox(height: 4),
          MuteText(tr.plusOpensNote, size: 12),
          const SizedBox(height: 12),
          _Field(
            tr.startTab,
            _drop<String>(starts.containsKey(s.startTab) ? s.startTab : '', starts, (v) {
              s.startTab = v;
              store.settingsChanged();
            }),
          ),
        ]),
      ),
      SectionHeader(tr.perTabDefaults),
      _NavGroup(children: [
        for (final t in tabs)
          _NavTile(
            icon: Icons.tune,
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: t.color.withValues(alpha: .15),
              child: Text(t.icon, style: const TextStyle(fontSize: 14)),
            ),
            title: t.name,
            value: summary(store, t.id),
            page: TabDefaultsPage(tabId: t.id),
          ),
      ]),
    ]);
  }
}

/// 單一分頁的預設欄位。
class TabDefaultsPage extends StatelessWidget {
  const TabDefaultsPage({super.key, required this.tabId});
  final String tabId;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final rt = tabById(tabId);
    final current = store.settings.recordDefaults[tabId];
    TabDefaults edit() => store.settings.defaultsOf(tabId);
    void changed() => store.settingsChanged();

    final healthAccounts = store.accounts.where((a) => !coreAccountIds.contains(a.id)).toList();
    final extras = rt.extras.where((x) => store.account(x.acc) != null).toList();
    final tags = store.tagsOf(tabId);
    final selectedTags = current?.tags ?? const <String>[];

    return _SubPage(title: '${rt.icon} ${rt.name}', children: [
      if (rt.acc == null && healthAccounts.isNotEmpty) ...[
        SectionHeader(tr.defaultItem),
        AppCard(
          child: _drop<String>(
            current?.account ?? '',
            {
              '': tr.lastUsedItem,
              for (final a in healthAccounts) a.id: '${a.icon} ${a.name}',
            },
            (v) {
              edit().account = v.isEmpty ? null : v;
              changed();
            },
          ),
        ),
      ],
      SectionHeader(tr.defaultTags),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (tags.isEmpty)
            MuteText(tr.noTags)
          else
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final t in tags)
                FilterChip(
                  label: Text('${t.icon} ${t.name}'.trim()),
                  selected: selectedTags.contains(t.name),
                  showCheckmark: false,
                  selectedColor: p.accent,
                  labelStyle: TextStyle(color: selectedTags.contains(t.name) ? p.onAccent : p.ink),
                  onSelected: (on) {
                    final d = edit();
                    on ? d.tags.add(t.name) : d.tags.remove(t.name);
                    changed();
                  },
                ),
            ]),
          const SizedBox(height: 8),
          MuteText(tr.defaultTagsNote, size: 12),
        ]),
      ),
      if (tabId != 'in') ...[
        SectionHeader(tr.defaultNeed),
        AppCard(
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final n in <Need?>[null, ...Need.values])
              ChoiceChip(
                label: Text(n == null ? tr.noneOption : '${n.icon} ${n.label}'),
                selected: current?.need == n,
                showCheckmark: false,
                selectedColor: p.accent,
                labelStyle: TextStyle(color: current?.need == n ? p.onAccent : p.ink),
                onSelected: (_) {
                  edit().need = n;
                  changed();
                },
              ),
          ]),
        ),
      ],
      if (extras.isNotEmpty) ...[
        SectionHeader(tr.extraFields),
        _NavGroup(children: [
          for (final x in extras)
            SwitchListTile(
              secondary: Text(store.account(x.acc)?.icon ?? '', style: const TextStyle(fontSize: 20)),
              title: Text(x.label),
              value: !(current?.hiddenExtras.contains(x.acc) ?? false),
              onChanged: (on) {
                final d = edit();
                on ? d.hiddenExtras.remove(x.acc) : d.hiddenExtras.add(x.acc);
                changed();
              },
            ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: MuteText(tr.extraFieldsNote, size: 12),
        ),
      ],
      const SizedBox(height: 20),
      if (current != null && !current.isEmpty)
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
          onPressed: () {
            store.settings.recordDefaults.remove(tabId);
            changed();
          },
          child: Text(tr.clearTabDefaults),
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
      title: tr.bodyMetrics,
      actions: [IconButton(tooltip: tr.addMetric, icon: const Icon(Icons.add), onPressed: store.addMetric)],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: MuteText(tr.metricsNote),
        ),
        for (final m in List.of(store.settings.metrics))
          Padding(
            key: ValueKey(m.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: _Field(tr.name, _text(m.name, (v) {
                  m.name = v;
                  store.settingsChanged();
                }))),
                const SizedBox(width: 8),
                SizedBox(width: 72, child: _Field(tr.unit, _text(m.unit, (v) {
                  m.unit = v;
                  store.settingsChanged();
                }))),
                const SizedBox(width: 8),
                SizedBox(width: 84, child: _Field(tr.scale, _text('${m.scale}', (v) {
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
    return _SubPage(title: tr.tags, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText(tr.tagsNote),
      ),
      _NavGroup(children: [
        for (final rt in recordTabs)
          _NavTile(
            icon: Icons.sell_outlined,
            leading: CircleAvatar(radius: 14, backgroundColor: rt.color.withValues(alpha: .15), child: Text(rt.icon, style: const TextStyle(fontSize: 14))),
            title: rt.name,
            value: tr.countUnit(store.tagsOf(rt.id).length),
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
  String newIcon = '';

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void _add() {
    final t = TagDef.parse(ctl.text);
    if (t == null) return;
    if (newIcon.isNotEmpty) t.icon = newIcon;
    LedgerScope.read(context).addTag(widget.tabId, t);
    ctl.clear();
    setState(() => newIcon = '');
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final rt = tabById(widget.tabId);
    final tags = List.of(store.tagsOf(widget.tabId));
    Widget tile(TagDef t) => ListTile(
          leading: TagIconButton(
            icon: t.icon,
            size: 40,
            onChanged: (v) {
              t.icon = v;
              store.settingsChanged();
            },
          ),
          title: Text(t.name),
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: p.outflow),
            onPressed: () {
              final i = store.removeTag(widget.tabId, t);
              showToast(context, tr.tagDeleted(t.name),
                  actionLabel: tr.undo, onAction: () => store.restoreTag(widget.tabId, i, t));
            },
          ),
        );
    return _SubPage(title: tr.tabTags(rt.name), children: [
      AppCard(
        child: Row(children: [
          TagIconButton(icon: newIcon, onChanged: (v) => setState(() => newIcon = v)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: ctl,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(hintText: tr.newTagFieldHint),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _add, child: Text(tr.add)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
        child: MuteText(tr.tapIconToChange, size: 12),
      ),
      if (tags.isEmpty)
        _NavGroup(children: [Padding(padding: const EdgeInsets.all(18), child: Center(child: MuteText(tr.noTags)))]),
      // 有大類（食衣住行育樂…）時分組顯示
      for (final (g, list) in groupTags(tags)) ...[
        if (tags.any((t) => t.group.isNotEmpty))
          SectionHeader(g.isEmpty ? tr.other : tagGroupName(g)),
        _NavGroup(children: [
          for (final t in list) tile(t),
        ]),
        const SizedBox(height: 6),
      ],
      const SizedBox(height: 12),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
        icon: const Icon(Icons.auto_awesome_outlined),
        label: Text(tr.addSuggestedTags),
        onPressed: () {
          final n = store.addSuggestedTags(widget.tabId);
          showToast(context, n > 0 ? tr.addedSuggestedTags(n) : tr.noNewSuggestedTags);
        },
      ),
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
    return _SubPage(title: tr.commonTemplates, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText(tr.templatesNote),
      ),
      _NavGroup(children: [
        if (list.isEmpty) Padding(padding: const EdgeInsets.all(18), child: Center(child: MuteText(tr.noTemplates))),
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
                showToast(context, tr.templateDeleted(t.name), actionLabel: tr.undo, onAction: () {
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

// ---------- 常用地點 ----------

/// 常用地點：排序、編輯名稱與預設標籤、刪除（可復原），以及從紀錄裡常出現的地點一鍵加入。
class PlacesPage extends StatelessWidget {
  const PlacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final places = store.settings.places;
    final frequent = store.frequentUnsavedPlaces();
    return _SubPage(
      title: tr.commonPlaces,
      actions: [
        IconButton(tooltip: tr.addPlace, icon: const Icon(Icons.add), onPressed: () => editPlace(context, null)),
      ],
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 10), child: MuteText(tr.placesNote)),
        AppCard(
          padding: EdgeInsets.zero,
          child: places.isEmpty
              ? Padding(padding: const EdgeInsets.all(18), child: Center(child: MuteText(tr.noPlaces)))
              : ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  onReorderItem: store.reorderPlaces,
                  children: [
                    for (var i = 0; i < places.length; i++)
                      ListTile(
                        key: ObjectKey(places[i]),
                        leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                        title: Text('${places[i].icon.isEmpty ? '' : '${places[i].icon} '}${places[i].name}'),
                        subtitle: places[i].tags.isEmpty
                            ? null
                            : Text(places[i].tags.map((t) => '#$t').join(' '), style: const TextStyle(fontSize: 12)),
                        onTap: () => editPlace(context, places[i]),
                        trailing: IconButton(
                          icon: Icon(Icons.delete_outline, color: p.outflow),
                          onPressed: () {
                            final place = places[i];
                            final at = store.removePlace(place);
                            showToast(context, tr.placeDeleted(place.name),
                                actionLabel: tr.undo, onAction: () => store.restorePlace(at, place));
                          },
                        ),
                      ),
                  ],
                ),
        ),
        if (frequent.isNotEmpty) ...[
          SectionHeader(tr.placesFromRecords),
          _NavGroup(children: [
            for (final (name, n) in frequent)
              ListTile(
                leading: Icon(Icons.history, color: p.mute),
                title: Text(name),
                subtitle: Text(tr.timesUsed(n), style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  tooltip: tr.addPlace,
                  icon: Icon(Icons.add_circle_outline, color: p.accentDeep),
                  onPressed: () => store.savePlace(name, tags: _commonTagsAt(store, name)),
                ),
              ),
          ]),
        ],
      ],
    );
  }

  /// 在這個地點最常用的標籤（最多 3 個），加入常用時當預設標籤。
  static List<String> _commonTagsAt(LedgerStore store, String place) {
    final count = <String, int>{};
    for (final m in store.data.months.values) {
      for (final e in m.events) {
        if (e.place != place) continue;
        for (final t in e.effectiveTags) {
          count[t] = (count[t] ?? 0) + 1;
        }
      }
    }
    final out = count.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in out.take(3)) e.key];
  }

  /// 新增（[place] 為 null）或編輯常用地點：名稱、圖示、預設標籤。
  static Future<void> editPlace(BuildContext context, PlaceDef? place) async {
    final store = LedgerScope.read(context);
    final nameCtl = TextEditingController(text: place?.name ?? '');
    final tags = List.of(place?.tags ?? const <String>[]);
    var icon = place?.icon ?? '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(place == null ? tr.addPlace : tr.editPlace, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(children: [
                TagIconButton(icon: icon, size: 44, onChanged: (v) => set(() => icon = v)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: nameCtl,
                    autofocus: place == null,
                    decoration: InputDecoration(hintText: tr.placeHintOut),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              MuteText(tr.placeDefaultTags),
              const SizedBox(height: 6),
              TagSelector(
                tabId: 'out',
                selected: tags,
                onToggle: (t) => set(() {
                  if (!tags.remove(t)) tags.add(t);
                }),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final name = nameCtl.text.trim();
                    if (name.isEmpty) return;
                    final dup = store.settings.placeNamed(name);
                    if (dup != null && dup != place) {
                      showToast(c, tr.placeExists(name));
                      return;
                    }
                    if (place == null) {
                      store.savePlace(name, tags: tags).icon = icon;
                    } else {
                      place
                        ..name = name
                        ..tags = tags
                        ..icon = icon;
                    }
                    store.settingsChanged();
                    Navigator.of(c).pop();
                  },
                  child: Text(tr.save),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    // 底部面板關閉動畫期間 TextField 還在用 controller，晚一點再釋放
    Future<void>.delayed(const Duration(milliseconds: 600), nameCtl.dispose);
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
          dialogTitle: tr.exportCsv,
          fileName: name,
          type: FileType.custom,
          allowedExtensions: ['csv'],
          bytes: bytes,
        );
        if (path == null) return;
        // 部分平台 saveFile 只回傳路徑，不寫檔
        final f = File(path);
        if (!await f.exists() || await f.length() == 0) await f.writeAsBytes(bytes, flush: true);
        if (context.mounted) showToast(context, tr.exportedTo(path));
      } else {
        final dir = await getTemporaryDirectory();
        final f = File('${dir.path}${Platform.pathSeparator}$name');
        await f.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(ShareParams(
          files: [XFile(f.path, mimeType: 'text/csv')],
          subject: tr.exportSubject(appName, name),
        ));
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: csv));
      if (context.mounted) showToast(context, tr.exportFallbackClipboard);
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
      if (context.mounted) showToast(context, tr.cannotOpenFile);
    }
  }

  /// 隨手記本機備份：不限副檔名（Android 的檔案選擇器認不得 .kbf），選好後依內容判斷。
  ///
  /// 備份可能有幾百 MB（大多是照片），所以只取檔案路徑、不把內容讀進記憶體；
  /// 背景 isolate 也只收到路徑，自己開檔、只讀中央目錄與 mymoney.sqlite。
  Future<void> _importKbfFile(BuildContext context) async {
    final nav = Navigator.of(context);
    var dialogOpen = false;
    void openDialog() {
      if (dialogOpen || !context.mounted) return;
      dialogOpen = true;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: AlertDialog(
            content: Row(children: [
              const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
              const SizedBox(width: 16),
              Expanded(child: Text(tr.kbfReading)),
            ]),
          ),
        ),
      );
    }

    void closeDialog() {
      if (!dialogOpen) return;
      dialogOpen = false;
      nav.pop();
    }

    String? path;
    Uint8List? bytes;
    var name = '';
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.any,
        // 不要 withData：大檔案整個讀進記憶體會閃退
        withData: false,
        // Android 會先把檔案複製到 App 快取，大檔案要一點時間，先顯示讀取中
        onFileLoading: (status) {
          if (status == FilePickerStatus.picking) openDialog();
        },
      );
      final file = res?.files.single;
      if (file == null) {
        closeDialog();
        return;
      }
      path = file.path;
      bytes = path == null ? file.bytes : null; // 沒有路徑的平台（網頁）才用位元組
      name = file.name;
    } catch (_) {
      closeDialog();
      if (context.mounted) showToast(context, tr.cannotOpenFile);
      return;
    }
    if (path == null && bytes == null) {
      closeDialog();
      return;
    }
    openDialog();

    KbfBook? book;
    String? error;
    try {
      book = path != null ? await _parseKbfFileInBackground(path) : await _parseKbfInBackground(bytes!);
    } on KbfException catch (e) {
      error = switch (e.error) {
        KbfError.notZip || KbfError.noDatabase => tr.kbfNotKbf,
        KbfError.unreadable => tr.kbfUnreadable,
        KbfError.tooLarge => tr.kbfTooLarge,
      };
    } catch (_) {
      error = tr.kbfUnreadable;
    }
    closeDialog();
    if (book == null) {
      // 失敗時馬上清掉檔案選擇器複製到快取的檔案；成功時留給匯入頁取照片，離開匯入頁才清
      if (path != null) {
        try {
          await FilePicker.platform.clearTemporaryFiles();
        } catch (_) {}
      }
      if (context.mounted) showToast(context, error ?? tr.kbfUnreadable);
      return;
    }
    if (!context.mounted) return;
    final b = book;
    final p = path;
    nav.push(MaterialPageRoute(
      builder: (_) => CsvImportPage.kbf(book: b, fileName: name, path: p, clearPickerCache: p != null),
    ));
  }

  Future<void> _importCsvText(BuildContext context) async {
    final text = await _pasteDialog(context, tr.pasteCsv, tr.pasteCsvHint);
    if (text != null && context.mounted) _openImport(context, text, tr.pastedContent);
  }

  void _openImport(BuildContext context, String text, String name) {
    // 大量替代字元代表不是 UTF-8（例如 Big5、GBK）
    final bad = '�'.allMatches(text).length;
    if (bad > 3) {
      showToast(context, tr.notUtf8);
      return;
    }
    final rows = decodeCsv(text);
    if (rows.length < 2) {
      showToast(context, tr.noDataRows);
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
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.next)),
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
    return _SubPage(title: tr.backupImportExport, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: MuteText(tr.dataNote),
      ),
      const SectionHeader('CSV'),
      _NavGroup(children: [
        ListTile(
          leading: Icon(Icons.ios_share, color: p.accentDeep),
          title: Text(tr.exportCsv),
          subtitle: Text(_desktop ? tr.chooseSaveLocation : tr.shareToSave, style: const TextStyle(fontSize: 12)),
          onTap: () => _exportCsv(context),
        ),
        ListTile(
          leading: Icon(Icons.file_open_outlined, color: p.accentDeep),
          title: Text(tr.importCsvFile),
          subtitle: Text(tr.importCsvFileSub(appName), style: const TextStyle(fontSize: 12)),
          onTap: () => _importCsvFile(context),
        ),
        ListTile(
          leading: Icon(Icons.content_paste, color: p.accentDeep),
          title: Text(tr.pasteCsvImport),
          onTap: () => _importCsvText(context),
        ),
        ListTile(
          leading: Icon(Icons.move_to_inbox_outlined, color: p.accentDeep),
          title: Text(tr.importKbfFile),
          subtitle: Text(tr.importKbfFileSub, style: const TextStyle(fontSize: 12)),
          onTap: () => _importKbfFile(context),
        ),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
        child: MuteText(tr.excelNote),
      ),
      SectionHeader(tr.fullBackup),
      _NavGroup(children: [
        ListTile(
          leading: Icon(Icons.copy_all_outlined, color: p.accentDeep),
          title: Text(tr.copyFullBackup),
          subtitle: Text(tr.copyFullBackupSub, style: const TextStyle(fontSize: 12)),
          onTap: () async {
            final json = store.exportJson();
            await Clipboard.setData(ClipboardData(text: json));
            if (context.mounted) showToast(context, tr.copiedKb((json.length / 1024).toStringAsFixed(1)));
          },
        ),
        ListTile(
          leading: Icon(Icons.restore, color: p.accentDeep),
          title: Text(tr.restoreBackup),
          subtitle: Text(tr.restoreBackupSub, style: const TextStyle(fontSize: 12)),
          onTap: () async {
            final raw = await _pasteDialog(context, tr.restoreBackup, tr.restoreBackupHint);
            if (raw == null || !context.mounted) return;
            try {
              LedgerScope.read(context).importJson(raw);
              showToast(context, tr.restoreDone);
            } catch (_) {
              showToast(context, tr.badFormat);
            }
          },
        ),
      ]),
      const SizedBox(height: 24),
      OutlinedButton(
        style: OutlinedButton.styleFrom(foregroundColor: p.outflow, minimumSize: const Size.fromHeight(46)),
        onPressed: () async {
          if (await _confirm(context, tr.clearAllQ, tr.clearAllBody)) {
            store.clearAll();
            if (context.mounted) showToast(context, tr.cleared);
          }
        },
        child: Text(tr.clearAll),
      ),
    ]);
  }
}

/// 在背景 isolate 解析 .kbf。放在最上層，讓閉包只帶著路徑或位元組（不會帶到 BuildContext 等無法傳送的物件）。
Future<KbfBook> _parseKbfFileInBackground(String path) => Isolate.run(() => parseKbfFile(path));

Future<KbfBook> _parseKbfInBackground(Uint8List data) => Isolate.run(() => parseKbf(data));
