// Shared parts of the Pets boards (F37 Pets, F38 Pet detail; "E · Pets & life skills" shared rules):
// the Primal Spirit Spring backdrop, the spring stone with its aura and halos, the bobbing pet,
// the pet art and short names the boards use, the `.mini` rarity chip and the assist / passive copy.

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../kit/kit.dart';

const petsBg = 'grounds/ground14_primal_spirit_spring';

/// The boards' short labels in the roster grid ("Serpent Hatchling", "Lava Salamander").
const _shortNames = {'Lake Serpent Hatchling': 'Serpent Hatchling', 'Ape Sovereign Heir': 'Ape Heir', 'Azure Dragon Hatchling': 'Azure Hatchling',
  'Vermilion Phoenix Chick': 'Phoenix Chick'};
const _shortBoss = {'Lava Salamander Lord': 'Lava Salamander', 'Star-Eater Leviathan': 'Star-Eater', 'Ancient Ape Sovereign': 'Ape Sovereign',
  'Sword Wraith Emperor': 'Sword Wraith', 'Taotie the Devourer': 'Taotie'};

String petShortName(String n) => _shortNames[n] ?? n;
String petSourceShort(PetDef d) =>
    d.source == 'capture' && ContentText.lang == 'en' ? (_shortBoss[d.boss] ?? d.boss ?? '') : d.sourceHint; // short forms: English only

/// The pet's sprite (the official stage-1 art until stages 2-3 are drawn, or the boards' stand-in).
String petArt(PetDef d) => Art.char(d.sprite);

/// CSS `filter: brightness(0) opacity(.6)` (undiscovered silhouettes, locked stages).
const silhouette = ColorFilter.matrix(<double>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, .6, 0]);

SlotRarity petFrame(Rarity r) => SlotRarity.values[r.index];

/// The rarity `.mini` (Spirit = cyan rim, as the boards draw it).
Widget rarityMini(Rarity r) => switch (r) {
      Rarity.spirit => mini(rarityNames[1], kind: MiniKind.cyan, color: const Color(0xFFC8FBFF)),
      Rarity.earth => mini(rarityNames[2], kind: MiniKind.jade),
      Rarity.heaven => mini(rarityNames[3], kind: MiniKind.violet),
      Rarity.immortal => mini(rarityNames[4], kind: MiniKind.gold),
      _ => mini(rarityNames[0], kind: MiniKind.mortal),
    };

/// The paw glyph of the Active chip and the Pets medallion.
const pawGlyph = GlyphDef(fills: [
  'M3.8 10a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0z', 'M15.8 10a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0z',
  'M7.3 5.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0z', 'M12.3 5.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0z',
  'M12 10c-3.5 0-6 3-6 6a3 3 0 0 0 3 3c1 0 2-.5 3-.5s2 .5 3 .5a3 3 0 0 0 3-3c0-3-2.5-6-6-6z',
]);

/// The aura, the dashed and dotted halos and the jade spring stone under a pet ([w] = stone width).
List<Widget> springStone({required Offset aura, required double auraSize, required Offset halo, required double haloSize, required Offset halo2, required double halo2Size,
        required Offset stone, required double stoneW, required List<Mote> motes}) =>
    [
      Positioned(left: aura.dx, top: aura.dy, child: IgnorePointer(child: Looping(builder: (c, t) {
        final b = Kf.breathe(t);
        return Opacity(opacity: b.opacity, child: Transform.scale(scale: b.scale,
            child: RadialGlow(width: auraSize, height: auraSize, colors: const [Color(0x8C9AFFD8), Color(0x009AFFD8)])));
      }))),
      Positioned(left: halo.dx, top: halo.dy, child: IgnorePointer(child: Looping(builder: (c, t) => Transform.rotate(angle: Kf.spin(t, 18),
          child: DashedCircle(size: haloSize, width: 2, color: const Color(0xCCC8FFE6)))))),
      Positioned(left: halo2.dx, top: halo2.dy, child: IgnorePointer(child: Looping(builder: (c, t) =>
          Transform.rotate(angle: -Kf.spin(t, 26), child: DashedCircle(size: halo2Size, width: 1.5, color: const Color(0xCCFFF6D6), dotted: true))))),
      Positioned(left: stone.dx, top: stone.dy, child: IgnorePointer(child: CustomPaint(size: Size(stoneW, 60), painter: _StonePainter()))),
      Positioned.fill(child: MoteLayer(motes)),
    ];

