// The Hub's status row under the profile plaque (F01, 14-UI-Tutorial §1.9): the buff chip (the buff that
// ends first: its icon and timer, "+N" more) opens the Active buffs sheet (every pill, meal, boost, bath and
// the Monthly Jade Card with its source, effect and time left; injuries apart as debuffs); the injury chip
// stays next to it. And the launch event's lanterns hanging from the Next Goal sign (13-Sect-Events §2,
// "lanterns hang along the stairs to the Hub"), shown only while the event runs.

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../sheets.dart';
import '../vm/board_fixture.dart' show BoardFixture;
import '../vm/cosmetics_vm.dart' show fmtLeft;
import '../vm/modal_vm.dart' show injuryEffectLine;
import 'cosm_common.dart' show SwayLantern;

/// The icon of a buff (its item; the boosts as on F57; the card = Jade; an injury = the cracked orb).
String buffIcon(ActiveBuff b) => switch (b.source) {
      BuffSource.pill || BuffSource.meal || BuffSource.bath => Art.ui(items[b.id]?.icon ?? 'items/pills/pill_qi_gathering'),
      BuffSource.boost => Art.ui(const {
            'qi_surge': 'hub/act_cultivate',
            'temper_surge': 'hub/act_train',
            'fortune_charm': 'hub/cur_stone',
            'artisan_focus': 'screens/skill_forging',
          }[b.id] ??
          'hub/act_cultivate'),
      BuffSource.card => Art.ui('hub/cur_jade'),
      BuffSource.injury => Art.ui('kit/status/st_injury'),
    };

/// The buff's name in the player's language.
String buffName(L10n t, ActiveBuff b) => switch (b.source) {
      BuffSource.boost => switch (b.id) {
          'qi_surge' => t.shQiSurge,
          'temper_surge' => t.shTemperSurge,
          'fortune_charm' => t.shFortune,
          _ => t.shArtisan,
        },
      BuffSource.card => t.shMonthlyTitle,
      BuffSource.injury => b.id == InjuryType.qiDeviation.name ? t.injQiDeviation('${b.stacks}') : t.injInternal('${b.stacks}'),
      _ => items[b.id]?.name ?? b.id,
    };

/// "+50% Qi rate · +15% ATK", "×2 Tempering"; an injury's own line.
String buffEffect(L10n t, ActiveBuff b) {
  if (b.debuff) {
    final n = b.stacks;
    return injuryEffectLine(t, b.id == InjuryType.qiDeviation.name ? InjuryType.qiDeviation : InjuryType.internalInjury, n);
  }
  String v(BuffEffect e) => e.mult ? '×${_num(e.value)}' : '+${_num(e.value * 100)}%';
  return [for (final e in b.effects) t.bfEffect(v(e), e.stat)].join(' · ');
}

String _num(double x) => x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1);

String _src(L10n t, ActiveBuff b) => t.bfSource(b.source.name);

String _left(L10n t, ActiveBuff b) => fmtLeft(t, math.max(60000, (b.secondsLeft * 1000).ceil()));

/// The status row at (40, 63): the buff chip (Hub only, hidden when no buff runs) and the injury chip.
List<Widget> statusRow(BuildContext context, GameController g, {bool buffs = true}) {
  final list = buffs ? g.sim.activeBuffs : const <ActiveBuff>[];
  final n = g.state.injuries.length;
  if (list.isEmpty && n == 0) return const [];
  final t = L10n.of(context);
  return [
    // 4 px up from the board so its tap box (with the 4 px padding) ends 2 px above the Map rail at y 90
    Positioned(left: 40, top: 59, child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (list.isNotEmpty) BuffChip(g, list),
      if (list.isNotEmpty && n > 0) const SizedBox(width: 4),
      if (n > 0)
        Pressable(
          onTap: () => showInjuries(context, g),
          semantics: t.injuriesLabel('$n'),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 4),
              child: KitPill(height: 20, padding: const EdgeInsets.fromLTRB(3, 0, 6, 0), gap: 2,
                  children: [KitImage(Art.ui('kit/status/st_injury'), width: 14, height: 14), St('×$n', size: 10, color: K.hp1)])),
        ),
    ])),
  ];
}

/// The buff chip: the first buff to end (icon + time left), "+N" for the others; tap = the sheet.
class BuffChip extends StatefulWidget {
  final GameController g;
  final List<ActiveBuff> buffs;
  const BuffChip(this.g, this.buffs, {super.key});

  @override
  State<BuffChip> createState() => _BuffChipState();
}

