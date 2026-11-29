// F63 Character creation: a 1:1 port of design/screens/F63_Create.dc.html, shown on a fresh save before
// the Hub (route /create). Male / Female in the plain Mortal robe (official art), 7 robe dyes, the
// name with its brush name (random-name button), Begin. The sim waits (time scale 0) until Begin.
//
// Dyes: the seven swatches are selectable and saved (GameState.dye, in the save); the preview and the
// two presets recolour the Mortal clothes in the picked dye in code (kit/hero_image.dart, creationDyes
// maps the swatch to its cosmetic dye; Moon White & Blue is the painted robe). The board's back arrow leads to the opening cutscene (F62 frame 3); Begin
// goes on to its title card (frame 4).

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart' show Material, MaterialType, TextField, InputDecoration, InputBorder, TextCapitalization;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';

/// The seven dyes of the board: id, two swatch colours, the split point.
class RobeDye {
  final String id;
  final Color light, dark;
  final double split;
  /// True for the painted robe (Moon White & Blue = Royal Blue); the others are recoloured in code.
  final bool hasArt;
  const RobeDye(this.id, this.light, this.dark, this.split, {this.hasArt = false});
}

const robeDyes = [
  RobeDye('moon_white', Color(0xFFFFFFFF), Color(0xFF2F5BD6), .48, hasArt: true),
  RobeDye('vermilion', Color(0xFFFFF1E0), Color(0xFFC21E10), .30),
  RobeDye('jade', Color(0xFFF4FFF8), Color(0xFF1E9A74), .30),
  RobeDye('ink_black', Color(0xFFEEE8DC), Color(0xFF2A2430), .30),
  RobeDye('sunset_gold', Color(0xFFFFF8DC), Color(0xFFD69A2A), .30),
  RobeDye('violet', Color(0xFFF6F0FF), Color(0xFF6A4AC0), .30),
  RobeDye('plum', Color(0xFFFFEAF2), Color(0xFFA8305E), .30),
];

String dyeName(L10n t, String id) => switch (id) {
      'vermilion' => t.crDyeVermilion,
      'jade' => t.crDyeJade,
      'ink_black' => t.crDyeInk,
      'sunset_gold' => t.crDyeGold,
      'violet' => t.crDyeViolet,
      'plum' => t.crDyePlum,
      _ => t.crDyeMoon,
    };

/// Brush names: surname and given syllables with their hanzi and meaning ("Lin Yue" = 林月 "forest moon").
const _surnames = [('Lin', '林', 'forest'), ('Yun', '云', 'cloud'), ('Bai', '白', 'white'), ('Ye', '叶', 'leaf'), ('Jiang', '江', 'river'),
  ('Liu', '柳', 'willow'), ('Lei', '雷', 'thunder'), ('Shi', '石', 'stone')];
const _given = [('Yue', '月', 'moon'), ('Xue', '雪', 'snow'), ('Chen', '辰', 'dawn star'), ('Lan', '岚', 'mountain mist'), ('Shuang', '霜', 'frost'),
  ('Yu', '羽', 'feather'), ('Xing', '星', 'star'), ('Chuan', '川', 'stream'), ('Ning', '宁', 'calm'), ('Feng', '风', 'wind'), ('Hua', '华', 'bloom'),
  ('Yuan', '远', 'far')];

/// A random brush name ("Yun Xue"): F63's dice and the name a new cultivator is offered.
String randomBrushName(math.Random rng) {
  final a = _surnames[rng.nextInt(_surnames.length)], b = _given[rng.nextInt(_given.length)];
  return '${a.$1} ${b.$1}';
}

/// The hanzi and meaning of a typed name when every syllable is in the lists ("lin yue" -> 林月, forest moon).
(String, String)? brushOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length != 2) return null;
  String norm(String s) => s.toLowerCase();
  final a = _surnames.where((x) => norm(x.$1) == norm(parts[0])).firstOrNull;
  final b = _given.where((x) => norm(x.$1) == norm(parts[1])).firstOrNull;
  if (a == null || b == null) return null;
  return ('${a.$2}${b.$2}', '${a.$3} ${b.$3}');
}

class F63Create extends StatefulWidget {
  final GameController g;
  const F63Create(this.g, {super.key});
  @override
  State<F63Create> createState() => _F63CreateState();
}

class _F63CreateState extends State<F63Create> {
  late bool female = widget.g.state.female;
  late String dye = widget.g.state.dye;
  final _rng = math.Random();
  /// A new cultivator is offered a random brush name (kept if the field is left empty).
  late final String _offered = widget.g.state.name.isNotEmpty ? widget.g.state.name : randomBrushName(_rng);
  late final name = TextEditingController(text: _offered);
  double _savedScale = 1;

