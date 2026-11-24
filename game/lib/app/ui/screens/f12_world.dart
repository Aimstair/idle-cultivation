// F12 World map · Mortal Plane (design/screens/F12_World.dc.html): the plane as a tall scroll climbed
// upward. Region medallions (realm seals) on the painted trail with name plates, a check once
// cleared, the pin and halo on your region, the next region locked ("Reach Nascent Soul"), the rest
// hidden in clouds. Plane tabs (Mortal Plane / Immortal, locked) and the 天路 seal in the header.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../vm/hero_look.dart';
import '../vm/map_vm.dart';

class F12World extends StatefulWidget {
  final GameController g;
  const F12World(this.g, {super.key});
  @override
  State<F12World> createState() => _F12WorldState();
}

class _F12WorldState extends State<F12World> {
  late final MapVm vm = MapVm(widget.g);
  late final ScrollController _scroll = ScrollController(
      initialScrollOffset: (worldRegions[vm.curRegion].at.dy - 400).clamp(0.0, 1688 - 844.0));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final g = widget.g;
    final cur = vm.curRegion;
    // the next region past the open ones is shown locked; clouds hide the rest above it. The board draws
    // the fog for region 4 (y 910) as the next one; it moves up with the next region.
    final shown = worldShownMax(vm.regionUnlocked);
    final fy = worldRegions[shown].at.dy - 910;
    final hidden = worldRegionCount - (shown + 1);
    return SizedBox(
      width: 390,
      height: 844,
      child: Stack(clipBehavior: Clip.none, children: [
          // full bleed (kit/bleed.dart): the map scrolls under the whole phone, its edges mirrored past the art
          const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
          Positioned.fill(child: BleedMapScroll(
            controller: _scroll,
            height: 1688,
            art: Art.bg('maps/world_mortal_plane'),
            artHeight: 1688,
            child: SizedBox(width: 390, height: 1688, child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: KitImage(Art.bg('maps/world_mortal_plane'), width: 390, height: 1688)),
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: MapTrail([
                for (var i = 0; i <= shown; i++) (worldTrail[i], vm.regionUnlocked(i) ? TrailTone.gold : TrailTone.dim),
              ], width: 3.5)))),
              // clouds over the regions beyond the next one
              if (hidden > 0)
                Positioned(left: 0, right: 0, top: fy, height: 1688, child: const FogLayer([
                  FogSpec(-50, 690, 220, 128, .95), FogSpec(120, 674, 240, 140, .95, reverse: true), FogSpec(240, 702, 220, 128, .95),
                  FogSpec(-30, 764, 200, 116, .92, reverse: true), FogSpec(150, 772, 210, 122, .92), FogSpec(270, 790, 190, 110, .9, reverse: true),
                  FogSpec(40, 820, 170, 100, .55), FogSpec(250, 840, 160, 94, .5, reverse: true), FogSpec(-40, 920, 150, 88, .4),
                  FogSpec(290, 930, 150, 88, .38, reverse: true),
                ])),
              if (hidden > 0)
                Positioned(left: 0, right: 0, top: 822 + fy, child: Center(child: _chipDim(t.mpMoreRegions('$hidden')))),
              for (var r = shown; r >= 0; r--) ..._region(context, t, g, r, cur),
            ])),
          )),
          // header
          const Positioned(left: 0, right: 0, top: 0, height: 120, child: IgnorePointer(child: EdgeBand.top(outer: Color(0x990E0814), child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x990E0814), Color(0x000E0814)])))))),
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => _back(context), semantics: t.mpBack)),
          Positioned(left: 86, top: 12, width: 218, height: 46, child: Semantics(label: t.mpPlane, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, bottom: 0, height: 7, child: Container(decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose]),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: K.rose, width: 1.5),
            ))),
            Positioned(left: 0, top: 0, width: 112, height: 40, child: FrameBox(Frame.tabOn, padding: const EdgeInsets.only(bottom: 9),
                child: Center(child: St(t.mpMortalPlane, size: 13)))),
            Positioned(left: 112, top: 0, width: 106, height: 40, child: Pressable(onTap: () => g.audio.sfx('ui_error'), semantics: t.mpImmortalLocked,
                child: FrameBox(Frame.tab, width: 106, height: 40, padding: const EdgeInsets.only(bottom: 9), child: Center(child: St(t.mpImmortal, size: 13, color: K.dim))))),
          ]))),
          const Positioned(right: 12, top: 12, child: Seal('天路', size: 42, fontSize: 16)),
          const Positioned(left: 0, right: 0, bottom: 0, height: 40, child: IgnorePointer(child: EdgeBand.bottom(outer: Color(0x731A0804), child: DecoratedBox(decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0x731A0804)])))))),
        ]),
    );
  }

  void _back(BuildContext context) {
    widget.g.audio.sfx('ui_tap');
    context.canPop() ? context.pop() : context.go('/');
  }

  Widget _chipDim(String text) => Container(
        padding: const EdgeInsets.fromLTRB(10, 2.5, 10, 2.5),
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.dim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: St.thin(text, size: 11, color: K.muted),
      );

  List<Widget> _region(BuildContext context, L10n t, GameController g, int r, int cur) {
    final w = worldRegions[r];
    final inCore = r < regions.length;
    final unlocked = inCore && vm.regionUnlocked(r);
    final cleared = inCore && vm.regionCleared(r);
    final here = r == cur;
    final left = w.at.dx >= 195; // the plate sits on the open side
    final size = here ? 64.0 : 56.0;
    final label = here
        ? t.mpRegionHere(w.label, realmName(t, w.band))
        : cleared
            ? t.mpRegionCleared(w.label, realmName(t, w.band))
            : unlocked
                ? t.mpRegionOpen(w.label, realmName(t, w.band))
                : t.mpRegionLocked(w.label, realmName(t, w.band), t.mpReach(realmName(t, w.band)));
    final x = w.at.dx, y = w.at.dy;
    // a plate on the left keeps 12 px from the screen edge (rounded phone corners): it narrows instead
    // of sliding under the medallion, and its name scales down to fit
    final gap = here ? 24.0 : (r == 3 ? 24.0 : 20.0);
    final bannerLeft = left ? math.max(12.0, x - w.bannerW - gap) : x + gap;
    final bannerW = left ? x - gap - bannerLeft : w.bannerW;
    return [
      if (here) ...[
        Positioned(left: x + (-55), top: y + (-55), child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 110, height: 110, colors: [Color(0xD9FFE7A0), Color(0x59FFD45A), Color(0x00FFD45A)], stops: [0, .55, 1]))))),
        Positioned(left: x + (-42), top: y + (-42), child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.rotate(angle: Kf.spin(tm, 12),
            child: const DashedCircle(size: 84, width: 2.5, color: Color(0xF2FFE7A0)))))),
      ],
      // the plate and its status chip (board offsets from the medallion centre)
      Positioned(
        left: bannerLeft,
        top: y + (here ? -22 : (r == 3 ? -24 : -14)),
        child: RegionBanner(width: bannerW, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: FittedBox(
            fit: BoxFit.scaleDown, child: St(here ? w.label : '${w.label} · ${w.bandLabel}', size: here ? 12.5 : 11.5, color: unlocked ? K.white : K.muted)))),
      ),
      if (here)
        Positioned(left: x + (left ? -170 : 40), top: y + (14), child: MapSub(gradient: MapSub.red, border: K.rose,
            children: [St.thin(t.mpYouAreHere(w.bandLabel), size: 10.5, color: K.hpText)])),
      if (!unlocked)
        Positioned(left: x + (left ? -170 : 40), top: y + (8), child: MapSub(children: [
          const PictIcon(Pict.lock, size: 10, color: K.goldEdge),
          St.thin(t.mpReach(realmName(t, w.band)), size: 10.5),
        ])),
      // medallion
      Positioned(left: x + (-size / 2), top: y + (-size / 2), child: Pressable(
        onTap: () {
          if (unlocked) {
            g.audio.sfx('ui_tap');
            context.push('/map/region/${w.n}');
          } else {
            g.audio.sfx('ui_error');
          }
        },
        semantics: label,
        child: _Medallion(w, size: size, locked: !unlocked, cleared: cleared && !here),
      )),
      if (here) Positioned(left: x + (-20), top: y + (-86), child: PlayerPin(portrait: heroLook(g.sim, 'portrait').path)),
    ];
  }

  /// "Golden Core" for the band "GC"; "Meridian Opening to Qi Sea" for "MO–QS".
  static String realmName(L10n t, String band) {
    String one(String id) => realmNameOf(Balance.realmIds.indexOf(id));
    final parts = band.split('–');
    return parts.length == 2 ? t.mpRealmRange(one(parts[0]), one(parts[1])) : one(band);
  }
}

