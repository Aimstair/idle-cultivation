// Parts of the Character boards (F30-F34, F53): the item slot with every tag the bag and paper doll
// use (`.slot` / `.bs` / `.tile`: +N, E, NEW, lock, selection glow), the 24 px roll bar (`.sb`), the
// range bar with its marker (`.rng`), the custom-height `.mini` tag, `.newtag`, text tabs drawn
// `.st.thin` at full opacity, a `.btn` with custom side borders, and outlined text with any outline
// colour (the gold buttons' #4A2A08).

import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'chips.dart';
import 'ambient.dart';
import 'motion.dart';
import 'slots.dart';
import 'text.dart';
import 'tokens.dart';

/// Outline colour of the text on gold buttons (`.btn.gold .st`).
const goldInk = Color(0xFF4A2A08);

List<Shadow> outlineShadows(Color c, {bool thin = false}) => thin
    ? [
        Shadow(offset: const Offset(1, 0), color: c), Shadow(offset: const Offset(-1, 0), color: c),
        Shadow(offset: const Offset(0, 1), color: c), Shadow(offset: const Offset(0, -1), color: c),
        Shadow(offset: const Offset(0, 2), color: c),
      ]
    : [
        Shadow(offset: const Offset(1.6, 0), color: c), Shadow(offset: const Offset(-1.6, 0), color: c),
        Shadow(offset: const Offset(0, 1.6), color: c), Shadow(offset: const Offset(0, -1.6), color: c),
        Shadow(offset: const Offset(1.2, 1.2), color: c), Shadow(offset: const Offset(-1.2, 1.2), color: c),
        Shadow(offset: const Offset(1.2, -1.2), color: c), Shadow(offset: const Offset(-1.2, -1.2), color: c),
        Shadow(offset: const Offset(0, 3), color: c),
      ];

/// `.st` with another outline colour (gold buttons: #4A2A08).
class StInk extends StatelessWidget {
  final String text;
  final double size;
  final Color color, ink;
  final bool thin;
  const StInk(this.text, {super.key, this.size = 14, this.color = K.white, this.ink = goldInk, this.thin = false});
  @override
  Widget build(BuildContext context) => Text(text, maxLines: 1, softWrap: false,
      style: baloo(size, color: color).copyWith(shadows: outlineShadows(ink, thin: thin)));
}

enum RollTone { gold, jade, violet, cyan }

List<Color> _rollFill(RollTone t) => switch (t) {
      RollTone.gold => const [K.roseRim, K.gold2],
      RollTone.jade => const [K.jade3, K.jadeBar1],
      RollTone.violet => const [K.vio3, K.vio1],
      RollTone.cyan => const [K.qi3, K.qi1],
    };

/// `.sb`: 24 x 7 roll bar (where an accessory stat landed in its range).
class RollBar extends StatelessWidget {
  final double value;
  final RollTone tone;
  final double width;
  const RollBar(this.value, {super.key, this.tone = RollTone.gold, this.width = 24});
  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 7,
        decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(4), border: Border.all(color: K.roseRim, width: 1)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: value.clamp(0.0, 1.0), heightFactor: 1,
              child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: _rollFill(tone)))))),
        ),
      );
}

/// `.rng`: 8 px range bar with a white marker where the roll landed (F32).
class RangeBar extends StatelessWidget {
  final double value;
  final RollTone tone;
  const RangeBar(this.value, {super.key, this.tone = RollTone.gold});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        final v = value.clamp(0.0, 1.0), w = box.maxWidth;
        return SizedBox(
          height: 13,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, top: 2.5, height: 8, child: Container(
              decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(4), border: Border.all(color: K.roseRim, width: 1.5)),
              child: ClipRRect(borderRadius: BorderRadius.circular(3), child: Align(alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(widthFactor: v, heightFactor: 1,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: _rollFill(tone))))))),
            )),
            Positioned(left: w * v - 2, top: -1.5, width: 4, height: 13, child: Container(decoration: BoxDecoration(
                color: K.white, borderRadius: BorderRadius.circular(2), boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]))),
          ]),
        );
      });
}

