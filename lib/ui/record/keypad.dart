import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// 記一筆的數字鍵盤。單手模式時寬度縮小並靠向慣用手；左手時功能鍵移到左欄。
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKey, this.oneHand = false, this.leftHand = false});
  final void Function(String key) onKey;
  final bool oneHand;
  final bool leftHand;

  static const _right = ['7', '8', '9', '⌫', '4', '5', '6', '+', '1', '2', '3', '-', '.', '0', '再記', '完成'];
  static const _left = ['⌫', '7', '8', '9', '+', '4', '5', '6', '-', '1', '2', '3', '完成', '.', '0', '再記'];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final keys = leftHand ? _left : _right;
    final h = oneHand ? 58.0 : 54.0;

    Widget key(String k) {
      final isOk = k == '完成';
      final isAgain = k == '再記';
      final isOp = k == '+' || k == '-' || k == '⌫';
      return Material(
        color: isOk ? null : p.card,
        child: Ink(
          decoration: isOk ? BoxDecoration(gradient: p.actionGradient) : null,
          child: InkWell(
            onTap: () => onKey(k),
            child: SizedBox(
              height: h,
              child: Center(
                child: k == '⌫'
                    ? Icon(Icons.backspace_outlined, color: p.mute, size: 22)
                    : Text(
                        k == '-'
                            ? '−'
                            : isOk
                                ? tr.done
                                : isAgain
                                    ? tr.again
                                    : k,
                        style: TextStyle(
                          fontSize: isOk || isAgain ? 16 : 22,
                          fontWeight: isOk ? FontWeight.w500 : FontWeight.w300,
                          color: isOk ? p.onAccent : isAgain ? p.accentDeep : isOp ? p.mute : p.ink,
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    }

    final grid = Container(
      color: p.line,
      padding: const EdgeInsets.only(top: 1),
      child: Column(children: [
        for (var r = 0; r < 4; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r < 3 ? 1 : 0),
            child: Row(children: [
              for (var c = 0; c < 4; c++) ...[
                if (c > 0) const SizedBox(width: 1),
                Expanded(child: key(keys[r * 4 + c])),
              ],
            ]),
          ),
      ]),
    );

    if (!oneHand) return grid;
    return Align(
      alignment: leftHand ? Alignment.centerLeft : Alignment.centerRight,
      child: FractionallySizedBox(widthFactor: .86, child: grid),
    );
  }
}
