import '../l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 主題色票。預設為「松果」淺色／深色（倉鼠 × 松鼠的森林儲糧色系），
/// 另保留原本的「薄荷」色系。見 docs/04-UI規格.md。
@immutable
class Palette extends ThemeExtension<Palette> {
  final Brightness brightness;
  final Color bg, card, ink, mute, line, soft;
  final Color accent, accentDeep, accent2, inflow, outflow, hero1, hero2;

  /// 主要動作（＋ 按鈕、送出、完成）的漸層兩端。
  final Color action1, action2;

  /// 放在 accent／動作漸層上的文字與圖示顏色。
  final Color onAccent;

  /// 圓餅圖等分類色。
  final List<Color> chart;

  const Palette({
    required this.brightness,
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.soft,
    required this.accent,
    required this.accentDeep,
    required this.accent2,
    required this.inflow,
    required this.outflow,
    required this.hero1,
    required this.hero2,
    required this.action1,
    required this.action2,
    required this.onAccent,
    required this.chart,
  });

  /// 松果・淺色：奶油底、蜂蜜橘主色、栗子棕、松針綠流入、赤松紅流出。
  static const pineconeLight = Palette(
    brightness: Brightness.light,
    bg: Color(0xFFFFF8EC),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF3B2A20),
    mute: Color(0xFF7D6A5B),
    line: Color(0xFFF0E4D3),
    soft: Color(0xFFFBF1E2),
    accent: Color(0xFFF4A340),
    accentDeep: Color(0xFF8B5A3C),
    accent2: Color(0xFFB84A24),
    inflow: Color(0xFF2F7A4C),
    outflow: Color(0xFFB84A24),
    hero1: Color(0xFFFFE9C7),
    hero2: Color(0xFFFBE0CF),
    action1: Color(0xFFF6B562),
    action2: Color(0xFFE8892B),
    onAccent: Color(0xFF3B2A20),
    chart: [
      Color(0xFFF4A340),
      Color(0xFF8B5A3C),
      Color(0xFF2F7A4C),
      Color(0xFF3D85C6),
      Color(0xFFB5527A),
      Color(0xFF9A8C80),
    ],
  );

  /// 松果・深色：夜巢底、暖蜂蜜主色、嫩芽綠流入、楓橘流出。
  static const pineconeDark = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF1E1712),
    card: Color(0xFF2B211A),
    ink: Color(0xFFF6EDE1),
    mute: Color(0xFFBBA894),
    line: Color(0xFF3D3027),
    soft: Color(0xFF33281F),
    accent: Color(0xFFF6B562),
    accentDeep: Color(0xFFF8C98A),
    accent2: Color(0xFFF08A62),
    inflow: Color(0xFF6CC48D),
    outflow: Color(0xFFF08A62),
    hero1: Color(0xFF3A2A1F),
    hero2: Color(0xFF33241A),
    action1: Color(0xFFF6B562),
    action2: Color(0xFFE8963F),
    onAccent: Color(0xFF1E1712),
    chart: [
      Color(0xFFF6B562),
      Color(0xFFC99470),
      Color(0xFF6CC48D),
      Color(0xFF7DB6E8),
      Color(0xFFE08AAE),
      Color(0xFFBBA894),
    ],
  );

  /// 薄荷・淺色（原本的色系）。
  static const mintLight = Palette(
    brightness: Brightness.light,
    bg: Color(0xFFF7F9FB),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1E2A32),
    mute: Color(0xFF8B98A5),
    line: Color(0xFFEDF1F4),
    soft: Color(0xFFF1F5F8),
    accent: Color(0xFF14B8A6),
    accentDeep: Color(0xFF0D9488),
    accent2: Color(0xFF38BDF8),
    inflow: Color(0xFF16A37A),
    outflow: Color(0xFFF0694F),
    hero1: Color(0xFFE2FAF3),
    hero2: Color(0xFFE6F0FF),
    action1: Color(0xFF14B8A6),
    action2: Color(0xFF38BDF8),
    onAccent: Color(0xFFFFFFFF),
    chart: _mintChart,
  );

  /// 薄荷・深色。
  static const mintDark = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF0F1417),
    card: Color(0xFF182024),
    ink: Color(0xFFE8EEF1),
    mute: Color(0xFF8696A0),
    line: Color(0xFF243036),
    soft: Color(0xFF1F2A2F),
    accent: Color(0xFF2DD4BF),
    accentDeep: Color(0xFF5EEAD4),
    accent2: Color(0xFF38BDF8),
    inflow: Color(0xFF3FD39A),
    outflow: Color(0xFFFF8A73),
    hero1: Color(0xFF123330),
    hero2: Color(0xFF152639),
    action1: Color(0xFF14B8A6),
    action2: Color(0xFF38BDF8),
    onAccent: Color(0xFFFFFFFF),
    chart: _mintChart,
  );

  static const _mintChart = [
    Color(0xFF14B8A6),
    Color(0xFF38BDF8),
    Color(0xFFF5A524),
    Color(0xFFF0694F),
    Color(0xFF9B7CF0),
    Color(0xFF8B98A5),
  ];

  /// 舊名稱相容。
  static const light = pineconeLight;
  static const dark = pineconeDark;

  LinearGradient get heroGradient =>
      LinearGradient(colors: [hero1, hero2], begin: Alignment.topLeft, end: Alignment.bottomRight);

  LinearGradient get actionGradient => LinearGradient(colors: [action1, action2]);

  Color chartColor(int i) => chart[i % chart.length];

  static Palette of(BuildContext context) => Theme.of(context).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(covariant ThemeExtension<Palette>? other, double t) =>
      other is Palette && t >= 0.5 ? other : this;
}

