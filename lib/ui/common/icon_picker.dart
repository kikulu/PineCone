import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// 內建圖示庫：依類別分組的表情符號，給標籤使用。
List<(String, List<String>)> get tagIconLibrary => [
      (tr.iconCatFood, const ['🍚', '🍜', '🍝', '🍣', '🍱', '🍙', '🍛', '🍲', '🥟', '🍞', '🥐', '🥪', '🍔', '🍕', '🌮', '🥗', '🍳', '🥚', '🍖', '🍗', '🥩', '🍤', '🍢', '🍽️']),
      (tr.iconCatDrink, const ['☕', '🧋', '🍵', '🥤', '🧃', '🥛', '🍺', '🍷', '🍶', '🥂', '🍸', '🧉', '💧', '🧊']),
      (tr.iconCatSnack, const ['🍰', '🍩', '🍪', '🍫', '🍬', '🍦', '🍿', '🥨', '🍎', '🍌', '🍇', '🍓', '🍉', '🍊', '🥝', '🍑', '🥑', '🌙']),
      (tr.iconCatTransport, const ['🚇', '🚌', '🚕', '🚗', '🛵', '🚲', '🛴', '🚄', '✈️', '🚢', '⛽', '🅿️', '🚏', '🧳']),
      (tr.iconCatShopping, const ['🛍️', '🛒', '👕', '👗', '👟', '👜', '💄', '🕶️', '⌚', '💍', '🎁', '📦', '🏷️', '🧾']),
      (tr.iconCatHome, const ['🏠', '🧻', '🧴', '🧹', '🧺', '🛋️', '🛏️', '💡', '🔌', '🔧', '📶', '📱', '💻', '🪴', '🐶', '🐱']),
      (tr.iconCatFun, const ['🎮', '🎬', '🎤', '🎵', '🎨', '📚', '🎲', '🎳', '🎢', '🏖️', '⛺', '📷', '🎫', '🎧', '📺', '🧩']),
      (tr.iconCatHealth, const ['💊', '🏥', '🩺', '🦷', '👓', '🩹', '💉', '🧠', '😴', '🛌', '🌅', '🧘', '❤️', '🫁', '⚖️', '🌡️']),
      (tr.iconCatSport, const ['🏃', '🚶', '🏋️', '🏊', '🚴', '🧗', '🤸', '⚽', '🏀', '🎾', '🏸', '🏓', '⛳', '🥾', '🎿', '🛹']),
      (tr.iconCatMoney, const ['💰', '💵', '💳', '🏦', '💼', '📈', '📉', '🪙', '🧧', '↩️', '🏧', '🧮', '📊', '💸']),
      (tr.iconCatPeople, const ['👨‍👩‍👧', '👶', '🧑‍🤝‍🧑', '🎉', '🎂', '💐', '💝', '🍻', '💌', '🙏', '🎓', '🧑‍💻', '👴', '🐾']),
      (tr.iconCatOther, const ['📝', '⭐', '🔥', '✅', '📌', '🗓️', '⏰', '🔔', '🎯', '🌱', '🍀', '☀️', '🌧️', '❄️', '🔁', '📎']),
    ];

/// 開啟圖示庫。回傳選到的圖示；選「不使用圖示」回傳空字串；關閉則回傳 null。
Future<String?> pickTagIcon(BuildContext context, {String current = ''}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _IconPickerSheet(current: current),
  );
}

class _IconPickerSheet extends StatelessWidget {
  const _IconPickerSheet({required this.current});
  final String current;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final lib = tagIconLibrary;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .6,
      child: DefaultTabController(
        length: lib.length,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
            child: Row(children: [
              Text(tr.chooseIcon, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const Spacer(),
              TextButton(onPressed: () => Navigator.of(context).pop(''), child: Text(tr.noIcon)),
            ]),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: p.accentDeep,
            unselectedLabelColor: p.mute,
            indicatorColor: p.accent,
            tabs: [for (final c in lib) Tab(text: c.$1)],
          ),
          Expanded(
            child: TabBarView(children: [
              for (final c in lib)
                GridView.count(
                  crossAxisCount: 6,
                  padding: const EdgeInsets.all(12),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: [
                    for (final e in c.$2)
                      Material(
                        color: e == current ? p.hero1 : p.soft,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(context).pop(e),
                          child: Center(child: Text(e, style: const TextStyle(fontSize: 26))),
                        ),
                      ),
                  ],
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// 標籤圖示按鈕：顯示目前圖示（沒有時顯示 ＋表情），點了開圖示庫。
class TagIconButton extends StatelessWidget {
  const TagIconButton({super.key, required this.icon, required this.onChanged, this.size = 44});
  final String icon;
  final ValueChanged<String> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tooltip(
      message: tr.chooseIcon,
      child: Material(
        color: p.soft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final v = await pickTagIcon(context, current: icon);
            if (v != null) onChanged(v);
          },
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: icon.isEmpty
                  ? Icon(Icons.add_reaction_outlined, color: p.accentDeep, size: size * .5)
                  : Text(icon, style: TextStyle(fontSize: size * .5)),
            ),
          ),
        ),
      ),
    );
  }
}
