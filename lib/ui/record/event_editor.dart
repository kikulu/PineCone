import 'package:flutter/material.dart';

import '../../logic/dates.dart';
import '../../models/models.dart';
import '../../state/ledger_store.dart';
import '../../theme/app_theme.dart';
import '../../data/photo_store.dart';
import '../common/photos.dart';
import '../common/tag_selector.dart';
import '../common/widgets.dart';
import '../../l10n/l10n.dart';

/// 進階多筆分錄編輯器：新增（帶入 [title]/[lines]）或修改／刪除既有 [event]。
Future<void> openEventEditor(BuildContext context,
    {LedgerEvent? event, String? title, List<LedgerLine>? lines, String? place}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Palette.of(context).bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (_) => EventEditor(event: event, title: title, lines: lines, place: place),
  );
}

class _LineDraft {
  String acc;
  int dir;
  final TextEditingController amt;
  final TextEditingController cat;
  _LineDraft(this.acc, this.dir, String amount, String category)
      : amt = TextEditingController(text: amount),
        cat = TextEditingController(text: category);
  void dispose() {
    amt.dispose();
    cat.dispose();
  }
}

class EventEditor extends StatefulWidget {
  const EventEditor({super.key, this.event, this.title, this.lines, this.place});
  final LedgerEvent? event;
  final String? title;
  final List<LedgerLine>? lines;
  final String? place;

  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  late final TextEditingController titleCtl;
  late DateTime time;
  final drafts = <_LineDraft>[];
  bool asTemplate = false;
  Need? need;
  final photos = <String>[];
  final tags = <String>[];
  bool tagsTouched = false;