class _Medallion extends StatelessWidget {
  final WorldRegion w;
  final double size;
  final bool locked, cleared;
  const _Medallion(this.w, {required this.size, required this.locked, required this.cleared});
  @override
  Widget build(BuildContext context) {
    final seal = size == 64 ? 48.0 : 42.0;
    return SizedBox(width: size, height: size, child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
      Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: locked
              ? const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF5A5A62), Color(0xFF2E2E36), Color(0xFF141418)], stops: [0, .55, 1])
              : const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF8A4A26), Color(0xFF4A2010), K.rose3], stops: [0, .55, 1]),
          border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 4)), BoxShadow(color: Color(0x591A0804), spreadRadius: 4)],
        ),
        foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: locked ? const Color(0xFF8A8A94) : const Color(0xFFD6A443), width: 2)),
      ),
      KitImage(Art.ui(w.sealArt), width: seal, height: seal, filter: locked ? grayBright(1, .75) : null, dropShadow: const Offset(0, 1), dropColor: K.shadow50),
      Padding(padding: const EdgeInsets.only(top: 3), child: Text(stack2(w.seal), textAlign: TextAlign.center,
          style: brush(size == 64 ? 16 : 14, color: locked ? const Color(0xFFD8D8E0) : const Color(0xFFFFF0B0), height: .92).copyWith(
              shadows: locked ? const [Shadow(color: Color(0xFF2A2A30), offset: Offset(0, 1))] : const [Shadow(color: Color(0xFF7A1008), offset: Offset(0, 1)), Shadow(color: Color(0xFF7A1008), blurRadius: 2)]))),
      if (cleared)
        Positioned(right: -6, bottom: -4, child: Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.medJade, border: Border.all(color: K.rose, width: 2),
              boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))]),
          child: const PictIcon(Pict.check, size: 12, color: K.white),
        )),
      if (locked) Positioned(right: -10, bottom: -8, child: KitImage(Art.ui('kit/map/lock_badge'), width: 26, height: 26)),
    ]));
  }
}
