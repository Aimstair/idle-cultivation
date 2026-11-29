// Buttons: `.btn` (primary jade, red, gold, dark, off) as carved tablets (kit/shapes.dart, the pill
// redesign of 2026-11-29) that sink when pressed,
// the round kit buttons (`btn_back`, `btn_close`, `btn_info`, `btn_plus`), `.rbtn` glyph buttons and
// `.med` medallions (dark / jade on / gold / locked).

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'motion.dart';
import 'shapes.dart';
import 'sound.dart';
import 'text.dart';
import 'tokens.dart';

enum BtnTone { primary, red, gold, dark, off }

/// The tablet fill of each button tone (jade confirm, red, gold buy, rosewood secondary, disabled).
ShapeTone btnShape(BtnTone t) => switch (t) {
      BtnTone.primary => ShapeTone.jade,
      BtnTone.red => ShapeTone.red,
      BtnTone.gold => ShapeTone.gold,
      BtnTone.dark => ShapeTone.rose,
      BtnTone.off => ShapeTone.off,
    };

/// Press feedback used by every kit button: the face moves down (UI-STYLE-SPEC "pressed = move down")
/// and gives a little (scale .97), easing in over 100 ms and settling back with a soft overshoot
/// (220 ms, ease-back). A quick tap still plays the whole press. Instant under Reduce Motion.
/// Every tap sounds (11-Audio §6): [sound] (default the soft wood tap) plays unless the callback asked
/// for a sound of its own; null keeps the tap silent.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double sink;
  final String? semantics;
  final String? sound;
  const Pressable({super.key, required this.child, this.onTap, this.sink = 2, this.semantics, this.sound = 'ui_tap'});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  bool _down = false;
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 220));
  late final _k = CurvedAnimation(parent: _c, curve: Curves.easeOut, reverseCurve: Curves.easeInBack);

  void _press() {
    _down = true;
    if (reduceMotion(context)) return setState(() => _c.value = 1);
    // let a quick tap finish its press before releasing
    _c.forward().whenCompleteOrCancel(() {
      if (!_down && mounted) _c.reverse();
    });
  }

  void _release() {
    _down = false;
    if (reduceMotion(context)) return setState(() => _c.value = 0);
    if (!_c.isAnimating) _c.reverse();
  }

  @override
  void dispose() {
    _k.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.semantics,
        enabled: widget.onTap != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onTap == null ? null : (_) => _press(),
          onTapCancel: _release,
          onTapUp: (_) => _release(),
          onTap: widget.onTap == null ? null : () => KitSound.tap(widget.onTap!, widget.sound),
          child: AnimatedBuilder(
            animation: _k,
            child: widget.child,
            builder: (c, child) {
              final k = _k.value; // dips just below 0 on the way back (ease-back)
              return Transform.translate(
                offset: Offset(0, widget.sink * k.clamp(0.0, 1.0)),
                child: Transform.scale(scale: 1 - .03 * k, child: child),
              );
            },
          ),
        ),
      );
}

/// `.btn` text button (min height 48), drawn as an A · carved tablet. The label is `.st` text; [child]
/// replaces it for icon + label rows. Without [width] it fills the width it is given (like the old plaque).
class KitButton extends StatelessWidget {
  final String? label;
  final Widget? child;
  final BtnTone tone;
  final VoidCallback? onTap;
  final double? width;
  final double height;
  final double fontSize;
  final String? semantics;
  final String? sound;
  const KitButton({super.key, this.label, this.child, this.tone = BtnTone.primary, this.onTap, this.width, this.height = 48,
      this.fontSize = 16, this.semantics, this.sound = 'ui_tap'});
  @override
  Widget build(BuildContext context) {
    final t = onTap == null ? BtnTone.off : tone;
    return Pressable(
      onTap: onTap,
      sink: 3,
      semantics: semantics ?? label,
      sound: sound,
      child: TabletBox(tone: btnShape(t), width: width, height: height, depth: btnDepth(height),
          padding: EdgeInsets.symmetric(horizontal: height < 40 ? 7 : 10),
          // the content shrinks to fit rather than overflow (longer translations, game/L10N.md)
          child: Center(child: FittedBox(fit: BoxFit.scaleDown,
              child: child ?? St(label ?? '', size: fontSize, color: t == BtnTone.off ? K.muted : K.white)))),
    );
  }
}

/// The press base under a tablet button of height [h] (2 px on small inline buttons, 3 on main ones).
double btnDepth(double h) => h < 36 ? 2 : 3;

enum RoundKind { back, close, info, plus }

/// The round kit buttons (44 x 44 back / close; 26 px plus on the Jade bar).
class RoundButton extends StatelessWidget {
  final RoundKind kind;
  final VoidCallback? onTap;
  final double size;
  final String semantics;
  const RoundButton(this.kind, {super.key, this.onTap, this.size = 44, required this.semantics});
  @override
  Widget build(BuildContext context) {
    final path = switch (kind) {
      RoundKind.back => Art.ui('kit/controls/btn_back'),
      RoundKind.close => Art.ui('kit/controls/btn_close'),
      RoundKind.info => Art.ui('kit/controls/btn_info'),
      RoundKind.plus => Art.ui('hub/btn_plus'),
    };
    // back and close sound like a panel closing; info and plus like a tap
    final sound = switch (kind) { RoundKind.back => 'ui_back', RoundKind.close => 'ui_close', _ => 'ui_tap' };
    return Pressable(onTap: onTap, semantics: semantics, sound: sound, child: KitImage(path, width: size, height: size));
  }
}

enum MedTone { dark, jade, gold }

/// `.rbtn` / `.med`: a round rosewood medallion with an inner gold ring; jade when on, gold for
/// highlights, desaturated when locked. [child] is the glyph or icon.
class Medallion extends StatelessWidget {
  final double size;
  final MedTone tone;
  final bool locked;
  final Widget? child;
  const Medallion({super.key, this.size = 48, this.tone = MedTone.dark, this.locked = false, this.child});
  @override
  Widget build(BuildContext context) {
    final grad = switch (tone) { MedTone.dark => KGrad.medDark, MedTone.jade => KGrad.medJade, MedTone.gold => KGrad.medGold };
    Widget w = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: grad,
        border: Border.all(color: K.rose, width: 2.5),
        boxShadow: [
          const BoxShadow(color: K.shadow, offset: Offset(0, 3)),
          if (tone == MedTone.jade) const BoxShadow(color: Color(0xE63FC79A), blurRadius: 14),
          if (tone == MedTone.gold) const BoxShadow(color: Color(0xE6FFD45A), blurRadius: 14),
        ],
      ),
      child: Stack(fit: StackFit.expand, children: [
        // inset 0 0 0 2px rgba(255,231,160,.8) (the ring hugs the rim, so the stack fills the disc)
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle,
            border: Border.all(color: tone == MedTone.dark ? const Color(0xCCFFE7A0) : const Color(0xE6FFF6D6), width: 2)))),
        if (child != null) Center(child: child),
      ]),
    );
    if (locked) w = ColorFiltered(colorFilter: grayBright(.7, .75), child: w);
    return w;
  }
}
