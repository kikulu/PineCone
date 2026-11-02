import 'package:flutter/material.dart';

/// 輕量明快色系：薄荷綠 + 天空藍。見 docs/04-UI規格.md。
@immutable
class Palette extends ThemeExtension<Palette> {
  final Color bg, card, ink, mute, line, soft;
  final Color accent, accentDeep, accent2, inflow, outflow, hero1, hero2;

  const Palette({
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
  });

  static const light = Palette(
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
  );

  static const dark = Palette(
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
  );

  LinearGradient get heroGradient =>
      LinearGradient(colors: [hero1, hero2], begin: Alignment.topLeft, end: Alignment.bottomRight);

  LinearGradient get actionGradient => const LinearGradient(colors: [Color(0xFF14B8A6), Color(0xFF38BDF8)]);

  static Palette of(BuildContext context) => Theme.of(context).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(covariant ThemeExtension<Palette>? other, double t) =>
      other is Palette && t >= 0.5 ? other : this;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
    primary: p.accent,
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
      backgroundColor: const Color(0xFF2A2F33),
      actionTextColor: const Color(0xFF5EEAD4),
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
