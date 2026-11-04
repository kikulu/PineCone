import 'package:flutter/material.dart';

import '../../legal.dart';
import '../../logic/csv_io.dart';
import '../../logic/dates.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';

/// CSV 匯入：PineCone 格式直接預覽；其他 App 的 CSV 先做欄位對應再預覽。
class CsvImportPage extends StatefulWidget {
  const CsvImportPage({super.key, required this.rows, required this.fileName});
  final List<List<String>> rows;
  final String fileName;

  @override
  State<CsvImportPage> createState() => _CsvImportPageState();
}

class _CsvImportPageState extends State<CsvImportPage> {
  late final bool native = isNativeCsv(widget.rows);
  late ColumnMapping mapping = autoDetectMapping(widget.rows.first);
  bool skipTransfers = true;
  bool categoriesAsTags = true;
  bool skipDuplicates = true;

  List<String> get header => widget.rows.first;

  ImportResult _result(LedgerStore store) => native
      ? importNativeCsv(widget.rows, store.settings)
      : importGenericCsv(
          widget.rows,
          mapping,
          options: GenericImportOptions(skipTransfers: skipTransfers, categoriesAsTags: categoriesAsTags),
        );

  bool get _mappingReady => native || ImportField.values.where((f) => f.required).every((f) => mapping[f] != null);

  void _import(LedgerStore store, ImportResult r) {
    final added = store.mergeImport(r, skipDuplicates: skipDuplicates);
    final dup = r.events.length - added;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showToastOn(
      messenger,
      '已匯入 $added 筆'
      '${r.snaps.isNotEmpty ? '、快照 ${r.snaps.length} 筆' : ''}'
      '${dup > 0 ? '，略過重複 $dup 筆' : ''}'
      '${r.skippedCount > 0 ? '，無法匯入 ${r.skippedCount} 列' : ''}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final r = _mappingReady ? _result(store) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('匯入 CSV')),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 32), children: [
        AppCard(
          color: p.hero1,
          child: Row(children: [
            Icon(native ? Icons.verified_outlined : Icons.swap_horiz, color: p.accentDeep),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.fileName, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                MuteText(native
                    ? '$appName 格式，${widget.rows.length - 1} 列'
                    : '其他 App 的格式，${widget.rows.length - 1} 列。請確認欄位對應，匯入的金額會記到「金錢」帳戶。'),
              ]),
            ),
          ]),
        ),
        if (!native) ...[
          SectionHeader('欄位對應',
              trailing: TextButton(
                onPressed: () => setState(() => mapping = autoDetectMapping(header)),
                child: const Text('重新自動偵測'),
              )),
          AppCard(
            child: Column(children: [
              for (final f in ImportField.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    SizedBox(
                      width: 128,
                      child: Text('${f.label}${f.required ? ' *' : ''}', style: const TextStyle(fontSize: 13)),
                    ),
                    Expanded(
                      child: DropdownButton<int?>(
                        value: mapping[f],
                        isExpanded: true,
                        hint: const Text('不使用', style: TextStyle(fontSize: 13)),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('不使用', style: TextStyle(fontSize: 13))),
                          for (var i = 0; i < header.length; i++)
                            DropdownMenuItem<int?>(
                              value: i,
                              child: Text(
                                '${header[i]}　${widget.rows.length > 1 && i < widget.rows[1].length ? '（例：${widget.rows[1][i]}）' : ''}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => mapping = {...mapping, f: v}),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 4),
          const MuteText('收支類型欄：含「收入」記為收入、含「支出」記為支出；沒有這一欄時，負數為支出、正數為收入。'
              '項目欄填「必要／非必要／可降低」會成為性質。'),
          const SectionHeader('選項'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              SwitchListTile(
                value: skipTransfers,
                onChanged: (v) => setState(() => skipTransfers = v),
                title: const Text('略過轉帳與餘額調整'),
              ),
              SwitchListTile(
                value: categoriesAsTags,
                onChanged: (v) => setState(() => categoriesAsTags = v),
                title: const Text('分類、子分類轉成標籤'),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 8),
        AppCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            value: skipDuplicates,
            onChanged: (v) => setState(() => skipDuplicates = v),
            title: const Text('略過重複的紀錄'),
            subtitle: const Text('同一分鐘、同標題、同金額視為重複', style: TextStyle(fontSize: 12)),
          ),
        ),
        SectionHeader('預覽', trailing: r == null ? null : MuteText('可匯入 ${r.events.length} 筆')),
        if (r == null)
          const AppCard(child: MuteText('請先對應「日期」與「金額」欄位', size: 13))
        else ...[
          if (r.skipped.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MuteText('無法匯入：${r.skipped.entries.map((e) => '${e.key} ${e.value} 列').join('、')}'),
            ),
          if (r.newAccounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MuteText('會新增帳戶：${r.newAccounts.map((a) => a.name).join('、')}'),
            ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(children: [
              if (r.events.isEmpty) const Padding(padding: EdgeInsets.all(14), child: MuteText('沒有可以匯入的紀錄')),
              for (final e in r.events.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    SizedBox(width: 92, child: MuteText('${md(e.time)} ${hm(e.time)}')),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        MuteText([
                          ...e.effectiveTags.map((t) => '#$t'),
                          if (e.need != null) e.need!.label,
                        ].join(' '), size: 11),
                      ]),
                    ),
                    Text(
                      e.lines.map((l) => '${l.dir > 0 ? '+' : '−'}${fmt(l.amt)}').join(' '),
                      style: TextStyle(color: (e.mainLine?.dir ?? -1) > 0 ? p.inflow : p.ink, fontWeight: FontWeight.w500),
                    ),
                  ]),
                ),
              if (r.events.length > 8) Padding(padding: const EdgeInsets.all(8), child: MuteText('…還有 ${r.events.length - 8} 筆')),
            ]),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: '匯入 ${r.events.length} 筆',
            onTap: r.events.isEmpty && r.snaps.isEmpty ? () {} : () => _import(store, r),
          ),
        ],
      ]),
    );
  }
}
