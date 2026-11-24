// View helpers of the quest screens (F54 Quests, F55 Honours, F56 Ranks, F68 Mail), the F71 quest
// toast and the Next Goal bubble: localized names of quests and Path steps, reward slots, "Go there"
// targets and short times. Reads the core (sim/quests.dart, honours.dart, mail.dart, ranks.dart).

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'modal_vm.dart' show fmtInt, realmAt;
import '../modals/toast_center.dart';

/// One reward slot: rarity frame, icon (under ui/), the count chip and a name for labels.
class RewardSlot {
  final SlotRarity rarity;
  final String icon, count, name;
  const RewardSlot(this.rarity, this.icon, this.count, this.name);
}

/// "6h 12m", "6d 11h", "29d", "45m".
String fmtQuestLeft(L10n t, double seconds) {
  final s = seconds.round();
  final d = s ~/ 86400, h = (s % 86400) ~/ 3600, m = (s % 3600) ~/ 60;
  if (d > 0) return h > 0 ? t.tuDH('$d', '$h') : t.tuD('$d');
  if (h > 0) return t.tuHM('$h', '$m');
  return t.tuM('${m < 1 ? 1 : m}');
}

/// Reward counts as the boards write them: 10, 2.5K, 5K, 1.2M.
String fmtCount(double v) {
  String trim(double x) => x.toStringAsFixed(x >= 100 ? 0 : 1).replaceAll(RegExp(r'\.0$'), '');
  if (v >= 1e6) return '${trim(v / 1e6)}M';
  if (v >= 1000) return '${trim(v / 1000)}K';
  return trim(v);
}

/// "2 days ago", "3 h ago", "just now".
String fmtAgo(L10n t, double seconds) {
  final d = (seconds / 86400).floor();
  if (d >= 2) return t.mlDaysAgo('$d');
  if (d == 1) return t.mlDayAgo;
  final h = (seconds / 3600).floor();
  if (h >= 1) return t.mlHoursAgo('$h');
  return t.mlJustNow;
}

class QuestsVm {
  final GameController g;
  final L10n t;
  QuestsVm(this.g, this.t);

  Sim get sim => g.sim;
  GameState get s => g.state;

  // ------------------------------------------------------------------ names
  String dailyName(String id, int target) {
    final n = fmtInt(target.toDouble());
    return switch (id) {
      'dq_qi3' => t.qsDqQi3(n),
      'dq_tap' || 'wq_tap' => t.qsDqTap(n),
      'dq_kill' => t.qsDqKill(n),
      'dq_boss' => t.qsDqBoss(n),
      'dq_offline' => t.qsDqOffline,
      'dq_mine' => t.qsDqMine(n),
      'dq_pills' => t.qsDqPills(n),
      'dq_body' => t.qsDqBody(n),
      'dq_bath' => t.qsDqBath,
      'dq_enhance' => t.qsDqEnhance(n),
      'dq_salvage' => t.qsDqSalvage(n),
      'dq_wood' => t.qsDqWood(n),
      'dq_dungeon' => t.qsDqDungeon(n),
      'dq_fish' => t.qsDqFish(n),
      'dq_cook' => t.qsDqCook(n),
      'dq_tower' => t.qsDqTower(n),
      'dq_pet' => t.qsDqPet(n),
      'dq_field' => t.qsDqField(n),
      'dq_attempt' => t.qsDqAttempt,
      'dq_sect' => t.qsDqSect,
      'dq_restore' => t.qsDqRestore(n),
      _ => id,
    };
  }

  DailyQuestDef questDef(String id) => id.startsWith('wq_') ? weeklyQuests.firstWhere((w) => w.id == id) : dailyQuestById(id);

