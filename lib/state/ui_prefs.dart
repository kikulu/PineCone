import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Hand { left, right }

/// 只跟這台裝置有關的偏好（不同步）：單手模式、慣用手。
class UiPrefs extends ChangeNotifier {
  static const _kOn = 'onehand_on';
  static const _kSide = 'onehand_side';

  bool oneHand = false;
  Hand hand = Hand.right;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    oneHand = p.getBool(_kOn) ?? false;
    hand = p.getString(_kSide) == 'left' ? Hand.left : Hand.right;
    notifyListeners();
  }

  Future<void> setOneHand(bool v) async {
    oneHand = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool(_kOn, v);
  }

  Future<void> setHand(Hand h) async {
    hand = h;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString(_kSide, h == Hand.left ? 'left' : 'right');
  }

  bool get leftHanded => oneHand && hand == Hand.left;
}

class UiPrefsScope extends InheritedNotifier<UiPrefs> {
  const UiPrefsScope({super.key, required UiPrefs prefs, required super.child}) : super(notifier: prefs);

  static UiPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiPrefsScope>()!.notifier!;

  static UiPrefs read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UiPrefsScope>()!.notifier!;
}