/// 可選的主題。[system] 依系統深淺色自動切換松果淺色／深色。
enum AppTheme {
  system('system', '跟隨系統', '自動切換松果淺色／深色', Palette.pineconeLight, Palette.pineconeDark),
  pineconeLight('pinecone_light', '松果・淺色', '奶油底 · 蜂蜜橘 · 栗子棕', Palette.pineconeLight, null),
  pineconeDark('pinecone_dark', '松果・深色', '夜巢底 · 暖蜂蜜 · 嫩芽綠', Palette.pineconeDark, null),
  mintLight('mint_light', '薄荷・淺色', '原本的薄荷綠 + 天空藍', Palette.mintLight, null),
  mintDark('mint_dark', '薄荷・深色', '原本色系的深色版', Palette.mintDark, null);

  const AppTheme(this.id, this._zh, this._zhHint, this.palette, this.darkPalette);
  final String id;
  final String _zh;
  final String _zhHint;

  /// 介面顯示名稱（依目前語言）。
  String get label => switch (this) {
        AppTheme.system => tr.followSystem,
        AppTheme.pineconeLight => tr.themePineconeLight,
        AppTheme.pineconeDark => tr.themePineconeDark,
        AppTheme.mintLight => tr.themeMintLight,
        AppTheme.mintDark => tr.themeMintDark,
      };

  String get hint => switch (this) {
        AppTheme.system => tr.themeSystemHint,
        AppTheme.pineconeLight => tr.themePineconeLightHint,
        AppTheme.pineconeDark => tr.themePineconeDarkHint,
        AppTheme.mintLight => tr.themeMintLightHint,
        AppTheme.mintDark => tr.themeMintDarkHint,
      };

  /// 繁中名稱（除錯用）。
  String get zhLabel => '$_zh（$_zhHint）';

  /// 固定主題的色票；[system] 時為淺色那組。
  final Palette palette;

  /// 只有 [system] 有：深色時使用的色票。
  final Palette? darkPalette;

  /// 預設：跟隨系統（松果淺色／深色）。
  static const fallback = AppTheme.system;

  static AppTheme fromId(String? id) =>
      AppTheme.values.firstWhere((t) => t.id == id, orElse: () => fallback);

  ThemeMode get mode => switch (this) {
        AppTheme.system => ThemeMode.system,
        _ => palette.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      };

  /// 給 MaterialApp.theme 用的淺色主題。
  ThemeData get light => buildTheme(palette.brightness == Brightness.light ? palette : Palette.pineconeLight);

  /// 給 MaterialApp.darkTheme 用的深色主題。
  ThemeData get dark => buildTheme(darkPalette ?? (palette.brightness == Brightness.dark ? palette : Palette.pineconeDark));
}

ThemeData buildTheme(Palette p) {
  final brightness = p.brightness;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    surface: p.card,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: p.ink),
    ),
    textTheme: Typography.material2021(platform: TargetPlatform.android)
        .black
        .apply(bodyColor: p.ink, displayColor: p.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.soft,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: brightness == Brightness.dark ? p.soft : p.ink,
      actionTextColor: brightness == Brightness.dark ? p.accentDeep : p.action1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: p.card,
      selectedColor: p.accent,
    ),
  );
}
