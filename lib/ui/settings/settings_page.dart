import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/models.dart';
import '../../models/record_tab.dart';
import '../../state/ledger_store.dart';
import '../../state/ui_prefs.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 32),
      children: [
        const Text('設定', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        const _OneHandCard(),
        SectionHeader('帳戶', trailing: TextButton(onPressed: store.addAccount, child: const Text('＋ 新增帳戶'))),
        const MuteText('每種資源一個帳戶。「每日基礎流出」用於熱量的基礎代謝，會算進熱量淨額。'
            '新增的帳戶會出現在「記一筆 › 健康」的記錄項目。'),
        const SizedBox(height: 8),
        for (final a in List.of(store.accounts))
          Padding(padding: const EdgeInsets.only(bottom: 10), child: _AccountEditor(account: a, key: ValueKey(a.id))),
        SectionHeader('身體狀態指標', trailing: TextButton(onPressed: store.addMetric, child: const Text('＋ 新增指標'))),
        AppCard(
          child: Column(children: [
            for (final m in List.of(store.settings.metrics)) _MetricEditor(metric: m, key: ValueKey(m.id)),
          ]),
        ),
        const SectionHeader('標籤', trailing: MuteText('點 × 刪除；舊紀錄不受影響')),
        const _TagManager(),
        const SectionHeader('常用範本', trailing: MuteText('記一筆時按「☆ 存範本」新增')),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: store.settings.templates.isEmpty
              ? const Padding(padding: EdgeInsets.all(14), child: Center(child: MuteText('沒有範本')))
              : Column(children: [
                  for (final t in List.of(store.settings.templates))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${t.icon} ${t.name}'.trim()),
                      subtitle: Text(lineSummary(store, t.lines), style: const TextStyle(fontSize: 12)),
                      trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => store.removeTemplate(t)),
                    ),
                ]),
        ),
        const SectionHeader('資料'),
        const _DataCard(),
      ],
    );
  }
}

class _OneHandCard extends StatelessWidget {
  const _OneHandCard();

  @override
  Widget build(BuildContext context) {
    final prefs = UiPrefsScope.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeader('操作'),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.oneHand,
            onChanged: prefs.setOneHand,
            title: const Text('單手模式'),
            subtitle: const Text('記一筆的分頁、標籤移到拇指附近，鍵盤靠向慣用手；＋ 按鈕移到角落', style: TextStyle(fontSize: 12)),
          ),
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
          const SizedBox(height: 8),
          const MuteText('👆 左右滑動：首頁／報表切換頁面、流水切換月份、記一筆切換分頁。這個設定只存在這台裝置。'),
        ]),
      ),
    ]);
  }
}

/// 小標題 + 輸入框。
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
      style: const TextStyle(fontSize: 14),
    );

Widget _drop<T>(T value, Map<T, String> items, ValueChanged<T> onChanged) => DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );

class _AccountEditor extends StatelessWidget {
  const _AccountEditor({super.key, required this.account});
  final Account account;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.read(context);
    final a = account;
    void changed() => store.settingsChanged();
    double toNum(String v) => double.tryParse(v) ?? 0;

    return AppCard(
      child: Column(children: [
        Row(children: [
          SizedBox(width: 56, child: _Field('圖示', _text(a.icon, (v) {
            a.icon = v;
            changed();
          }))),
          const SizedBox(width: 6),
          Expanded(child: _Field('名稱', _text(a.name, (v) {
            a.name = v;
            changed();
          }))),
          const SizedBox(width: 6),
          SizedBox(width: 76, child: _Field('單位', _text(a.unit, (v) {
            a.unit = v;
            changed();
          }))),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: _Field('流入叫', _text(a.inLabel, (v) {
            a.inLabel = v;
            changed();
          }))),
          const SizedBox(width: 6),
          Expanded(child: _Field('流出叫', _text(a.outLabel, (v) {
            a.outLabel = v;
            changed();
          }))),
          const SizedBox(width: 6),
          Expanded(
            child: _Field('預設方向', _drop<int>(a.defaultDir, {1: '流入 +', -1: '流出 −'}, (v) {
              a.defaultDir = v;
              changed();
            })),
          ),
          const SizedBox(width: 6),
          Expanded(child: _Field('每日基礎流出', _text(fmtPlain(a.base), (v) {
            a.base = toNum(v);
            changed();
          }, number: true))),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: _Field('目標看', _drop<Measure>(a.goal.measure, {Measure.inflow: '流入', Measure.outflow: '流出', Measure.net: '淨額'}, (v) {
              a.goal.measure = v;
              changed();
            })),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _Field('類型', _drop<GoalKind>(a.goal.kind, {GoalKind.max: '上限', GoalKind.min: '至少'}, (v) {
              a.goal.kind = v;
              changed();
            })),
          ),
          const SizedBox(width: 6),
          Expanded(child: _Field('數值', _text(fmtPlain(a.goal.value), (v) {
            a.goal.value = toNum(v);
            changed();
          }, number: true))),
          const SizedBox(width: 6),
          Expanded(
            child: _Field('週期', _drop<Period>(a.goal.period, {Period.day: '每日', Period.month: '每月'}, (v) {
              a.goal.period = v;
              changed();
            })),
          ),
        ]),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _confirm(context, '刪除「${a.name}」帳戶？', '已記錄的分錄會保留，但不再顯示這個帳戶。', () => store.removeAccount(a)),
            style: TextButton.styleFrom(foregroundColor: p.outflow, padding: EdgeInsets.zero),
            child: const Text('刪除這個帳戶', style: TextStyle(fontSize: 12)),
          ),
        ),
      ]),
    );
  }
}