  String stepText(PathStep st) {
    String itemName(String id) => items[id]?.name ?? id;
    switch (st.kind) {
      case 'reach':
        final r = int.parse(st.arg);
        return t.qpReach(st.n > 1 || r == 0 ? '${realmAt(r).id} ${st.n}' : realmAt(r).name);
      case 'killsOn':
        return t.qpKillsOn('${st.n}', maps.firstWhere((m) => m.id == st.arg).name);
      case 'equipSword':
        return t.qpEquipSword;
      case 'exercise':
        return t.qpExercise(exercises[st.arg]?.name ?? st.arg);
      case 'mine':
        return t.qpMine('${st.n}', itemName(st.arg));
      case 'boss':
        final m = maps.firstWhere((m) => m.id == st.arg);
        return t.qpBoss(monsters[m.boss]?.name ?? m.name);
      case 'craft':
        return st.arg == 'foundation_pill' ? t.qpCraftFirst(itemName(st.arg)) : t.qpCraft(itemName(st.arg));
      case 'forge':
        return t.qpForge;
      case 'dungeon':
        return t.qpDungeon(dungeons.where((d) => d.id == st.arg).firstOrNull?.name ?? st.arg);
      case 'body':
        return t.qpBody(bodyStages[(st.n - 1).clamp(0, bodyStages.length - 1)].name);
      case 'trib':
        return t.qpTrib(tribulations[st.arg]?.numeral ?? '');
      case 'skill':
        return t.qpSkill(lifeSkill(st.arg).name, '${st.n}');
      case 'tower':
        return t.qpTower('${st.n}');
      case 'viewRebirth':
        return t.qpViewRebirth;
    }
    return st.kind;
  }

  /// The Next Goal bubble's two lines: a break near the middle ("Defeat the\nBamboo Viper King").
  String twoLines(String text) {
    if (text.length <= 16) return text;
    if (text.startsWith('Defeat the ')) return 'Defeat the\n${text.substring(11)}';
    final mid = text.length ~/ 2;
    var best = -1;
    for (var i = 0; i < text.length; i++) {
      if (text[i] == ' ' && (best < 0 || (i - mid).abs() < (best - mid).abs())) best = i;
    }
    return best < 0 ? text : '${text.substring(0, best)}\n${text.substring(best + 1)}';
  }

  String stepIcon(PathStep st) => switch (st.kind) {
        'reach' || 'viewRebirth' => 'kit/rewards/quest_story',
        'killsOn' || 'boss' => 'hub/act_battle',
        'equipSword' => 'items/swords/jian_t1_iron',
        'exercise' || 'body' => 'hub/act_train',
        'mine' || 'skill' => 'items/drops/pickaxe_iron',
        'craft' => 'hub/alchemy',
        'forge' => 'screens/skill_forging',
        'dungeon' => 'kit/map/node_dungeon',
        'trib' => 'kit/vfx/fx_lightning',
        'tower' => 'kit/map/node_tower',
        _ => 'kit/rewards/quest_story',
      };

  // ------------------------------------------------------------------ rewards
  /// Slots of a resolved reward. [stoneIcon]: F54 draws Spirit Stones with the stat icon, F68 with the coin.
  List<RewardSlot> slots(Map<String, double> m, {String stoneIcon = 'kit/rarity/stat_stones'}) => [
        for (final e in m.entries) ?_slot(e.key, e.value, stoneIcon),
      ];

