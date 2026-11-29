// F71A toasts, a port of design/canvas/F71A_ToastSeal.dc.html (the user's pick, 2026-10-25):
//  1 · progress: one ink strip under the top bar, a cinnabar seal stamped on its left, one short line,
//      one at a time (2.5 s), repeats merge ("×2");
//  2 · resources: no text, icon + "+N" flying from the hero to its counter along a faint dotted trail;
//      the counter glows when it lands; Qi rises into the Qi gauge;
//  3 · setback: the same strip with the muted seal and an optional reward chip.
// Tips use the same strip with one action pill. The model lives in toast_center.dart. Everything is
// still under Reduce Motion (the strip and gains just appear and go).

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'modal_queue.dart';
import 'toast_center.dart';

/// Where a screen's toasts go: the strip's top, and (Hub, Train) the counters gains fly to.
class ToastPlaces {
  final double stripTop;
  /// The Hub top bar is on screen: Spirit Stones and Jade fly to its counters.
  final bool counters;
  /// The Qi gauge's cap (F01 Hub), where Qi rises.
  final Offset? qiCap;
  /// Where gains leave from (the hero's chest; under the strip on other screens).
  final Offset origin;
  const ToastPlaces({this.stripTop = 92, this.counters = false, this.qiCap, this.origin = const Offset(195, 325)});

  /// F01 Hub: board positions (F71A frames 1-3), the strip 8 px lower with the top bar (kit/hub_bar.dart).
  static const hub = ToastPlaces(stripTop: 100, counters: true, qiCap: Offset(302, 289));
  /// F02 Train: the same top bar, no Qi gauge.
  static const train = ToastPlaces(stripTop: 100, counters: true, origin: Offset(195, 300));
}

/// The coin centres of the Hub top bar (CurrencyBar at (228, 17) / (228, 49), coin at -13/-3, 32 px) and
/// where a gain's icon lands (board: the `.gain` ends 13 px right of the coin centre, 3 px lower).
const _coin = {'stones': Offset(231, 30), 'jade': Offset(231, 62)};
const _land = {'stones': Offset(244, 33), 'jade': Offset(244, 65)};

/// The toast layer over a screen: the seal strip, the tip strip and the resource gains.
class F71ToastLane extends StatelessWidget {
  final GameController g;
  final ToastPlaces at;
  const F71ToastLane(this.g, {super.key, this.at = ToastPlaces.hub});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final still = reduceMotion(context);
    final c = g.modals.toasts;
    final now = DateTime.now();
    final cur = c.current;
    // one strip at a time: a tip waits while a seal strip shows (they never stack over the Hub's goal
    // bubble and rail labels), and its time on screen only runs while it is drawn (ModalQueue.tipSeen)
    final tip = g.modals.modal == null && cur == null ? g.modals.tip : null;
    final gains = c.liveGains(now);
    return Stack(clipBehavior: Clip.none, children: [
      if (gains.isNotEmpty) Positioned.fill(child: IgnorePointer(child: _GainLayer(c, gains, at, now, still))),
      if (cur != null)
        Positioned(left: 0, right: 0, top: at.stripTop, child: Align(alignment: Alignment.topCenter,
            child: _Strip(cur, t, still, onTap: cur.onTap == null ? null : () {
              c.dismiss(cur);
              cur.onTap!(context);
            }))),
      if (tip != null)
        Positioned(left: 0, right: 0, top: at.stripTop, child: Align(alignment: Alignment.topCenter,
            child: _Strip(_tipToast(t, tip), t, still, onTap: () => _tipTap(t, tip)))),
    ]);
  }

  // ------------------------------------------------------------------ tips (info with one action)
  SealToast _tipToast(L10n t, ModalEntry tip) {
    final s = switch (tip.d['kind']) {
      'note' => SealToast(ToastTier.info, '示', tip.d['text'] as String, action: tip.d['action'] as String),
      'site' => SealToast(ToastTier.info, '地', groundById(tip.d['id'] as String).meditate ? t.tipBetterSite : t.tipBetterGround, action: t.tipSwitch),
      _ => SealToast(ToastTier.info, '體', t.tipBodyWeak, action: t.tileTrain),
    };
    s.shown = g.modals.tipSeen(tip);
    s.sticky = true;
    return s;
  }

  void _tipTap(L10n t, ModalEntry tip) {
    g.modals.close(tip);
    switch (tip.d['kind']) {
      case 'note':
        g.act((_) {}, sfx: 'ui_tap');
        (tip.d['onTap'] as VoidCallback?)?.call();
      case 'site':
        g.act((sm) => sm.selectGround(tip.d['id'] as String), sfx: 'ui_tap');
      default:
        g.setActivity(Activity.train);
    }
  }
}

