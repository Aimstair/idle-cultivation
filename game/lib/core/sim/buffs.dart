// Active buffs (pure; the Hub's buff chip and sheet, 14-UI-Tutorial §1.9): one list of every timed bonus
// the game runs (pill buffs, the meal, the Jade/ad boosts, the running bath, the Monthly Jade Card) and,
// apart, the injuries (debuffs). Read-only views over GameState.buffs, bath, monthlyUntilMs, injuries.
part of '../sim.dart';

enum BuffSource { pill, meal, boost, bath, card, injury }

/// One effect of a buff: +[value] on [stat] (0.5 = +50%), or ×[value] when [mult].
/// Stats: qi | atk | def | spd | hp | all | critDmg | gather | fire | temper | stones | life.
class BuffEffect {
  final String stat;
  final double value;
  final bool mult;
  const BuffEffect(this.stat, this.value, {this.mult = false});
}

class ActiveBuff {
  /// Item id (pill, meal, bath), boost id ('qi_surge' ...), 'monthly_card', or the injury type's name.
  final String id;
  final BuffSource source;
  final double secondsLeft;
  final List<BuffEffect> effects;
  /// Injury stacks (1 for buffs).
  final int stacks;
  const ActiveBuff(this.id, this.source, this.secondsLeft, this.effects, {this.stacks = 1});
  bool get debuff => source == BuffSource.injury;
}

/// What each boost multiplies (content/cosmetics.dart `boosts`).
const boostStats = {'qi_surge': 'qi', 'temper_surge': 'temper', 'fortune_charm': 'stones', 'artisan_focus': 'life'};

extension SimBuffs on Sim {
  /// Every running buff, the one that ends first leading (the Hub chip shows its timer).
  List<ActiveBuff> get activeBuffs {
    final out = <ActiveBuff>[];
    s.buffs.forEach((id, left) {
      if (left <= 0) return;
      if (id.startsWith(mealBuffPrefix)) {
        final r = cookRecipes[id.substring(mealBuffPrefix.length)];
        if (r == null) return;
        final pow = s.buffPow[id] ?? 1;
        out.add(ActiveBuff(r.id, BuffSource.meal, left, [for (final e in r.buff.entries) BuffEffect(e.key, e.value * pow)]));
        return;
      }
      final pill = pillBuffs[id];
      if (pill != null) {
        out.add(ActiveBuff(id, BuffSource.pill, left, [BuffEffect(pill.stat, s.buffPow[id] ?? pill.value)]));
        return;
      }
      final boost = boosts[id];
      if (boost != null) {
        out.add(ActiveBuff(id, BuffSource.boost, left, [BuffEffect(boostStats[id] ?? 'qi', id == 'qi_surge' ? qiSurgeMult : boost.mult, mult: true)]));
      }
    });
    final bath = activeBath;
    if (bath != null) out.add(ActiveBuff(bath.id, BuffSource.bath, s.bathLeft, [BuffEffect('temper', bath.temperMult, mult: true)]));
    if (monthlyActive) {
      out.add(ActiveBuff('monthly_card', BuffSource.card, (s.monthlyUntilMs - clock()) / 1000, const [BuffEffect('qi', monthlyCardQi)]));
    }
    out.sort((a, b) => a.secondsLeft.compareTo(b.secondsLeft));
    return out;
  }

  /// The injuries, one row per type: stacks and the time until the last stack heals.
  List<ActiveBuff> get activeDebuffs => [
        for (final type in InjuryType.values)
          if (stacks(type) > 0)
            ActiveBuff(type.name, BuffSource.injury,
                s.injuries.where((i) => i.type == type).fold(0.0, (m, i) => math.max(m, i.remaining)), const [], stacks: stacks(type)),
      ];
}
