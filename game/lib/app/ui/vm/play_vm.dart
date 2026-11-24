// View model of the activity screens (F01 Hub, F02 Train): everything they display, read from the
// current core in one place. Values the core has no system for yet are marked STUB(core) and return
// a neutral value (no badge, no tag); the lead wires them when the systems land.

import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/art.dart';
import '../kit/tokens.dart';
import 'board_fixture.dart';
import 'modal_vm.dart' show realmAt;
import 'onboarding.dart';
import 'quests_vm.dart' show QuestsVm;
import 'cosmetics_vm.dart' show fmtLeft;
import 'hero_look.dart';
import '../screens/f63_create.dart' show brushOf;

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
  /// The round portrait: the realm robe's stand in the worn dye (vm/hero_look.dart).
  String get portrait => heroLook(sim, 'portrait').path;
  /// The brush name picked at creation (F63, saved); an older save's name is matched against the brush lists.
  String get nameHanzi => s.nameHanzi.isNotEmpty ? s.nameHanzi : (brushOf(s.name)?.$1 ?? '');
  String get name => s.name;
  String get realm => '${realms[s.realm].name} ${s.level}';
  String get realmSeal => realms[s.realm].hanzi;
  String get stones => fmtNum(s.stones);
  String get jade => '${s.jade}';

  // ------------------------------------------------------------------ rails
  /// Alchemy (the life-skills rail, F40): open worker slots standing idle (no job queued), so a finished
  /// brew or an empty furnace shows. Brews go straight to the bag, so idle slots are what needs a tap.
  String? get alchemyBadge {
    if (fx != null) return fx!.alchemyBadge;
    final idle = sim.workerViews.where((w) => w.open && w.job == null).length;
    return idle > 0 ? '$idle' : null;
  }
  /// Mail: unread letters (sim/mail.dart). Quests: everything claimable, achievements included (sim/quests.dart).
  String? get mailBadge => fx?.mailBadge ?? (sim.mailUnread > 0 ? '${sim.mailUnread}' : null);
  String? get questsBadge => fx?.questsBadge ?? (sim.unclaimedRewards > 0 ? '${sim.unclaimedRewards}' : null);
  /// FREE on Shop: the Daily Chest can be opened now (F50).
  bool get shopFree => fx?.shopFree ?? sim.adBlockReason('daily_chest') == null;
  /// The running event's countdown (F58; sim/cosmetics.dart).
  String? get eventChip => fx?.eventChip ?? (sim.eventActive ? fmtLeft(t, sim.eventMsLeft) : null);
  /// The launch event's lanterns hang on the Hub while the event runs (13-Sect-Events §2).
  bool get eventLanterns => sim.hubLanterns;
  /// The Starter rail icon stays until the pack is bought (F52); no offers in the first 10 minutes of
  /// play (05-Monetization guardrails).
  bool get starterOffer => !s.starterBought && (g.demoMode || s.playSeconds >= adMinPlaySeconds);

  /// The side rails stay hidden during the first tutorial steps (F64 board: First breath, Breakthrough,
  /// Chaining); each icon then appears when its system unlocks (00-Registry §1, 14-UI-Tutorial §1.3).
  bool get railsShown => s.tutorialDone || s.tutorialStep >= 3;
  bool get mapRail => reached('combat_maps');
  bool get alchemyRail => reached('mining');
  bool get gearRail => reached('equipment');
  bool get rebirthRail => reached('rebirth');
  /// Quests (F54) is an M2 system; its icon stands as on the board from Daily Quests' unlock (FE 1).
  bool get questsRail => reached('daily_quests');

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

  bool get petsUnlocked => sim.petsUnlocked; // by the deepest realm reached (pets are kept through Rebirth; sim/pets.dart)
  String get petsAt => unlockById('pets').at; // "NS 1"

  // ------------------------------------------------------------------ next goal
  /// The Next Goal bubble (14-UI-Tutorial §1.2): "Open your meridians" at MO 1 (F64), then the current step
  /// of the Path of Cultivation (11-Quests §3) with its progress, ×25 Jade and Go! target. Once the chain in
  /// this build is done, the goal falls back to the derived chain: each combat map in order (defeat its
  /// boss, progress = zones cleared of 3), or the next unlock (00-Registry §1), without a reward.
  GoalVm get goal {
    void battle() => g.setActivity(Activity.battle);
    void meditate() => g.setActivity(Activity.meditate);
    if (fx?.goalBoss != null) {
      return GoalVm(t.goalDefeatBoss(monsters[fx!.goalBoss!]?.name ?? fx!.goalBoss!), fx!.goalDone! / fx!.goalOf!, '${fx!.goalDone}/${fx!.goalOf}', fx!.goalReward, battle);
    }
    final cur = ladderPos(s.realm, s.level);
    if (cur == 0) return GoalVm(t.goalOpenMeridians, 0, '0/1', null, meditate);
    // the Path of Cultivation (11-Quests §3): the main-quest step, its progress, ×25 Jade and Go! (sim/quests.dart)
    final step = sim.pathCurrent;
    if (step != null) {
      final qv = QuestsVm(g, t);
      final (v, tg) = sim.pathProgress(step.$2);
      return GoalVm(qv.twoLines(qv.stepText(step.$2)), tg <= 0 ? 0 : (v / tg).clamp(0.0, 1.0), '${v.floor()}/${tg.round()}', pathStepJade,
          qv.stepGo(step.$2));
    }
    if (!sim.battleUnlocked) {
      return GoalVm(t.goalReachBattle('${realms[0].name} 5'), s.level / 5, '${s.level}/5', null, meditate);
    }
    final next = unlocks.where((u) => u.shipped && u.card && ladderPos(u.realm, u.level) > cur).firstOrNull;
    GoalVm reach(int realm, int level, [UnlockDef? u]) {
      final same = realm == s.realm;
      final of = same ? level : 9; // across a realm gate: this realm's levels first
      final text = u != null ? t.goalUnlockAt(u.at, u.name) : t.goalReachRealm(level > 1 ? '${realmAt(realm).name} $level' : realmAt(realm).name);
      return GoalVm(text, (s.level / of).clamp(0.0, 1.0), '${s.level}/$of', null, meditate);
    }
    for (var i = 0; i < maps.length; i++) {
      if (sim.bossClearedOn(i)) continue;
      final m = maps[i];
      final need = ladderPos(m.minRealm, m.minLevel);
      if (cur >= need && sim.mapUnlocked(i)) {
        final k = sim.zonesCleared(i);
        final w = sim.winsOn(i);
        final part = k < 3 ? w[k] / winsToClear : 0.0;
        return GoalVm(t.goalDefeatBoss(monsters[m.boss]?.name ?? m.name), ((k + part) / 3).clamp(0.0, 1.0), '$k/3', null,
            () => s.mapIdx == i ? battle() : g.router?.push('/map/stage/${i + 1}'));
      }
      if (next != null && ladderPos(next.realm, next.level) <= need) return reach(next.realm, next.level, next);
      return reach(m.minRealm, m.minLevel);
    }
    if (next != null) return reach(next.realm, next.level, next);
    final nr = s.realm + 1 < realms.length ? realms[s.realm + 1] : realmBeyond;
    return GoalVm(t.goalReachRealm(nr.name), s.level / 9, '${s.level}/9', null, meditate);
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
  String get meditateRibbonName =>
      (ContentText.lang == 'en' ? const {'moonlit_lake_pavilion': 'Moonlit Lake'}[meditateGround.id] : null) ?? meditateGround.name;
  /// The site's element glyph (水 Water); grounds without an element show 静 (stillness).
  String get meditateGlyph => elemHanzi[meditateGround.element]?.isNotEmpty == true ? elemHanzi[meditateGround.element]! : '静';

  /// The plaque destination: the next level, or at level 9 the realm behind the gate.
  String get qiDestination => s.level < 9 ? '${realms[s.realm].name} ${s.level + 1}' : (sim.gateRealm?.name ?? '');

  /// The tap hint shows until the first tap on this screen (saved flags 'tap_qi' / 'tap_train', set by
  /// HeroTap), and not while a tutorial step draws its own pointer.
  bool get showTapHint =>
      !s.tipsSeen.contains(s.activity == Activity.train ? 'tap_train' : 'tap_qi') && ShellDirector.current?.step == null;

  // ------------------------------------------------------------------ body (Train)
  StageVm stage(int i) {
    if (i < 0) return StageVm(t.mortalBody, '凡体');
    if (i < bodyStages.length) return StageVm(bodyStages[i].name, bodyStages[i].hanzi);
    // past the v1.0 ceiling (Golden Body 9): the sealed Diamond Vajra Body
    return StageVm(bodyStageBeyond.name, bodyStageBeyond.hanzi);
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
  /// The current combat map's short name + zone ("Grove Z2"; the board's "Peak Z2" is Thunder Peak).
  MapDef get _map => maps[s.mapIdx.clamp(0, maps.length - 1)];
  String get battleChip {
    if (!sim.battleUnlocked) return t.realmShort(realmAbbr(0), '5');
    // the board's "Peak Z2" (English short form; other languages name the map: Thunder Peak, zone 2)
    if (fx?.battleChip != null) return ContentText.lang == 'en' ? fx!.battleChip! : t.zoneChip(maps[5].name, '2');
    final short = _map.name.split(' ').last;
    return s.zone >= 3 ? t.bossChip(short) : t.zoneChip(short, '${s.zone + 1}');
  }

  String get battleWhere => s.zone >= 3 ? _map.name : t.zoneChip(_map.name, '${s.zone + 1}');
  bool get battleLocked => !sim.battleUnlocked;
  bool get trainLocked => !sim.bodyUnlocked;
  String get trainLockChip => t.realmShort(realmAbbr(1), '1');
}
