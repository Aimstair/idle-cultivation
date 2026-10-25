// Panels and frames: `.win`, `.card` / `.card.sel`, `.parch`, `.banner`, `.ribbon`, `.toast`, the
// section rule (`.sec`: small caps label + a fading gold line), the modal scroll (dimmed screen,
// centred frame, round close button), and the secondary-screen backdrop (painted place + dim + band).

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'sound.dart';
import 'text.dart';
import 'tokens.dart';

/// `.win` big framed window.
class KitWindow extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double? width, height;
  const KitWindow({super.key, required this.child, this.padding = EdgeInsets.zero, this.width, this.height});
  @override
  Widget build(BuildContext context) => FrameBox(Frame.win, padding: padding, width: width, height: height, child: child);
}

/// `.card` (or `.card.sel` when [selected]) list row / tile.
class KitCard extends StatelessWidget {
  final Widget child;
  final bool selected;
  final EdgeInsets padding;
  final double? width, height;
  const KitCard({super.key, required this.child, this.selected = false, this.padding = EdgeInsets.zero, this.width, this.height});
  @override
  Widget build(BuildContext context) =>
      FrameBox(selected ? Frame.cardSel : Frame.card, padding: padding, width: width, height: height, child: child);
}

/// `.parch` formal document (ink text).
class KitParchment extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double? width, height;
  const KitParchment({super.key, required this.child, this.padding = EdgeInsets.zero, this.width, this.height});
  @override
  Widget build(BuildContext context) => FrameBox(Frame.parch, padding: padding, width: width, height: height,
      child: DefaultTextStyle.merge(style: const TextStyle(color: K.ink), child: child));
}

/// `.banner` (44 px header banner) with a centred `.st` title.
class KitBanner extends StatelessWidget {
  final String text;
  final double? width;
  final double fontSize;
  const KitBanner(this.text, {super.key, this.width, this.fontSize = 16});
  @override
  Widget build(BuildContext context) => FrameBox(Frame.banner, width: width, height: 44, child: Center(child: St(text, size: fontSize)));
}

/// `.ribbon` (50 px reward ribbon) with a centred `.st` title.
class KitRibbon extends StatelessWidget {
  final String text;
  final double? width;
  final double fontSize;
  const KitRibbon(this.text, {super.key, this.width, this.fontSize = 17});
  @override
  Widget build(BuildContext context) => FrameBox(Frame.ribbon, width: width, height: 50, child: Center(child: St(text, size: fontSize)));
}

/// `.toast` frame (F71) with an optional leading icon.
class KitToast extends StatelessWidget {
  final String text;
  final Widget? icon;
  final double? width;
  const KitToast(this.text, {super.key, this.icon, this.width});
  @override
  Widget build(BuildContext context) => FrameBox(Frame.toast, width: width,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[icon!, const SizedBox(width: 6)],
        Flexible(child: Text(text, textAlign: TextAlign.center, style: nunito(12.5, weight: FontWeight.w800, height: 1.2))),
      ]));
}

/// `.sec` section rule: small caps label, optional hint, and a gold line fading to the right.
class SectionRule extends StatelessWidget {
  final String label;
  final String? hint;
  const SectionRule(this.label, {super.key, this.hint});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 16,
        child: Row(children: [
          Lbl(label),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 2, decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [K.goldRim, Color(0x00E8B657)]),
            boxShadow: [BoxShadow(color: Color(0x992A1008), offset: Offset(0, 1))],
          ))),
          if (hint != null) ...[const SizedBox(width: 8), Text(hint!, maxLines: 1, style: nunito(9.5, color: K.tanDim2, weight: FontWeight.w800, height: 1))],
        ]),
      );
}

/// The painted backdrop of a secondary screen (SCREENS-BRIEF §3.3): a ground / map image full-bleed,
/// a dimming layer, and a darker band behind the header.
class ScreenBackdrop extends StatelessWidget {
  final String image;
  final double dim;
  final double bandHeight;
  const ScreenBackdrop(this.image, {super.key, this.dim = .6, this.bandHeight = 92});
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: KitImage(image, fit: BoxFit.cover, alignment: Alignment.topCenter)),
        Positioned.fill(child: ColoredBox(color: Color.fromRGBO(30, 16, 22, dim))),
        Positioned(left: 0, right: 0, top: 0, height: bandHeight, child: const DecoratedBox(decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE0100608), Color(0x00100608)])))),
      ]);
}

/// Modal scroll: the screen behind stays visible under `rgba(16,6,8,.7)`, a centred `.win` frame
/// with a round close button at its top-right corner.
class ModalScroll extends StatelessWidget {
  final Widget child;
  final VoidCallback? onClose;
  final double width;
  final EdgeInsets padding;
  final String closeLabel;
  const ModalScroll({super.key, required this.child, this.onClose, this.width = 350, this.padding = const EdgeInsets.all(4), this.closeLabel = 'Close'});
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: GestureDetector(onTap: onClose == null ? null : () => KitSound.tap(onClose!, 'ui_close'),
            child: const ColoredBox(color: K.modalDim))),
        Center(
          child: Stack(clipBehavior: Clip.none, children: [
            KitWindow(width: width, padding: padding, child: child),
            if (onClose != null)
              Positioned(right: -6, top: -6, child: RoundButton(RoundKind.close, onTap: onClose, semantics: closeLabel)),
          ]),
        ),
      ]);
}
