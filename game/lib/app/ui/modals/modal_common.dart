// Shared pieces of the modal boards: the dim over the screen underneath, the round close / back
// buttons at their board positions, the big lacquer action plaque (`.btn.red` + brush glyph), and
// the small style helpers for ink-on-parchment copy.

import 'package:flutter/widgets.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart';
import 'modal_queue.dart';

/// The dimmed screen under a modal (`rgba(16,6,8,.72)` on F03/F04, other tints per board). Taps on
/// it are swallowed (cards close with their own buttons).
class ModalDim extends StatelessWidget {
  final Color color;
  const ModalDim(this.color, {super.key});
  @override
  Widget build(BuildContext context) => Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {},
      child: Bleed(child: ColoredBox(color: color)))); // the dim covers the whole phone (kit/bleed.dart)
}

/// The round close (×) at a board position.
Widget closeAt(double left, double top, VoidCallback onTap, String label) =>
    Positioned(left: left, top: top, child: RoundButton(RoundKind.close, onTap: onTap, semantics: label));

/// The round back arrow at (10, 12) (F21 header; board (8, 10), nudged in for rounded phone corners).
Widget backAt(VoidCallback onTap, String label) => Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: onTap, semantics: label));

/// Closes [e] (the queue plays the close sound), then rebuilds.
void closeModal(GameController g, ModalEntry e) {
  g.modals.close(e);
  g.act((_) {});
}

/// Ink copy on parchment (`.ink`, Nunito 700).
TextStyle inkStyle(double size, {Color color = K.ink, FontWeight weight = FontWeight.w700, double height = 1.25}) =>
    nunito(size, color: color, weight: weight, height: height);

/// The `.btn.red` / `.btn.off` action plaque with a brush glyph and an `.st` label (F03 Attempt, F05
/// Temper, F08 Try again, F21 Face the Heavens). [extra] follows the label (a chip or a sub line).
class ActionPlaque extends StatelessWidget {
  final double width, height;
  final String glyph;
  final double glyphSize, labelSize;
  final Widget label;
  final Widget? extra;
  final bool off;
  final double glyphGap;
  final VoidCallback? onTap;
  final String semantics;
  final bool glow;
  const ActionPlaque({super.key, required this.width, required this.height, required this.glyph, this.glyphSize = 28, this.labelSize = 19,
      required this.label, this.extra, this.off = false, this.glyphGap = 4, this.onTap, required this.semantics, this.glow = true});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: Stack(clipBehavior: Clip.none, children: [
          if (glow && !off)
            Positioned(left: 10, right: 10, top: 10, bottom: 6, child: IgnorePointer(child: Looping(builder: (c, t) => Opacity(
                  // @keyframes glowpulse: .35 -> .85
                  opacity: .35 + .5 * Kf.wave(t, 2.2),
                  child: const BlurGlow(color: Color(0xE6FF7850), blur: 14),
                )))),
          Positioned.fill(child: Pressable(
            onTap: onTap,
            sink: 3,
            semantics: semantics,
            child: TabletBox(tone: off ? ShapeTone.off : ShapeTone.red, width: width, height: height, depth: btnDepth(height),
                padding: const EdgeInsets.symmetric(horizontal: 8), child: Center(child: FitRow(alignment: Alignment.center, children: [
              Opacity(opacity: off ? .85 : 1, child: Text(glyph, style: brush(glyphSize, color: off ? const Color(0xFFE9E2F0) : K.goldEdge)
                  .copyWith(shadows: [const Shadow(blurRadius: 2, color: K.rose), Shadow(offset: const Offset(0, 2), color: off ? K.rose : K.lacInk)]))),
              SizedBox(width: glyphGap + 6),
              label,
              ?extra,
            ]))),
          )),
        ]),
      );
}

/// `.chip.st.thin` as used inside buttons ("~14 min", "+231K Qi", "HP 91% · Blood 2/3").
Widget btnChip(String text, Color color, {double size = 11}) => KitChip(text, color: color, size: size, thin: true);