/// `.mini` with the boards' per-use height, padding, colours and an optional leading icon.
class Tag extends StatelessWidget {
  final String? text;
  final Widget? icon, trailing;
  final Color border, color;
  final double height, fontSize, gap;
  final EdgeInsets padding;
  final bool outlined;
  const Tag({super.key, this.text, this.icon, this.trailing, this.border = K.roseRim, this.color = K.tan, this.height = 19,
      this.fontSize = 10, this.gap = 3, this.padding = const EdgeInsets.fromLTRB(6, 1, 6, 0), this.outlined = false});
  const Tag.jade(this.text, {super.key, this.icon, this.trailing, this.height = 19, this.fontSize = 10, this.gap = 3,
      this.padding = const EdgeInsets.fromLTRB(6, 1, 6, 0), this.outlined = false})
      : border = K.jade2, color = K.tileCultivateChip;
  const Tag.gold(this.text, {super.key, this.icon, this.trailing, this.height = 19, this.fontSize = 10, this.gap = 3,
      this.padding = const EdgeInsets.fromLTRB(6, 1, 6, 0), this.outlined = false})
      : border = K.goldEdge, color = K.goldEdge;
  const Tag.red(this.text, {super.key, this.icon, this.trailing, this.height = 19, this.fontSize = 10, this.gap = 3,
      this.padding = const EdgeInsets.fromLTRB(6, 1, 6, 0), this.outlined = false})
      : border = const Color(0xFFE0533D), color = K.hpText;
  const Tag.violet(this.text, {super.key, this.icon, this.trailing, this.height = 19, this.fontSize = 10, this.gap = 3,
      this.padding = const EdgeInsets.fromLTRB(6, 1, 6, 0), this.outlined = false})
      : border = K.vio2, color = K.vioText;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(color: const Color(0xBF1A0804), borderRadius: BorderRadius.circular(7), border: Border.all(color: border, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ?icon,
          if (icon != null && text != null) SizedBox(width: gap),
          if (text != null)
            outlined
                ? St.thin(text!, size: fontSize, color: color)
                : Text(text!, maxLines: 1, softWrap: false, style: baloo(fontSize, color: color, height: 1.5)),
          if (trailing != null) ...[SizedBox(width: gap), trailing!],
        ]),
      );
}

/// `.newtag`: the kit's NEW flag with the label in its left part.
class NewTag extends StatelessWidget {
  final double width, height;
  final String label;
  const NewTag(this.label, {super.key, this.width = 38, this.height = 17});
  @override
  Widget build(BuildContext context) => SizedBox(width: width, height: height, child: Stack(children: [
        Positioned.fill(child: KitImage(Art.ui('kit/rewards/tag_new'))),
        Positioned(left: 0, right: 6, top: 0, bottom: 1, child: Center(child: St.thin(label, size: 9))),
      ]));
}

/// Where a slot's lock badge sits: the bag draws it top-left, the library top-right.
enum LockAt { topLeft, topRight }

/// `.slot` / `.bs` / `.tile`: kit rarity frame, item icon, and the boards' tags.
class GearSlot extends StatelessWidget {
  final double size;
  final SlotRarity rarity;
  final String? icon; // path under ui/ (items/...)
  final double iconInset; // fraction of the size (17% on every board)
  final String? chip; // "+6" / "Lv 5" (bottom-right)
  final double chipFont;
  final bool equipped, isNew, locked, selected, dimIcon;
  final String equippedLabel, newLabel;
  final LockAt lockAt;
  /// Library tiles (`.tile .lkb`): the badge sits at left 11, top -5 (the board's cascade).
  final double? lockLeft;
  final double lockSize;
  final Widget? overlay;
  /// A slow glint across the well for Spirit tier and up and for NEW items (Bag, Equipment).
  final bool shine;
  /// Offsets this slot's glint in its cycle (the item's uid), so a grid never glints in step.
  final int shineSeed;
  const GearSlot({super.key, this.size = 58, this.rarity = SlotRarity.mortal, this.icon, this.iconInset = .17, this.chip,
      this.chipFont = 10.5, this.equipped = false, this.isNew = false, this.locked = false, this.selected = false, this.dimIcon = false,
      this.equippedLabel = 'E', this.newLabel = 'NEW', this.lockAt = LockAt.topLeft, this.lockSize = 20, this.lockLeft, this.overlay,
      this.shine = false, this.shineSeed = 0});

