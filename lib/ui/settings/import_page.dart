import 'dart:isolate';

import 'package:file_picker/file_picker.dart' show FilePicker;
import 'package:flutter/material.dart';

import '../../data/photo_store.dart';
import '../../legal.dart';
import '../../logic/csv_io.dart';
import '../../logic/dates.dart';
import '../../logic/kbf_import.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../../l10n/l10n.dart';

/// 匯入：PineCone 格式直接預覽；其他 App 的 CSV 先做欄位對應再預覽；
/// 隨手記備份（.kbf）用 [CsvImportPage.kbf]，可調整選項再預覽。
class CsvImportPage extends StatefulWidget {
  const CsvImportPage({super.key, required this.rows, required this.fileName})
      : kbf = null,
        kbfPath = null,
        clearPickerCache = false;

  /// [path] 是備份檔的位置（匯入照片時要再讀）；[clearPickerCache] 為 true 時，
  /// 離開頁面時清掉檔案選擇器複製到快取的檔案。
  const CsvImportPage.kbf({
    super.key,
    required KbfBook book,
    required this.fileName,
    String? path,
    this.clearPickerCache = false,
  })  : kbf = book,
        kbfPath = path,
        rows = const [
          ['']
        ];
  final List<List<String>> rows;
  final String fileName;
  final KbfBook? kbf;
  final String? kbfPath;
  final bool clearPickerCache;

  @override
  State<CsvImportPage> createState() => _CsvImportPageState();
}

class _CsvImportPageState extends State<CsvImportPage> {
  late final bool native = widget.kbf == null && isNativeCsv(widget.rows);
  bool get isKbf => widget.kbf != null;
  KbfOptions kbfOptions = const KbfOptions();

  /// 一併匯入附在備份裡的照片（需要備份檔路徑與照片資料夾）。
  late bool importPhotos = canImportPhotos;
  bool get canImportPhotos => widget.kbfPath != null && PhotoStore.ready;

  @override
  void dispose() {
    if (widget.clearPickerCache) {
      // 只有 Android／iOS 有；其他平台可能直接丟出例外
      try {
        FilePicker.platform.clearTemporaryFiles().catchError((_) => null);
      } catch (_) {}
    }
    super.dispose();
  }
  (ImportResult, KbfStats)? _kbfCache;
  KbfOptions? _kbfCacheFor;

  /// 隨手記轉換結果（選項沒變就沿用，避免每次重繪都重算上萬筆）。
  (ImportResult, KbfStats) _kbfResult() {
    if (_kbfCache == null || _kbfCacheFor != kbfOptions) {
      _kbfCache = importKbf(widget.kbf!, kbfOptions);
      _kbfCacheFor = kbfOptions;
    }
    return _kbfCache!;
  }

  late ColumnMapping mapping = autoDetectMapping(widget.rows.first);
  bool skipTransfers = true;
  bool categoriesAsTags = true;
  bool skipDuplicates = true;

  List<String> get header => widget.rows.first;

  ImportResult _result(LedgerStore store) => isKbf
      ? _kbfResult().$1
      : native
      ? importNativeCsv(widget.rows, store.settings)
      : importGenericCsv(
          widget.rows,
          mapping,
          options: GenericImportOptions(skipTransfers: skipTransfers, categoriesAsTags: categoriesAsTags),
        );

  bool get _mappingReady => isKbf || native || ImportField.values.where((f) => f.required).every((f) => mapping[f] != null);

  Future<void> _import(LedgerStore store, ImportResult r) async {
    final added = store.mergeImport(r, skipDuplicates: skipDuplicates);
    final dup = r.events.length - added;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    var photos = 0;
    // 照片另外匯入：紀錄先存好，再分批從備份取出照片（重複匯入時補到已有的紀錄上）
    final kbf = widget.kbf, path = widget.kbfPath, dir = PhotoStore.dirPath;
    if (kbf != null && importPhotos && path != null && dir != null) {
      final jobs = kbfPhotoJobs(kbf, r.events);
      if (jobs.isNotEmpty) photos = await _importPhotos(store, path, dir, jobs);
    }
    if (!mounted) return;
    nav.pop();
    showToastOn(
      messenger,
      '${tr.importedSummary(added)}'
      '${r.snaps.isNotEmpty ? tr.importedSnaps(r.snaps.length) : ''}'
      '${photos > 0 ? tr.importedPhotos(photos) : ''}'
      '${dup > 0 ? tr.importedDup(dup) : ''}'
      '${r.skippedCount > 0 ? tr.importedFailed(r.skippedCount) : ''}',
    );
  }

