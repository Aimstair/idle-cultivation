// View model of the activity screens (F01 Hub, F02 Train): everything they display, read from the
// current core in one place. Values the core has no system for yet are marked STUB(core) and return
// a neutral value (no badge, no tag); the lead wires them when the systems land.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/prefs.dart';
import '../kit/art.dart';
import '../kit/tokens.dart';
import 'board_fixture.dart';

class GoalVm {
  final String text, count;
  final double progress;
  final int? rewardJade;
  final void Function() go;
  const GoalVm(this.text, this.progress, this.count, this.rewardJade, this.go);
}

class StageVm {
  final String name, hanzi;
  const StageVm(this.name, this.hanzi);
}

class ExerciseVm {
  final String id, name, icon;
  final int mastery;
  final bool active, focus, unlocked;
  final String unlockStage;
  const ExerciseVm(this.id, this.name, this.icon, this.mastery, this.active, this.focus, this.unlocked, this.unlockStage);
}

class ConsumableVm {
  final String id, name, icon;
  final int owned;
  final bool active;
  final double mult;
  final int minutesLeft;
  const ConsumableVm(this.id, this.name, this.icon, this.owned, {this.active = false, this.mult = 1, this.minutesLeft = 0});
}

class PlayVm {
  final GameController g;
  final L10n t;
  final BoardFixture? fx;
  PlayVm(this.g, this.t) : fx = BoardFixture.of(g);

  GameState get s => g.state;
  Sim get sim => g.sim;

  // ------------------------------------------------------------------ top bar
  String get portrait => Art.char(s.female ? 'hero_f_portrait' : 'hero_m_portrait');
  /// The brush name picked at creation (F63, AppPrefs); the sample hero Lin Yue is 林月.
  String get nameHanzi => AppPrefs.i.nameHanzi.isNotEmpty ? AppPrefs.i.nameHanzi : (s.name == 'Lin Yue' ? '林月' : '');
  String get name => s.name;
  String get realm => '${realms[s.realm].name} ${s.level}';
  String get realmSeal => realms[s.realm].hanzi;
  String get stones => fmtNum(s.stones);
  String get jade => '${s.jade}';

  // ------------------------------------------------------------------ rails
  /// STUB(core): Alchemy ready count (finished brews / idle furnace), Mail unread, Quests claimable,
  /// Daily Chest ready (FREE on Shop), the running event's countdown, the Starter offer still open.
  String? get alchemyBadge => fx?.alchemyBadge;
  String? get mailBadge => fx?.mailBadge;
  String? get questsBadge => fx?.questsBadge;
  /// FREE on Shop: the Daily Chest can be opened now (F50).
  bool get shopFree => fx?.shopFree ?? sim.adBlockReason('daily_chest') == null;
  String? get eventChip => fx?.eventChip;
  /// The Starter rail icon stays until the pack is bought (F52).
  bool get starterOffer => !s.starterBought;

  /// "!" on Gear when the bag holds an unequipped piece of a higher rarity than the equipped one.
  bool get gearBadge {
    for (final it in s.bag) {
      if (!it.isGear || s.equipped.values.contains(it.uid)) continue;
      final cur = sim.equippedItem(it.def.kind);
      if (cur == null || it.rarity.index > cur.rarity.index) return true;
    }
    return false;
  }

  bool reached(String unlockId) {
    final u = unlockById(unlockId);
    return ladderPos(s.realm, s.level) >= ladderPos(u.realm, u.level);
  }

  bool get petsUnlocked => reached('pets');
  String get petsAt => unlockById('pets').at; // "NS 1"

  // ------------------------------------------------------------------ next goal (M0 chain until the main quest lands)
  /// STUB(core): the main-quest step. Until quests exist this walks the M0 chain (battle unlock, the
  /// three zones and the boss of map 1, the next realm). The reward is unknown without quests.
  GoalVm get goal {
    void battle() => g.setActivity(Activity.battle);
    void meditate() => g.setActivity(Activity.meditate);
    if (fx?.goalBoss != null) {
      return GoalVm(t.goalDefeatBoss(fx!.goalBoss!), fx!.goalDone! / fx!.goalOf!, '${fx!.goalDone}/${fx!.goalOf}', fx!.goalReward, battle);
    }
    if (!sim.battleUnlocked) {
      return GoalVm(t.goalReachBattle('${realms[0].name} 5'), s.level / 5, '${s.level}/5', null, meditate);
    }
    for (var z = 0; z < 3; z++) {
      if (s.zoneWins[z] < winsToClear) {
        return GoalVm(t.goalClearZone(map1.zones[z].name, map1.name), s.zoneWins[z] / winsToClear, '${s.zoneWins[z]}/$winsToClear', null, battle);
      }
    }
    if (!s.bossCleared) return GoalVm(t.goalDefeatBoss(monsters[map1.boss]?.name ?? ''), 3 / 4, '3/4', null, battle);
    final next = s.realm + 1 < realms.length ? realms[s.realm + 1] : realmBeyond;
    return GoalVm(t.goalReachRealm(next.name), s.level / 9, '${s.level}/9', null, meditate);
  }