  @override
  Widget build(BuildContext context) {
    final inset = size * iconInset, inner = size - 2 * inset;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        if (selected)
          // `.bs.sel::before`: a 2.5 px jade ring at inset -4 plus a 14 px glow, drawn as rings only so the
          // slot's dark well stays untinted
          Positioned(left: -6.5, top: -6.5, right: -6.5, bottom: -6.5, child: IgnorePointer(child: Looping(builder: (c, t) => Opacity(
              opacity: Kf.pulse(t),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
                    child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(14.5),
                        border: Border.all(color: const Color(0xF23FC79A), width: 5))))),
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(14.5),
                    border: Border.all(color: K.jadeBar1, width: 2.5)))),
              ]))))),
        Positioned.fill(child: KitImage(rarityFrame(icon == null ? SlotRarity.empty : rarity))),
        if (icon != null)
          Positioned(left: inset, top: inset, width: inner, height: inner,
              child: KitImage(Art.ui(icon!), filter: dimIcon ? grayBright(1, .45) : null)),
        // the glint runs inside the frame's well (8..64 of the 72-unit frame)
        if (shine && icon != null && rarity != SlotRarity.empty && (isNew || rarity.index >= SlotRarity.spirit.index))
          Positioned.fill(left: size * .11, top: size * .11, right: size * .11, bottom: size * .11,
              child: SlotGlint(radius: size * .12, seed: shineSeed * 31 + (icon.hashCode & 0xFFFF))),
        ?overlay,
        if (chip != null)
          Positioned(right: -4, bottom: -4, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(color: K.rose, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5)),
            child: Text(chip!, style: baloo(chipFont, color: K.cream, height: (chipFont + 4.5) / chipFont)),
          )),
        if (equipped)
          Positioned(left: -4, top: -4, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jadeBar1, K.jadeBar2]),
                borderRadius: BorderRadius.circular(8), border: Border.all(color: K.rose, width: 1.5)),
            child: Text(equippedLabel, style: baloo(size >= 60 ? 10 : 9.5, color: const Color(0xFF0E3A2C), height: 14 / 9.5)),
          )),
        if (locked)
          Positioned(left: lockLeft ?? (lockAt == LockAt.topLeft ? -5 : null), right: lockLeft == null && lockAt == LockAt.topRight ? -5 : null, top: -5,
              // library tiles: the board's `.tile.lk>img+img` filter greys the badge with the icon
              child: KitImage(Art.ui('kit/map/lock_badge'), width: lockSize, height: lockSize,
                  filter: dimIcon && lockLeft != null ? grayBright(1, .45) : null)),
        if (isNew) Positioned(right: -7, top: -8, child: NewTag(newLabel, width: 36, height: 16)),
      ]),
    );
  }
}

class TextTab {
  final String label;
  final String? badge;
  final double fontSize;
  const TextTab(this.label, {this.badge, this.fontSize = 13});
}

/// `.tab` / `.tab.on` row with `.st.thin` labels at full opacity (F33, F34).
class TextTabs extends StatelessWidget {
  final List<TextTab> tabs;
  final int selected;
  final ValueChanged<int>? onSelect;
  final double width, gap;
  const TextTabs({super.key, required this.tabs, required this.selected, this.onSelect, this.width = 86, this.gap = 3});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Pressable(
            onTap: onSelect == null ? null : () => onSelect!(i),
            sink: 0,
            semantics: tabs[i].label,
            child: Stack(clipBehavior: Clip.none, children: [
              FrameBox(i == selected ? Frame.tabOn : Frame.tab, width: width, height: 40, padding: const EdgeInsets.only(bottom: 9),
                  child: Center(child: Transform.translate(offset: const Offset(0, 3),
                      child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(tabs[i].label, size: tabs[i].fontSize))))),
              if (tabs[i].badge != null) Positioned(right: -4, top: -10, child: KitBadge(tabs[i].badge!)),
            ]),
          ),
        ],
      ]);
}

/// `.btn` with its own side borders (F34 uses 12 px sides) and any content.
class BtnBox extends StatelessWidget {
  final BtnTone tone;
  final Widget child;
  final double? width;
  final double height, side;
  final VoidCallback? onTap;
  final String? semantics;
  const BtnBox({super.key, this.tone = BtnTone.primary, required this.child, this.width, this.height = 48, this.side = 16, this.onTap,
      this.semantics});
  @override
  Widget build(BuildContext context) {
    final f = switch (onTap == null && tone != BtnTone.off ? BtnTone.off : tone) {
      BtnTone.primary => Frame.btn,
      BtnTone.red => Frame.btnRed,
      BtnTone.gold => Frame.btnGold,
      BtnTone.dark => Frame.btnDark,
      BtnTone.off => Frame.btnOff,
    };
    final v = height < 40 ? 11.0 : 14.0;
    return Pressable(
      onTap: onTap,
      sink: 4,
      semantics: semantics,
      // CSS centres the content across the whole button (it may run into the side borders): lay it over
      // the full plaque with a 6 px margin instead of inside the 9-slice border.
      child: SizedBox(width: width, height: height, child: Stack(children: [
        Positioned.fill(child: NineSlice(asset: f.path, slice: f.slice, border: EdgeInsets.symmetric(vertical: v, horizontal: side))),
        Positioned.fill(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6),
            child: onBtnFace(Center(child: FittedBox(fit: BoxFit.scaleDown, child: child)), v))),
      ])),
    );
  }
}

/// A row of children with [gap] between them, centred (the boards' `display:flex; gap`).
Widget gapRow(List<Widget> children, {double gap = 4, MainAxisAlignment align = MainAxisAlignment.center,
        CrossAxisAlignment cross = CrossAxisAlignment.center}) =>
    Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: align, crossAxisAlignment: cross, children: [
      for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
    ]);