  RewardSlot? _slot(String k, double v, String stoneIcon) {
    final n = fmtCount(v);
    final tier = tierOfRealm(s.realm);
    switch (k) {
      case 'stones':
        return RewardSlot(SlotRarity.mortal, stoneIcon, n, t.mlStones);
      case 'jade':
        return RewardSlot(SlotRarity.mortal, 'hub/cur_jade', n, t.mlJade(fmtInt(v)));
      case 'insight':
        return RewardSlot(SlotRarity.spirit, 'items/pills/pill_insight', n, t.mlInsight(n));
      case 'temper10m':
        return RewardSlot(SlotRarity.spirit, 'kit/rarity/stat_tempering', t.tuM('${(v / 60).round()}'), t.mlTemper);
      case 'karma':
        return RewardSlot(SlotRarity.heaven, 'hub/rebirth', n, t.mlKarma(n));
      case 'gear_earth':
        return RewardSlot(SlotRarity.earth, 'items/armor/robe_t$tier', n, t.mlEarthGear);
      case 'gear_heaven': // Path chapters 5-6: a Heaven-rarity item in a random slot of your tier
        return RewardSlot(SlotRarity.heaven, 'items/armor/robe_t$tier', n, t.mlHeavenGear);
      case 'weapon_spirit':
        return RewardSlot(SlotRarity.spirit, items[jianByTier[tier - 1]]!.icon, n, t.mlSpiritSword);
      case 'talisman_earth':
        return RewardSlot(SlotRarity.earth, 'items/armor/talisman_t$tier', n, t.mlEarthTalisman);
      case 'boots_spirit': // login Newcomer day 5 (content/login.dart)
        return RewardSlot(SlotRarity.spirit, 'items/armor/boots_t$tier', n, t.lgSpiritBoots);
      case 'jian_earth': // login Newcomer day 7
        return RewardSlot(SlotRarity.earth, items[jianByTier[tier - 1]]!.icon, n, t.lgEarthJian);
    }
    if (k.startsWith('cos_')) {
      // the login Monthly day-28 robe: a dye or a robe set (the icon is tinted where it is drawn, F72)
      final c = cosmeticById(k.substring(4));
      if (c == null) return null;
      return RewardSlot(SlotRarity.spirit, c.type == CosmeticType.dye ? 'items/armor/robe_t2' : 'items/armor/robe_t3', n,
          c.type == CosmeticType.dye ? t.lgDyeName(c.name) : c.name);
    }
    final d = items[k];
    if (d == null) return null;
    return RewardSlot(d.kind == ItemKind.pill ? SlotRarity.spirit : SlotRarity.mortal, d.icon, n, d.name);
  }

  /// "+2.5K" (the F71 toast's reward: the first line of the reward).
  String rewardShort(Map<String, double> m) {
    if (m.isEmpty) return '';
    final e = m.entries.first;
    return e.key == 'jade' ? t.shJadeGained(fmtNum(e.value)) : '+${fmtNum(e.value)}';
  }

  String grantText(QuestGrant gr) => [for (final x in slots(gr.items, stoneIcon: 'hub/cur_stone')) '${x.name}${x.name.contains('×') ? '' : ' ×${x.count}'}']
      .join(', ');

  // ------------------------------------------------------------------ go there
  void go(String where) {
    final sim = g.sim;
    g.audio.sfx('ui_tap');
    switch (where) {
      case 'battle':
        if (sim.battleUnlocked) {
          g.setActivity(Activity.battle);
          g.router?.go('/');
        }
      case 'boss':
        g.router?.push('/map/stage/${s.mapIdx + 1}');
      case 'meditate':
        g.setActivity(Activity.meditate);
        g.router?.go('/');
      case 'train':
        if (sim.bodyUnlocked) g.setActivity(Activity.train);
        g.router?.go('/');
      case 'mining':
        g.router?.push('/life/mining');
      case 'alchemy':
        g.router?.push('/life/alchemy');
      case 'woodcutting' || 'fishing' || 'cooking': // v1.0 life skills (screens/skill_gather.dart, skill_cooking.dart)
        g.router?.push('/life/$where');
      case 'forge':
        g.router?.push('/life/forge?tab=enhance');
      case 'salvage':
        g.router?.push('/life/forge?tab=salvage');
      case 'dungeons':
        g.router?.push('/dungeons');
      case 'rebirth':
        g.router?.push('/rebirth');
      case 'gear':
        g.router?.push('/gear');
      case 'tower':
        g.router?.push('/map');
    }
  }