class _BuffChipState extends State<BuffChip> {
  @override
  void initState() {
    super.initState();
    if (BoardFixture.openBuffs) {
      BoardFixture.openBuffs = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showBuffs(context, widget.g);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final b = widget.buffs.first, more = widget.buffs.length - 1;
    return Pressable(
      onTap: () => showBuffs(context, widget.g),
      sound: null, // the sheet plays ui_open
      semantics: t.bfChipLabel(widget.buffs.length, _left(t, b)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: KitPill(height: 20, padding: const EdgeInsets.fromLTRB(2, 0, 6, 0), gap: 3,
            extraShadow: const [BoxShadow(color: Color(0x663FC79A), blurRadius: 6)],
            children: [
              KitImage(buffIcon(b), width: 16, height: 16),
              St(_left(t, b), size: 10, color: K.jade1),
              if (more > 0) St('+$more', size: 10, color: K.goldEdge),
            ]),
      ),
    );
  }
}

/// The Active buffs sheet: buffs (soonest to end first), then the injuries; tap an injury for its cure.
Future<void> showBuffs(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).bfTitle, (c) {
      final t = L10n.of(c);
      final buffs = g.sim.activeBuffs, debuffs = g.sim.activeDebuffs;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (buffs.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(t.bfNone, style: nunito(12.5, color: K.muted))),
        for (final b in buffs) _BuffRow(b, t),
        if (debuffs.isNotEmpty) ...[
          const SizedBox(height: 8),
          St(t.injuriesTitle, size: 14, color: K.hp1),
          const SizedBox(height: 4),
          for (final b in debuffs)
            Pressable(onTap: () {
              Navigator.of(c).pop();
              showInjuries(context, g);
            }, semantics: t.bfRowLabel(buffName(t, b), buffEffect(t, b), _left(t, b)), child: _BuffRow(b, t)),
        ],
      ]);
    }, width: 344);

class _BuffRow extends StatelessWidget {
  final ActiveBuff b;
  final L10n t;
  const _BuffRow(this.b, this.t);
  @override
  Widget build(BuildContext context) {
    final bad = b.debuff;
    final row = Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
      decoration: BoxDecoration(
        color: bad ? const Color(0x4D5A0A04) : const Color(0x591A0804),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: bad ? const Color(0xFFA81A0E) : const Color(0xFF8A5A1E), width: 1.5),
      ),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: const Color(0xFF1A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.goldRim, width: 1.5)),
          child: KitImage(buffIcon(b), width: 30, height: 30),
        ),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Flexible(child: Text(buffName(t, b), maxLines: 1, overflow: TextOverflow.ellipsis, style: baloo(13.5, color: K.cream, height: 1.15))),
            if (!bad) ...[
              const SizedBox(width: 6),
              PlaqueBox(
                tone: ShapeTone.well,
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(_src(t, b), maxLines: 1, style: nunito(9.5, color: K.jade1, height: 1.2)),
              ),
            ],
          ]),
          const SizedBox(height: 2),
          Text(buffEffect(t, b), maxLines: 2, overflow: TextOverflow.ellipsis,
              style: nunito(11, color: bad ? K.hpText : K.muted, height: 1.2)),
        ])),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          St(_left(t, b), size: 13, color: bad ? K.hp1 : K.jade1),
          Text(bad ? t.bfHeals : t.bfLeftShort, style: nunito(9.5, color: K.dim, height: 1.2)),
        ]),
      ]),
    );
    return bad ? row : Semantics(label: t.bfRowLabel(buffName(t, b), buffEffect(t, b), _left(t, b)), excludeSemantics: true, child: row);
  }
}

/// The launch event's two lanterns, hung by red cords from under the Next Goal sign, either side of the head (x 139
/// and 251, 2026-11-29: clear of the hero's head and of the Qi reading and gauge at x 266+; the Hub hides them while
/// the first-use tap hint sits under the sign); decoration only, swaying unless Reduce Motion is on.
class HubLanterns extends StatelessWidget {
  const HubLanterns({super.key});
  static const _at = <(double, double, double)>[(139, 218, 0), (251, 224, 1.3)]; // cord x, lantern top, sway delay
  static const size = 28.0;
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Stack(clipBehavior: Clip.none, children: [
        for (final (x, top, d) in _at) ...[
          Positioned(left: x - .75, top: 160, width: 1.5, height: top - 158, child: const ColoredBox(color: Color(0xFF7A1A0C))),
          Positioned(left: x - size / 2, top: top, child: SwayLantern(size, delay: d)),
        ],
      ]));
}
