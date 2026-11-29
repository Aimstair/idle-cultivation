// Palette, gradients and type of the final-look boards (design/screens/_base.css,
// art/ui/UI-STYLE-SPEC.md, SCREENS-BRIEF §3.1-3.2). Every colour a board uses comes from here.

import 'package:flutter/painting.dart';

/// Palette tokens (CSS hex values from `_base.css` and the boards).
abstract final class K {
  // rosewood (frames, plates) and the outline
  static const rose = Color(0xFF2A1008); // outline #2A1008
  static const rose1 = Color(0xFF5A2A16), rose2 = Color(0xFF3A190C), rose3 = Color(0xFF1A0804);
  static const roseWell = Color(0xFF120402); // goal bar well
  static const roseRim = Color(0xFF8A5A1E); // dim gold rim (wells, mini chips)
  static const shadow = Color(0x73140804); // rgba(20,8,4,.45) drop under plates
  static const shadow50 = Color(0x80140804); // rgba(20,8,4,.5)
  static const shadow40 = Color(0x66140804); // rgba(20,8,4,.4) icon drop-shadow
  // gold (rims, hero action, currency)
  static const gold1 = Color(0xFFFFF6C8), gold2 = Color(0xFFFFD45A), gold3 = Color(0xFFD69A2A), gold4 = Color(0xFF9A5E14);
  static const goldEdge = Color(0xFFFFE7A0), goldRim = Color(0xFFE8B657), goldDeep = Color(0xFFE8A030);
  // red lacquer
  static const lac1 = Color(0xFFFF6A44), lac2 = Color(0xFFC21E10), lac3 = Color(0xFF5A0A04), lacInk = Color(0xFF4A0A04);
  static const seal1 = Color(0xFFF04A30), seal2 = Color(0xFF9E1208), sealPaper = Color(0xFFB0281A);
  // jade
  static const jade1 = Color(0xFFC8FFE6), jade2 = Color(0xFF3FC79A), jade3 = Color(0xFF0E6A50);
  static const jadeBar1 = Color(0xFF9AFFD8), jadeBar2 = Color(0xFF2FC49A);
  // pools
  static const qi1 = Color(0xFFC8FBFF), qi2 = Color(0xFF5FD3E0), qi3 = Color(0xFF1A8E98), qiText = Color(0xFF9AF6FF);
  static const hp1 = Color(0xFFFF9A86), hp2 = Color(0xFFF0503A), hp3 = Color(0xFFA81A0E), hpText = Color(0xFFFFD9C8);
  static const vio1 = Color(0xFFE6DCFF), vio2 = Color(0xFF8C7BD9), vio3 = Color(0xFF5A48B0), vioText = Color(0xFFDCD6F5);
  static const karma1 = Color(0xFFEAD8FF), karma2 = Color(0xFF9A6AE8), karma3 = Color(0xFF3A1E7A);
  // parchment and ink
  static const parch1 = Color(0xFFFFF8E4), parch2 = Color(0xFFE9CF98), paper = Color(0xFFFBF1DC);
  static const ink = Color(0xFF3A1A0C), ink2 = Color(0xFF7A5A44);
  // text
  static const cream = Color(0xFFFFF3D6), muted = Color(0xFFE9D9C0), dim = Color(0xFF9A8A7A);
  static const tan = Color(0xFFF2D9A8), tanDim = Color(0xFFC9BCA8), tanDim2 = Color(0xFFC9B49A);
  static const white = Color(0xFFFFFFFF);
  // screen
  static const page = Color(0xFF1E1A2A), dimLayer = Color(0x991E1016); // rgba(30,16,22,.6)
  static const modalDim = Color(0xB3100608); // rgba(16,6,8,.7)
  // activity tile label colours (F01/F02/F10)
  static const tileBattle = Color(0xFFFFD9C8), tileCultivate = Color(0xFFC8FFE6), tileCultivateChip = Color(0xFFB8FFE0);
  static const tileTrain = Color(0xFFDCD6F5), tileTrainOn = Color(0xFFE6DCFF);
}

/// Spacing scale (2026-11-29 spacing pass): the gaps between components, sections and text lines.
/// xs 4 (icon to its label, chips in a row), sm 8 (lines in a card, items in a row), md 12 (card inner
/// padding, card to card), lg 16 (section to section), xl 24 (block to block).
abstract final class KSpace {
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 24;
  /// Inner padding of a dark card / panel: the same on top and bottom.
  static const card = EdgeInsets.symmetric(horizontal: md, vertical: 10);
}