String fmtPlain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

class _MetricEditor extends StatelessWidget {
  const _MetricEditor({super.key, required this.metric});
  final Metric metric;

  @override
  Widget build(BuildContext context) {
    final store = LedgerScope.read(context);
    final m = metric;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: _Field('名稱', _text(m.name, (v) {
            m.name = v;
            store.settingsChanged();
          }))),
        const SizedBox(width: 6),
        SizedBox(width: 70, child: _Field('單位', _text(m.unit, (v) {
            m.unit = v;
            store.settingsChanged();
          }))),
        const SizedBox(width: 6),
        SizedBox(
          width: 96,
          child: _Field(
              '評分制（0=數字）',
              _text('${m.scale}', (v) {
            m.scale = int.tryParse(v) ?? 0;
            store.settingsChanged();
          }, number: true)),
        ),
        IconButton(onPressed: () => store.removeMetric(m), icon: const Icon(Icons.close)),
      ]),
    );
  }
}

class _TagManager extends StatefulWidget {
  const _TagManager();
  @override
  State<_TagManager> createState() => _TagManagerState();
}

class _TagManagerState extends State<_TagManager> {
  String tab = recordTabs.first.id;
  final ctl = TextEditingController();

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void _add() {
    final t = TagDef.parse(ctl.text);
    if (t == null) return;
    LedgerScope.read(context).addTag(tab, t);
    ctl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final rt in recordTabs) ...[
          Padding(padding: const EdgeInsets.only(top: 6, bottom: 6), child: MuteText(rt.name)),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in List.of(store.tagsOf(rt.id)))
              InputChip(
                label: Text(t.display, style: const TextStyle(fontSize: 13)),
                backgroundColor: p.soft,
                onDeleted: () {
                  final i = store.removeTag(rt.id, t);
                  showToast(context, '已刪除標籤「${t.name}」',
                      actionLabel: '復原', onAction: () => store.restoreTag(rt.id, i, t));
                },
              ),
          ]),
        ],
        const SizedBox(height: 12),
        Row(children: [
          SizedBox(
            width: 96,
            child: _drop<String>(tab, {for (final t in recordTabs) t.id: t.name}, (v) => setState(() => tab = v)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: ctl,
              onSubmitted: (_) => _add(),
              decoration: const InputDecoration(hintText: '新標籤，如「🍣 壽司」'),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(onPressed: _add, child: const Text('新增')),
        ]),
      ]),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.read(context);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const MuteText('📱 資料存在這台裝置。匯出的 JSON 與網頁原型通用。'),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () async {
                final json = store.exportJson();
                await Clipboard.setData(ClipboardData(text: json));
                if (context.mounted) showToast(context, '已複製到剪貼簿（${(json.length / 1024).toStringAsFixed(1)} KB）');
              },
              child: const Text('匯出（複製 JSON）'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: () => _import(context), child: const Text('匯入'))),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: p.outflow),
            onPressed: () => _confirm(context, '清除全部資料？', '所有紀錄與設定都會回到預設，無法復原。建議先匯出備份。', store.clearAll),
            child: const Text('清除全部資料'),
          ),
        ),
      ]),
    );
  }

  Future<void> _import(BuildContext context) async {
    final ctl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('匯入資料'),
        content: TextField(
          controller: ctl,
          maxLines: 6,
          decoration: const InputDecoration(hintText: '貼上先前匯出的 JSON（會覆蓋現有資料）'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('匯入')),
        ],
      ),
    );
    final raw = ctl.text;
    ctl.dispose();
    if (ok != true || !context.mounted) return;
    try {
      LedgerScope.read(context).importJson(raw);
      showToast(context, '匯入完成');
    } catch (_) {
      showToast(context, '格式不正確');
    }
  }
}

Future<void> _confirm(BuildContext context, String title, String body, VoidCallback onOk) async {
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
  if (ok == true) onOk();
}
