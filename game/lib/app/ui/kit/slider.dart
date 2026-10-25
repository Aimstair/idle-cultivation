// The kit slider (F11 Combat settings, F67 Settings): `slider_track` 9-slice (16 px tall, 8 px border),
// a coloured fill 6 px tall inside the trough, and the gold `slider_knob` (28 px). Tap or drag to set;
// values snap to [step].

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'sound.dart';
import 'tokens.dart';

enum SliderTone { hp, hp2, qi, pill }

class KitSlider extends StatelessWidget {
  final double value; // 0..1
  /// The fill starts here (the resume slider's fill begins at the retreat point: `.hp2`).
  final double fillFrom;
  final SliderTone tone;
  final double step, min, max;
  final ValueChanged<double>? onChanged;
  final String semantics;
  const KitSlider({super.key, required this.value, this.fillFrom = 0, this.tone = SliderTone.hp, this.step = 0.05, this.min = 0,
      this.max = 1, this.onChanged, this.semantics = ''});

  static const _fills = {
    SliderTone.hp: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.hp1, K.hp2, K.hp3], stops: [0, .55, 1]),
    SliderTone.hp2: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFC2B4), Color(0xFFD8604A), Color(0xFF8E2A1A)], stops: [0, .55, 1]),
    SliderTone.qi: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.qi1, K.qi2, K.qi3], stops: [0, .55, 1]),
    SliderTone.pill: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.goldEdge, K.goldDeep]),
  };
  static const _glow = {
    SliderTone.hp: Color(0xB3F0503A), SliderTone.qi: Color(0xB35FD3E0), SliderTone.pill: Color(0xB3E8A030),
  };

  void _set(double dx, double cw) {
    if (onChanged == null) return;
    var v = ((dx - 8) / cw).clamp(0.0, 1.0);
    v = (v / step).round() * step;
    final next = v.clamp(min, max);
    if ((next - value).abs() > 1e-9) KitSound.play?.call('ui_tick'); // a soft wood tick per step
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        slider: true,
        label: semantics,
        value: '${(value * 100).round()}%',
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          final cw = w - 16; // content box of the 9-slice
          final v = value.clamp(0.0, 1.0);
          final f0 = fillFrom.clamp(0.0, 1.0);
          // CSS: .hp width calc(v + 2px) from left -4; .hp2 from calc(f0 - 4px) to the knob
          final fl = tone == SliderTone.hp2 ? 8 + f0 * cw - 4 : 4.0;
          final fr = tone == SliderTone.hp2 ? 8 + v * cw : 4 + v * cw + 2;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _set(d.localPosition.dx, cw),
            onHorizontalDragUpdate: (d) => _set(d.localPosition.dx, cw),
            child: SizedBox(
              height: 28,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, right: 0, top: 6, height: 16, child: FrameBox(Frame.sliderTrack)),
                if (fr > fl)
                  Positioned(left: fl, width: fr - fl, top: 11, height: 6, child: DecoratedBox(decoration: BoxDecoration(
                    gradient: _fills[tone],
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [if (_glow[tone] != null) BoxShadow(color: _glow[tone]!, blurRadius: 6)],
                  ))),
                Positioned(left: 8 + v * cw - 14, top: 0, child: KitImage(Art.ui('kit/controls/slider_knob'), width: 28, height: 28,
                    dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
              ]),
            ),
          );
        }),
      );
}