  GameController get g => widget.g;

  @override
  void initState() {
    super.initState();
    // the sim waits while the player chooses (board demos keep their frozen state)
    if (!g.demoMode) {
      _savedScale = g.timeScale == 0 ? 1 : g.timeScale;
      g.timeScale = 0;
    }
    name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void _random() {
    g.audio.sfx('ui_tap');
    name.text = randomBrushName(_rng);
  }

  void _begin() {
    final n = name.text.trim().isEmpty ? _offered : name.text.trim();
    final brush = brushOf(n);
    g.act((s) {
      s.s.name = n;
      s.s.female = female;
      s.s.dye = dye;
      s.s.nameHanzi = brush?.$1 ?? '';
      s.s.tutorialStep = 0;
      s.s.tutorialSkipped = false;
      s.s.tipsSeen.clear();
    }, sfx: 'ui_claim');
    if (!g.demoMode) g.timeScale = _savedScale;
    g.audio.unlock();
    g.audio.stinger('stg_unlock');
    g.save();
    g.router?.go('/intro?frame=4'); // the title card (F62 frame 4), then the Hub and the tutorial
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final bn = brushOf(name.text);
    final cosDye = creationDyes[dye];
    final hero = dyedPath(Art.char(female ? 'hero_f_mortal_stand' : 'hero_m_mortal_stand'), cosDye);
    final heroW = female ? 416 * 777 / 1448 : 195.0;
    final hut = groundById('humble_hut');
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      // the village hut in morning light
      // full bleed (kit/bleed.dart)
      const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
      Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground00a_humble_hut'), fit: BoxFit.cover))),
      const Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: Color(0x80241214))))),
      const Positioned.fill(child: IgnorePointer(child: BleedGradient(RadialGradient(
          center: Alignment(.56, -.76), radius: 2.06, colors: [Color(0x8CFFE2AA), Color(0x00FFE2AA)], stops: [0, .46])))),
      const Positioned(left: 0, top: 0, width: 390, height: 140, child: IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x80100608), Color(0x00100608)], stops: [0, .55, 1])))))),
      const Positioned(left: 0, right: 0, bottom: 0, height: 380, child: IgnorePointer(child: EdgeBand.bottom(outer: Color(0xEB1A0804), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xC71A0804), Color(0xEB1A0804)], stops: [0, .35, 1])))))),

      // header (the back arrow returns to the opening cutscene, F62 frame 3)
      Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, semantics: t.lfBack, onTap: () {
        g.audio.sfx('ui_tap');
        g.router?.go('/intro?frame=3');
      })),
      const Positioned(left: 60, top: 11, child: Seal('启程', size: 42, fontSize: 16.5)),
      Positioned(left: 112, top: 14, child: St(t.crTitle, size: 21)),
      Positioned(left: 113, right: 14, top: 40, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, // ends 14 px in (id ran off)
          child: Text(t.crSub, maxLines: 1, style: nunito(11.5, color: K.muted, height: 1)))),

      // the chosen body, standing in the light
      Positioned(left: 55, top: 150, child: IgnorePointer(child: Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
            child: const RadialGlow(width: 280, height: 380, colors: [Color(0x80FFE2AA), Color(0x00FFE2AA)])));
      }))),
      Positioned(left: 123, top: 514, child: IgnorePointer(child: Container(width: 144, height: 24,
          decoration: const BoxDecoration(color: Color(0x731A0804), borderRadius: BorderRadius.all(Radius.elliptical(72, 12)))))),
      Positioned(left: 195 - heroW / 2, top: 114, width: heroW, height: 416, child: IgnorePointer(child: _glow(hero, heroW, 416))),
      Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(clipBehavior: Clip.none, children: [
            for (final (i, m) in const [(120.0, 470.0, 0.0), (260.0, 480.0, 1.4), (200.0, 500.0, 2.8), (300.0, 440.0, 3.9)].indexed)
              Builder(key: ValueKey(i), builder: (_) {
                final r = Kf.rise(tm, 5, m.$3);
                if (reduceMotion(c)) return const SizedBox();
                return Positioned(left: m.$1, top: m.$2 + r.dy, child: Opacity(opacity: r.opacity.clamp(0.0, 1.0), child: Transform.scale(scale: r.scale,
                    child: Container(width: 5, height: 5, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFF0B8),
                        boxShadow: [BoxShadow(color: Color(0xE6FFE08A), blurRadius: 8, spreadRadius: 2)])))));
              }),
          ])))),

      // presets: male / female
      Positioned(left: 0, width: 390, top: 106, child: Text(t.crChoose.toUpperCase(), textAlign: TextAlign.center,
          style: lbl().copyWith(letterSpacing: 2))),
      Positioned(left: 10, top: 150, child: _Preset(label: t.crMale, sprite: dyedPath(Art.char('hero_m_mortal_stand'), cosDye), on: !female,
          crop: const Rect.fromLTWH(-36, -23, 118, 251), semantics: female ? t.crMale : t.crSelected(t.crMale), onTap: () => _pick(false))),
      Positioned(left: 296, top: 150, child: _Preset(label: t.crFemale, sprite: dyedPath(Art.char('hero_f_mortal_stand'), cosDye), on: female,
          crop: const Rect.fromLTWH(-42, -22, 120, 223), semantics: female ? t.crSelected(t.crFemale) : t.crFemale, onTap: () => _pick(true))),

      // robe dyes
      Positioned(left: 14, top: 546, child: Lbl(t.crRobeDye, drop: false)),
      Positioned(right: 14, top: 544, child: Text(t.crRobeHint, style: nunito(10.5, color: K.dim, height: 1))),
      Positioned(left: 14, top: 562, width: 362, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (final d in robeDyes)
          _DyeButton(d, on: d.id == dye, semantics: d.id == dye ? t.crSelected(dyeName(t, d.id)) : dyeName(t, d.id), onTap: () {
            g.audio.sfx('ui_tap');
            setState(() => dye = d.id);
          }),
      ])),
      Positioned(left: 14, top: 612, width: 128, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: St.thin(dyeName(t, dye), size: 12, color: K.jade1))),
      // right-aligned 14 px in from the edge like the robe hint above (es ran off the screen)
      Positioned(left: 150, right: 14, top: 612, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
          child: Text(t.crDyeHint, maxLines: 1, style: nunito(10.5, color: K.dim, height: 1)))),

      // name + brush name
      Positioned(left: 14, top: 640, child: Lbl(t.crName, drop: false)),
      Positioned(left: 210, top: 640, child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Text(t.crBrushName.toUpperCase(), style: lbl()),
        if (bn != null) Text(' · "${bn.$2}"', style: baloo(10.5, color: K.dim)),
      ])),
      Positioned(left: 12, top: 656, child: FrameBox(Frame.field, width: 188, height: 46, padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(type: MaterialType.transparency, child: Semantics(label: t.crNameLabel, child: TextField(
            controller: name,
            maxLength: 16,
            maxLines: 1,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z' \-]"))],
            cursorColor: K.ink,
            cursorWidth: 2,
            style: baloo(16, color: K.ink, height: 1.2),
            decoration: const InputDecoration(isDense: true, counterText: '', border: InputBorder.none, contentPadding: EdgeInsets.only(top: 7, bottom: 3)),
          ))))),
      Positioned(left: 206, top: 660, width: 128, height: 38, child: Stack(children: [
        Positioned.fill(child: KitImage(Art.ui('hub/plate_name'))),
        Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: .6), child: Center(child: Text(bn?.$1 ?? '—',
            style: brush_(23.5))))),
      ])),
      Positioned(left: 338, top: 655, child: Pressable(onTap: _random, semantics: t.crRandom, child: const Medallion(size: 46,
          child: Glyph(_dice, size: 22, color: K.goldEdge)))),

      // begin
      Positioned(left: 70, top: 736, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
          child: const SizedBox(width: 250, height: 52, child: BlurGlow(color: Color(0xBFFF7850), blur: 16, radius: 30)))))),
      Positioned(left: 45, top: 722, child: BtnBox(tone: BtnTone.red, width: 300, height: 70, onTap: _begin, semantics: t.crBegin,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('启程', style: brush(30, color: K.goldEdge).copyWith(shadows: const [Shadow(blurRadius: 2, color: K.lacInk), Shadow(offset: Offset(0, 2), color: K.lacInk),
              Shadow(offset: Offset(1, 0), color: K.lacInk), Shadow(offset: Offset(-1, 0), color: K.lacInk)])),
            const SizedBox(width: 10),
            St(t.crBegin, size: 22),
          ]))),
      Positioned(left: 0, width: 390, top: 802, child: Text(t.crFoot(hut.name, '${realms[0].name} 1'), textAlign: TextAlign.center,
          style: nunito(10.5, color: K.dim, height: 1))),
    ]));
  }

  void _pick(bool f) {
    g.audio.sfx('ui_tap');
    setState(() => female = f);
  }

  static TextStyle brush_(double size) => brush(size, color: K.goldEdge).copyWith(shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)]);

  Widget _glow(String path, double w, double h) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7, tileMode: TileMode.decal),
          child: Image.asset(plainPath(path), width: w, height: h, fit: BoxFit.fill, color: const Color(0x80FFE2AA), colorBlendMode: BlendMode.srcIn,
              errorBuilder: (c, e, s) => const SizedBox()),
        )),
        KitImage(path, width: w, height: h),
      ]);
}