// ------------------------------------------------------------------ the seal strip

/// `.stamp`: a dark ink pill (h 42, r 21, gold inner rim), the seal (50 px, -8deg) stamped over its left
/// end, the line in outlined Baloo 15.5, an optional "×2" badge, reward chip or action pill.
class _Strip extends StatelessWidget {
  final SealToast s;
  final L10n t;
  final bool still;
  final VoidCallback? onTap;
  const _Strip(this.s, this.t, this.still, {this.onTap});

  /// The widest a strip gets: 20 px in from each side of the stage (the seal overhangs 6 px more).
  static const maxWidth = 350.0;

  @override
  Widget build(BuildContext context) {
    final ms = s.shown == null ? 0 : DateTime.now().difference(s.shown!).inMilliseconds;
    // @keyframes stripin: in from -14 px over the first 300 ms, out to -6 px over the last 400 ms
    var op = 1.0, dy = 0.0;
    if (!still) {
      if (ms < 300) {
        final e = Kf.easeOut(ms / 300);
        op = e;
        dy = -14 * (1 - e);
      } else if (!s.sticky && ms > s.ms - 400) {
        final k = ((ms - (s.ms - 400)) / 400).clamp(0.0, 1.0);
        op = 1 - k;
        dy = -6 * k;
      }
    }
    // @keyframes stampin: the seal drops in from scale 1.7, overshoots to .94, settles at 1
    var ss = 1.0, so = 1.0;
    if (!still && ms < 520) {
      if (ms < 100) {
        so = 0;
      } else if (ms < 380) {
        final e = Kf.easeOut((ms - 100) / 280);
        ss = 1.7 - .76 * e;
        so = e;
      } else {
        ss = .94 + .06 * Kf.easeOut((ms - 380) / 140);
      }
    }
    final line = s.line(t);
    final action = s.actionLine(t);
    final label = [s.label(t) ?? line, if (s.count > 1) '×${s.count}', if (s.chipText != null) s.chipText!, ?action].join(', ');
    Widget pill = Container(
      height: 42,
      padding: EdgeInsets.fromLTRB(54, 0, action != null ? 6 : 16, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xF23A190C), Color(0xF21A0804)]),
        borderRadius: BorderRadius.all(Radius.circular(21)),
        boxShadow: [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: Color(0x59000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(21)),
        border: Border.all(color: const Color(0xB3E8B657), width: 1.5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        // a long line (a translated tip) shrinks rather than pushing the strip past [maxWidth]
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(line, size: 15.5))),
        if (s.count > 1) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(7, 1.5, 7, 1.5),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xCCE8B657), width: 1.5)),
            child: Text('×${s.count}', style: baloo(13, color: K.goldEdge)),
          ),
        ],
        if (s.chipText != null) ...[
          const SizedBox(width: 8),
          if (s.chipIcon == 'insight') const CustomPaint(size: Size.square(20), painter: _InsightGlyph())
          else if (s.chipIcon != null) KitImage(s.chipIcon!, width: 20, height: 20),
          const SizedBox(width: 2),
          St(s.chipText!, size: 14, color: const Color(0xFFE6DCFF)),
        ],
        if (action != null) ...[
          const SizedBox(width: 10),
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.jade3, Color(0xFF0A3F30)]),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: K.jade2, width: 1.5),
            ),
            child: St.thin(action, size: 12.5, color: K.goldEdge),
          ),
        ],
      ]),
    );
    Widget w = Stack(clipBehavior: Clip.none, children: [
      ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxWidth), child: pill),
      Positioned(left: -6, top: -6, child: Opacity(opacity: so, child: Transform.scale(scale: ss, child: _StampSeal(s.seal, muted: s.muted)))),
    ]);
    w = Opacity(opacity: op.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, dy), child: w));
    w = Semantics(container: true, liveRegion: true, button: onTap != null, label: label, excludeSemantics: true, child: w);
    return onTap == null ? IgnorePointer(child: w) : Pressable(onTap: onTap, sink: 2, child: w);
  }
}