class _StonePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final cx = s.width / 2, rx = s.width / 2 - 25;
    c.drawOval(Rect.fromCenter(center: Offset(cx, 40), width: (rx + 4) * 2, height: 32), Paint()..color = const Color(0x8C0E3A2C));
    final top = Rect.fromCenter(center: Offset(cx, 30), width: rx * 2, height: 36);
    c.drawOval(top, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xF28FD9B8), Color(0xF22E6A58)]).createShader(top));
    c.drawOval(top, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
    c.drawOval(Rect.fromCenter(center: Offset(cx, 28), width: rx * 1.48, height: 20), Paint()
      ..color = const Color(0xB3C8FFE6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_StonePainter o) => false;
}

/// A bobbing pet sprite with the soft jade glow (`.bob` 3.6 s, drop-shadow 12-14 px).
Widget bobbingPet(String path, double w, double h, {String? semantics}) => Looping(builder: (c, t) => Transform.translate(
      offset: Offset(0, Kf.bob(t, 3.6)),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: -14, top: -14, right: -14, bottom: -14, child: ImageFiltered(
            imageFilter: _blur, child: KitImage(path, width: w + 28, height: h + 28, fit: BoxFit.contain,
                filter: const ColorFilter.mode(Color(0x8CB4FFDC), BlendMode.srcIn)))),
        KitImage(path, width: w, height: h, fit: BoxFit.contain, dropShadow: const Offset(0, 3), semanticLabel: semantics),
      ]),
    ));

final _blur = ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6);

/// The pulse ellipse under a pet (`.pulse`, 3 s).
Widget stonePulse(double w, double h) => IgnorePointer(child: Looping(builder: (c, t) => Opacity(opacity: Kf.pulse(t, 3),
    child: RadialGlow(width: w, height: h, colors: const [Color(0xD9C8FFE6), Color(0x00C8FFE6)]))));

// ------------------------------------------------------------------ copy

/// The role title of the assist card: "Healer" for healers, else the assist's name ("Fire Bite").
String petRoleTitle(L10n t, PetDef d) => d.assist.kind == 'heal' ? t.ptHealer : d.assist.name;

/// The status icon of an assist (F37 role card, F38 abilities).
String petAssistIcon(PetDef d) => switch (d.assist.status ?? d.assist.kind) {
      'heal' => 'kit/status/st_regen',
      'shield' => 'kit/status/st_shield',
      'root' => 'kit/status/st_root',
      'burn' => 'kit/status/st_burn',
      'poison' => 'kit/status/st_poison',
      'slow' => 'kit/status/st_slow',
      'freeze' => 'kit/status/st_freeze',
      'defDown' => 'kit/status/st_armorbreak',
      'atkUp' => 'kit/status/st_enrage',
      _ => 'kit/rarity/stat_atk',
    };

/// The icon of a passive stat (F38: Farming speed shows the Spirit Grass).
String petPassiveIcon(String stat) => switch (stat) {
      'farming' => 'items/materials/herb_spirit_grass',
      'mining' => 'items/materials/ore_copper',
      'fishing' => 'items/pills/rod_iron',
      'alchemy' => 'items/drops/furnace_clay',
      'qi' || 'maxQi' => 'kit/rarity/stat_qi',
      'hp' => 'kit/rarity/stat_hp',
      'def' => 'kit/rarity/stat_def',
      'spd' => 'kit/rarity/stat_spd',
      'dodge' => 'kit/rarity/stat_dodge',
      'crit' => 'kit/rarity/stat_crit',
      'critDmg' => 'kit/rarity/stat_critdmg',
      'temper' => 'kit/rarity/stat_tempering',
      'stones' => 'kit/rarity/stat_stones',
      'offline' => 'kit/rarity/stat_luck',
      _ => 'kit/rarity/stat_atk',
    };

String _pct(double v) {
  final p = v * 100;
  final s = (p - p.roundToDouble()).abs() < .05 ? p.round().toString() : p.toStringAsFixed(1);
  return '$s%';
}

String petPct(double v) => _pct(v);

/// "+9.9% Qi · +6.2% HP" (F37 passive slots).
String petPassiveLine(L10n t, Map<String, double> m) => [for (final e in m.entries) '+${_pct(e.value)} ${petStatName(t, e.key)}'].join(' · ');

String petStatName(L10n t, String stat) => switch (stat) {
      'qi' => t.ptStatQi,
      'hp' => t.ptStatHp,
      'atk' => t.ptStatAtk,
      'def' => t.ptStatDef,
      'spd' => t.ptStatSpd,
      'dodge' => t.ptStatDodge,
      'crit' => t.ptStatCrit,
      'critDmg' => t.ptStatCritDmg,
      'temper' => t.ptStatTemper,
      'farming' => t.ptStatFarming,
      'mining' => t.ptStatMining,
      'fishing' => t.ptStatFishing,
      'alchemy' => t.ptStatAlchemy,
      'maxQi' => t.ptStatMaxQi,
      'offline' => t.ptStatOffline,
      'stones' => t.ptStatStones,
      'all' => t.ptStatAll,
      'lightningRes' => t.ptStatLightning,
      _ => stat,
    };