const _dice = GlyphDef(strokes: ['M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1-4 4h-10a4 4 0 0 1-4-4v-10a4 4 0 0 1 4-4z'], fills: [
  'M7.1 8.5a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0z', 'M14.1 8.5a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0z', 'M10.6 12a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0z',
  'M7.1 15.5a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0z', 'M14.1 15.5a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0z',
], width: 2.4);

/// `.pres`: the 76 px portrait ring with the label under it; jade ring + check when chosen.
class _Preset extends StatelessWidget {
  final String label, semantics;
  /// The Art.char path (maybe dyed).
  final String sprite;
  final bool on;
  final Rect crop;
  final VoidCallback onTap;
  const _Preset({required this.label, required this.sprite, required this.on, required this.crop, required this.semantics, required this.onTap});
  @override
  Widget build(BuildContext context) {
    Widget ring = Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: K.rose, width: 3),
        boxShadow: [
          if (on) const BoxShadow(color: K.jade2, spreadRadius: 3),
          if (on) const BoxShadow(color: Color(0xE63FC79A), blurRadius: 16, spreadRadius: 3),
          const BoxShadow(color: K.shadow50, offset: Offset(0, 3)),
        ],
      ),
      child: ClipOval(child: DecoratedBox(
        decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: .9, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: crop.left, top: crop.top, width: crop.width, height: crop.height, child: KitImage(sprite, width: crop.width, height: crop.height)),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: on ? K.jade1 : const Color(0xE6E8B657), width: 2.5)))),
        ]),
      )),
    );
    if (!on) ring = ColorFiltered(colorFilter: saturate(.7), child: ColorFiltered(colorFilter: grayBright(0, .8), child: ring));
    return Pressable(
      onTap: onTap,
      semantics: semantics,
      child: SizedBox(width: 84, height: 106, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 4, top: 0, child: ring),
        if (on) const Positioned(right: 2, top: -4, child: _Ok(24, 12)),
        Positioned(left: -10, right: -10, top: 82, child: St(label, size: 13, color: on ? K.jade1 : K.white, align: TextAlign.center)),
      ])),
    );
  }
}

