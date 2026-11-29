// The Character sub-nav (14-UI-Tutorial §1.7, boards F30-F34): a rosewood ledge with six round
// medallions (Overview · Equipment · Techniques · Bag · Pets · Cosmetics). The current one glows jade
// with a turning dashed ring; Pets shows a padlock until NS 1. Exact `.nav` geometry: 100 px tall,
// fade to #1A0804, ledge at bottom 86, tabs 62 x 76 spread across 382 px at bottom 6; here 58 x 76 across
// 374 px, so the end labels clear the rounded phone corners and the tap areas keep 5 px apart.

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'bleed.dart';
import 'buttons.dart';
import 'glyph.dart';
import 'motion.dart';
import 'text.dart';
import 'tokens.dart';

class NavTab {
  final String label;
  final GlyphDef glyph;
  final bool locked;
  final String? semantics;
  final VoidCallback? onTap;
  const NavTab(this.label, this.glyph, {this.locked = false, this.semantics, this.onTap});
}

class CharacterNav extends StatelessWidget {
  final List<NavTab> tabs;
  final int active;
  const CharacterNav({super.key, required this.tabs, required this.active});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 390,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          // the fade reaches the phone's sides and foot (bleed.dart)
          const Positioned.fill(child: IgnorePointer(child: EdgeBand.bottom(outer: K.rose3, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0x001A0804), Color(0xD91A0804), K.rose3], stops: [0, .35, 1])))))),
          Positioned(left: 0, top: -2, child: IgnorePointer(child: KitImage(Art.ui('hub/ledge_divider'), width: 390, height: 16))),
          Positioned(left: 8, right: 8, top: 18, height: 76, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 0; i < tabs.length; i++) _tab(tabs[i], i == active),
          ])),
        ]),
      );

  Widget _tab(NavTab t, bool on) => Pressable(
        onTap: t.onTap,
        sink: on ? 0 : 2,
        semantics: t.semantics ?? t.label,
        child: SizedBox(
          width: 58,
          height: 76,
          child: Stack(clipBehavior: Clip.none, children: [
            if (on) ...[
              Positioned(left: -6, top: -10, child: IgnorePointer(child: RadialGlow(width: 70, height: 70,
                  colors: const [Color(0xBFA0FFD6), Color(0x403FC79A), Color(0x003FC79A)], stops: const [0, .6, 1]))),
              Positioned(left: 1, top: -3, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 10),
                  child: const DashedCircle(size: 56, width: 2.5, color: Color(0xE6C8FFE6)))))),
            ],
            Positioned(left: 5, top: 4, child: Stack(clipBehavior: Clip.none, children: [
              Medallion(size: 48, tone: on ? MedTone.jade : MedTone.dark, locked: t.locked, child: Glyph(t.glyph, size: 24)),
              if (t.locked) Positioned(right: -2, top: -4, child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20)),
            ])),
            Positioned(left: -12, right: -12, top: 56, child: St(t.label, size: 10, align: TextAlign.center,
                color: on ? K.tileCultivate : t.locked ? K.dim : K.cream)),
          ]),
        ),
      );
}
