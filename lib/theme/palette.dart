import 'package:material_ui/material_ui.dart';

/// Token warna persis dari file desain (.light / .dark).
class Palette extends ThemeExtension<Palette> {
  final Color bg, card, ink, mute, line, brand, onbrand, accent, onaccent;
  final Color tile;
  final Color cIn, cOut;
  final List<Color> chart;

  const Palette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.brand,
    required this.onbrand,
    required this.accent,
    required this.onaccent,
    required this.tile,
    required this.cIn,
    required this.cOut,
    required this.chart,
  });

  static const light = Palette(
    bg: Color(0xFFFFFBE5),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF17333A),
    mute: Color(0xFF4F666C),
    line: Color(0xFFEDE5B8),
    brand: Color(0xFF335C67),
    onbrand: Color(0xFFFFF3B0),
    accent: Color(0xFFE09F3E),
    onaccent: Color(0xFF17333A),
    tile: Color(0xFFFFF3B0),
    cIn: Color(0xFF0B6B47),
    cOut: Color(0xFFA83C17),
    chart: [Color(0xFF335C67), Color(0xFFE09F3E), Color(0xFF9E3D2F), Color(0xFF8FB3B0)],
  );

  static const dark = Palette(
    bg: Color(0xFF12262B),
    card: Color(0xFF1C363D),
    ink: Color(0xFFFFF8D6),
    mute: Color(0xFFABC1C5),
    line: Color(0xFF335C67),
    brand: Color(0xFFE09F3E),
    onbrand: Color(0xFF17282D),
    accent: Color(0xFFFFF3B0),
    onaccent: Color(0xFF17333A),
    tile: Color(0xFFFFF8D6),
    cIn: Color(0xFF7FDBAE),
    cOut: Color(0xFFFFA585),
    chart: [Color(0xFF8FB3B0), Color(0xFFE09F3E), Color(0xFFE07A68), Color(0xFFFFF3B0)],
  );

  /// Garis pemisah baris di dalam kartu.
  static const sep = Color(0x59808C8C);

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      bg: l(bg, other.bg),
      card: l(card, other.card),
      ink: l(ink, other.ink),
      mute: l(mute, other.mute),
      line: l(line, other.line),
      brand: l(brand, other.brand),
      onbrand: l(onbrand, other.onbrand),
      accent: l(accent, other.accent),
      onaccent: l(onaccent, other.onaccent),
      tile: l(tile, other.tile),
      cIn: l(cIn, other.cIn),
      cOut: l(cOut, other.cOut),
      chart: [for (var i = 0; i < chart.length; i++) l(chart[i], other.chart[i])],
    );
  }
}

const double kRadiusNav = 100;

ThemeData buildTheme(bool dark) {
  final p = dark ? Palette.dark : Palette.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'Fredoka',
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    colorScheme: ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: p.brand,
      onPrimary: p.onbrand,
      secondary: p.accent,
      onSecondary: p.onaccent,
      surface: p.card,
      onSurface: p.ink,
      error: p.cOut,
      onError: Colors.white,
      outline: p.line,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: Typography.material2021().black.apply(
      fontFamily: 'Fredoka',
      bodyColor: p.ink,
      displayColor: p.ink,
    ),
  );
  return base.copyWith(
    extensions: [p],
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.brand),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    }),
  );
}