/// The jade check badge (`.ok`).
class _Ok extends StatelessWidget {
  final double size, glyph;
  const _Ok(this.size, this.glyph);
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medJade, border: Border.all(color: K.rose, width: 2)),
        child: Glyph(Glyphs.check, size: glyph, color: K.rose3, width: 4.5),
      );
}

/// `.dye`: a 44 px swatch (two colours split on the diagonal) with its gloss; jade ring + check when on.
class _DyeButton extends StatelessWidget {
  final RobeDye d;
  final bool on;
  final String semantics;
  final VoidCallback onTap;
  const _DyeButton(this.d, {required this.on, required this.semantics, required this.onTap});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        semantics: semantics,
        child: SizedBox(width: 44, height: 44, child: Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [d.light, d.light, d.dark, d.dark],
                  stops: [0, d.split, d.split + (d.split > .4 ? .04 : .06), 1]),
              border: Border.all(color: K.rose, width: 2.5),
              boxShadow: [
                if (on) const BoxShadow(color: K.jade2, spreadRadius: 3),
                if (on) const BoxShadow(color: Color(0xE63FC79A), blurRadius: 14, spreadRadius: 3),
                const BoxShadow(color: K.shadow50, offset: Offset(0, 3)),
              ],
            ),
            child: Stack(children: [
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
                  border: Border.all(color: on ? K.white : const Color(0xD9FFE7A0), width: 2)))),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: const [Color(0x00140804), Color(0x00140804), Color(0x59140804)],
                  stops: const [0, .7, 1])))),
              Positioned(left: 6.5, top: 3.5, child: Transform.rotate(angle: -20 * math.pi / 180, child: Container(width: 14, height: 8,
                  decoration: const BoxDecoration(color: Color(0x8CFFFFFF), borderRadius: BorderRadius.all(Radius.elliptical(7, 4)))))),
            ]),
          ),
          if (on) const Positioned(right: -6, top: -6, child: _Ok(20, 11)),
        ])),
      );
}