  /// 每批 [batch] 筆紀錄在背景 isolate 取出照片，取完就掛到紀錄上（中途停止也保留已完成的）。
  /// 回傳成功的照片張數。
  Future<int> _importPhotos(LedgerStore store, String path, String dir, List<KbfPhotoJob> jobs,
      {int batch = 30}) async {
    final total = jobs.fold(0, (a, j) => a + j.files.length);
    final progress = ValueNotifier(0);
    var stop = false;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: ValueListenableBuilder<int>(
            valueListenable: progress,
            builder: (_, done, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr.kbfPhotosProgress(done, total)),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: total == 0 ? null : done / total),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () {
                stop = true;
                Navigator.of(c).pop();
              },
              child: Text(tr.kbfStop),
            ),
          ],
        ),
      ),
    );
    var ok = 0;
    for (var i = 0; i < jobs.length && !stop; i += batch) {
      final part = jobs.sublist(i, i + batch > jobs.length ? jobs.length : i + batch);
      Map<String, List<String>> got;
      try {
        got = await _extractInBackground(path, dir, part);
      } catch (_) {
        break; // 備份檔讀不到（例如快取被清掉）：保留已匯入的照片
      }
      store.attachPhotos(got);
      ok += got.values.fold(0, (a, l) => a + l.length);
      progress.value += part.fold(0, (a, j) => a + j.files.length);
    }
    if (!stop && mounted) Navigator.of(context).pop(); // 關閉進度
    progress.dispose();
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final r = _mappingReady ? _result(store) : null;

    final kbf = widget.kbf;
    final stats = isKbf ? _kbfResult().$2 : null;

    return Scaffold(
      appBar: AppBar(title: Text(isKbf ? tr.importKbfFile : tr.importCsv)),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 32), children: [
        AppCard(
          color: p.hero1,
          child: Row(children: [
            Icon(isKbf ? Icons.move_to_inbox_outlined : (native ? Icons.verified_outlined : Icons.swap_horiz),
                color: p.accentDeep),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.fileName, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                MuteText(kbf != null
                    ? tr.kbfFormat(kbf.bookName.isEmpty ? '—' : kbf.bookName, kbf.transactions.length)
                    : native
                        ? tr.nativeFormat(appName, widget.rows.length - 1)
                        : tr.otherFormat(widget.rows.length - 1)),
              ]),
            ),
          ]),
        ),
        if (kbf != null) ...[
          SectionHeader(tr.options),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              SwitchListTile(
                value: kbfOptions.keepZero,
                onChanged: (v) => setState(() => kbfOptions =
                    KbfOptions(keepZero: v, account: kbfOptions.account, members: kbfOptions.members)),
                title: Text(tr.kbfKeepZero),
                subtitle: Text(tr.kbfKeepZeroSub, style: const TextStyle(fontSize: 12)),
              ),
              if (stats != null && stats.photoRecords > 0)
                SwitchListTile(
                  value: importPhotos && canImportPhotos && stats.photoFiles > 0,
                  onChanged: canImportPhotos && stats.photoFiles > 0 ? (v) => setState(() => importPhotos = v) : null,
                  title: Text(tr.kbfPhotos),
                  subtitle: Text(
                    stats.photoFiles > 0
                        ? tr.kbfPhotosSub(stats.photoFiles, _size(stats.photoBytes), stats.photoRecordsCloudOnly)
                        : tr.kbfPhotosNone(stats.photoRecordsCloudOnly),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              SwitchListTile(
                value: kbfOptions.members,
                onChanged: (v) => setState(() => kbfOptions =
                    KbfOptions(keepZero: kbfOptions.keepZero, account: kbfOptions.account, members: v)),
                title: Text(tr.kbfMembers),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr.kbfAccountMode),
                  const SizedBox(height: 8),
                  SegmentedButton<KbfAccountMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: KbfAccountMode.none, label: Text(tr.kbfAccountNone)),
                      ButtonSegment(value: KbfAccountMode.tag, label: Text(tr.kbfAccountTag)),
                      ButtonSegment(value: KbfAccountMode.title, label: Text(tr.kbfAccountTitle)),
                    ],
                    selected: {kbfOptions.account},
                    onSelectionChanged: (v) => setState(() => kbfOptions =
                        KbfOptions(keepZero: kbfOptions.keepZero, account: v.first, members: kbfOptions.members)),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 6),
          MuteText([
            tr.kbfRulesNote,
            if (stats != null && stats.foreign.isNotEmpty)
              tr.kbfForeignNote(kbf.baseCurrency, stats.foreign.entries.map((e) => '${e.key} ${e.value}').join(tr.listSep)),
            if (kbf.deletedCount > 0) tr.kbfDeletedNote(kbf.deletedCount),
          ].join('\n')),
        ],
        if (!native && !isKbf) ...[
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
                          if (e.place != null) '📍${e.place}',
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

String _size(int bytes) => bytes >= 1 << 30
    ? '${(bytes / (1 << 30)).toStringAsFixed(1)} GB'
    : bytes >= 1 << 20
        ? '${(bytes / (1 << 20)).toStringAsFixed(1)} MB'
        : '${(bytes / 1024).ceil()} KB';

/// 放在最上層，讓閉包只帶著路徑與工作清單（不會帶到 State、BuildContext）。
Future<Map<String, List<String>>> _extractInBackground(String path, String dir, List<KbfPhotoJob> jobs) =>
    Isolate.run(() => extractKbfPhotos(path, dir, jobs));