/// Gradients used across boards.
abstract final class KGrad {
  static const roseV = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose2, K.rose3]);
  static const goldFill = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, K.goldDeep]);
  static const goldText = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .5, 1]);
  static const violetText = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFFF6F2FF), Color(0xFFD9D0F5), Color(0xFF9A8CD0)], stops: [0, .5, 1]);
  static const qiBar = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.qi1, K.qi2, K.qi3], stops: [0, .55, 1]);
  static const hpBar = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.hp1, K.hp2, K.hp3], stops: [0, .55, 1]);
  static const jadeBar = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jadeBar1, K.jadeBar2, K.jade3], stops: [0, .55, 1]);
  static const violetBar = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.vio1, K.vio2, K.vio3], stops: [0, .55, 1]);
  /// Vertical pool gauges (Hub Qi, Train HP): the fill is lit across its width.
  static const qiPillar = LinearGradient(colors: [Color(0xFF0E6E78), Color(0xFF8FF0F6), Color(0xFF1A8E98)], stops: [0, .45, 1]);
  static const hpPillar = LinearGradient(colors: [Color(0xFF8E140A), Color(0xFFF0503A), Color(0xFFA81A0E)], stops: [0, .45, 1]);
  /// `.seal`: radial-gradient(circle at 35% 30%, #F04A30, #9E1208).
  static const seal = RadialGradient(center: Alignment(-.3, -.4), radius: 1.1, colors: [K.seal1, K.seal2]);
  /// `.bdg` red badge.
  static const badge = RadialGradient(center: Alignment(-.3, -.44), radius: .9, colors: [Color(0xFFFF9A7A), Color(0xFFE01C0C), Color(0xFF8E0A04)], stops: [0, .55, 1]);
  /// `.rbtn` / `.med` dark medallion.
  static const medDark = RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF7A3A1E), K.rose2, K.rose3], stops: [0, .6, 1]);
  static const medJade = RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.jadeBar1, K.jadeBar2, K.jade3], stops: [0, .55, 1]);
  static const medGold = RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [K.gold1, K.goldRim, K.roseRim], stops: [0, .55, 1]);
  /// The white highlight laid over medallions: radial-gradient(circle at 38% 28%, rgba(255,255,255,.5), transparent 45%).
  static RadialGradient hilite([double a = .5]) => RadialGradient(center: const Alignment(-.24, -.44), radius: .63,
      colors: [Color.fromRGBO(255, 255, 255, a), const Color(0x00FFFFFF)]);
}

/// Font families (pubspec `fonts:`). Latin and Vietnamese come from Baloo 2 / Nunito; Simplified Chinese
/// falls back to ZCOOL KuaiLe (headings, Baloo's role) and Noto Sans SC (body, Nunito's role), 08-Art-Bible §5.
/// The fallbacks hold only the hanzi of the strings (tool/build_assets.py --fonts, game/L10N.md).
abstract final class KFont {
  static const baloo = 'Baloo2', nunito = 'Nunito', brush = 'MaShanZheng', zcool = 'ZcoolKuaiLe', notoSc = 'NotoSansSC';
  /// Fallbacks of the heading face (Baloo 2) and of the body face (Nunito).
  static const headFallback = [zcool, notoSc], bodyFallback = [notoSc, zcool];
}

/// `.disp` / `.st` face: Baloo 2 800, CSS line-height 1.
TextStyle baloo(double size, {Color color = K.white, FontWeight weight = FontWeight.w800, double height = 1, double? spacing}) => TextStyle(
    fontFamily: KFont.baloo, fontFamilyFallback: KFont.headFallback, fontSize: size, fontWeight: weight, color: color, height: height,
    letterSpacing: spacing, leadingDistribution: TextLeadingDistribution.even);

/// `.ic` body copy: Nunito 700/800.
TextStyle nunito(double size, {Color color = K.cream, FontWeight weight = FontWeight.w700, double height = 1.3}) => TextStyle(
    fontFamily: KFont.nunito, fontFamilyFallback: KFont.bodyFallback, fontSize: size, fontWeight: weight, color: color, height: height,
    leadingDistribution: TextLeadingDistribution.even);

/// `.brush`: Ma Shan Zheng (hanzi seals, glyphs).
TextStyle brush(double size, {Color color = K.goldEdge, double height = 1}) => TextStyle(
    // Baloo first: the brush subset has the English letters only, so a Vietnamese place name drew gaps
    fontFamily: KFont.brush, fontFamilyFallback: const [KFont.baloo, ...KFont.headFallback], fontSize: size, color: color, height: height,
    leadingDistribution: TextLeadingDistribution.even);