/// `.seal` at 50 px with one hanzi at 28 (rotate -8deg); `.seal.dim` for setbacks.
class _StampSeal extends StatelessWidget {
  final String hanzi;
  final bool muted;
  const _StampSeal(this.hanzi, {this.muted = false});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -8 * math.pi / 180,
        child: Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: muted
                ? const RadialGradient(center: Alignment(-.3, -.4), radius: 1.1, colors: [Color(0xFF9A6A5E), Color(0xFF5A2E26)])
                : KGrad.seal,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: K.goldEdge, width: 2),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5), BoxShadow(color: K.shadow, offset: Offset(0, 3))],
          ),
          child: Text(hanzi, textAlign: TextAlign.center, style: brush(28, color: muted ? const Color(0xFFF3DCCB) : K.goldEdge, height: .95)),
        ),
      );
}

/// The board's Insight glyph: a violet diamond with an open eye.
class _InsightGlyph extends CustomPainter {
  const _InsightGlyph();
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 20);
    final d = Path()..moveTo(10, 1.5)..lineTo(18.5, 10)..lineTo(10, 18.5)..lineTo(1.5, 10)..close();
    c.drawPath(d, Paint()..color = const Color(0xFF8C7BD9));
    c.drawPath(d, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeJoin = StrokeJoin.round);
    c.drawPath(Path()..moveTo(4.6, 10)..quadraticBezierTo(10, 5.2, 15.4, 10)..quadraticBezierTo(10, 14.8, 4.6, 10)..close(),
        Paint()..color = const Color(0xFFE6DCFF));
    c.drawCircle(const Offset(10, 10), 2.3, Paint()..color = K.rose);
  }

  @override
  bool shouldRepaint(_InsightGlyph o) => false;
}

// ------------------------------------------------------------------ resource gains

