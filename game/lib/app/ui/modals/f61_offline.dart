// F61 Offline return: a 1:1 port of design/screens/F61_Offline.dc.html (390 x 844), drawn by the
// OverlayHost over whatever screen is open. The screen behind dims; the jade treasure chest bursts open
// above the report window: 闭关 seal, "Welcome back from seclusion", time away and the Routine; How
// the time burned (the incense stick in Battle / Train / Meditate bands with time, place and the
// retreats; the ember at the burning end); Max Qi grew / Max HP grew; the spoils ("512 kills in
// Thunder Peak"); the Qi pool ribbon (no affordability hint: Vessel v2, never "ready to break
// through"); the life-skill line, injuries healed, the offline-cap line; Collect · Collect ×2 (ad).

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/rewarded_ad.dart';
import '../kit/kit.dart';
import '../screens/life_common.dart';
import '../vm/gear_vm.dart';

class F61Offline extends StatefulWidget {
  final GameController g;
  final OfflineSummary sum;
  const F61Offline(this.g, this.sum, {super.key});
  @override
  State<F61Offline> createState() => _F61OfflineState();
}

class _F61OfflineState extends State<F61Offline> {
  bool _busy = false;
  GameController get g => widget.g;
  OfflineSummary get sum => widget.sum;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final s = g.state;
    final full = s.qi >= s.qiMax - 1e-6;
    final lines = _lines(t);
    final spoils = _spoils(t);
    // nothing dropped: one line instead of the 74 px item row, and everything under it moves up (no empty band)
    final d = spoils == null ? 56.0 : 0.0;
    // the actions follow the info lines (0-3 of them) and the window ends under the footer: no empty band
    final actTop = 356 - d + 28.0 * lines.length + 8;
    final footTop = actTop + 68;
    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0xB8100608)))), // the whole phone (kit/bleed.dart)
      // the chest reveal
      Positioned(left: 0, top: 0, width: 390, height: 200, child: IgnorePointer(child: ClipRect(child: Looping(builder: (c, tm) {
        final b = Kf.breathe(tm);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 45, top: -70, child: Transform.rotate(angle: Kf.spin(tm, 22),
              child: KitImage(Art.ui('kit/rewards/burst_levelup'), width: 300, height: 300, opacity: .85))),
          Positioned(left: 95, top: -20, child: Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
              child: const RadialGlow(width: 200, height: 200, colors: [Color(0x8C9AFFD8), Color(0x009AFFD8)])))),
        ]);
      })))),
      Positioned(left: 129, top: 14, child: IgnorePointer(child: Looping(builder: (c, tm) => Transform.translate(offset: Offset(0, Kf.bob(tm)),
          child: KitImage(Art.ui('kit/rewards/chest_jade_open'), width: 132, height: 132, dropShadow: const Offset(0, 6), dropColor: const Color(0x590A0406)))))),
      const Positioned.fill(child: IgnorePointer(child: MoteLayer([Mote.jade(170, 120, 0), Mote(200, 110, .9), Mote.jade(228, 124, 1.8), Mote(152, 104, 2.7),
        Mote.jade(244, 100, 3.4)], period: 4.2, size: 6))),
      // the report
      Positioned(left: 12, top: 150, width: 366, height: footTop + 30 + 44, child: KitWindow(child: Stack(clipBehavior: Clip.none, children: [
        // seal + title as one group, centred on the chest's axis (the window's centre)
        Positioned(left: 0, right: 0, top: -8, child: Center(child: FitRow(alignment: Alignment.center, children: [
          const Seal('闭关', size: 46, fontSize: 18),
          const SizedBox(width: 10),
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            St(t.lfWelcomeBack, size: 18),
            const SizedBox(height: 4),
            RichLineLite(
                sum.routineName == null ? t.lfAwayFor(fmtSpan(t, sum.awaySeconds)) : t.lfAwayRoutine(fmtSpan(t, sum.awaySeconds), sum.routineName!),
                maxLines: 1, style: nunito(11, color: K.muted, height: 1.2)),
          ]),
        ]))),
        Positioned(left: 0, top: 46, child: Text(t.lfHowTimeBurned.toUpperCase(), style: lbl())),
        Positioned(left: 0, top: 58, width: 322, height: 74, child: _Incense(sum: sum, t: t, retreatPct: s.retreatPct)),
        // grown tiles
        Positioned(left: 0, top: 138, child: _grow(t.lfMaxQiGrew, '+${fmtNum(sum.qiMaxGained)}', 'kit/rarity/stat_qi', K.qiText, K.qi1,
            const [Color(0xFF143A40), Color(0xFF0C1E22)])),
        Positioned(left: 165, top: 138, child: _grow(t.lfMaxHpGrew, '+${fmtCount(sum.hpMaxGained)}', 'kit/rarity/stat_hp', K.vioText, K.vio1,
            const [Color(0xFF2A2450), Color(0xFF160F2E)])),
        // spoils
        Positioned(left: 0, top: 200, child: RichLineLite(
            sum.kills > 0 ? t.lfSpoilsKills('${sum.kills}', _mapName().toUpperCase()) : t.lfSpoils, strong: K.hpText,
            style: lbl().copyWith(fontSize: 10.5))),
        Positioned(left: 0, top: 216, width: 322, child: spoils ?? Text(t.lfNoSpoils, style: nunito(11, color: K.dim))),
        // the Qi pool ribbon
        Positioned(left: -6, top: 300 - d, width: 334, height: 46, child: FrameBox(Frame.ribbon, child: Center(child: FitRow(alignment: Alignment.center,
            children: [
          KitImage(Art.ui('kit/rarity/stat_qi'), width: 26, height: 26, dropShadow: const Offset(0, 1), dropColor: K.shadow50),
          const SizedBox(width: 8),
          St(full ? t.lfQiPoolFull : t.lfQiPool, size: 14),
          const SizedBox(width: 8),
          St.thin('${fmtNum(s.qi)} / ${fmtNum(s.qiMax)}', size: 11.5, color: K.goldEdge),
        ])))),
        for (final (i, l) in lines.indexed) Positioned(left: 0, top: 356 - d + 28.0 * i, width: 322, child: l),
        // actions
        Positioned(left: 0, top: actTop, child: BtnBox(
          width: 150,
          height: 60,
          semantics: t.lfCollect,
          onTap: _busy ? null : _collect,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Glyph(CraftGlyphs.tick, size: 22, color: K.white, width: 4),
            const SizedBox(width: 6),
            St(t.lfCollect, size: 17),
          ]),
        )),
        Positioned(left: 158, top: actTop, child: _doubleButton(t)),
        Positioned(left: 0, top: footTop, width: 322, child: Text(t.lfOfflineFooter, textAlign: TextAlign.center,
            style: nunito(10, color: K.dim, height: 1.2))),
      ]))),
    ]));
  }

  String _mapName() {
    final id = sum.battleMap;
    final m = maps.where((x) => x.id == id).firstOrNull;
    return m?.name ?? '';
  }

  Widget _grow(String k, String v, String icon, Color kc, Color vc, List<Color> bg) => Container(
        width: 157,
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bg),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: K.rose, width: 2),
          boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 2))],
        ),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0x8CFFE7A0), width: 1.5)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          KitImage(Art.ui(icon), width: 30, height: 30, dropShadow: const Offset(0, 1), dropColor: K.shadow50),
          const SizedBox(width: 8),
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k.toUpperCase(), style: lbl(color: kc, size: 9.5)),
            const SizedBox(height: 3),
            St(v, size: 19, color: vc),
          ]),
        ]),
      );

  Widget? _spoils(L10n t) {
    final cells = <Widget>[];
    Widget cell(SlotRarity r, String icon, String name, {String? count, String? sub, bool isNew = false}) => SizedBox(width: 52, child: Column(children: [
          SizedBox(width: 50, height: 50, child: Stack(clipBehavior: Clip.none, children: [
            GearSlot(size: 50, rarity: r, icon: icon, chip: count, chipFont: 11),
            if (isNew) Positioned(left: 4, top: 4, child: KitImage(Art.ui('kit/rewards/tag_new'), width: 26, height: 14)),
          ])),
          const SizedBox(height: 3),
          for (final (i, line) in [...name.split('\n'), ?sub].indexed)
            SizedBox(width: 52, child: FittedBox(fit: BoxFit.scaleDown, child: Text(line, maxLines: 1,
                style: nunito(9.5, color: sub != null && i == name.split('\n').length ? K.goldEdge : K.muted,
                    weight: sub != null && i == name.split('\n').length ? FontWeight.w800 : FontWeight.w700, height: 1.05)))),
        ]));
    for (final gr in sum.gear.take(2)) {
      final id = gr['id'] as String;
      cells.add(cell(SlotRarity.values[(gr['r'] as int).clamp(0, 4)], items[id]?.icon ?? '', _twoWords(itemName(id)), isNew: true));
    }
    if (sum.stonesGained > 0) cells.add(cell(SlotRarity.mortal, 'hub/cur_stone', t.lfSpiritStones.length > 14 ? _twoWords(t.lfSpiritStones) : t.lfSpiritStones, sub: '+${fmtNum(sum.stonesGained)}'));
    final gearIds = {for (final gr in sum.gear) gr['id']};
    for (final e in sum.itemsGained.entries) {
      if (cells.length >= 5) break;
      if (gearIds.contains(e.key) || items[e.key]?.isGear == true) continue;
      cells.add(cell(materialFrame(e.key), items[e.key]?.icon ?? '', _twoWords(_plural(_bare(itemName(e.key)), e.value.toDouble())),
          count: '${e.value}'));
    }
    if (cells.isEmpty) return null;
    return Row(mainAxisAlignment: cells.length >= 4 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
        children: [for (final (i, c) in cells.take(5).indexed) ...[if (i > 0 && cells.length < 4) const SizedBox(width: 14), c]]);
  }

  /// "Frostbite Saber" -> "Frostbite\nSaber" (the spoil names break after the first word).
  String _twoWords(String s) {
    final i = s.indexOf(' ');
    return i < 0 ? s : '${s.substring(0, i)}\n${s.substring(i + 1)}';
  }

  List<Widget> _lines(L10n t) {
    final out = <Widget>[];
    final skills = <Widget>[];
    for (final e in sum.lifeSkills.entries) {
      final items0 = e.value.entries.where((x) => x.key != 'xp' && x.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
      if (items0.isEmpty) continue;
      final it = items0.first;
      final name = lifeSkills.where((k) => k.id == e.key).firstOrNull?.name ?? e.key;
      final what = it.key == 'stones' ? t.lfSpiritStones : _plural(_bare(itemName(it.key)), it.value);
      if (skills.isNotEmpty) skills.add(Text('·', style: nunito(11, color: K.dim)));
      skills.add(KitImage(Art.ui(it.key == 'stones' ? 'hub/cur_stone' : items[it.key]?.icon ?? ''), width: 20, height: 20,
          dropShadow: const Offset(0, 1), dropColor: K.shadow50));
      skills.add(RichLineLite('<w>$name</w> +${fmtNum(it.value)} $what', style: nunito(11, color: K.muted, height: 1.2)));
    }
    if (skills.isNotEmpty) out.add(FitRow(children: [for (final (i, w) in skills.indexed) ...[if (i > 0) const SizedBox(width: 7), w]]));
    if (sum.healed.isNotEmpty) {
      final h = sum.healed.first;
      final type = h['type'] == 'internalInjury' ? t.lfInternalInjury : t.lfQiDeviation;
      out.add(Row(children: [
        KitImage(Art.ui('kit/status/st_injury'), width: 20, height: 20, dropShadow: const Offset(0, 1), dropColor: K.shadow50),
        const SizedBox(width: 7),
        Expanded(child: RichLineLite(t.lfInjuriesHealed('${sum.healed.length}', type, _ago(t, (h['ago'] as num).toDouble())),
            maxLines: 1, style: nunito(11, color: K.muted, height: 1.2))),
      ]));
    }
    final cap = t.lfHours('${(sum.capSeconds / 3600).round()}');
    out.add(Row(children: [
      Glyph(CraftGlyphs.timer, size: 20, color: K.dim, width: 2.4),
      const SizedBox(width: 7),
      Expanded(child: RichLineLite(sum.capped ? t.lfCapReached(cap, fmtSpan(t, sum.awaySeconds)) : t.lfCapWithin(cap, fmtSpan(t, sum.unusedSeconds)),
          strong: K.muted, maxLines: 1, style: nunito(10.5, color: K.dim, height: 1.2))),
    ]));
    return out;
  }

  /// Pills and cores read in the plural ("6 Healing Pills", "42 Beast Cores"); ores and essences stay as they are.
  String _plural(String name, double n) =>
      n != 1 && ContentText.lang == 'en' && (name.endsWith('Pill') || name.endsWith('Core')) ? '${name}s' : name; // English only

  /// "Beast Core (T3)" -> "Beast Core".
  String _bare(String name) => name.replaceFirst(RegExp(r'\s*\(.*\)$'), '');

  /// "3h", "3h 20m", "45m".
  String _ago(L10n t, double s) {
    final m = (s / 60).round();
    return m >= 60 ? (m % 60 == 0 ? t.tuH('${m ~/ 60}') : t.tuHM('${m ~/ 60}', '${m % 60}')) : t.tuM('$m');
  }

  Widget _doubleButton(L10n t) {
    final why = g.sim.adBlockReason('offline_x2', offline: sum);
    final ok = why == null && !_busy;
    return Stack(clipBehavior: Clip.none, children: [
      BtnBox(
        tone: BtnTone.gold,
        width: 164,
        height: 60,
        semantics: t.lfCollect2Label,
        onTap: ok ? _double : () => lifeToast(g, why == 'capped' ? t.lfAdCapped : t.lfAdLocked),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(size: const Size(22, 22), painter: _AdGlyph()),
          const SizedBox(width: 6),
          St(t.lfCollect2, size: 17, color: ok ? K.white : K.muted),
        ]),
      ),
      Positioned(right: -10, top: -12, child: KitBadge(t.lfAd)),
    ]);
  }

  Future<void> _double() async {
    setState(() => _busy = true);
    final watched = await showRewardedAd('offline_x2');
    if (!mounted) return;
    if (watched) {
      GrantResult? r;
      g.act((sm) => r = sm.grantAd('offline_x2', offline: sum), sfx: 'ui_confirm');
      if (r?.ok != true) lifeToast(g, L10n.of(context).lfAdLocked);
    }
    _collect();
  }

  void _collect() {
    g.collectOffline();
  }
}

