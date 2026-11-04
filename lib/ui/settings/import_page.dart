import 'package:flutter/material.dart';

import '../../legal.dart';
import '../../logic/csv_io.dart';
import '../../logic/dates.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../../l10n/l10n.dart';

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
      '${tr.importedSummary(added)}'
      '${r.snaps.isNotEmpty ? tr.importedSnaps(r.snaps.length) : ''}'
      '${dup > 0 ? tr.importedDup(dup) : ''}'
      '${r.skippedCount > 0 ? tr.importedFailed(r.skippedCount) : ''}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final r = _mappingReady ? _result(store) : null;

    return Scaffold(
      appBar: AppBar(title: Text(tr.importCsv)),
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
                    ? tr.nativeFormat(appName, widget.rows.length - 1)
                    : tr.otherFormat(widget.rows.length - 1)),
              ]),
            ),
          ]),
        ),
        if (!native) ...[
          SectionHeader(tr.columnMapping,
              trailing: TextButton(
                onPressed: () => setState(() => mapping = autoDetectMapping(header)),
                child: Text(tr.redetect),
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
                        hint: Text(tr.notUsed, style: const TextStyle(fontSize: 13)),
                        items: [
                          DropdownMenuItem<int?>(value: null, child: Text(tr.notUsed, style: const TextStyle(fontSize: 13))),
                          for (var i = 0; i < header.length; i++)
                            DropdownMenuItem<int?>(
                              value: i,
                              child: Text(
                                '${header[i]}　${widget.rows.length > 1 && i < widget.rows[1].length ? tr.exampleValue(widget.rows[1][i]) : ''}',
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
          MuteText(tr.mappingNote),
          SectionHeader(tr.options),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              SwitchListTile(
                value: skipTransfers,
                onChanged: (v) => setState(() => skipTransfers = v),
                title: Text(tr.skipTransfers),
              ),
              SwitchListTile(
                value: categoriesAsTags,
                onChanged: (v) => setState(() => categoriesAsTags = v),
                title: Text(tr.categoriesAsTags),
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
            title: Text(tr.skipDuplicates),
            subtitle: Text(tr.skipDuplicatesSub, style: const TextStyle(fontSize: 12)),
          ),
        ),
        SectionHeader(tr.preview, trailing: r == null ? null : MuteText(tr.canImport(r.events.length))),
        if (r == null)
          AppCard(child: MuteText(tr.mapDateAmountFirst, size: 13))
        else ...[
          if (r.skipped.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MuteText(tr.cannotImportList(r.skipped.entries.map((e) => tr.reasonRows(e.key, e.value)).join(tr.listSep))),
            ),
          if (r.newAccounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MuteText(tr.willAddAccounts(r.newAccounts.map((a) => a.name).join(tr.listSep))),
            ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(children: [
              if (r.events.isEmpty) Padding(padding: const EdgeInsets.all(14), child: MuteText(tr.nothingToImport)),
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
              if (r.events.length > 8) Padding(padding: const EdgeInsets.all(8), child: MuteText(tr.moreRecords(r.events.length - 8))),
            ]),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: tr.importN(r.events.length),
            onTap: r.events.isEmpty && r.snaps.isEmpty ? () {} : () => _import(store, r),
          ),
        ],
      ]),
    );
  }
}