/// `.gain` flights: from the hero along a quadratic curve to the counter (`@keyframes flyA`: fade and
/// grow from .6 over 15%, land at 70%, shrink to .8 and fade), a dotted trail under each, and the
/// counter's glow (`.cnt-glow`) when it lands. Qi rises in place by the gauge (`@keyframes risegain`);
/// gains with no counter on this screen rise in place over the hero.
class _GainLayer extends StatelessWidget {
  final ToastCenter c;
  final List<GainFly> gains;
  final ToastPlaces at;
  final DateTime now;
  final bool still;
  const _GainLayer(this.c, this.gains, this.at, this.now, this.still);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final trails = <({Offset a, Offset ctl, Offset b, double op})>[];
    final glows = <Widget>[];
    final chips = <Widget>[];
    var inPlace = 0;
    for (final gn in gains) {
      final ms = now.difference(gn.at).inMilliseconds;
      if (gn.frozen == null && ms < 0) continue;
      final k = gn.frozen ?? (ms / ToastCenter.flyMs).clamp(0.0, 1.0);
      final fly = at.counters && _land.containsKey(gn.target);
      final rise = !fly && gn.target == 'qi' && at.qiCap != null;
      if (fly) {
        final b = _land[gn.target]!;
        final a = at.origin + Offset(gn.slot.isEven ? -13 : 11, gn.slot.isEven ? 5 : -5);
        final ctl = Offset((a.dx + b.dx) / 2 + (gn.slot.isEven ? -50 : 45), a.dy + (b.dy - a.dy) * .55);
        if (still) {
          chips.add(_chip(t, gn, b, 1, 1));
          continue;
        }
        final e = k < .7 ? _easeInOut(k / .7) : 1.0;
        final p = _bez(a, ctl, b, e);
        final op = k < .15 ? k / .15 : k < .7 ? 1.0 : 1 - (k - .7) / .3;
        final sc = k < .7 ? .6 + .4 * e : 1 - .2 * (k - .7) / .3;
        trails.add((a: a, ctl: ctl, b: b, op: op * .7));
        chips.add(_chip(t, gn, p, op, sc));
        if (k >= .7) {
          if (gn.frozen == null) c.arrive(gn);
          final gk = (k - .7) / .3;
          glows.add(_glow(_coin[gn.target]!, gk < .2 ? gk / .2 : 1 - (gk - .2) / .8));
        } else if (gn.frozen != null) {
          glows.add(_glow(_coin[gn.target]!, .7)); // the board's pulsing glow, held
        }
      } else {
        // risegain: up from +8 px, held 20-70%, out to -10 px
        final base = rise
            ? at.qiCap! + const Offset(-52, -13)
            : at.origin + Offset(((inPlace % 3) - 1) * 46.0, -40 - 30.0 * (inPlace ~/ 3));
        if (!rise) inPlace++;
        if (still) {
          chips.add(_chip(t, gn, base, 1, 1, small: gn.target == 'qi'));
          continue;
        }
        final dy = k < .2 ? 8 * (1 - k / .2) : k < .7 ? 0.0 : -10 * (k - .7) / .3;
        final op = k < .2 ? k / .2 : k < .7 ? 1.0 : 1 - (k - .7) / .3;
        chips.add(_chip(t, gn, base + Offset(0, dy), op, 1, small: gn.target == 'qi'));
        if (rise && k > .3 && k < 1) glows.add(_glow(at.qiCap!, math.sin(math.pi * (k - .3) / .7), color: const Color(0xF27FE6EE)));
        if (k >= .7 && gn.frozen == null) c.arrive(gn);
      }
    }
    return Stack(clipBehavior: Clip.none, children: [
      if (trails.isNotEmpty) Positioned.fill(child: CustomPaint(painter: _TrailPainter(trails))),
      ...glows,
      ...chips,
    ]);
  }

  static Offset _bez(Offset a, Offset c, Offset b, double t) => a * ((1 - t) * (1 - t)) + c * (2 * (1 - t) * t) + b * (t * t);
  static double _easeInOut(double x) => x < .5 ? 2 * x * x : 1 - math.pow(-2 * x + 2, 2) / 2;

  /// The `.gain` chip (icon 28, or 24 for Qi, + "+N" in outlined Baloo 15) with its icon centred on [p].
  Widget _chip(L10n t, GainFly gn, Offset p, double op, double sc, {bool small = false}) {
    final s = small ? 24.0 : 28.0;
    return Positioned(left: p.dx - s / 2, top: p.dy - s / 2, child: Opacity(opacity: op.clamp(0.0, 1.0),
        child: Transform.scale(scale: sc, alignment: Alignment.centerLeft, child: Semantics(label: gainLabel(t, gn.amount, gn.label), child: Row(mainAxisSize: MainAxisSize.min, children: [
          KitImage(gn.icon, width: s, height: s, dropShadow: const Offset(0, 2), dropColor: K.shadow),
          const SizedBox(width: 3),
          St(gn.amount, size: 15, color: gn.color),
        ])))));
  }

  /// `.cnt-glow`: a 58 px warm radial glow over the counter's coin, added (screen) so the coin shows through.
  Widget _glow(Offset centre, double op, {Color color = const Color(0xB3FFE6A0)}) => Positioned(
      left: centre.dx - 29, top: centre.dy - 29,
      child: Opacity(opacity: op.clamp(0.0, 1.0), child: CustomPaint(size: const Size.square(58), painter: _ScreenGlow(color))));
}

/// The faint dotted trail: `stroke #FFE7A0, width 2, dasharray 2 7, round caps`.
class _TrailPainter extends CustomPainter {
  final List<({Offset a, Offset ctl, Offset b, double op})> trails;
  _TrailPainter(this.trails);
  @override
  void paint(Canvas canvas, Size size) {
    for (final tr in trails) {
      final p = Paint()
        ..color = K.goldEdge.withValues(alpha: tr.op.clamp(0.0, 1.0))
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(tr.a.dx, tr.a.dy)..quadraticBezierTo(tr.ctl.dx, tr.ctl.dy, tr.b.dx, tr.b.dy);
      for (final m in path.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 9) {
          final seg = m.extractPath(d, math.min(d + 2, m.length));
          canvas.drawPath(seg, p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter o) => true;
}

class _ScreenGlow extends CustomPainter {
  final Color color;
  const _ScreenGlow(this.color);
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    c.drawCircle(Offset(r, r), r, Paint()
      ..blendMode = BlendMode.screen
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)]).createShader(Offset.zero & s));
  }

  @override
  bool shouldRepaint(_ScreenGlow o) => o.color != color;
}