  /// 原本沒有值的選填欄位先收起，只顯示按鈕；按了才展開。
  bool showPhotos = false, showTags = false, showPlace = false;
  late final TextEditingController placeCtl;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    titleCtl = TextEditingController(text: e?.title ?? widget.title ?? '');
    time = e?.time ?? DateTime.now();
    need = e?.need;
    photos.addAll(e?.photos ?? const []);
    tags.addAll(e?.effectiveTags ?? const []);
    showPhotos = photos.isNotEmpty;
    placeCtl = TextEditingController(text: e?.place ?? widget.place ?? '');
    showPlace = placeCtl.text.isNotEmpty;
    // 性質放在標籤區塊裡（標籤的優先項）
    showTags = tags.isNotEmpty || need != null;
    final src = e?.lines ?? widget.lines ?? const <LedgerLine>[];
    for (final l in src) {
      drafts.add(_LineDraft(l.acc, l.dir, l.amt > 0 ? fmtPlain(l.amt) : '', l.cat));
    }
    if (drafts.isEmpty) drafts.add(_LineDraft('money', -1, '', ''));
  }

  static String fmtPlain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  void dispose() {
    titleCtl.dispose();
    placeCtl.dispose();
    for (final d in drafts) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTime() async {
    final d = await showDatePicker(
        context: context, initialDate: time, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(time));
    if (!mounted) return;
    setState(() => time = DateTime(d.year, d.month, d.day, t?.hour ?? time.hour, t?.minute ?? time.minute));
  }

  Future<void> _addPhotos(bool camera) async {
    final names = await pickPhotos(context, camera: camera);
    if (names.isNotEmpty && mounted) setState(() => photos.addAll(names));
  }

  void _toggleTag(String t) => setState(() {
        tagsTouched = true;
        tags.contains(t) ? tags.remove(t) : tags.add(t);
      });

  void _save() {
    final store = LedgerScope.read(context);
    final lines = <LedgerLine>[];
    for (final d in drafts) {
      var amt = double.tryParse(d.amt.text.trim()) ?? 0;
      var dir = d.dir;
      if (amt < 0) {
        amt = -amt;
        dir = -dir;
      }
      if (amt > 0) lines.add(LedgerLine(acc: d.acc, dir: dir, amt: amt, cat: d.cat.text.trim()));
    }
    if (lines.isEmpty) {
      showToast(context, tr.needOneLine);
      return;
    }
    final old = widget.event;
    final title = titleCtl.text.trim().isEmpty ? tr.untitled : titleCtl.text.trim();
    final e = LedgerEvent(
      id: old?.id ?? newId(),
      time: time,
      title: title,
      icon: old?.icon,
      tab: old?.tab,
      // 沒動過標籤就保留原樣（原本可能是由分類推得的標籤）
      tags: tagsTouched ? (tags.isEmpty ? null : List.of(tags)) : old?.tags,
      need: need,
      photos: List.of(photos),
      place: placeCtl.text,
      lines: lines,
    );
    if (old != null) {
      store.replaceEvent(e);
    } else {
      store.addEvent(e);
    }
    if (asTemplate) {
      store.addTemplate(Template(
        id: newId(),
        name: title,
        icon: e.icon ?? '',
        tab: e.tab ?? '',
        tags: e.tags ?? [],
        need: need,
        place: e.place,
        lines: lines.map((l) => l.copy()).toList(),
      ));
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    showToastOn(messenger, tr.savedToast(title));
  }

  void _delete() {
    final store = LedgerScope.read(context);
    final removed = store.removeEvent(widget.event!.id);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    if (removed != null) {
      showToastOn(messenger, tr.deletedToast, actionLabel: tr.undo, onAction: () => store.addEvent(removed));
    }
  }

  /// 這筆紀錄所屬的分頁（標籤選擇器的常用排名與標籤清單依分頁）。
  String get _tabId {
    final e = widget.event;
    return e == null ? 'out' : tabOfEvent(e).id;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final store = LedgerScope.of(context);
    final editing = widget.event != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(editing ? tr.editRecord : tr.multiLineRecord, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          MuteText(tr.event),
          const SizedBox(height: 4),
          TextField(controller: titleCtl, decoration: InputDecoration(hintText: tr.eventHint)),
          const SizedBox(height: 12),
          MuteText(tr.time),
          const SizedBox(height: 4),
          InkWell(
            onTap: _pickTime,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(color: p.soft, borderRadius: BorderRadius.circular(12)),
              child: Text('${dayLabel(time)}  ${hm(time)}'),
            ),
          ),
          const SizedBox(height: 12),
          MuteText(tr.linesHint),
          const SizedBox(height: 6),
          for (final d in drafts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(
                  flex: 5,
                  child: DropdownButtonFormField<String>(
                    initialValue: store.account(d.acc) != null ? d.acc : null,
                    isExpanded: true,
                    items: [
                      for (final a in store.accounts)
                        DropdownMenuItem(value: a.id, child: Text('${a.icon} ${a.name}', overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => setState(() {
                      if (v == null) return;
                      d.acc = v;
                      d.dir = store.account(v)?.defaultDir ?? d.dir;
                    }),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 40,
                  height: 44,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, side: BorderSide(color: p.line)),
                    onPressed: () => setState(() => d.dir = -d.dir),
                    child: Text(d.dir > 0 ? '+' : '−',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: d.dir > 0 ? p.inflow : p.outflow)),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: d.amt,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: InputDecoration(hintText: tr.amountHint),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(flex: 3, child: TextField(controller: d.cat, decoration: InputDecoration(hintText: tr.categoryHint))),
                IconButton(
                  onPressed: () => setState(() {
                    drafts.remove(d);
                    WidgetsBinding.instance.addPostFrameCallback((_) => d.dispose());
                  }),
                  icon: Icon(Icons.close, size: 18, color: p.mute),
                ),
              ]),
            ),
          TextButton.icon(
            onPressed: () => setState(() {
              final a = store.accounts.isEmpty ? null : store.accounts.first;
              drafts.add(_LineDraft(a?.id ?? 'money', a?.defaultDir ?? -1, '', ''));
            }),
            icon: const Icon(Icons.add),
            label: Text(tr.addLine),
          ),
          if (showTags) ...[
            const SizedBox(height: 4),
            MuteText(tr.tags),
            const SizedBox(height: 4),
            // 已選的排最上面；其他從常用、搜尋或展開「全部標籤」找，不再一次攤開所有標籤
            TagSelector(
              tabId: _tabId,
              selected: tags,
              onToggle: _toggleTag,
              need: _tabId == 'in' ? null : need,
              onNeed: _tabId == 'in' ? null : (n) => setState(() => need = n),
            ),
            const SizedBox(height: 8),
          ],
          if (showPlace) ...[
            MuteText(tr.placeAny),
            const SizedBox(height: 4),
            TextField(
              controller: placeCtl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr.placeHintOut,
                prefixIcon: Icon(Icons.place_outlined, color: p.accentDeep),
              ),
            ),
            const SizedBox(height: 6),
            // 常用地點（★）在前，再接最近用過的；常用地點會一併加上它的標籤
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final (name, saved) in store.placeSuggestions(query: placeCtl.text, limit: 8))
                ActionChip(
                  avatar: Icon(saved ? Icons.star : Icons.history, size: 16, color: saved ? p.accent : p.mute),
                  label: Text(name, style: const TextStyle(fontSize: 13)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() {
                    placeCtl.text = name;
                    for (final t in store.settings.placeNamed(name)?.tags ?? const <String>[]) {
                      if (!tags.contains(t)) {
                        tags.add(t);
                        tagsTouched = true;
                        showTags = true;
                      }
                    }
                  }),
                ),
            ]),
            const SizedBox(height: 12),
          ],
          if (showPhotos) ...[
            const SizedBox(height: 4),
            Row(children: [
              MuteText(tr.photos),
              const Spacer(),
              if (PhotoStore.cameraSupported)
                IconButton(
                  tooltip: tr.takePhoto,
                  onPressed: () => _addPhotos(true),
                  icon: Icon(Icons.photo_camera_outlined, color: p.accentDeep),
                ),
              IconButton(
                tooltip: tr.gallery,
                onPressed: () => _addPhotos(false),
                icon: Icon(Icons.add_photo_alternate_outlined, color: p.accentDeep),
              ),
            ]),
            PhotoStrip(photos: photos, onRemove: (n) => setState(() => photos.remove(n))),
          ],
          // 還沒展開的選填欄位：只顯示按鈕
          if (!showTags || !showPhotos || !showPlace) ...[
            const SizedBox(height: 4),
            MuteText(tr.moreFields, size: 12),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (!showTags)
                ActionChip(
                  avatar: Icon(Icons.sell_outlined, size: 18, color: p.accentDeep),
                  label: Text(tr.tags),
                  onPressed: () => setState(() => showTags = true),
                ),
              if (!showPlace)
                ActionChip(
                  avatar: Icon(Icons.place_outlined, size: 18, color: p.accentDeep),
                  label: Text(tr.placeAny),
                  onPressed: () => setState(() => showPlace = true),
                ),
              if (!showPhotos)
                ActionChip(
                  avatar: Icon(Icons.photo_library_outlined, size: 18, color: p.accentDeep),
                  label: Text(tr.photos),
                  onPressed: () => setState(() => showPhotos = true),
                ),
            ]),
            const SizedBox(height: 4),
          ],
          CheckboxListTile(
            value: asTemplate,
            onChanged: (v) => setState(() => asTemplate = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(tr.saveAsTemplateLong, style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(height: 8),
          Row(children: [
            if (editing)
              Expanded(
                child: OutlinedButton(
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(foregroundColor: p.outflow, minimumSize: const Size.fromHeight(46)),
                  child: Text(tr.delete),
                ),
              ),
            if (editing) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                child: Text(tr.cancel),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: GradientButton(label: tr.save, onTap: _save, height: 46)),
          ]),
        ]),
      ),
    );
  }
}