  /// Where a Path step's Go! leads.
  VoidCallback stepGo(PathStep st) {
    void battleOn(String mapId) {
      final i = maps.indexWhere((m) => m.id == mapId);
      if (i < 0) return;
      if (s.mapIdx == i && sim.battleUnlocked) {
        g.setActivity(Activity.battle);
        g.router?.go('/');
      } else {
        g.audio.sfx('ui_tap');
        g.router?.push('/map/stage/${i + 1}');
      }
    }

    return switch (st.kind) {
      'killsOn' || 'boss' => () => battleOn(st.arg),
      'equipSword' => () => go('gear'),
      'exercise' || 'body' => () => go('train'),
      'mine' || 'skill' => () => go('mining'),
      'craft' => () => go('alchemy'),
      'forge' => () {
          g.audio.sfx('ui_tap');
          g.router?.push('/life/forge?tab=craft');
        },
      'dungeon' => () => go('dungeons'),
      'tower' => () => go('tower'),
      'viewRebirth' => () => go('rebirth'),
      _ => () => go('meditate'),
    };
  }

  // ------------------------------------------------------------------ toasts
  /// After a claim (with the claim sound): the rewards fly from the hero to their counters (F71A, icon
  /// and number only); the full list goes to the toast log.
  void claimed(QuestGrant gr) {
    if (gr.isEmpty) {
      g.act((_) {}, sfx: 'ui_claim');
      return;
    }
    g.act((sm) => sm.notice('claim', '', {'detail': t.qsGot(grantText(gr))}), sfx: 'ui_claim');
    final c = g.modals.toasts;
    c.gainAll([
      for (final x in slots(gr.items, stoneIcon: 'hub/cur_stone'))
        (icon: Art.ui(x.icon), amount: '+${x.count}', label: x.name,
            target: x.icon == 'hub/cur_stone' ? 'stones' : x.icon == 'hub/cur_jade' ? 'jade' : null, color: K.cream),
    ]);
  }
}

/// The F71 "Quest complete" line for a live toast {kind, id}: `Defeat 200 monsters · <g>+2.5K</g>`.
String questToastLine(GameController g, L10n t, Map<String, dynamic> q) {
  final vm = QuestsVm(g, t);
  final sim = g.sim;
  final id = '${q['id']}';
  switch (q['kind']) {
    case 'daily' || 'weekly':
      final list = q['kind'] == 'daily' ? sim.q.daily : sim.q.weekly;
      final x = list.where((s) => s.id == id).firstOrNull;
      if (x == null) return '';
      return '${vm.dailyName(x.id, x.target)} · <g>${vm.rewardShort(x.reward)}</g>';
    case 'path':
      final st = sim.pathStepByKey(id);
      return st == null ? '' : '${vm.stepText(st)} · <g>${vm.t.shJadeGained('$pathStepJade')}</g>';
    default:
      final a = achievements.where((x) => x.id == id).firstOrNull;
      return a == null ? '' : '${a.name} · <g>${a.bonus}</g>';
  }
}

/// Claim › on the F71 toast: claims that quest / step / achievement.
void questToastClaim(GameController g, L10n t, Map<String, dynamic> q) {
  final vm = QuestsVm(g, t);
  final id = '${q['id']}';
  late QuestGrant r;
  g.act((sm) {
    switch (q['kind']) {
      case 'daily':
        r = sm.claimDaily(sm.q.daily.indexWhere((x) => x.id == id));
      case 'weekly':
        r = sm.claimWeekly(sm.q.weekly.indexWhere((x) => x.id == id));
      case 'path':
        r = sm.claimPathStep(id);
      case 'achievement':
        r = sm.claimAchievement(id);
      default:
        r = QuestGrant.none; // a fixture toast
    }
  });
  vm.claimed(r);
}

/// F71A Quest complete: a progress strip (seal 完; honours 榮) with a Claim pill; a tap claims it.
void pushQuestToast(GameController g, Map<String, dynamic> q) {
  final honour = !const {'daily', 'weekly', 'path'}.contains(q['kind']);
  g.modals.toasts.push(SealToast(ToastTier.progress, honour ? '榮' : '完', '',
      key: 'quest|${q['kind']}|${q['id']}',
      textOf: (t) => honour ? t.toastHonourDone : t.toastQuestDone,
      semanticsOf: (t) => t.toastQuestLabel(questToastLine(g, t, q).replaceAll(RegExp(r'</?\w>'), '')),
      actionOf: (t) => t.toastClaim,
      onTap: (c) => questToastClaim(g, L10n.of(c), q)));
}