/// The assist line with `<j>` jade bold spans for RichLineLite (F37 "Heals 5% Max HP ≈ 11.7K HP/min in battle").
String petAssistLine(L10n t, Sim sim, PetState p, {bool you = false}) {
  final d = petDef(p.id)!;
  final a = d.assist;
  final st = sim.petStageMultOf(p);
  switch (a.kind) {
    case 'heal':
      return (you ? t.ptHealsYou : t.ptHeals)(_pct(a.pct * st), fmtNum(sim.petHealPerMin(p)));
    case 'shield':
      return t.ptShieldLine(_pct(a.pct * st));
    case 'root':
      return t.ptRootLine;
    case 'buff':
      return t.ptRoarLine(_pct(a.pct * st));
    case 'debuff':
      return a.status == 'poison' ? t.ptPoisonLine : t.ptDefDownLine(_pct(a.pct * st));
  }
  final power = fmtNum(sim.petAssistPower(p) * a.pct);
  final hits = a.hits > 1 ? ' ×${a.hits}' : '';
  final status = switch (a.status) {
    'burn' => t.ptPlusBurn,
    'slow' => t.ptPlusSlow,
    'freeze' => t.ptPlusFreeze,
    _ => '',
  };
  return t.ptDmgLine(_pct(a.pct), '$power$hits', status);
}

/// "every 8 s".
String petEvery(L10n t, PetDef d) => t.ptEvery(d.assist.every.toStringAsFixed(0));

/// The stage multiplier as the boards write it ("×1", "×1.5", "×2.25").
String stageMultText(double m) => '×${m == m.roundToDouble() ? m.toStringAsFixed(0) : m.toString()}';

double clamp01(double v) => math.max(0.0, math.min(1.0, v));

// ------------------------------------------------------------------ small action sheet
/// One action of [actionSheet]: a label, an optional note under it, and what it does (null = off).
class SheetAction {
  final String label;
  final String? note;
  final VoidCallback? onTap;
  final bool gold;
  const SheetAction(this.label, this.onTap, {this.note, this.gold = false});
}

/// A small kit panel (rosewood, gold rim) with a title, a line of copy and up to four actions; used by
/// the plot and incubator taps (prices show only here, after the tap: no affordability hints).
Future<void> actionSheet(BuildContext context, {required String title, String? body, required List<SheetAction> actions, String? close}) {
  KitSound.play?.call('ui_open');
  return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: close ?? 'Close',
      barrierColor: K.modalDim,
      pageBuilder: (c, a1, a2) => Center(child: Container(
        width: 300,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [K.rose1, K.rose2]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: K.rose, width: 2.5),
          boxShadow: const [BoxShadow(color: K.goldRim, spreadRadius: 2), BoxShadow(color: K.shadow50, blurRadius: 30, offset: Offset(0, 10))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          St(title, size: 17, color: K.goldEdge, align: TextAlign.center),
          if (body != null) ...[
            const SizedBox(height: 8),
            RichLineLite(body, align: TextAlign.center, style: nunito(12, color: K.muted, height: 1.3)),
          ],
          const SizedBox(height: 12),
          for (final a in actions) ...[
            KitButton(
              tone: a.onTap == null ? BtnTone.off : a.gold ? BtnTone.gold : BtnTone.dark,
              height: 44,
              semantics: a.label,
              onTap: a.onTap == null
                  ? null
                  : () {
                      Navigator.of(c).pop();
                      a.onTap!();
                    },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                St(a.label, size: 13, color: a.onTap == null ? K.muted : K.white),
                if (a.note != null) Text(a.note!, style: nunito(9.5, color: K.tan, height: 1.1)),
              ]),
            ),
            const SizedBox(height: 6),
          ],
        ]),
      )),
    );
}

/// A column centred in its box that may overflow it evenly on both sides, like the boards' CSS flex
/// centring (the F38 cards pack a little more than their inner height).
class CenterCol extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  const CenterCol({super.key, required this.children, this.crossAxisAlignment = CrossAxisAlignment.center});
  @override
  Widget build(BuildContext context) => OverflowBox(maxHeight: double.infinity,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: crossAxisAlignment, children: children));
}