/// `.lbl`: small caps section label (Baloo 2 800, 10.5 px, letter-spacing 1, uppercase).
TextStyle lbl({Color color = K.goldEdge, double size = 10.5}) => baloo(size, color: color, spacing: 1);

/// CSS `text-shadow` outlines as Flutter shadows (blur 0), so the outline matches the boards exactly.
abstract final class KOutline {
  /// `.st`: 1.6 px on the axes, 1.2 px on the diagonals, plus a 3 px drop.
  static const st = [
    Shadow(offset: Offset(1.6, 0), color: K.rose), Shadow(offset: Offset(-1.6, 0), color: K.rose),
    Shadow(offset: Offset(0, 1.6), color: K.rose), Shadow(offset: Offset(0, -1.6), color: K.rose),
    Shadow(offset: Offset(1.2, 1.2), color: K.rose), Shadow(offset: Offset(-1.2, 1.2), color: K.rose),
    Shadow(offset: Offset(1.2, -1.2), color: K.rose), Shadow(offset: Offset(-1.2, -1.2), color: K.rose),
    Shadow(offset: Offset(0, 3), color: K.rose),
  ];
  /// `.st.thin`: 1 px outline plus a 2 px drop.
  static const thin = [
    Shadow(offset: Offset(1, 0), color: K.rose), Shadow(offset: Offset(-1, 0), color: K.rose),
    Shadow(offset: Offset(0, 1), color: K.rose), Shadow(offset: Offset(0, -1), color: K.rose),
    Shadow(offset: Offset(0, 2), color: K.rose),
  ];
  /// The Hub name plate's brush name (1.4 / 1 px, 2.5 px drop).
  static const brushName = [
    Shadow(offset: Offset(1.4, 0), color: K.rose), Shadow(offset: Offset(-1.4, 0), color: K.rose),
    Shadow(offset: Offset(0, 1.4), color: K.rose), Shadow(offset: Offset(0, -1.4), color: K.rose),
    Shadow(offset: Offset(1, 1), color: K.rose), Shadow(offset: Offset(-1, 1), color: K.rose),
    Shadow(offset: Offset(1, -1), color: K.rose), Shadow(offset: Offset(-1, -1), color: K.rose),
    Shadow(offset: Offset(0, 2.5), color: K.rose),
  ];
  /// Location ribbon glyph: `0 0 2px #2A1008, 0 2px 0 #2A1008`.
  static const glyph = [Shadow(blurRadius: 2, color: K.rose), Shadow(offset: Offset(0, 2), color: K.rose)];
  /// Ladder medallion hanzi: `0 1.5px 0 #2A1008`.
  static const drop15 = [Shadow(offset: Offset(0, 1.5), color: K.rose)];
}

/// Number format used on every board: 48.2K, 1.29M, 296K (three significant figures above 10K), up to
/// Qa (1e15) for the x100 game units of Qi and HP (2026-10-25).
String fmtNum(double v) {
  if (v.isNaN || v.isInfinite) return '0';
  final a = v.abs();
  String sig(double x, String u) => '${x >= 100 ? x.toStringAsFixed(0) : x >= 10 ? x.toStringAsFixed(1) : x.toStringAsFixed(2)}$u';
  if (a >= 1e15) return sig(v / 1e15, 'Qa');
  if (a >= 1e12) return sig(v / 1e12, 'T');
  if (a >= 1e9) return sig(v / 1e9, 'B');
  if (a >= 1e6) return sig(v / 1e6, 'M');
  if (a >= 1e4) return sig(v / 1e3, 'K');
  if (a >= 100) return v.toStringAsFixed(0);
  if (a >= 10) return v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  return v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
}

/// A gain's number, compact like the board ("+5", "+96", "+1.2K", "+3.4M", up to Qa): K from 1,000,
/// so a tap reads "+1.1K" (toasts, tap floats).
String fmtGain(double v) {
  final a = v.abs();
  String one(double x, String u) => '${x >= 100 ? x.toStringAsFixed(0) : x.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}$u';
  if (a >= 1e15) return one(v / 1e15, 'Qa');
  if (a >= 1e12) return one(v / 1e12, 'T');
  if (a >= 1e9) return one(v / 1e9, 'B');
  if (a >= 1e6) return one(v / 1e6, 'M');
  if (a >= 1e3) return one(v / 1e3, 'K');
  return a >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
}

/// Multiplier chip text: ×1.32.
String fmtMult(double m) => '×${m.toStringAsFixed(2)}';