  // ------------------------------------------------------------------ Qi (Hub)
  double get qi => s.qi;
  double get qiMax => s.qiMax;
  double get qiRate => fx?.qiRate ?? sim.qiRateNow;
  GroundDef get meditateGround => sim.activeGround('meditate');
  double get meditateMult => sim.groundEffMult(meditateGround);
  String get meditateArt => Art.bg(meditateGround.art.replaceFirst('bg/', ''));
  /// The ribbon's short name: the board writes "Moonlit Lake" for Moonlit Lake Pavilion; longer
  /// names shrink to fit.
  String get meditateRibbonName => const {'moonlit_lake_pavilion': 'Moonlit Lake'}[meditateGround.id] ?? meditateGround.name;
  /// The site's element glyph (水 Water); grounds without an element show 静 (stillness).
  String get meditateGlyph => elemHanzi[meditateGround.element]?.isNotEmpty == true ? elemHanzi[meditateGround.element]! : '静';

  /// The plaque destination: the next level, or at level 9 the realm behind the gate.
  String get qiDestination => s.level < 9 ? '${realms[s.realm].name} ${s.level + 1}' : (sim.gateRealm?.name ?? '');

  /// STUB(core): "shown on first use" needs a tutorial flag; for now the hint shows until the first tap
  /// of the session (`lastTapAt` is not saved).
  bool get showTapHint => s.lastTapAt < 0;

  // ------------------------------------------------------------------ body (Train)
  StageVm stage(int i) {
    if (i < 0) return StageVm(t.mortalBody, '凡体');
    if (i < bodyStages.length) return StageVm(bodyStages[i].name, bodyStages[i].hanzi);
    // past the M1 ceiling: Jade Flesh (00-Registry hanzi 玉肌; the core has none yet)
    return StageVm(bodyStageBeyond.name, bodyStageBeyond.hanzi.isEmpty ? '玉肌' : bodyStageBeyond.hanzi);
  }

  int get bodyStage => s.bodyStage;
  bool get bodyUnlocked => sim.bodyUnlocked;
  int get layer => bodyUnlocked ? s.bodyLayer : 0;
  String get bodyTitle => bodyUnlocked ? '${stage(s.bodyStage).name} ${s.bodyLayer}' : t.mortalBody;
  double get hp => s.hp;
  double get hpMax => sim.hpMaxEff;
  double get temperRateNow => fx?.temperRate ?? sim.temperNow;
  /// Total Tempering multiplier over the stage/layer base (ground × exercise × bath × stages × injuries).
  double get temperMult {
    final base = bodyUnlocked ? temperRate(s.bodyStage, s.bodyLayer) : mortalTemper;
    return base <= 0 ? 1 : sim.temperNow / base;
  }

  GroundDef get trainGround => sim.activeGround('train');
  double get trainMult => sim.groundEffMult(trainGround);
  String get trainArt => Art.bg(trainGround.art.replaceFirst('bg/', ''));

  String get bodyDestination {
    if (!bodyUnlocked) return bodyStages.first.name;
    if (s.bodyLayer < 9) return '${stage(s.bodyStage).name} ${s.bodyLayer + 1}';
    return (sim.nextBodyStage ?? bodyStageBeyond).name;
  }

  List<ExerciseVm> get exerciseRow => [
        for (final e in exercises.values)
          ExerciseVm(e.id, e.name, Art.ui('screens/${e.icon}'), sim.masteryLevel(e.id), s.exercise == e.id, trainGround.focus == e.id,
              sim.exerciseUnlocked(e.id), stage(e.unlockStage).name),
      ];

  /// The bath slot: the running bath, else the best unlocked bath (Purple Cloud from Silver Marrow).
  ConsumableVm get bath {
    final a = sim.activeBath;
    if (a != null) {
      return ConsumableVm(a.id, a.name, Art.ui(items[a.id]?.icon ?? 'items/pills/bath_medicinal'), sim.count(a.id),
          active: true, mult: a.temperMult, minutesLeft: (s.bathLeft / 60).ceil());
    }
    var pick = baths.values.first;
    for (final b in baths.values) {
      if (sim.bathUnlocked(b.id) && sim.count(b.id) > 0) pick = b;
    }
    return ConsumableVm(pick.id, pick.name, Art.ui(items[pick.id]?.icon ?? 'items/pills/bath_medicinal'), sim.count(pick.id), mult: pick.temperMult);
  }

  /// The beast-blood slot: the highest-tier blood owned, else the blood of the current stage's tier.
  ConsumableVm get blood {
    final ids = bloodTiers.keys.toList()..sort((a, b) => bloodTiers[b]!.compareTo(bloodTiers[a]!));
    var id = ids.firstWhere((i) => sim.count(i) > 0, orElse: () => '');
    if (id.isEmpty) {
      final tier = bodyStageTier(s.bodyStage.clamp(0, 9));
      id = bloodTiers.entries.firstWhere((e) => e.value == tier, orElse: () => bloodTiers.entries.first).key;
    }
    final def = items[id];
    return ConsumableVm(id, def?.name ?? id, Art.ui(def?.icon ?? 'items/drops/drop_viper_blood'), sim.count(id));
  }

  // ------------------------------------------------------------------ activity tiles
  /// Map short name + zone ("Grove Z2"; the board's "Peak Z2" is Thunder Peak).
  String get battleChip {
    if (!sim.battleUnlocked) return t.realmShort(realms[0].id, '5');
    if (fx?.battleChip != null) return fx!.battleChip!;
    final short = map1.name.split(' ').last;
    return s.zone >= 3 ? t.bossChip(short) : t.zoneChip(short, '${s.zone + 1}');
  }

  String get battleWhere => '${map1.name} ${s.zone >= 3 ? '' : 'Z${s.zone + 1}'}'.trim();
  bool get battleLocked => !sim.battleUnlocked;
  bool get trainLocked => !sim.bodyUnlocked;
  String get trainLockChip => t.realmShort(realms[1].id, '1');
}