class _AdGlyph extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 24);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 5, 20, 14), const Radius.circular(3)),
        Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 2.6);
    c.drawPath(Path()..moveTo(10, 9)..lineTo(15, 12)..lineTo(10, 15)..close(), Paint()..color = K.rose);
    c.restore();
  }

  @override
  bool shouldRepaint(_AdGlyph o) => false;
}

// ------------------------------------------------------------------ the incense stick
class _Incense extends StatelessWidget {
  final OfflineSummary sum;
  final L10n t;
  final double retreatPct;
  const _Incense({required this.sum, required this.t, required this.retreatPct});

  static const _fills = {
    Activity.battle: [K.hp1, K.hp2, K.hp3],
    Activity.train: [K.vio1, K.vio2, K.vio3],
    Activity.meditate: [K.jade1, K.jade2, K.jade3],
  };
  static const _legend = {Activity.battle: K.white, Activity.train: K.vio1, Activity.meditate: K.jade1};

  @override
  Widget build(BuildContext context) {
    final bands = [for (final b in sum.bands) if (b.seconds > 1) b];
    final total = bands.fold<double>(0, (a, b) => a + b.seconds);
    const x0 = 22.0, w = 288.0;
    final xs = <double>[];
    var x = x0;
    for (final b in bands) {
      xs.add(x);
      x += total <= 0 ? 0 : w * b.seconds / total;
    }
    // legends: the three longest bands, left to right
    final shown = ([...bands.indexed]..sort((a, b) => b.$2.seconds.compareTo(a.$2.seconds))).take(3).toList()..sort((a, b) => a.$1.compareTo(b.$1));
    // the board sets three legends at x 4 / 112 / 214; fewer bands start at their own band
    final lx = <double>[];
    for (final (k, (i, _)) in shown.indexed) {
      lx.add(shown.length == 3 ? const [4.0, 112.0, 214.0][k] : math.max(4.0, xs[i] - 18));
    }
    double lw(int k) => (k + 1 < lx.length ? lx[k + 1] : 322) - lx[k] - 8; // 8 px between legends (4 let them read as one line)
    final battle = bands.where((b) => b.activity == Activity.battle).firstOrNull;
    final act = {Activity.battle: t.lfActBattle, Activity.train: t.lfActTrain, Activity.meditate: t.lfActMeditate};
    return Stack(clipBehavior: Clip.none, children: [
      // holder and the stick
      Positioned(left: 4, top: 10, child: Container(width: 18, height: 18, decoration: BoxDecoration(color: K.rose2, border: Border.all(color: K.rose, width: 2)),
          padding: const EdgeInsets.all(1), child: Container(decoration: BoxDecoration(color: K.rose1, borderRadius: BorderRadius.circular(2))))),
      Positioned(left: 19, top: 13, width: 294, height: 12, child: Container(decoration: BoxDecoration(color: K.rose3, borderRadius: BorderRadius.circular(6),
          border: Border.all(color: K.goldRim, width: 2)))),
      for (final (i, b) in bands.indexed)
        Positioned(left: xs[i], top: 16, width: math.max(0, (i + 1 < xs.length ? xs[i + 1] : x0 + w) - xs[i]), height: 6, child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: _fills[b.activity]!, stops: const [0, .55, 1]),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(i == 0 ? 3 : 0), right: Radius.circular(i == bands.length - 1 ? 3 : 0)),
            ))),
      for (var i = 1; i < xs.length; i++) Positioned(left: xs[i] - 1, top: 13, width: 2, height: 12, child: const ColoredBox(color: K.rose)),
      // ash tip and the ember
      Positioned(left: 302, top: 15, width: 8, height: 8, child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(4),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD9D2C6), Color(0xFF8A8176)])))),
      Positioned(left: 307, top: 15, child: Looping(builder: (c, tm) => Opacity(opacity: .6 + .4 * Kf.wave(tm, 1.1), child: Container(width: 8, height: 8,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF9A4A)),
          child: Center(child: Container(width: 4, height: 4, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFF0B8)))))))),
      Positioned(left: 302, top: -12, child: Looping(builder: (c, tm) {
        final k = Kf.phase(tm, 3.2);
        return Opacity(opacity: reduceMotion(c) ? .5 : (k < .2 ? k / .2 * .8 : .8 * (1 - (k - .2) / .8)) * .7,
            child: Transform.translate(offset: Offset(6 * k, -26 * k + 0), child: Transform.scale(scale: .8 + .6 * k,
                child: const Glyph(GlyphDef(strokes: ['M12 22 c-5 -5 5 -9 0 -14 c-4 -4 2 -7 1 -10'], width: 1.6), size: 24, color: K.muted))));
      })),
      // legends
      for (final (k, (_, b)) in shown.indexed) ...[
        Positioned(left: lx[k], top: 36, child: Text('${act[b.activity]} ${fmtSpan(t, b.seconds)}', maxLines: 1,
            style: baloo(11, color: _legend[b.activity]!, height: 1).copyWith(shadows: KOutline.thin))),
        Positioned(left: lx[k], top: 51, width: lw(k), child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(b.label, maxLines: 1, style: nunito(9.5, color: K.dim, height: 1)))),
      ],
      if (battle != null && battle.retreats > 0)
        Positioned(left: 4, top: 64, child: Text(t.lfRetreatedLine('${battle.retreats}', '${(retreatPct * 100).round()}'), maxLines: 1,
            style: baloo(9.5, color: K.hpText, height: 1))),
    ]);
  }
}
