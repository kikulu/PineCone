/// 多國語言：繁體中文、英文、韓文、日文。
///
/// 文字來源在 `tool/l10n_strings.py`，執行 `python3 tool/gen_l10n.py` 產生 `strings.dart`。
/// 程式裡用 `tr.xxx` 取字串；每種語言都必須實作所有字串，漏掉會編譯失敗。
library;

import 'package:flutter/widgets.dart';

import 'strings.dart';

export 'strings.dart';

/// 使用者可選的語言。[system] 依裝置語言，不支援的語言用英文。
enum AppLanguage {
  system('system', null),
  zhTW('zh_TW', Locale('zh', 'TW')),
  en('en', Locale('en')),
  ko('ko', Locale('ko')),
  ja('ja', Locale('ja'));

  const AppLanguage(this.id, this.locale);
  final String id;
  final Locale? locale;

  /// 語言選單上顯示的名稱，一律用該語言自己的寫法。
  String get nativeName => switch (this) {
        AppLanguage.system => tr.followSystem,
        AppLanguage.zhTW => '繁體中文',
        AppLanguage.en => 'English',
        AppLanguage.ko => '한국어',
        AppLanguage.ja => '日本語',
      };

  static AppLanguage fromId(String? id) =>
      AppLanguage.values.firstWhere((l) => l.id == id, orElse: () => AppLanguage.system);

  /// 實際使用的語言（[system] 時依裝置語言決定）。
  AppLanguage resolve([Locale? device]) {
    if (this != AppLanguage.system) return this;
    final d = device ?? WidgetsBinding.instance.platformDispatcher.locale;
    return switch (d.languageCode) {
      'zh' => AppLanguage.zhTW,
      'ko' => AppLanguage.ko,
      'ja' => AppLanguage.ja,
      _ => AppLanguage.en,
    };
  }

  S get strings => switch (resolve()) {
        AppLanguage.zhTW => const SZhTw(),
        AppLanguage.ko => const SKo(),
        AppLanguage.ja => const SJa(),
        _ => const SEn(),
      };
}

/// App 支援的語系（給 MaterialApp.supportedLocales）。
const supportedAppLocales = [Locale('zh', 'TW'), Locale('en'), Locale('ko'), Locale('ja')];

class L10n {
  L10n._();

  /// 目前的字串表。預設繁體中文；啟動時依設定或裝置語言替換。
  static S current = const SZhTw();

  /// 目前字串表對應的語系。
  static Locale get locale => current.locale;

  /// 換語言後讓整個畫面（包含已開啟的頁面）重繪。
  static void rebuildAll() {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }
}

/// 目前語言的字串表，例如 `tr.save`。
S get tr => L10n.current;

/// 把兩段文字接起來：中文、日文直接相連，其他語言中間加空格（例如「熱量攝取」、"Calories Intake"）。
String joinWords(String a, String b) => switch (L10n.current.locale.languageCode) {
      'zh' || 'ja' => '$a$b',
      _ => '$a $b',
    };
