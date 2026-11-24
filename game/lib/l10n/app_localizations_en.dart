// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get lcTitle => 'Idle Cultivation';

  @override
  String get lcTagline => 'BECOME THE STRONGEST AGAIN';

  @override
  String get lcBanner => '聚气 · Gathering qi';

  @override
  String get lcStatusSave => 'Recalling your path…';

  @override
  String get lcStatusScene => 'Opening the meridians…';

  @override
  String get lcStatusScreen => 'Circulating qi…';

  @override
  String get lcStatusSound => 'Tuning the guqin…';

  @override
  String get lcStatusDone => 'Qi gathered';

  @override
  String get lcStatusSlow => 'Still gathering… slow connection';

  @override
  String get lcStatusFailed => 'Can\'t reach the sect';

  @override
  String get lcRetry => 'Retry';

  @override
  String lcLoadingLabel(String pct) {
    return 'Loading, $pct percent';
  }

  @override
  String get lcTipSeal => '诀';

  @override
  String get lcTip1 =>
      'Every tap is one second of meditation. Tap often, cultivate faster.';

  @override
  String get lcTip2 =>
      'Win 20 fights to clear a zone. Clearing Zone 3 calls out the boss.';

  @override
  String get lcTip3 =>
      'Losing a fight resets the zone to 0/20. Retreating keeps your progress.';

  @override
  String lcTip4(String h, String cave) {
    return 'Away from the game, you keep cultivating for up to $h hours ($cave with the Immortal Cave).';
  }

  @override
  String get lcTip5 =>
      'A failed breakthrough roll gives Insight, and the next try is more likely to succeed.';

  @override
  String get lcTip6 =>
      'A better Cultivation Ground multiplies your Qi. Choose one on the map.';

  @override
  String get lcTip7 =>
      'Training tempers the body: every new layer raises your HP.';

  @override
  String get lcTip8 =>
      'Set a Routine and your cultivator fights, trains and rests without you.';

  @override
  String get lcEnterGlyph => '入定';

  @override
  String get lcEnter => 'Tap to enter';

  @override
  String get lcEnterLabel => 'Tap to enter the game';

  @override
  String lcVersion(String version) {
    return 'v$version';
  }

  @override
  String get lfBack => 'Back';

  @override
  String get lfAdviceCeiling =>
      'Great time · you stand at this version\'s peak';

  @override
  String get lfBackWorkers => 'Back to Workers';

  @override
  String lfMinutes(String n) {
    return '$n min';
  }

  @override
  String lfHoursMinutes(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String lfHours(String n) {
    return '$n h';
  }

  @override
  String lfLv(String n) {
    return 'Lv $n';
  }

  @override
  String get lfWorkersTitle => 'Workers';

  @override
  String lfBusyCount(String busy, String total) {
    return '$busy / $total';
  }

  @override
  String get lfBusy => 'busy';

  @override
  String get lfOffline => 'Offline';

  @override
  String get lfCap => 'cap';

  @override
  String get lfLifeSkills => 'Life skills';

  @override
  String get lfWorkersFooter =>
      'Workers keep going whatever you\'re doing. Tap a skill to pick its node or recipe.';

  @override
  String get lfImmortalCave => 'Immortal Cave';

  @override
  String lfReachRealm(String realm) {
    return 'Reach $realm';
  }

  @override
  String lfWorkerLockedLabel(String n, String realm) {
    return 'Worker $n: locked, unlocks at $realm';
  }

  @override
  String lfWorkerLockedCaveLabel(String n, String realm) {
    return 'Worker $n: locked, unlocks at $realm, or sooner with the Immortal Cave';
  }

  @override
  String lfWorkerN(String n) {
    return 'Worker $n';
  }

  @override
  String get lfWorker2Desc => 'A second pair of hands for a node or a recipe';

  @override
  String get lfWorker3Desc => 'A third pair of hands for a node or a recipe';

  @override
  String get lfWorker4Desc => 'Immortal Cave adds a worker at any realm';

  @override
  String get lfOrImmortalCave => 'or Immortal Cave ›';

  @override
  String get lfWorkerIdleDesc => 'Idle · pick a node or a recipe';

  @override
  String get lfWorkerIdleOut => 'Tap to put this worker to work';

  @override
  String lfQueueOf(String n, String max) {
    return 'queue $n/$max';
  }

  @override
  String get lfRareYield => 'rare yield';

  @override
  String get lfMainYield => 'main yield';

  @override
  String lfPerHourOut(String n, String item, String xp) {
    return '≈$n $item/h · $xp XP/h';
  }

  @override
  String lfFurnaceTime(String mult) {
    return 'Furnace $mult';
  }

  @override
  String lfNextJob(String name) {
    return 'next $name';
  }

  @override
  String lfPillsOut(String n, String xp, String pct) {
    return '≈$n pills/h · $xp XP/h · $pct% success';
  }

  @override
  String lfCraftsOut(String n, String xp) {
    return '≈$n/h · $xp XP/h';
  }

  @override
  String lfWorkerBusyLabel(String n, String job, String out) {
    return 'Worker $n: $job, $out. Tap to reassign';
  }

  @override
  String lfWorkerIdleLabel(String n) {
    return 'Worker $n: idle. Tap to give it a job';
  }

  @override
  String get lfFarming => 'Farming';

  @override
  String lfFieldsReady(String n) {
    return 'Fields · $n ready';
  }

  @override
  String get lfIdle => 'Idle';

  @override
  String lfOpensLater(String name) {
    return '$name opens in v1.0';
  }

  @override
  String lfSkillRowLabel(String name, String level, String status) {
    return '$name, level $level, $status';
  }

  @override
  String get lfMiningTitle => 'Mining';

  @override
  String lfXpOf(String into, String next) {
    return '$into / $next XP';
  }

  @override
  String lfXpPerSwing(String xp) {
    return '+$xp / swing';
  }

  @override
  String get lfMastery => 'Mastery';

  @override
  String lfPerksAt(String a, String b, String c, String d) {
    return 'perks at $a · $b · $c · $d';
  }

  @override
  String get lfFocus => 'Focus';

  @override
  String get lfFocusMainLabel => 'Switch focus to main yield';

  @override
  String get lfFocusRareLabel => 'Switch focus to rare yield';

  @override
  String get lfFocusNeedsJob => 'Assign a worker first';

  @override
  String get lfMiningNow => 'Mining…';

  @override
  String get lfMine => 'Mine';

  @override
  String lfMiningBigLabel(String node, String n) {
    return 'Mining $node with Worker $n. Tap to stop';
  }

  @override
  String lfMineBigLabel(String node) {
    return 'Start mining $node';
  }

  @override
  String get lfQueue => 'Queue';

  @override
  String lfQueueLabel(String n, String max) {
    return 'Job queue, $n of $max';
  }

  @override
  String get lfQueueEmpty => 'The queue is empty';

  @override
  String lfQueueList(String n, String max, String jobs) {
    return 'Queue $n/$max: $jobs';
  }

  @override
  String lfStonesN(String n) {
    return '$n Spirit Stones';
  }

  @override
  String lfActiveNodeLabel(String node, String n) {
    return 'Active node: $node, Worker $n';
  }

  @override
  String lfActiveNodeIdleLabel(String node) {
    return 'Best node: $node, no worker on it';
  }

  @override
  String lfNodeLevel(String n) {
    return 'Lv $n node';
  }

  @override
  String lfSwingLine(String base, String now, String tool) {
    return 'Swing $base → <b>$now</b> with the $tool';
  }

  @override
  String lfOrePerHour(String n, String ore) {
    return '≈$n $ore / h';
  }

  @override
  String lfRareChance(String item, String pct) {
    return '$item $pct';
  }

  @override
  String lfXpPerHour(String n) {
    return '$n XP / h';
  }

  @override
  String get lfRareSwitchLabel => 'Rare yield: ×2 rare drops, −40% ore';

  @override
  String get lfRareYieldCap => 'Rare yield';

  @override
  String get lfMainYieldCap => 'Main yield';

  @override
  String lfFocusRule(String mult, String cut) {
    return 'rare ×$mult · ore −$cut%';
  }

  @override
  String lfNextTool(String n) {
    return 'Next: Forging $n';
  }

  @override
  String get lfMiningNowChip => 'Mining now';

  @override
  String get lfQueuedChip => 'Queued';

  @override
  String lfQueuedN(String n) {
    return 'Queued ×$n';
  }

  @override
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  ) {
    return 'Lv $lv · $secs · $xp XP · rare: $rare $pct';
  }

  @override
  String lfNodeMetaLocked(String ore, String secs, String xp) {
    return '$ore · $secs · $xp XP';
  }

  @override
  String lfPerHourShort(String n) {
    return '≈$n / h';
  }

  @override
  String lfMiningLevel(String n) {
    return 'Mining $n';
  }

  @override
  String lfNodeLabel(
    String node,
    String lv,
    String secs,
    String n,
    String ore,
  ) {
    return '$node, level $lv, $secs, about $n $ore per hour';
  }

  @override
  String lfNodeLockedLabel(String node, String lv) {
    return '$node, locked, needs Mining $lv';
  }

  @override
  String lfQueuedToast(String node) {
    return '$node ×200 queued';
  }

  @override
  String lfQueueFull(String max) {
    return 'Queue full ($max)';
  }

  @override
  String lfPerkDouble(String pct) {
    return 'Double ore $pct%';
  }

  @override
  String lfPerkBonus(String pct) {
    return 'Bonus stones $pct%';
  }

  @override
  String lfPerkFast(String pct) {
    return '−$pct% swing time';
  }

  @override
  String lfPerkReached(String lv, String perk) {
    return '$lv · $perk';
  }

  @override
  String get lfMealChip => 'Meal';

  @override
  String get lfWoodcuttingTitle => 'Woodcutting';

  @override
  String get lfFishingTitle => 'Fishing';

  @override
  String get lfCookingTitle => 'Cooking';

  @override
  String lfXpPerChop(String xp) {
    return '+$xp / chop';
  }

  @override
  String lfXpPerCast(String xp) {
    return '+$xp / cast';
  }

  @override
  String lfXpPerDish(String xp) {
    return '+$xp / dish';
  }

  @override
  String get lfChop => 'Chop';

  @override
  String get lfChopping => 'Chopping…';

  @override
  String get lfFish => 'Fish';

  @override
  String get lfFishingNow => 'Fishing…';

  @override
  String lfGatherOnLabel(String node, String n) {
    return '$node with Worker $n. Tap to stop';
  }

  @override
  String lfGatherStartLabel(String node) {
    return 'Start on $node';
  }

  @override
  String lfTreeLevel(String n) {
    return 'Lv $n tree';
  }

  @override
  String lfSpotLevel(String n) {
    return 'Lv $n spot';
  }

  @override
  String lfChopLine(String base, String now, String tool) {
    return 'Chop $base → <b>$now</b> with the $tool';
  }

  @override
  String lfCastLine(String base, String now, String tool) {
    return 'Cast $base → <b>$now</b> with the $tool';
  }

  @override
  String get lfRareSwitchLabelAny =>
      'Rare yield: ×2 rare drops, −40% main yield';

  @override
  String lfFocusRuleWood(String mult, String cut) {
    return 'rare ×$mult · logs −$cut%';
  }

  @override
  String lfFocusRuleFish(String mult, String cut) {
    return 'rare ×$mult · fish −$cut%';
  }

  @override
  String get lfChoppingNowChip => 'Chopping now';

  @override
  String get lfFishingNowChip => 'Fishing now';

  @override
  String lfWoodcuttingLevel(String n) {
    return 'Woodcutting $n';
  }

  @override
  String lfFishingLevel(String n) {
    return 'Fishing $n';
  }

  @override
  String lfCookingLevel(String n) {
    return 'Cooking $n';
  }

  @override
  String lfNodeLockedSkillLabel(String node, String skill, String lv) {
    return '$node, locked, needs $skill $lv';
  }

  @override
  String lfPerkDoubleLogs(String pct) {
    return 'Double logs $pct%';
  }

  @override
  String lfPerkSeasoned(String pct) {
    return 'Seasoned Wood +$pct% fuel';
  }

  @override
  String lfPerkFastAction(String pct) {
    return '−$pct% action time';
  }

  @override
  String lfPerkPearls(String pct) {
    return '+$pct% pearls';
  }

  @override
  String lfPerkDoubleCatch(String pct) {
    return 'Double catch $pct%';
  }

  @override
  String lfPerkCookTwo(String pct) {
    return 'Cook 2 · $pct%';
  }

  @override
  String lfPerkMealTime(String pct) {
    return 'Meals +$pct% time';
  }

  @override
  String lfPerkCookFast(String pct) {
    return '−$pct% cook time';
  }

  @override
  String get lfAxe => 'Axe';

  @override
  String get lfRod => 'Rod';

  @override
  String lfToolTraitChop(String pct) {
    return '−$pct% chop time';
  }

  @override
  String lfToolTraitCast(String pct) {
    return '−$pct% cast time';
  }

  @override
  String lfBurnShort(String pct) {
    return 'burn $pct';
  }

  @override
  String lfSkillOpensAt(String name, String when) {
    return '$name · $when';
  }

  @override
  String get lfMeals => 'Meals';

  @override
  String get lfPetFood => 'Pet food';

  @override
  String get lfNoMeal => 'No meal';

  @override
  String get lfNoMealLabel => 'No meal active';

  @override
  String lfMealNowLabel(String name, String left) {
    return 'Active meal: $name, $left left';
  }

  @override
  String get lfEat => 'Eat';

  @override
  String lfEatLabel(String name) {
    return 'Eat $name';
  }

  @override
  String get lfNoMealToEat => 'No meal in the bag · cook one';

  @override
  String get lfCook => 'Cook';

  @override
  String get lfCookingNow => 'Cooking…';

  @override
  String lfCookOnLabel(String name, String n) {
    return 'Cooking $name with Worker $n. Tap to stop';
  }

  @override
  String lfCookStartLabel(String name) {
    return 'Cook $name until the ingredients run out';
  }

  @override
  String lfCookMissing(String n, String item) {
    return 'Missing $n $item';
  }

  @override
  String lfPetXp(String n) {
    return '+$n pet XP';
  }

  @override
  String lfRecipeLevel(String n) {
    return 'Lv $n recipe';
  }

  @override
  String lfCookLine(String base, String now, String burn) {
    return 'Cook $base → <b>$now</b> · burn $burn';
  }

  @override
  String lfCookMeta(String lv, String secs, String gives) {
    return 'Lv $lv · $secs · $gives';
  }

  @override
  String get lfOpensLaterShort => 'Opens later';

  @override
  String lfOwnedN(String n) {
    return '×$n';
  }

  @override
  String get lfCookingNowChip => 'Cooking now';

  @override
  String lfCookRowLabel(String name, String lv, String gives, String n) {
    return '$name, level $lv, $gives, $n owned';
  }

  @override
  String lfCookRowLockedLabel(String name, String lv) {
    return '$name, locked, needs Cooking $lv';
  }

  @override
  String get lfAlchemyTitle => 'Alchemy';

  @override
  String lfFurnaceLabel(
    String name,
    String success,
    String shift,
    String time,
  ) {
    return '$name: +$success% success, +$shift% quality, $time time';
  }

  @override
  String lfFurnaceUpgradeLabel(String name, String stones) {
    return 'Upgrade to the $name for $stones Spirit Stones';
  }

  @override
  String get lfFurnaceIdle => 'The furnace is idle';

  @override
  String lfBrewingLabel(String name, String done, String target, String left) {
    return 'Brewing now: $name, $done of $target, $left left';
  }

  @override
  String get lfFuel => 'Fuel';

  @override
  String lfFuelBonus(String success, String shift) {
    return '+$success% / +$shift%';
  }

  @override
  String lfFuelLabel(String state, String wood, String n) {
    return 'Auto-fuel $state: $wood ×$n per brew';
  }

  @override
  String get lfOn => 'on';

  @override
  String get lfOff => 'off';

  @override
  String get lfNoFuel => 'No fuel wood in the bag';

  @override
  String lfFuelLine(String wood, String n, String left) {
    return '$wood ×$n a brew · $left left';
  }

  @override
  String lfRecipeLabel(String name, String n) {
    return '$name, $n owned';
  }

  @override
  String lfRecipeLockedLabel(String name, String level) {
    return '$name, needs Alchemy $level';
  }

  @override
  String get lfBrewingTag => 'Brewing';

  @override
  String lfSelectedRecipeLabel(String name) {
    return 'Selected recipe: $name';
  }

  @override
  String lfGateTag(String from, String to) {
    return 'Gate · $from 9 → $to';
  }

  @override
  String lfXpPlus(String n) {
    return '+$n XP';
  }

  @override
  String get lfSuccess => 'success';

  @override
  String lfSrcBase(String n) {
    return '$n base';
  }

  @override
  String lfSrcLevel(String n) {
    return '$n lvl';
  }

  @override
  String lfSrcFurnace(String n) {
    return '+$n furnace';
  }

  @override
  String lfSrcFuel(String n) {
    return '+$n fuel';
  }

  @override
  String get lfQuality => 'Quality';

  @override
  String lfQualityLabel(String low, String mid, String high, String perfect) {
    return 'Quality odds: Low $low%, Mid $mid%, High $high%, Perfect $perfect%';
  }

  @override
  String lfLow(String n) {
    return 'Low $n';
  }

  @override
  String lfMid(String n) {
    return 'Mid $n';
  }

  @override
  String lfHigh(String n) {
    return 'High $n';
  }

  @override
  String lfPerfect(String n) {
    return 'Perfect $n';
  }

  @override
  String get lfKindGate => 'Gate pill';

  @override
  String get lfKindChance => 'Breakthrough pill';

  @override
  String get lfKindBuff => 'Qi pill';

  @override
  String get lfKindCombat => 'Combat pill';

  @override
  String get lfKindRestore => 'Restoration pill';

  @override
  String get lfKindBody => 'Body pill';

  @override
  String lfSourceBoss(String boss, String map, String region) {
    return '<b>$boss</b>, $map R$region';
  }

  @override
  String lfSourceMap(String map, String region) {
    return '$map R$region';
  }

  @override
  String lfSourceNode(String node, String level) {
    return '$node · Mining $level';
  }

  @override
  String lfSourceRecipe(String level) {
    return 'Alchemy $level';
  }

  @override
  String lfNeedLine(String n, String item, String where) {
    return 'Need <r>$n $item</r> · $where';
  }

  @override
  String lfMissingLabel(String n, String item, String where) {
    return 'Need $n $item: $where. Tap to go there';
  }

  @override
  String lfQueueStripLabel(String n, String max) {
    return 'Queue, $n of $max jobs';
  }

  @override
  String lfQueueOfMax(String n, String max) {
    return 'Queue $n/$max';
  }

  @override
  String lfEndsIn(String time) {
    return 'ends in $time';
  }

  @override
  String get lfFewer => 'Fewer';

  @override
  String get lfMore => 'More';

  @override
  String lfBatchOf(String n, String max) {
    return 'batch $n of $max';
  }

  @override
  String lfBatchMax(String furnace, String n) {
    return '$furnace: $n per brew';
  }

  @override
  String get lfBrew => 'Brew';

  @override
  String lfBrewLabel(String name) {
    return 'Brew $name';
  }

  @override
  String lfBrewLockedLabel(String level) {
    return 'Brew: needs Alchemy $level';
  }

  @override
  String lfBrewMissingLabel(String n) {
    return 'Brew: not possible, $n ingredients missing';
  }

  @override
  String lfNeedsAlchemy(String level) {
    return 'needs Alchemy $level';
  }

  @override
  String get lfMissingOne => 'missing 1 ingredient';

  @override
  String lfMissingMany(String n) {
    return 'missing $n ingredients';
  }

  @override
  String get lfRepeat => 'Repeat';

  @override
  String get lfRepeatLabel => 'Repeat until the ingredients run out';

  @override
  String get lfAllBusy => 'All workers busy';

  @override
  String lfAlreadyBrewing(String name) {
    return 'Already brewing $name';
  }

  @override
  String lfQueuedToastShort(String name) {
    return '$name queued';
  }

  @override
  String get lfForgeTitle => 'Forge';

  @override
  String lfForgingLv(String n) {
    return 'Forging $n';
  }

  @override
  String get lfTabCraft => 'Craft';

  @override
  String get lfTabEnhance => 'Enhance';

  @override
  String get lfTabReforge => 'Reforge';

  @override
  String get lfTabSalvage => 'Salvage';

  @override
  String lfGearPickLabel(String name, String enh) {
    return '$name +$enh';
  }

  @override
  String lfXpAStrike(String xp) {
    return '+$xp XP a strike';
  }

  @override
  String get lfNothingEquipped => 'Equip a piece of gear to enhance it.';

  @override
  String get lfDamage => 'Damage';

  @override
  String lfEnhanceFromTo(String from, String to) {
    return 'Enhance from +$from to +$to';
  }

  @override
  String lfPipsLabel(String lvl, String next, String cap) {
    return 'Enhancement +$lvl of 15, next +$next, cap +$cap';
  }

  @override
  String lfCapAtPrev(String n, String realm) {
    return '+$n cap at $realm';
  }

  @override
  String lfCapAt(String n, String realm) {
    return 'cap +$n at $realm';
  }

  @override
  String lfSelectedLabel(String name) {
    return 'Selected: $name';
  }

  @override
  String lfRarityTier(String rarity, String tier) {
    return '$rarity · T$tier';
  }

  @override
  String lfEnhanceInfo(String pct, String share) {
    return 'Every + adds $pct% to the sword\'s × Damage bonus. A failed strike keeps your level: the Refining Stones are used and half the Spirit Stones come back. Transfer moves the + to a new piece for $share% of its cost.';
  }

  @override
  String get lfEnhanceInfoLabel => 'How enhancing works';

  @override
  String lfPerMiss(String pct) {
    return '+$pct% per miss';
  }

  @override
  String lfFailKeeps(String n) {
    return 'Fail keeps +$n · ½ stones back';
  }

  @override
  String get lfEquippedEnhance => 'Equipped · tap to enhance';

  @override
  String get lfNext => 'Next';

  @override
  String lfMilestoneCap(String n, String value) {
    return '+$n $value · cap';
  }

  @override
  String lfMilestoneGlow(String n, String value) {
    return '+$n $value · glow';
  }

  @override
  String lfEnhanceRule(String pct, String n) {
    return 'Each + adds <b>$pct%</b> to Damage ×. A miss keeps +$n, uses the Refining Stones and refunds half the Spirit Stones.';
  }

  @override
  String lfToPlus(String n) {
    return 'To +$n';
  }

  @override
  String lfToPlusLabel(String n) {
    return 'Strike repeatedly until +$n or out of Refining Stones';
  }

  @override
  String get lfStrike => 'Strike';

  @override
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  ) {
    return 'Strike: enhance the $name to +$to for $stones Spirit Stones and $ref Refining Stones, $pct% success';
  }

  @override
  String get lfTransfer => 'Transfer';

  @override
  String lfTransferLabel(String n, String pct) {
    return 'Transfer this +$n to another piece for $pct% of its cost';
  }

  @override
  String get lfStrikeShort => 'Not enough stones';

  @override
  String lfStrikeOk(String name) {
    return 'Success! $name';
  }

  @override
  String lfStrikeFail(String n) {
    return 'Strike failed · +$n';
  }

  @override
  String lfStrikesMade(String n, String lvl) {
    return '$n strikes · now +$lvl';
  }

  @override
  String get lfTransferTitle => 'Enhancement transfer';

  @override
  String lfTransferBody(String n, String pct) {
    return 'Move this +$n to another piece of the same slot for $pct% of its cost. The old piece drops to +0.';
  }

  @override
  String lfTransferNone(String slot) {
    return 'No other $slot in your Bag below this level.';
  }

  @override
  String lfTransferTo(String name, String stones) {
    return 'Move to $name for $stones Spirit Stones';
  }

  @override
  String lfTransferDone(String name, String n) {
    return '$name is now +$n';
  }

  @override
  String get lfCatSwords => 'Swords';

  @override
  String get lfCatArmor => 'Armor';

  @override
  String get lfCatAccessories => 'Accessories';

  @override
  String get lfCatTools => 'Tools';

  @override
  String get lfPickaxe => 'Pickaxe';

  @override
  String lfToolTrait(String pct) {
    return '−$pct% swing time';
  }

  @override
  String get lfArmorTrait => 'Rolls its main stat and affixes';

  @override
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  ) {
    return 'Selected recipe: $name, tier $tier $type, forges in $time for $xp Forging XP';
  }

  @override
  String lfTierType(String tier, String type) {
    return 'T$tier · $type';
  }

  @override
  String lfCraftLockedLabel(String name, String tier, String level) {
    return '$name, tier $tier, locked until Forging $level';
  }

  @override
  String lfCraftRecipeLabel(String name, String tier) {
    return '$name, tier $tier';
  }

  @override
  String get lfOwned => 'Owned';

  @override
  String lfCraftCardLabel(String name) {
    return 'Recipe: $name';
  }

  @override
  String lfTierForging(String tier, String level) {
    return 'T$tier · Forging $level';
  }

  @override
  String get lfNeeds => 'Needs';

  @override
  String lfNeedsLabel(String list) {
    return 'Ingredients, needed / owned: $list';
  }

  @override
  String get lfRarityOdds => 'Rarity odds';

  @override
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h) {
    return 'Rarity odds at Forging $lvl: Mortal $m%, Spirit $s%, Earth $e%, Heaven $h%';
  }

  @override
  String get lfForgeIdle => 'No craft running';

  @override
  String lfTierLocked(String tier, String level) {
    return 'T$tier · Forging $level';
  }

  @override
  String get lfCraftRule =>
      'Damage × rolls in the rarity\'s range; a higher Forging level tilts the odds. Immortal never crafts.';

  @override
  String lfCraftQueueLabel(String n, String max) {
    return 'Craft queue: $n of $max slots busy. Add this craft to the queue';
  }

  @override
  String get lfForge => 'Forge';

  @override
  String lfForgeLabel(String name, String stones) {
    return 'Forge one $name for $stones Spirit Stones';
  }

  @override
  String get lfForgeRepeatLabel =>
      'Repeat: forge this recipe until the ingredients run out';

  @override
  String lfForgeMissing(String n, String item) {
    return 'Missing $n $item';
  }

  @override
  String get lfSpiritStones => 'Spirit Stones';

  @override
  String lfForgingStarted(String name) {
    return 'Forging $name…';
  }

  @override
  String get lfNoAffixes => 'No affix to reforge';

  @override
  String lfRerollHeadLabel(String stat, String value, String range) {
    return 'Reroll $stat: now $value, the range is $range';
  }

  @override
  String get lfNewAffix => 'new affix';

  @override
  String get lfRerollValue => 'Reroll value';

  @override
  String get lfRerollType => 'Reroll type';

  @override
  String get lfReforgeInfo =>
      'Pick one affix. Reroll value keeps its type and rolls a new value in the tier\'s range; Reroll type draws a new affix from the slot\'s pool. Rarity, set, main stat, enhancement level and the number of stats never change.';

  @override
  String get lfReforgeInfoLabel => 'How reforging works';

  @override
  String lfReforgeCardLabel(String name, String n) {
    return 'Selected: $name, $n affixes';
  }

  @override
  String lfStatsN(String n) {
    return '$n stats';
  }

  @override
  String lfEnhAffixes(String enh, String n) {
    return '+$enh · $n affixes';
  }

  @override
  String get lfEquippedReforge => 'Equipped · tap to reforge';

  @override
  String lfReforge2At(String realm) {
    return 'Reforge II · $realm 1';
  }

  @override
  String get lfLastRolls => 'Last rolls';

  @override
  String get lfNoRolls => 'No rolls yet';

  @override
  String lfRollNow(String value) {
    return '$value · now';
  }

  @override
  String get lfReforgeRule =>
      'Never changes rarity, set, main stat or affix count. Reroll type draws a new affix instead.';

  @override
  String get lfHistory => 'History';

  @override
  String get lfHistoryLabel => 'Reforge history for this piece';

  @override
  String lfHistoryToast(String rolls) {
    return 'Last rolls: $rolls';
  }

  @override
  String get lfReforge => 'Reforge';

  @override
  String lfReforgeLabel(String stat, String dao, String stones) {
    return 'Reforge: reroll $stat for $dao Dao Pattern Stone and $stones Spirit Stones';
  }

  @override
  String get lfLock => 'Lock';

  @override
  String lfLockLabel(String realm) {
    return 'Lock affixes: part of Reforge II, reach $realm 1';
  }

  @override
  String lfAffixLabel(String stat, String value, String range) {
    return '$stat, $value, range $range';
  }

  @override
  String lfReforged(String stat, String value) {
    return '$stat → $value';
  }

  @override
  String lfHeapLabel(String n, String stones, String ref) {
    return '$n items picked: $stones Spirit Stones and $ref Refining Stones back';
  }

  @override
  String get lfPickToSalvage => 'Tap gear to pick it';

  @override
  String get lfBagPick => 'Bag · gear · tap to pick';

  @override
  String lfBagSlots(String n, String used, String cap) {
    return '$n of $used / $cap slots';
  }

  @override
  String lfReturnsLabel(String n) {
    return 'Returns for the $n selected items';
  }

  @override
  String get lfYouGetBack => 'You get back';

  @override
  String lfItemsN(String n) {
    return '$n items';
  }

  @override
  String get lfSalvageInfo =>
      'Salvage returns Spirit Stones by rarity and tier; Earth adds 1 ore of its tier; enhanced pieces return half their Refining Stones; Heaven has a 10% Dao Pattern Stone chance, Immortal always gives 1. Locked and equipped pieces can\'t be picked.';

  @override
  String get lfSalvageInfoLabel => 'What salvage returns';

  @override
  String lfTierOre(String n) {
    return 'T$n ore';
  }

  @override
  String get lfConfirmEarth => 'Confirm Earth+';

  @override
  String lfConfirmEarthLabel(String state) {
    return 'Confirm before salvaging Earth rarity and above: $state';
  }

  @override
  String get lfAutoSalvage => 'Auto-salvage';

  @override
  String lfAutoSalvageLabel(String state) {
    return 'Auto-salvage: $state';
  }

  @override
  String lfAutoSalvageCount(String n, String max) {
    return 'Auto-salvage $n/$max';
  }

  @override
  String lfAutoSalvageLockedLabel(String max, String n) {
    return 'Auto-salvage, locked: salvage $max items by hand for Hoarder\'s Regret ($n of $max)';
  }

  @override
  String get lfPerItem => 'Per item';

  @override
  String lfSalvageRule(String pct) {
    return 'Enhanced gear returns half its Refining Stones. Heaven: $pct% Dao Pattern Stone, Immortal: 1.';
  }

  @override
  String get lfSelectAll => 'Select all';

  @override
  String get lfSelectAllLabel => 'Select every unlocked Spirit-or-lower item';

  @override
  String lfSalvageN(String n) {
    return 'Salvage ×$n';
  }

  @override
  String lfSalvageLabel(String n, String stones, String ref) {
    return 'Salvage the $n selected items for $stones Spirit Stones and $ref Refining Stones';
  }

  @override
  String get lfFilters => 'Filters';

  @override
  String get lfFiltersLabel => 'Filters: the rarities Select all picks';

  @override
  String lfSalvageLockedLabel(String name) {
    return '$name, locked: never salvaged';
  }

  @override
  String lfSalvagePickLabel(String name, String rarity, String tier) {
    return '$name, $rarity, tier $tier';
  }

  @override
  String get lfConfirmEarthToast => 'Earth gear · tap again';

  @override
  String lfSalvaged(String n) {
    return 'Salvaged $n';
  }

  @override
  String get lfRebirthTitle => 'Rebirth';

  @override
  String get lfMortalBody => 'Mortal Body';

  @override
  String lfReincarnateQ(String realm, String body) {
    return 'Reincarnate? · $realm · $body';
  }

  @override
  String lfLifeLabel(String n, String days) {
    return 'Life $n, $days days';
  }

  @override
  String lfLifeN(String n) {
    return 'Life $n';
  }

  @override
  String lfDaysShort(String n) {
    return '$n d';
  }

  @override
  String lfDays(String n) {
    return '$n days';
  }

  @override
  String lfAdviceGreat(String time) {
    return 'Great time · next level takes $time';
  }

  @override
  String lfAdviceGood(String time) {
    return 'Good time · next level takes $time';
  }

  @override
  String lfAdviceEarly(String pct) {
    return 'Too early · only +$pct% more Qi rate';
  }

  @override
  String get lfYouWillGain => 'You will gain';

  @override
  String get lfQiRateX => 'Qi rate ×';

  @override
  String get lfBodyX => 'Body ×';

  @override
  String get lfKarma => 'Karma';

  @override
  String lfKarmaBalance(String n) {
    return 'balance → $n';
  }

  @override
  String lfProjectionLabel(String realm, String next, String now) {
    return 'Back to $realm in about $next; this life took $now';
  }

  @override
  String get lfThisLife => 'This life';

  @override
  String get lfNextLife => 'Next life';

  @override
  String lfBackIn(String realm, String time) {
    return 'Back to <g>$realm</g> in ~$time';
  }

  @override
  String lfBackInTease(String realm, String time, String next, String gain) {
    return 'Back to <g>$realm</g> in ~$time · <l>$next</l> would give +$gain×';
  }

  @override
  String get lfSoulKeeps => 'Your soul keeps';

  @override
  String get lfKeep1 => 'Gear, swords, inventory';

  @override
  String get lfKeep2 => 'Techniques, pets, fields';

  @override
  String get lfKeep3 => 'Life skills, mastery';

  @override
  String get lfKeep4 => 'Jade, achievements, titles';

  @override
  String get lfKeep5 => 'Routines, retreat points';

  @override
  String lfKeepStones(String pct) {
    return '<g>$pct%</g> of Spirit Stones';
  }

  @override
  String get lfLeftBehind => 'Left behind';

  @override
  String get lfLose1 => 'Realm, level, both pools';

  @override
  String get lfLose2 => 'Body stage, layers';

  @override
  String lfLoseStones(String pct) {
    return '$pct% of Spirit Stones';
  }

  @override
  String get lfLose4 => 'Maps, grounds, dungeons';

  @override
  String get lfLose5 => 'Buffs, tower floor';

  @override
  String get lfInjuriesCleared => 'Injuries cleared';

  @override
  String get lfNotYet => 'Not yet';

  @override
  String get lfClaim => 'Claim ›';

  @override
  String get lfHoldFooter =>
      'Hold 2 s · the fill shows your progress · new lives start with full starting pools';

  @override
  String get lfHoldLabel =>
      'Hold for 2 seconds to reincarnate and begin the next life';

  @override
  String get lfHoldToReincarnate => 'Hold to Reincarnate';

  @override
  String lfBeginNextLife(String n) {
    return 'Begin the next life · Life $n';
  }

  @override
  String lfLifeBegins(String n) {
    return 'Life $n begins.';
  }

  @override
  String lfLifeBeginsToast(String n) {
    return 'Life $n begins';
  }

  @override
  String get lfSkip => 'Tap to skip';

  @override
  String lfQuestWarning(String n) {
    return '$n quest rewards unclaimed';
  }

  @override
  String get lfRoutineTitle => 'Routine';

  @override
  String get lfRoutineName => 'Routine name';

  @override
  String lfRenameLabel(String name) {
    return 'Routine name: $name, tap to rename';
  }

  @override
  String get lfSteps => 'Steps';

  @override
  String lfOfUnlocked(String n) {
    return 'of $n unlocked';
  }

  @override
  String get lfStartFromPreset => 'Start from a preset';

  @override
  String lfStepN(String n) {
    return 'Step $n';
  }

  @override
  String get lfStep4Label =>
      'Step 4 is locked: unlock it with the Karma perk Disciplined Routine';

  @override
  String get lfKarmaPerk => 'Karma perk';

  @override
  String get lfDisciplinedRoutine => 'Disciplined Routine';

  @override
  String lfLoopLabel(String state) {
    return 'Repeat from step 1: $state';
  }

  @override
  String get lfRepeatFrom1 => 'Repeat from step 1';

  @override
  String get lfLoopOn => 'Loop · on';

  @override
  String get lfLoopOff => 'Loop · off';

  @override
  String get lfUpkeepPerLoop => 'Upkeep per loop';

  @override
  String get lfFree => 'Free';

  @override
  String lfStonesPerHour(String n) {
    return '$n stones / h';
  }

  @override
  String get lfReadsAs => 'Reads as';

  @override
  String get lfSafety1 =>
      'Routines never break through and never start a tribulation.';

  @override
  String lfSafety2(String pct) {
    return 'After a breakthrough, Battle waits until HP reaches your resume point ($pct%).';
  }

  @override
  String get lfNoLoopYet => 'No loop finished yet';

  @override
  String lfLastLoop(String time) {
    return 'Last loop · $time';
  }

  @override
  String lfMaxQiPlus(String n) {
    return '+$n Max Qi';
  }

  @override
  String lfMaxHpPlus(String n) {
    return '+$n Max HP';
  }

  @override
  String lfKillsN(String n) {
    return '$n kills';
  }

  @override
  String get lfPause => 'Pause';

  @override
  String get lfStartRoutine => 'Start Routine';

  @override
  String lfRoutinesLocked(String realm) {
    return 'Routines open at $realm';
  }

  @override
  String lfRunningLoop(String n) {
    return 'Running · loop $n';
  }

  @override
  String get lfNotSaved => 'Not started';

  @override
  String get lfPaused => 'Paused';

  @override
  String get lfPresetGrind => 'Grind & Grow';

  @override
  String get lfPresetBody => 'Body Focus';

  @override
  String get lfPresetPure => 'Pure Cultivation';

  @override
  String lfPresetLabel(String name) {
    return 'Start from the preset $name';
  }

  @override
  String get lfActBattle => 'Battle';

  @override
  String get lfActTrain => 'Train';

  @override
  String get lfActMeditate => 'Meditate';

  @override
  String lfStepActLabel(String n, String act) {
    return 'Step $n: $act. Tap to change the activity';
  }

  @override
  String get lfFor => 'for';

  @override
  String get lfUntil => 'until';

  @override
  String lfReorderLabel(String n) {
    return 'Reorder step $n (long-press removes it)';
  }

  @override
  String get lfOneStepMin => 'One step minimum';

  @override
  String get lfAddStep => 'Add a step';

  @override
  String lfLocationLabel(String place) {
    return 'Location: $place. Tap to change';
  }

  @override
  String lfHpBelow(String pct) {
    return 'HP below $pct%';
  }

  @override
  String get lfHpFull => 'HP is full';

  @override
  String get lfQiFull => 'Qi is full';

  @override
  String get lfOneHour => '1 hour';

  @override
  String get lfRetreatPoint => '= retreat point';

  @override
  String get lfResumePoint => '= resume point';

  @override
  String get lfOrQiMax => 'or: until Qi = Max';

  @override
  String lfUntilLabel(String cond) {
    return 'Until: $cond. Tap to change';
  }

  @override
  String lfReadsHpBelow(String pct) {
    return 'until HP < $pct%';
  }

  @override
  String get lfReadsHpFull => 'until HP is full';

  @override
  String get lfReadsQiFull => 'until Qi is full';

  @override
  String lfReadsFor(String time) {
    return 'for $time';
  }

  @override
  String lfReadsFight(String place, String until) {
    return 'fight in <b>$place</b> $until';
  }

  @override
  String lfReadsTrain(String place, String until) {
    return 'train at <b>$place</b> $until';
  }

  @override
  String lfReadsMeditate(String place, String until) {
    return 'meditate at <b>$place</b> $until';
  }

  @override
  String get lfReadsThen => ', then ';

  @override
  String get lfReadsRepeat => 'Repeat.';

  @override
  String get lfWelcomeBack => 'Welcome back from seclusion';

  @override
  String lfAwayFor(String time) {
    return 'You were away <g>$time</g>';
  }

  @override
  String lfAwayRoutine(String time, String routine) {
    return 'You were away <g>$time</g> · Routine: <j>$routine</j>';
  }

  @override
  String get lfHowTimeBurned => 'How the time burned';

  @override
  String get lfMaxQiGrew => 'Max Qi grew';

  @override
  String get lfMaxHpGrew => 'Max HP grew';

  @override
  String lfSpoilsKills(String n, String map) {
    return 'SPOILS · <b>$n KILLS</b> IN $map';
  }

  @override
  String get lfSpoils => 'SPOILS';

  @override
  String get lfNoSpoils => 'Nothing dropped this time.';

  @override
  String get lfQiPoolFull => 'Your Qi pool is full';

  @override
  String get lfQiPool => 'Your Qi pool';

  @override
  String get lfInternalInjury => 'Internal Injury';

  @override
  String get lfQiDeviation => 'Qi Deviation';

  @override
  String lfInjuriesHealed(String n, String type, String ago) {
    return '<j>$n injury healed</j> ($type, ended $ago ago)';
  }

  @override
  String lfCapReached(String cap, String away) {
    return 'Stopped at the <b>$cap</b> offline cap · away $away';
  }

  @override
  String lfCapWithin(String cap, String unused) {
    return 'Within the <b>$cap</b> offline cap · $unused unused · no upkeep';
  }

  @override
  String get lfCollect => 'Collect';

  @override
  String get lfCollect2 => 'Collect ×2';

  @override
  String get lfCollect2Label => 'Watch an ad to collect twice the spoils';

  @override
  String get lfAd => 'ad';

  @override
  String get lfAdCapped => 'No more ×2 today';

  @override
  String get lfAdLocked => '×2 isn\'t available right now';

  @override
  String get lfOfflineFooter =>
      'Spoils go to your Bag · levels are never bought while you\'re away';

  @override
  String lfRetreatedLine(String n, String pct) {
    return 'retreated ×$n at HP $pct% · resumed after Train';
  }

  @override
  String get shTitle => 'Shop';

  @override
  String get shTabFeatured => 'Featured';

  @override
  String get shTabJade => 'Jade';

  @override
  String get shTabNoAds => 'No Ads';

  @override
  String get shTabCosmetics => 'Cosmetics';

  @override
  String get shTabJadeShop => 'Jade Shop';

  @override
  String get shTabEvents => 'Events';

  @override
  String get shPromise =>
      'Jade buys cosmetics and convenience only. Money never buys realms or permanent power.';

  @override
  String get shRestore => 'Restore Purchases';

  @override
  String shBilled(String currency, String store) {
    return 'Prices in $currency · billed through $store';
  }

  @override
  String get shPerDay => ' / day';

  @override
  String get shForDays => 'per month';

  @override
  String get shMostPopular => 'MOST POPULAR';

  @override
  String get shMonthlyTitle => 'Monthly Jade Card';

  @override
  String shMonthlyDesc(String n, String total, String pct) {
    return '$n Jade every login day, renews monthly.\n$total Jade a month · <c>+$pct% Qi</c> while active.';
  }

  @override
  String shJadeTotal(String n) {
    return '$n Jade total';
  }

  @override
  String get shPerMonth => ' / month';

  @override
  String shDaysLeft(int n) {
    return 'Active · $n d left';
  }

  @override
  String get shActive => 'Active';

  @override
  String get shOneTime => 'ONE-TIME';

  @override
  String get shPermanent => 'PERMANENT';

  @override
  String get shFreeToday => 'FREE TODAY';

  @override
  String get shStarterName => 'Starter Pack';

  @override
  String shStarterDesc(String pills, String jade) {
    return 'Spirit gear set · $pills Qi pills · $jade Jade';
  }

  @override
  String get shCaveName => 'Immortal Cave';

  @override
  String shCaveDesc(String base, String h) {
    return 'Offline $base → <j>$h</j> · +1 worker · forever';
  }

  @override
  String shHours(int n) {
    return '$n h';
  }

  @override
  String get shNoAdsName => 'Remove Ads';

  @override
  String get shNoAdsDesc => 'All ad rewards instantly. No ads, ever.';

  @override
  String get shChestName => 'Daily Chest';

  @override
  String get shChestDesc => 'Bonus stones and materials, once a day.';

  @override
  String get shFreeAd => 'Free · ad';

  @override
  String get shChestLabel => 'Open the Daily Chest, watch an ad';

  @override
  String get shChestTomorrow => 'Tomorrow';

  @override
  String get shChestSoon => 'From day 2';

  @override
  String get shOwnedBtn => 'Owned';

  @override
  String get shNoAdsLine => 'All ad rewards, instantly and forever.';

  @override
  String get shFirstBuyRibbon => 'First purchase of every pack ×2';

  @override
  String get shFirstBuyTag => '×2 FIRST BUY';

  @override
  String get shJadeWord => 'Jade';

  @override
  String shBonus(String n) {
    return '+$n bonus';
  }

  @override
  String shPackLabel(String n, String price) {
    return '$n Jade for $price';
  }

  @override
  String get shAdRewards => 'Ad rewards';

  @override
  String get shAdRewardsHint => 'what Remove Ads speeds up';

  @override
  String get shPerAttempt => '1 per attempt';

  @override
  String shPerDay2(int n) {
    return '$n a day';
  }

  @override
  String get shAdsNote =>
      'With Remove Ads every reward above arrives at once, no video. The daily limits stay the same.';

  @override
  String get shAdsOwnedNote =>
      'Remove Ads is yours: every reward above arrives at once, no video. The daily limits stay the same.';

  @override
  String get shAutoBtTitle => 'Auto-Breakthrough';

  @override
  String get shAutoBtDesc =>
      'Breaks through levels 1–8 for you when your pool already covers the cost. Never gates, never cheaper or more likely.';

  @override
  String get shAutoBtDesc2 =>
      'Breaks through levels 1–8 for you when your pool already covers the cost. Never gates. Never cheaper or more likely.';

  @override
  String shAutoBtLabel(int n) {
    return 'Auto-Breakthrough, permanent, $n Jade';
  }

  @override
  String get shOnOffSettings => 'On / off in Settings';

  @override
  String shJadePrice(int n) {
    return '$n Jade';
  }

  @override
  String get shSecPermanent => 'Permanent';

  @override
  String get shHintPermanent => 'bought once · kept through every rebirth';

  @override
  String shBagTitle(int n) {
    return 'Bag +$n slots';
  }

  @override
  String shBagDesc(String a, String b) {
    return '$a → <j>$b</j> slots · every life';
  }

  @override
  String shBagStep(int k, int n) {
    return 'Step $k of $n';
  }

  @override
  String shThen(String price) {
    return 'then $price';
  }

  @override
  String get shLastStep => 'last one';

  @override
  String shBagDone(int n) {
    return 'All $n bought';
  }

  @override
  String get shMaxed => 'Maxed';

  @override
  String get shKarmaTitle => 'Karma respec';

  @override
  String get shKarmaDesc => 'Reset all Karma perks';

  @override
  String shKarmaLim(String n) {
    return 'First free · then $n Jade';
  }

  @override
  String get shComing => 'Coming';

  @override
  String get shSecDaily => 'Daily';

  @override
  String shHintDaily(String time) {
    return 'resets at $time · caps shared with the ad';
  }

  @override
  String get shEntryTitle => 'Extra dungeon entry';

  @override
  String get shEntryDesc => 'One more dungeon run today';

  @override
  String shToday(int a, int b) {
    return '$a / $b today';
  }

  @override
  String shByAd(int n) {
    return '+$n by ad';
  }

  @override
  String get shPavTitle => 'Sword Pavilion refresh';

  @override
  String get shPavDesc => 'Three new swords, right now';

  @override
  String get shAdSkipTitle => 'Jade instead of an ad';

  @override
  String shAdSkipDesc(String n) {
    return 'Skip any rewarded ad (speed-up: $n)';
  }

  @override
  String get shSameCap => 'same cap as the ad';

  @override
  String get shSecBoosts => 'Boosts';

  @override
  String shHintBoosts(String h, String max, String n) {
    return '$h each, stack to $max · $n a day, shared with the ad';
  }

  @override
  String get shQiSurge => 'Qi Surge';

  @override
  String get shQiSurgeDesc => '×2 Qi';

  @override
  String get shTemperSurge => 'Tempering Surge';

  @override
  String get shTemperSurgeDesc => '×2 Tempering';

  @override
  String get shFortune => 'Fortune Charm';

  @override
  String get shFortuneDesc => '×2 battle Stones';

  @override
  String get shArtisan => 'Artisan\'s Focus';

  @override
  String get shArtisanDesc => '×2 life-skill speed';

  @override
  String get shSecInstant => 'Instant';

  @override
  String get shHintInstant => 'no limit · pick the timer next';

  @override
  String shSpeedTitle(String min) {
    return 'Speed-up −$min min';
  }

  @override
  String get shSpeedDesc => 'worker jobs';

  @override
  String get shNoJob => 'No job';

  @override
  String get shFinishTitle => 'Finish now';

  @override
  String shFinishDesc(String n, String min) {
    return '$n per $min min left';
  }

  @override
  String get shCureTitle => 'Injury cure';

  @override
  String shCureDesc(String min) {
    return 'or wait $min min';
  }

  @override
  String get shJadeFooter =>
      'Paid in Jade · a free player earns about 1,300 Jade a month';

  @override
  String shJadeGained(String n) {
    return '+$n Jade';
  }

  @override
  String shStonesGained(String n) {
    return '+$n Spirit Stones';
  }

  @override
  String get shThanks => 'Purchase complete';

  @override
  String get shPending => 'Purchase pending…';

  @override
  String get shFailed => 'Purchase failed';

  @override
  String get shOwned => 'Already owned';

  @override
  String get shRestored => 'Purchases restored';

  @override
  String get shAdCapped => 'No more today';

  @override
  String get shAdLater => 'Not available yet';

  @override
  String get shShortJade => 'Not enough Jade';

  @override
  String get shCantBuy => 'Can\'t buy that right now';

  @override
  String get soDialog => 'Starter Pack offer';

  @override
  String get soOneTime => 'ONE-TIME OFFER';

  @override
  String get soLine =>
      'Everything a young cultivator needs to leave the valley.';

  @override
  String get soRobe => 'Spirit Robe';

  @override
  String get soBracers => 'Bracers';

  @override
  String get soBoots => 'Boots';

  @override
  String get soPills => 'Qi Pills';

  @override
  String soDetail(String tier, String n) {
    return 'Spirit-rarity gear at your tier (T$tier) · $n Qi Gathering Pills';
  }

  @override
  String get soIncludes => 'INCLUDES';

  @override
  String soIncludesLine(String jade, String n) {
    return '$jade Jade · $n items';
  }

  @override
  String get soNotNow => 'Not now';

  @override
  String get soFoot =>
      'Shown at most once a day, never more. Buy once, keep it through every rebirth.';

  @override
  String get muSub => 'Settings, help and more';

  @override
  String get muAccount => 'Account';

  @override
  String get muLocalSave => 'Saved on this device';

  @override
  String get muSettings => 'Settings';

  @override
  String get muSettingsSub => 'Sound · alerts · account';

  @override
  String get muHelp => 'Help';

  @override
  String get muHelpSub => 'FAQ · guides';

  @override
  String get muSupport => 'Support';

  @override
  String get muSupportSub => 'Write to the Elders';

  @override
  String get muJournal => 'Journal';

  @override
  String get muJournalSub => 'Memory journal';

  @override
  String get muCosmetics => 'Cosmetics';

  @override
  String get muCosmeticsSub => 'Robes & dyes';

  @override
  String get muPavilion => 'Sword Pavilion';

  @override
  String muPavilionSub(String t) {
    return 'Refresh in $t';
  }

  @override
  String muOpensAt(String at) {
    return 'Opens at $at';
  }

  @override
  String get muSect => 'Sect';

  @override
  String get muSectSub => 'Locked · coming soon';

  @override
  String get muEvents => 'Events';

  @override
  String get muEventsSub => 'No event right now';

  @override
  String get muId => 'ID';

  @override
  String get muIdCopied => 'Player ID copied';

  @override
  String muIdLabel(String id) {
    return 'Player ID $id, tap to copy';
  }

  @override
  String muVersion(String v, String b) {
    return 'v$v ($b)';
  }

  @override
  String get muDebug => 'Debug';

  @override
  String get muLegal => 'Privacy · Terms · Credits';

  @override
  String get muFooter => 'Privacy · Terms · Credits · Idle Cultivation © 2026';

  @override
  String get seTitle => 'Settings';

  @override
  String get seSound => 'Sound';

  @override
  String get seMusic => 'Music';

  @override
  String get seEffects => 'Effects';

  @override
  String get seAmbience => 'Ambience';

  @override
  String get seNotifications => 'Notifications';

  @override
  String get seMax2 => 'max 2 a day';

  @override
  String seNotifyCap(int h) {
    return 'Offline gains capped ($h h)';
  }

  @override
  String get seNotifyCapLabel => 'Offline cap reached';

  @override
  String get seNotifyRoutine => 'Routine stopped';

  @override
  String get seQuiet => 'Quiet hours';

  @override
  String get seOff => 'Off';

  @override
  String get seCultivation => 'Cultivation';

  @override
  String get seAutoBt => 'Auto-Breakthrough';

  @override
  String get seOwned => 'Owned';

  @override
  String seAutoBtGet(int n) {
    return '$n Jade';
  }

  @override
  String get seDisplay => 'Display & comfort';

  @override
  String get seLanguage => 'Language';

  @override
  String get seEnglish => 'English';

  @override
  String get seReduceMotion => 'Reduce motion';

  @override
  String get seHoldTap => 'Hold to auto-tap · 5/s';

  @override
  String get seAccount => 'Account';

  @override
  String get seCloud => 'Cloud save';

  @override
  String get seCloudSoon => 'coming soon';

  @override
  String get seLink => 'Link';

  @override
  String get seExport => 'Export save code';

  @override
  String get seExportBody =>
      'Your whole save as one code. Keep it somewhere safe or send it to support.';

  @override
  String seExportSize(String size) {
    return '$size · base64 of the gzipped save';
  }

  @override
  String get seCopy => 'Copy code';

  @override
  String get seCopied => 'Save code copied';

  @override
  String get seRestore => 'Restore purchases';

  @override
  String get seCheck => 'Check';

  @override
  String get sePrivacy => 'Privacy policy';

  @override
  String get seTerms => 'Terms';

  @override
  String get seCredits => 'Credits';

  @override
  String get crTitle => 'Your new body';

  @override
  String get crSub => 'Reborn as a mortal · you remember everything';

  @override
  String get crChoose => 'Choose your body';

  @override
  String get crMale => 'Male';

  @override
  String get crFemale => 'Female';

  @override
  String crSelected(String name) {
    return '$name, selected';
  }

  @override
  String get crRobeDye => 'Robe dye';

  @override
  String get crRobeHint => 'Realm robes change as you climb';

  @override
  String get crDyeHint => 'Recolours the robe · more dyes in Cosmetics';

  @override
  String get crDyeMoon => 'Moon White & Blue';

  @override
  String get crDyeVermilion => 'Vermilion';

  @override
  String get crDyeJade => 'Jade';

  @override
  String get crDyeInk => 'Ink Black';

  @override
  String get crDyeGold => 'Sunset Gold';

  @override
  String get crDyeViolet => 'Violet';

  @override
  String get crDyePlum => 'Plum';

  @override
  String get crName => 'Name';

  @override
  String get crBrushName => 'Brush name';

  @override
  String get crNameLabel => 'Name, tap to edit';

  @override
  String get crRandom => 'Random name';

  @override
  String get crBegin => 'Begin';

  @override
  String crFoot(String place, String realm) {
    return 'Your journey begins at the $place, $realm';
  }

  @override
  String get tuSkip => 'Skip tutorial';

  @override
  String tuCounter(int n, int total) {
    return 'Tutorial · $n of $total';
  }

  @override
  String get tuGotIt => 'Got it';

  @override
  String get tu1Label => 'First breath';

  @override
  String get tu1Title => 'Tap to open your meridians';

  @override
  String get tu1Body =>
      'Tap your cultivator to gather Qi faster. Your dantian expands only when it is <b>full</b>, and only while you <b>Meditate</b>.';

  @override
  String get tu1Foot => '1 s of Qi per tap · first level-up in seconds';

  @override
  String get tu2Label => 'Break through';

  @override
  String get tu2Title => 'Spend your Qi to rise';

  @override
  String get tu2Body =>
      'Your pool covers the first cost. Tap <b>Breakthrough</b>: it spends current Qi, and Max Qi stays.';

  @override
  String get tu2Foot => 'Breaking through spends Qi. Refill, then grow again.';

  @override
  String get tu3Label => 'No cap';

  @override
  String get tu3Title => 'Max Qi never stops growing';

  @override
  String get tu3Body =>
      'A big pool can pay for several breakthroughs in a row, but you\'ll only see the cost when you try.';

  @override
  String get tu4Label => 'Battle';

  @override
  String get tu4Title => 'Battle is open';

  @override
  String tu4Body(String place) {
    return 'Tap <b>Battle</b>. Your cultivator fights on their own in $place.';
  }

  @override
  String tu4Foot(String at) {
    return 'Unlocked at $at';
  }

  @override
  String get tu5Label => 'Battle';

  @override
  String get tu5Title => 'Watch your pools';

  @override
  String tu5Body(String pct) {
    return 'In battle, HP and Qi drain much faster than they slowly regenerate, and nothing grows while fighting. At the <b>retreat point</b> ($pct% HP) your cultivator stops fighting to avoid dying.';
  }

  @override
  String get tu5Foot => 'Set it in Combat settings';

  @override
  String get tu6Label => 'Body';

  @override
  String get tu6Title => 'Train is open';

  @override
  String get tu6Body =>
      'Training refills HP 10× faster than base regen. Only a full body grows stronger, and only while you <b>Train</b>.';

  @override
  String tu6Foot(String at) {
    return 'Unlocked at $at · tap to train faster';
  }

  @override
  String get tuMemory1 => 'Memory Fragment I';

  @override
  String tuMonthlyLogin(int n) {
    return 'Monthly Jade Card · +$n Jade';
  }

  @override
  String get tuOk => 'OK';

  @override
  String get tuVisit => 'Visit';

  @override
  String get tuBag => 'Bag';

  @override
  String get tuTipWorkers => 'Workers never stop';

  @override
  String get tuTipPavilion => 'Swords for Spirit Stones';

  @override
  String get tuTipBag => 'Bag nearly full';

  @override
  String get tuTipLosses => 'Try an easier zone';

  @override
  String get tuTipTribHp => 'Refill HP first';

  @override
  String get tuTipAccessory => 'Check your new accessory';

  @override
  String get mClose => 'Close';

  @override
  String get mBack => 'Back';

  @override
  String get mLater => 'Later';

  @override
  String get mHp => 'HP';

  @override
  String get mQi => 'Qi';

  @override
  String mAlchemyN(String lvl) {
    return 'Alchemy $lvl';
  }

  @override
  String mDungeonN(String n) {
    return 'Dungeon $n';
  }

  @override
  String mRegionN(String n) {
    return 'Region $n';
  }

  @override
  String get mWardPill => 'Ward Pill';

  @override
  String mWaitMin(String m) {
    return '~$m min';
  }

  @override
  String mWaitMinShort(String m) {
    return '~${m}m';
  }

  @override
  String mWaitHm(String h, String m) {
    return '~${h}h ${m}m';
  }

  @override
  String get mWaitNever => '—';

  @override
  String get mRatingLow => 'Low';

  @override
  String get mRatingFair => 'Fair';

  @override
  String get mRatingGood => 'Good';

  @override
  String get mRatingCertain => 'Certain';

  @override
  String mOrdinal(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'first',
      '2': 'second',
      '3': 'third',
      '4': 'fourth',
      '5': 'fifth',
      '6': 'sixth',
      '7': 'seventh',
      '8': 'eighth',
      '9': 'ninth',
      'other': 'last',
    });
    return '$_temp0';
  }

  @override
  String get btRealmBreakthrough => 'Realm Breakthrough';

  @override
  String btFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String get btStep1Vessel => 'Step 1 · Gate pill';

  @override
  String btQiCovers(String cost) {
    return '<b>Qi covers the cost</b> <s>· cost $cost</s>';
  }

  @override
  String btQiShort(String cost) {
    return '<b>Qi is short</b> <s>· cost $cost</s>';
  }

  @override
  String btQiHaveOk(String qi) {
    return 'Qi $qi ✓';
  }

  @override
  String btQiHave(String qi) {
    return 'Qi $qi';
  }

  @override
  String btGatePill(String name, String grade) {
    return '<b>Gate pill · $name</b> <s>$grade</s>';
  }

  @override
  String btGrade(String grade) {
    return '$grade grade';
  }

  @override
  String get btPillMissing => 'not owned';

  @override
  String btOwned(String n) {
    return '×$n owned';
  }

  @override
  String get btStep2Roll => 'Step 2 · Heaven\'s roll';

  @override
  String get btSuccess => 'success';

  @override
  String get btNoRoll =>
      'No roll at this gate: with the Qi cost covered it always opens.';

  @override
  String get btAdWatched => 'Ad watched';

  @override
  String get btWatchAd => 'Watch an ad';

  @override
  String get btIfFails =>
      '<b>If the roll fails:</b> half of the Qi you put in is lost, <j>+1 Insight</j> for next time. The pill is kept. No injury.';

  @override
  String btIfSucceedsRealm(String target) {
    return '<b>If it succeeds:</b> you enter $target.';
  }

  @override
  String btIfSucceedsTrib(String trib, String last) {
    return '<r>If it succeeds: Tribulation $trib</r> follows$last. It is fought with your <b>current HP</b>.';
  }

  @override
  String btLastStrike(String n, String mult) {
    return ' (strike $n hits $mult)';
  }

  @override
  String btHpLine(String hp, String max, String pct) {
    return 'HP $hp / $max · $pct';
  }

  @override
  String get btMayPostpone => 'You may postpone it and Train up first.';

  @override
  String get btAttempt => 'Attempt Breakthrough';

  @override
  String get btAdLabel => 'Watch an ad for +10% success chance';

  @override
  String get btAdDone => '✓ +10%';

  @override
  String get btChanceFooter =>
      '2 chance pills per attempt · the gate pill does not count';

  @override
  String get btBaseChance => 'Base chance';

  @override
  String btInsightN(String n) {
    return 'Insight ×$n';
  }

  @override
  String btBodyPart(String stage) {
    return 'Body · $stage';
  }

  @override
  String get btAffix => 'Accessory affix';

  @override
  String btPillInUseLabel(String name, String bonus, String n) {
    return '$name in use, $bonus, $n owned. Tap to change pill';
  }

  @override
  String get btInUse => 'In use';

  @override
  String get btPillAddLabel => 'Empty chance-pill slot. Tap to add a pill';

  @override
  String get btAddPill => 'Add pill';

  @override
  String btPillLockedLabel(String name, String bonus, String lvl) {
    return '$name, $bonus, none owned. Alchemy level $lvl';
  }

  @override
  String get neTitleQi => 'Not enough Qi';

  @override
  String get neTitleHp => 'Not enough HP';

  @override
  String get neSeal => '危险';

  @override
  String get neWillFail => 'This attempt will fail.';

  @override
  String neCostsQi(String action, String dest, String cost, String have) {
    return '$action → $dest costs <b>$cost Qi</b>. You have $have.';
  }

  @override
  String neCostsHp(String action, String dest, String cost, String have) {
    return '$action → $dest costs <b>$cost HP</b>. You have $have.';
  }

  @override
  String get neCurrentVsRequired => 'Current vs required';

  @override
  String neMax(String max) {
    return 'Max $max';
  }

  @override
  String neHave(String v) {
    return 'have $v';
  }

  @override
  String neCost(String v) {
    return 'cost $v';
  }

  @override
  String get neWhatYouLose => 'What you would lose';

  @override
  String neDrainedQi(String have) {
    return '<b>Qi drained to 0.</b> <m>The $have you have is gone; Max Qi and your level stay.</m>';
  }

  @override
  String neDrainedHp(String have) {
    return '<b>HP drops to 1.</b> <m>The $have you have is gone; Max HP and your layer stay.</m>';
  }

  @override
  String neStackQi(String rate, String atk, String time) {
    return '<c>+1 Qi Deviation stack</c> <m>·</m> <b>Qi rate $rate · ATK $atk</b> <m>· $time</m>';
  }

  @override
  String neStackHp(String rate, String def, String time) {
    return '<r>+1 Internal Injury stack</r> <m>·</m> <b>Tempering $rate · DEF $def</b> <m>· $time</m>';
  }

  @override
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  ) {
    return 'You already carry <b>×$n</b> ($left left) → together <r>×$total: Qi rate $rate · ATK $atk</r>';
  }

  @override
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  ) {
    return 'You already carry <b>×$n</b> ($left left) → together <r>×$total: Tempering $rate · DEF $def</r>';
  }

  @override
  String get neRefillFirst => 'Refill first';

  @override
  String neMeditateLabel(String wait) {
    return 'Meditate to refill, about $wait';
  }

  @override
  String neTrainLabel(String wait) {
    return 'Train to refill, about $wait';
  }

  @override
  String get neMeditateRefill => 'Meditate to refill';

  @override
  String get neTrainRefill => 'Train to refill';

  @override
  String neQiPillLabel(String gain, String n) {
    return 'Use a Qi Recovery Pill, restores 50% of Max Qi ($gain), $n owned';
  }

  @override
  String neHealPillLabel(String gain, String n) {
    return 'Use a Healing Pill, restores 30% of Max HP ($gain), $n owned';
  }

  @override
  String get neUseQiPill => 'Use Qi Recovery Pill';

  @override
  String get neUseHealPill => 'Use Healing Pill';

  @override
  String nePlusQi(String v) {
    return '+$v Qi';
  }

  @override
  String nePlusHp(String v) {
    return '+$v HP';
  }

  @override
  String get neTryLabelQi =>
      'Try anyway: the attempt fails and you take a Qi Deviation stack';

  @override
  String get neTryLabelHp =>
      'Try anyway: the attempt fails and you take an Internal Injury stack';

  @override
  String get neTryAnyway => 'Try anyway';

  @override
  String get neTryNoteQi =>
      'Fails, drains Qi, adds the stack.\nNot recommended.';

  @override
  String get neTryNoteHp =>
      'Fails, HP drops to 1, adds the stack.\nNot recommended.';

  @override
  String get bsTitle => 'Body stage breakthrough';

  @override
  String bsStep1(String cost) {
    return 'Step 1 · HP check · cost $cost';
  }

  @override
  String bsHpCovers(String cost) {
    return '<b>HP covers the cost</b> <s>· cost $cost</s>';
  }

  @override
  String bsHpShort(String cost) {
    return '<b>HP is short</b> <s>· cost $cost</s>';
  }

  @override
  String bsHave(String v) {
    return 'have $v';
  }

  @override
  String bsHpPct(String p) {
    return 'HP $p';
  }

  @override
  String get bsBlood => 'Blood';

  @override
  String get bsPill => 'Pill';

  @override
  String get bsStep2 => 'Step 1 · Breakthrough materials';

  @override
  String get bsStep3 => 'Step 2 · What changes';

  @override
  String bsDefMult(String m) {
    return 'DEF ×$m';
  }

  @override
  String get bsMaxHp => 'Max HP';

  @override
  String get bsVisualSilver => 'Silver veins glow while training.';

  @override
  String get bsLeftStays =>
      'Whatever HP is left after the cost stays in the pool.';

  @override
  String bsNoRoll(String rate, String def, String min) {
    return '<b>No roll.</b> With the materials it always succeeds, if your HP lasts the whole breakthrough. Run dry: <r>HP drops to 1 and +1 Internal Injury</r> ($rate Tempering, $def DEF, $min min). Materials are kept.';
  }

  @override
  String get bsTemper => 'Breakthrough';

  @override
  String bsTemperNotReady(String reasons) {
    return 'Breakthrough: not ready. $reasons';
  }

  @override
  String bsHealLabel(String n) {
    return 'Use a Healing Pill: restores 30% of Max HP, $n owned';
  }

  @override
  String bsHealTag(String p) {
    return '+$p Max HP';
  }

  @override
  String bsTrainLabel(String wait) {
    return 'Train to refill, about $wait';
  }

  @override
  String bsTrainTag(String wait) {
    return 'Train $wait';
  }

  @override
  String bsGoBossLabel(String map, String boss) {
    return 'Go to $map and defeat $boss';
  }

  @override
  String get bsAllReady => 'Everything is ready · temper through';

  @override
  String bsFixFooter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fix the red items and the plaque lights up',
      two: 'Fix both red items and the plaque lights up',
      one: 'Fix the red item and the plaque lights up',
    );
    return '$_temp0';
  }

  @override
  String bsSourceMining(String lvl, String map) {
    return 'Mining $lvl · $map';
  }

  @override
  String bsSourceBoss(String boss, String map) {
    return '$boss, $map boss';
  }

  @override
  String bsSourceMarrow(String lvl) {
    return 'Alchemy $lvl · the only body pill';
  }

  @override
  String bsNeedMore(String n, String source) {
    return 'Need $n more: $source';
  }

  @override
  String bsGoLabel(String map) {
    return 'Go to $map';
  }

  @override
  String get ruRealmReached => 'Realm reached';

  @override
  String get ruBodyReached => 'Body stage reached';

  @override
  String ruFromToTrib(String from, String to, String n) {
    return '$from → $to · Tribulation $n cleared';
  }

  @override
  String get ruQiRate => 'Qi rate';

  @override
  String get ruMaxQi => 'Max Qi';

  @override
  String get ruMaxHp => 'Max HP';

  @override
  String get ruTempering => 'Tempering';

  @override
  String get ruExercise => 'Exercise';

  @override
  String get ruBath => 'Bath';

  @override
  String get ruTribRewards => 'Tribulation rewards:';

  @override
  String ruEssence(String n) {
    return 'Thunder Essence ×$n';
  }

  @override
  String ruJade(String n) {
    return 'Jade ×$n';
  }

  @override
  String get ruNewPaths => 'New paths open';

  @override
  String ruMemory(String n) {
    return 'Memory Fragment $n';
  }

  @override
  String ruMemoryLabel(String n) {
    return 'Memory Fragment $n, open the Past Life journal';
  }

  @override
  String get ruConsolidating => 'Consolidating…';

  @override
  String ruNewPoolQi(String a, String b) {
    return 'New pool $a / $b · Qi refills before it grows again';
  }

  @override
  String ruNewPoolHp(String a, String b) {
    return 'New pool $a / $b · HP refills before it grows again';
  }

  @override
  String get ruContinue => 'Continue';

  @override
  String get qdSeal => '走火';

  @override
  String get iiSeal => '内伤';

  @override
  String get qdTitle => 'Qi Deviation';

  @override
  String get iiTitle => 'Internal Injury';

  @override
  String get qdSub => 'Your Qi ran wild before it could break through.';

  @override
  String get iiSub => 'Your body gave way before it could break through.';

  @override
  String get qdHadVsNeeded => 'Had vs needed';

  @override
  String qdHad(String v) {
    return 'had $v';
  }

  @override
  String qdNow(String v) {
    return '· now $v';
  }

  @override
  String qdNeeded(String v) {
    return 'needed $v';
  }

  @override
  String qdStack(String n) {
    return 'Qi Deviation · stack $n';
  }

  @override
  String iiStack(String n) {
    return 'Internal Injury · stack $n';
  }

  @override
  String qdRate(String r) {
    return 'Qi rate $r';
  }

  @override
  String qdAtk(String a) {
    return ' · ATK $a';
  }

  @override
  String iiRate(String r) {
    return 'Tempering $r';
  }

  @override
  String iiDef(String d) {
    return ' · DEF $d';
  }

  @override
  String qdHeals(String time) {
    return 'Heals by itself in $time · stacks are unlimited';
  }

  @override
  String qdLeftLabel(String time) {
    return '$time left';
  }

  @override
  String qdSafe(String max) {
    return '<j>Your level and Max Qi are safe.</j> <m>Only the Qi you had is gone. Max Qi $max keeps its growth.</m>';
  }

  @override
  String iiSafe(String max) {
    return '<j>Your layer and Max HP are safe.</j> <m>Only the HP you had is gone. Max HP $max keeps its growth.</m>';
  }

  @override
  String qdNextTime(String pct, String action) {
    return 'Next time: refill to the <b>$pct marker</b> before you tap $action. The warning will tell you.';
  }

  @override
  String get qdWaysOut => 'Three ways out';

  @override
  String qdCureLabel(String n) {
    return 'Cure with a Meridian Mending Pill, clears all stacks, $n owned';
  }

  @override
  String get qdCure => 'Cure now';

  @override
  String qdMeditateLabel(String wait) {
    return 'Meditate to refill, about $wait at the reduced rate';
  }

  @override
  String iiTrainLabel(String wait) {
    return 'Train to refill, about $wait at the reduced rate';
  }

  @override
  String qdMeditateTag(String wait) {
    return 'Meditate $wait';
  }

  @override
  String iiTrainTag(String wait) {
    return 'Train $wait';
  }

  @override
  String qdQiPillTag(String p) {
    return '+$p Qi';
  }

  @override
  String get rfSeal => '未成';

  @override
  String get rfTitle => 'The Heavens Refused';

  @override
  String get rfSub => 'Not this time. Your foundation is unharmed.';

  @override
  String get rfHalfLost => 'Half the cost is lost';

  @override
  String rfLostQi(String v) {
    return '−$v Qi';
  }

  @override
  String rfQiCost(String qi, String cost) {
    return 'Qi $qi · cost $cost';
  }

  @override
  String rfNeeds(String v) {
    return 'needs $v to try again';
  }

  @override
  String rfInsight(String n) {
    return '+1 Insight → ×$n';
  }

  @override
  String rfInsightNext(String p) {
    return '<b>$p</b> on the next roll · spent on success';
  }

  @override
  String rfKept(String pill) {
    return 'No injury · $pill kept';
  }

  @override
  String get rfKeptNote => 'Gate pill kept.';

  @override
  String get rfKeptSpentNote =>
      'Gate pill kept; the chance pill was spent by the roll.';

  @override
  String rfNextRoll(String a, String b) {
    return 'Next roll <j>$a</j> <m>· $b with a new chance pill</m>';
  }

  @override
  String get rfTryAgain => 'Try again';

  @override
  String rfTryLabel(String need) {
    return 'Try again: not yet, needs $need Qi';
  }

  @override
  String rfQiChip(String qi) {
    return 'Qi $qi';
  }

  @override
  String rfQiPillTag(String p) {
    return '+$p Max Qi';
  }

  @override
  String get tribSeal => '天劫';

  @override
  String get tribTitle => 'Heavenly Tribulation';

  @override
  String tribSub(String num, String name, String from, String into) {
    return '$num · $name · $from → $into';
  }

  @override
  String tribStrikesLabel(String n) {
    return '$n strikes';
  }

  @override
  String get tribStrikes => 'strikes';

  @override
  String tribHeroLabel(String name) {
    return '$name waits on the summit';
  }

  @override
  String tribRealmBody(String realm, String body) {
    return '$realm · $body';
  }

  @override
  String get tribPending => 'Breakthrough pending';

  @override
  String get tribAsksLabel => 'Recommended versus your stats';

  @override
  String get tribAsks => 'Heaven asks';

  @override
  String get tribNeeded => 'Needed';

  @override
  String get tribYours => 'Yours';

  @override
  String get tribMaxHp => 'Max HP';

  @override
  String get tribResist => 'Lightning resist';

  @override
  String tribDamageOnly(String dmg) {
    return 'est. $dmg damage in all';
  }

  @override
  String tribResistLine(String parts, String dmg) {
    return 'Resist: $parts · est. $dmg damage in all';
  }

  @override
  String get tribPoolsLabel => 'The fight uses your current pools';

  @override
  String get tribNotFull => 'not full';

  @override
  String get tribSpentGate => 'spent on the gate';

  @override
  String tribSurvival(String rating, String pct) {
    return 'Survival from your <r>current</r> HP. Train to full first and it becomes <j>$rating · $pct</j>.';
  }

  @override
  String get tribSurvivalFull => 'Survival from your <j>full</j> HP.';

  @override
  String get tribReward => 'Reward';

  @override
  String tribRewardLine(String e, String j) {
    return 'Essence ×$e · $j Jade';
  }

  @override
  String get tribFace => 'Face the Heavens';

  @override
  String tribFaceSub(String hp, String rating) {
    return 'with $hp HP · $rating';
  }

  @override
  String tribRetryIn(String time) {
    return 'Retry in $time · or watch an ad';
  }

  @override
  String get tribFaceLabel => 'Face the Heavens: start the tribulation now';

  @override
  String get tribPostponeLabel =>
      'Postpone and refill: a one-tap Routine, Train to full then Meditate to full';

  @override
  String get tribPostpone => 'Postpone & refill';

  @override
  String get tribPostponeSub => 'Routine: Train to full → Meditate to full';

  @override
  String tribHealLabel(String n) {
    return 'Use a Healing Pill now, $n owned';
  }

  @override
  String tribLossRule(String min, String retry) {
    return 'Loss: Internal Injury ($min min) only · realm stays pending · retry in $retry min / ad';
  }

  @override
  String f22HeroLabel(String name, String n) {
    return '$name braces under strike $n';
  }

  @override
  String f22StrikeOf(String a, String n) {
    return 'Strike $a of $n';
  }

  @override
  String get f22Strike => 'Strike';

  @override
  String f22Of(String n) {
    return 'of $n';
  }

  @override
  String f22HudLabel(String name, String hp, String max, String qi) {
    return '$name, HP $hp of $max, Qi $qi';
  }

  @override
  String f22Qi(String p) {
    return 'Qi $p';
  }

  @override
  String f22HealAuto(String p) {
    return 'Healing Pill auto at $p';
  }

  @override
  String f22Won(String realm) {
    return 'The Heavens yield · $realm opens';
  }

  @override
  String get f22Survival => 'Survival';

  @override
  String get f22AtRisk => 'At risk';

  @override
  String get f22OnTrack => 'On track';

  @override
  String f22Rest(String range, String dmg, String last) {
    return 'strikes $range est. <v>$dmg</v>$last';
  }

  @override
  String f22LastX(String m) {
    return ' (last $m)';
  }

  @override
  String get f22Falls => 'HP falls to 0 · heal now';

  @override
  String f22Ends(String hp) {
    return 'Ends at ~$hp HP';
  }

  @override
  String f22HealFires(String p, String v) {
    return 'below $p a Healing Pill fires (+$v)';
  }

  @override
  String f22HealLabel(String n, String p) {
    return 'Use a Healing Pill now, $n owned, auto at $p HP';
  }

  @override
  String f22Footer(String ord, String realm) {
    return 'Survive the $ord and $realm opens · heaven judges you alone, pets wait below';
  }

  @override
  String get f22Lost => 'Struck down';

  @override
  String f22LostSub(String time) {
    return 'Internal Injury · the realm stays pending · retry in $time';
  }

  @override
  String unDialogLabel(String name) {
    return '$name unlocked';
  }

  @override
  String get unSeal => '解锁';

  @override
  String unNew(String name) {
    return 'New: $name';
  }

  @override
  String unAt(String realm, String level) {
    return 'UNLOCKED AT $realm $level';
  }

  @override
  String get unGoThere => 'Go there';

  @override
  String unAlso(String at) {
    return 'Also unlocked at $at';
  }

  @override
  String get unDescRoutines =>
      'Chain Battle, Train and Meditate into a loop that keeps running while you\'re away.';

  @override
  String get unDescCombat =>
      'Fight monsters on the map for Spirit Stones, gear and materials. Twenty wins clear a zone.';

  @override
  String get unDescPavilion =>
      'A sword shop whose stock changes every 6 hours. Spend Spirit Stones on swords and manuals.';

  @override
  String get unDescBody =>
      'Train your body: HP grows while you train, and every stage hardens your DEF.';

  @override
  String get unDescAlchemy =>
      'Brew pills from herbs: healing, Qi recovery and the pills that help you break through.';

  @override
  String get unDescForging => 'Enhance, craft and salvage gear at the forge.';

  @override
  String get unDescDungeon =>
      'Clear the waves and the boss of Spirit Vein Cave for ore, crystals and gear.';

  @override
  String get unDescRebirth =>
      'Not yet. Rebirth when progress slows: start again with Karma for permanent perks.';

  @override
  String get unDescTribulations =>
      'From Golden Core on, the Heavens test each breakthrough with lightning. HP, DEF and resist decide it.';

  @override
  String get unFindRoutines =>
      'Find it later on the ⟳ tile beside Battle · Cultivate · Train.';

  @override
  String get unFindCombat => 'Find it later on the Battle tile and the Map.';

  @override
  String get unFindShop => 'Find it later in the Shop.';

  @override
  String get unFindBody => 'Find it later on the Train tile beside Cultivate.';

  @override
  String get unFindAlchemy => 'Find it later on the Alchemy icon on the left.';

  @override
  String get unFindForge => 'Find it later on the Gear screen.';

  @override
  String get unFindMap => 'Find it later on the Map.';

  @override
  String get unFindRebirth => 'Find it later on the Rebirth icon on the right.';

  @override
  String get unFindTribulations =>
      'It comes after a successful roll at a realm gate.';

  @override
  String get unDescWoodcutting =>
      'Fell spirit trees for wood: alchemy fuel, Forge recipes and rare herbs.';

  @override
  String get unDescFishing =>
      'Fish spirit waters for fish to cook and rare pearls for accessories.';

  @override
  String get unDescCooking =>
      'Cook fish and grain into meals that strengthen you, and food for your pets.';

  @override
  String get unFindWorkers => 'Find it later on the Alchemy icon → Workers.';

  @override
  String get unPreset => 'Preset · Grind & Grow';

  @override
  String unUntilHp(String p) {
    return 'until HP < $p';
  }

  @override
  String get unUntilFull => 'until HP full';

  @override
  String get unFor1h => 'for 1 h';

  @override
  String get unMeditate => 'Meditate';

  @override
  String get unRepeats =>
      'Repeats · never breaks through or starts a tribulation';

  @override
  String get grToast => 'Ground unlocked';

  @override
  String grToastSub(String name, String verb, String mult) {
    return '$name · $verb $mult';
  }

  @override
  String get grMeditate => 'Meditate';

  @override
  String get grTrain => 'Train';

  @override
  String grDialogLabel(String name) {
    return '$name unlocked';
  }

  @override
  String get grMeditationSite => 'Meditation Site';

  @override
  String get grTrainingGround => 'Training Ground';

  @override
  String grKindElement(String kind, String el) {
    return '$kind · $el';
  }

  @override
  String grKindFocus(String kind, String ex) {
    return '$kind · $ex';
  }

  @override
  String get grMinRealm => 'Min realm';

  @override
  String get grUpkeep => 'Upkeep';

  @override
  String get grFree => 'Free';

  @override
  String grPerHour(String v) {
    return '$v/h';
  }

  @override
  String get grAffinity => 'Affinity';

  @override
  String grAffinityValue(String el, String p) {
    return '$el $p';
  }

  @override
  String get grFocus => 'Focus';

  @override
  String grFocusValue(String p) {
    return '$p XP';
  }

  @override
  String get grCompared => 'Compared with your site';

  @override
  String grRate(String v) {
    return '$v/s';
  }

  @override
  String grQiWhile(String a, String b) {
    return 'Qi while meditating · $a → $b';
  }

  @override
  String grHpWhile(String a, String b) {
    return 'Tempering while training · $a → $b';
  }

  @override
  String grHintNone(String method, String el, String p) {
    return 'Your method, <b>$method</b>, has no element. Learn a $el method for $p more here.';
  }

  @override
  String grHintMatch(String method, String p) {
    return 'Your method, <b>$method</b>, matches this site: $p included.';
  }

  @override
  String grHintOther(String method, String mel, String el, String p) {
    return 'Your method, <b>$method</b> ($mel), does not match. A $el method adds $p here.';
  }

  @override
  String grHintFocus(String ex, String p) {
    return 'Train <b>$ex</b> here for $p mastery XP.';
  }

  @override
  String get grUseNow => 'Use now';

  @override
  String get grUseNowNote =>
      'Use now opens the map with the Meditate filter on.';

  @override
  String get grUseNowNoteTrain =>
      'Use now opens the map with the Train filter on.';

  @override
  String toastBtDetail(String m) {
    return 'Breakthrough · ATK $m';
  }

  @override
  String toastTemperDetail(String m) {
    return 'Breakthrough · DEF $m';
  }

  @override
  String get toastAuto => 'Auto';

  @override
  String get tipBetterSite => 'Better site unlocked';

  @override
  String get tipBetterGround => 'Better ground unlocked';

  @override
  String get tipSwitch => 'Switch';

  @override
  String get tipBodyWeak => 'Body lags · train first';

  @override
  String get toastQuestDone => 'Quest complete';

  @override
  String get toastClaim => 'Claim';

  @override
  String toastUnlocked(String name) {
    return '$name unlocked';
  }

  @override
  String get toastHonourDone => 'Honour earned';

  @override
  String toastQuestLabel(String quest) {
    return '$quest complete, tap to claim';
  }

  @override
  String lfFurnaceToast(String name, String success) {
    return '$name · +$success% success';
  }

  @override
  String lfLockToast(String realm) {
    return 'Opens at $realm 1';
  }

  @override
  String lfAutoSalvageToast(String n, String max) {
    return 'Salvage $n/$max by hand';
  }

  @override
  String get lfLockedToast => 'Locked · never salvaged';

  @override
  String get lfStep4Toast => 'Needs Disciplined Routine';

  @override
  String get qsTitle => 'Quests';

  @override
  String qsResetsIn(String t) {
    return 'Resets in $t';
  }

  @override
  String get qsTabDaily => 'Daily';

  @override
  String get qsTabWeekly => 'Weekly';

  @override
  String get qsTabPath => 'Path';

  @override
  String get qsTabHonours => 'Honours';

  @override
  String get qsDailyMerit => 'Daily Merit';

  @override
  String qsMeritDone(String n, String of) {
    return '$n / $of done';
  }

  @override
  String qsRerollFree(String n) {
    return 'Reroll · $n free';
  }

  @override
  String get qsRerollAd => 'Reroll · ad';

  @override
  String get qsRerollNone => 'No rerolls';

  @override
  String get qsRerollPick => 'Tap › to reroll';

  @override
  String get qsRerollCancel => 'Reroll off';

  @override
  String get qsOpen => 'Open!';

  @override
  String qsMerit5(String jade) {
    return '5/5 · +$jade Jade · +1 pt';
  }

  @override
  String get qsMerit3 => '3/5';

  @override
  String get qsOpenChest3 => 'Open the 3-quest chest';

  @override
  String get qsOpenChest5 => 'Open the 5-quest chest';

  @override
  String get qsWeeklyChest => 'Weekly Chest';

  @override
  String qsWeeklyNext(String pts, String reward) {
    return 'Next at $pts pts: $reward · 1 pt per full day';
  }

  @override
  String get qsWeeklyAll => 'All chests reached · 1 pt per full day';

  @override
  String qsWeeklyReady(String pts) {
    return '$pts-pt chest ready · tap to open';
  }

  @override
  String qsChestTier(String pts) {
    return '$pts pts';
  }

  @override
  String qsPathLabel(String c, String i, String n) {
    return 'Path · Chapter $c · $i/$n';
  }

  @override
  String get qsPathDone => 'Path · all chapters done';

  @override
  String get qsPathDoneLine => 'The path goes on beyond the Void';

  @override
  String qsChapter(String n, String name) {
    return 'Chapter $n · $name';
  }

  @override
  String get qsChapterReward => 'Chapter reward';

  @override
  String qsStepReward(String n) {
    return 'Each step: Jade ×$n';
  }

  @override
  String get qsClaimAll => 'Claim all';

  @override
  String get qsClaim => 'Claim reward';

  @override
  String qsGoTo(String where) {
    return 'Go to $where';
  }

  @override
  String qsLockedDaily(String at) {
    return 'Daily Quests open at $at';
  }

  @override
  String qsLockedHonours(String at) {
    return 'Honours open at $at';
  }

  @override
  String get qsLockedNote => 'What you achieve before then is kept.';

  @override
  String get qsClaimed => 'Claimed';

  @override
  String qsGot(String what) {
    return 'Claimed: $what';
  }

  @override
  String qsDqQi3(String n) {
    return 'Break through $n Qi levels';
  }

  @override
  String qsDqTap(String n) {
    return 'Tap your cultivator $n times';
  }

  @override
  String qsDqKill(String n) {
    return 'Defeat $n monsters';
  }

  @override
  String qsDqBoss(String n) {
    return 'Defeat any map boss $n times';
  }

  @override
  String get qsDqOffline => 'Collect offline gains once';

  @override
  String qsDqMine(String n) {
    return 'Mine $n ore';
  }

  @override
  String qsDqPills(String n) {
    return 'Craft $n pills';
  }

  @override
  String qsDqBody(String n) {
    return 'Gain a body layer or $n mastery';
  }

  @override
  String get qsDqBath => 'Use a Medicinal Bath';

  @override
  String qsDqEnhance(String n) {
    return 'Enhance gear $n times';
  }

  @override
  String qsDqSalvage(String n) {
    return 'Salvage $n items';
  }

  @override
  String qsDqWood(String n) {
    return 'Cut $n wood';
  }

  @override
  String qsDqDungeon(String n) {
    return 'Run $n dungeon entries';
  }

  @override
  String qsDqFish(String n) {
    return 'Catch $n fish';
  }

  @override
  String qsDqCook(String n) {
    return 'Cook $n meals';
  }

  @override
  String qsDqTower(String n) {
    return 'Climb $n Trial Tower floors';
  }

  @override
  String qsDqPet(String n) {
    return 'Feed your pet $n times';
  }

  @override
  String qsDqField(String n) {
    return 'Harvest $n Spirit Field plots';
  }

  @override
  String get qsDqAttempt => 'Attempt a gate or Tribulation';

  @override
  String get qsDqSect => 'Contribute to your Sect once';

  @override
  String qsDqRestore(String n) {
    return 'Use $n restoration pills';
  }

  @override
  String qpReach(String realm) {
    return 'Reach $realm';
  }

  @override
  String qpKillsOn(String n, String map) {
    return 'Defeat $n monsters in $map';
  }

  @override
  String get qpEquipSword => 'Buy or equip a sword';

  @override
  String qpExercise(String exercise) {
    return 'Start $exercise';
  }

  @override
  String qpMine(String n, String ore) {
    return 'Mine $n $ore';
  }

  @override
  String qpBoss(String boss) {
    return 'Defeat the $boss';
  }

  @override
  String qpCraftFirst(String pill) {
    return 'Craft your first $pill';
  }

  @override
  String qpCraft(String pill) {
    return 'Craft a $pill';
  }

  @override
  String get qpForge => 'Forge an item';

  @override
  String qpDungeon(String dungeon) {
    return 'Clear $dungeon once';
  }

  @override
  String qpBody(String stage) {
    return 'Complete $stage';
  }

  @override
  String qpTrib(String n) {
    return 'Survive Tribulation $n';
  }

  @override
  String qpSkill(String skill, String n) {
    return 'Reach $skill $n';
  }

  @override
  String qpTower(String n) {
    return 'Clear Trial Tower floor $n';
  }

  @override
  String get qpViewRebirth => 'View the Rebirth screen';

  @override
  String get hnFromAch => 'FROM ACHIEVEMENTS';

  @override
  String hnQiTotal(String pct) {
    return '+$pct% Qi';
  }

  @override
  String hnAll(String n, String of) {
    return 'All · $n/$of';
  }

  @override
  String hnCatCount(String name, String n, String of) {
    return '$name $n/$of';
  }

  @override
  String get hnCatCultivation => 'Cultivation';

  @override
  String get hnCatBody => 'Body';

  @override
  String get hnCatRebirth => 'Rebirth';

  @override
  String get hnCatCombat => 'Combat';

  @override
  String get hnCatGear => 'Gear';

  @override
  String get hnCatSkills => 'Skills';

  @override
  String get hnCatCollection => 'Collection';

  @override
  String get hnCatSocial => 'Social';

  @override
  String get hnDone => 'Done!';

  @override
  String hnActive(String bonus) {
    return '$bonus active';
  }

  @override
  String get hnFooter =>
      'Achievement bonuses are permanent and survive Rebirth. All of them together reach +300% Qi.';

  @override
  String hnClaimLabel(String bonus) {
    return 'Claim: $bonus';
  }

  @override
  String get hnKindPermanent => 'PERMANENT';

  @override
  String get hnKindBreakthrough => 'BREAKTHROUGH';

  @override
  String get hnKindOnce => 'ONE-TIME';

  @override
  String get hnKindUnlock => 'UNLOCK';

  @override
  String get hnTitles => 'Titles';

  @override
  String get hnTitleNone => 'No title';

  @override
  String get hnTitleOn => 'Worn';

  @override
  String hnTitleEarned(String title) {
    return 'New title: $title';
  }

  @override
  String hnAchDone(String name) {
    return 'Achievement: $name';
  }

  @override
  String get rkTitle => 'Ranks';

  @override
  String get rkGlobal => 'Global';

  @override
  String get rkTabRealm => 'Realm';

  @override
  String get rkTabPower => 'Power';

  @override
  String get rkTabTower => 'Trial Tower';

  @override
  String rkSeason(String n) {
    return 'Season $n';
  }

  @override
  String rkEndsIn(String time) {
    return '· ends in $time';
  }

  @override
  String get rkThisWeek => 'This week';

  @override
  String rkResetsIn(String time) {
    return '· resets in $time';
  }

  @override
  String get rkAllTime => 'All-time';

  @override
  String get rkAllTimeSub => '· highest realm reached';

  @override
  String get rkOfflineTag => '· offline';

  @override
  String rkRewards(String a, String b) {
    return 'Top 100: title frame + <j>Jade ×$a</j> · Top 1,000: <j>Jade ×$b</j>';
  }

  @override
  String get rkRewardsRealm => 'Top 100: title frame';

  @override
  String get rkRewardsTower =>
      'Top 10: <j>Tower Lord frame</j> · Top 100: Tower Lord title';

  @override
  String get rkYou => 'YOU';

  @override
  String rkToday(String n) {
    return '▲$n today';
  }

  @override
  String get rkNoTitle => 'No title';

  @override
  String get rkFooter =>
      'Ranks come from cloud-validated saves only. Friends filter arrives with Sects.';

  @override
  String get rkLoading => 'Reading the Heavenly Ranks…';

  @override
  String get rkLoadingSub => 'Your own score is below.';

  @override
  String get rkOffline => 'Ranks need a connection';

  @override
  String get rkOfflineSub =>
      'Your own score is below. The boards load when you are online.';

  @override
  String get rkEmpty => 'No one is ranked yet';

  @override
  String get rkEmptySub => 'Your next cloud save puts you on this board.';

  @override
  String get rkEmptyTowerSub =>
      'Clear a floor this week; your next cloud save ranks you.';

  @override
  String get rkPending => 'Checking your latest progress';

  @override
  String get rkNameHidden => 'Name hidden · tap to change';

  @override
  String rkYouLabel(String rank, String score) {
    return 'Your rank: $rank, $score. Tap to change your name on the ranks.';
  }

  @override
  String get rkNameTitle => 'Your name on the ranks';

  @override
  String get rkNameSub =>
      'Your cultivator\'s name, shown on every board: 2 to 16 letters (spaces, \' and - allowed).';

  @override
  String get rkNameField => 'Name';

  @override
  String get rkNameSave => 'Save';

  @override
  String get rkNameCancel => 'Cancel';

  @override
  String get rkNameErrLength => '2 to 16 letters, please';

  @override
  String get rkNameErrChars => 'Letters, spaces, \' and - only';

  @override
  String get rkNameErrBlocked => 'That name can\'t be shown on the ranks';

  @override
  String get rkNameErrOffline =>
      'The Heavens can\'t be reached. Try again later.';

  @override
  String rkFloor(String n) {
    return 'F$n';
  }

  @override
  String rkRowLabel(String rank, String name, String score) {
    return 'Rank $rank: $name, $score';
  }

  @override
  String get mlTitle => 'Mail';

  @override
  String mlStatus(String u, String c) {
    return '$u unread · $c to claim';
  }

  @override
  String mlFrom(String who, String when) {
    return 'From $who · $when';
  }

  @override
  String mlAttachments(String n) {
    return 'Attachments · $n';
  }

  @override
  String mlExpiresIn(String t) {
    return 'Expires in $t';
  }

  @override
  String get mlVanish => 'Unclaimed letters vanish with their gifts.';

  @override
  String get mlClaim => 'Claim';

  @override
  String mlClaimedAgo(String t) {
    return 'claimed $t';
  }

  @override
  String mlPage(String i, String n) {
    return '— $i of $n —';
  }

  @override
  String get mlEmpty => 'No letters';

  @override
  String get mlEmptySub =>
      'Gifts from the Elders, quest leftovers and event rewards arrive here.';

  @override
  String mlDaysAgo(String n) {
    return '$n days ago';
  }

  @override
  String get mlDayAgo => '1 day ago';

  @override
  String mlHoursAgo(String n) {
    return '$n h ago';
  }

  @override
  String get mlJustNow => 'just now';

  @override
  String get mlUnread => 'Unread';

  @override
  String mlOpenLetter(String title) {
    return 'Open letter: $title';
  }

  @override
  String get mlStones => 'Spirit Stones';

  @override
  String mlJade(String n) {
    return 'Jade ×$n';
  }

  @override
  String mlInsight(String n) {
    return 'Insight ×$n';
  }

  @override
  String get mlTemper => 'Tempering burst';

  @override
  String get mlEarthGear => 'Earth gear piece';

  @override
  String get mlHeavenGear => 'Heaven gear piece';

  @override
  String get mlSpiritSword => 'Spirit sword';

  @override
  String get mlEarthTalisman => 'Earth Talisman';

  @override
  String mlKarma(String n) {
    return 'Karma ×$n';
  }

  @override
  String qsRebirthUnclaimed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n quest rewards unclaimed',
      one: '1 quest reward unclaimed',
    );
    return '$_temp0';
  }

  @override
  String get tapToGatherQi => 'Tap to gather Qi';

  @override
  String get tapToTrainFaster => 'Tap to train faster';

  @override
  String get breakthrough => 'Breakthrough';

  @override
  String get temperThrough => 'Breakthrough';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return 'Defeated · $zone back to 0/$wins';
  }

  @override
  String get menu => 'Menu';

  @override
  String get buyJade => 'Buy Jade';

  @override
  String profileOpen(String name, String realm) {
    return '$name, $realm. Open the character overview';
  }

  @override
  String get railMap => 'Map';

  @override
  String get railAlchemy => 'Alchemy';

  @override
  String get railGear => 'Gear';

  @override
  String get railPets => 'Pets';

  @override
  String get railMail => 'Mail';

  @override
  String get railStarter => 'Starter';

  @override
  String get railQuests => 'Quests';

  @override
  String get railShop => 'Shop';

  @override
  String get railEvent => 'Event';

  @override
  String get railRebirth => 'Rebirth';

  @override
  String get railRanks => 'Ranks';

  @override
  String get tagBestValue => 'Best Value!';

  @override
  String get tagFree => 'FREE';

  @override
  String realmShort(String realm, String level) {
    return '$realm $level';
  }

  @override
  String lockedUntil(String system, String when) {
    return '$system, locked until $when';
  }

  @override
  String get comingSoonBody => 'This opens in a coming update.';

  @override
  String get nextGoal => 'Next Goal';

  @override
  String get goalGo => 'Go!';

  @override
  String goalDefeatBoss(String boss) {
    return 'Defeat the\n$boss';
  }

  @override
  String goalClearZone(String zone, String map) {
    return 'Clear $zone\nin $map';
  }

  @override
  String goalReachBattle(String target) {
    return 'Reach $target\nto start battling';
  }

  @override
  String goalReachRealm(String realm) {
    return 'Reach\n$realm';
  }

  @override
  String goalReward(String n) {
    return '×$n';
  }

  @override
  String goalLabel(String goal, String progress) {
    return 'Next goal: $goal, $progress. Go';
  }

  @override
  String qiPerSecond(String rate) {
    return '+$rate Qi/s';
  }

  @override
  String poolOfMax(String max) {
    return '/ $max';
  }

  @override
  String qiGaugeLabel(String current, String max) {
    return 'Qi $current of $max max';
  }

  @override
  String hpGaugeLabel(String current, String max) {
    return 'HP $current of $max max';
  }

  @override
  String meditateGroundLabel(String ground, String rate, String mult) {
    return 'Meditation Site: $ground, $rate Qi per second, $mult. Opens the map with the Meditate filter';
  }

  @override
  String get breakthroughGlyph => '突破';

  @override
  String breakthroughLabel(String target) {
    return 'Breakthrough to $target';
  }

  @override
  String get auto => 'Auto';

  @override
  String get autoOff => 'Auto off';

  @override
  String autoLabel(String state) {
    return 'Routine: $state';
  }

  @override
  String get routineOn => 'running';

  @override
  String get routineOff => 'off';

  @override
  String get heroTapLabel => 'Your cultivator. Tap to gather Qi';

  @override
  String get tileBattle => 'Battle';

  @override
  String get tileCultivate => 'Cultivate';

  @override
  String get tileTrain => 'Train';

  @override
  String zoneChip(String map, String zone) {
    return '$map Z$zone';
  }

  @override
  String bossChip(String map) {
    return '$map Boss';
  }

  @override
  String tileBattleLabel(String where) {
    return 'Battle: $where';
  }

  @override
  String tileCultivateLabel(String ground, String mult) {
    return 'Cultivate: $ground $mult';
  }

  @override
  String tileTrainLabel(String ground, String mult) {
    return 'Train: $ground $mult';
  }

  @override
  String get temperGlyph => '炼体';

  @override
  String temperLabel(String target) {
    return 'Breakthrough to $target';
  }

  @override
  String layerOfNine(String n) {
    return 'Layer $n / 9';
  }

  @override
  String layerOfNineLabel(String n) {
    return 'Layer $n of 9';
  }

  @override
  String temperRate(String rate) {
    return '+$rate/s';
  }

  @override
  String temperRateLabel(String rate) {
    return 'Tempering per second, $rate. Tap for the sources breakdown';
  }

  @override
  String stageTempered(String stage) {
    return '$stage, tempered';
  }

  @override
  String stageCurrent(String stage) {
    return '$stage, current stage';
  }

  @override
  String stageNextLocked(String stage) {
    return '$stage, next stage, locked';
  }

  @override
  String get mortalBody => 'Mortal Body';

  @override
  String masteryChip(String level) {
    return 'M$level';
  }

  @override
  String exerciseLabel(String name, String level) {
    return '$name, mastery $level';
  }

  @override
  String exerciseActiveLabel(String name, String level) {
    return '$name, active, mastery $level';
  }

  @override
  String get exerciseFocusSuffix => 'focus exercise here: +50% mastery XP';

  @override
  String exerciseLocked(String name, String stage) {
    return '$name, unlocks at $stage';
  }

  @override
  String bathActiveChip(String mult, String min) {
    return '×$mult · ${min}m';
  }

  @override
  String bathActiveLabel(String name, String mult, String min) {
    return '$name active: ×$mult Tempering, $min minutes left';
  }

  @override
  String ownedChip(String n) {
    return '×$n';
  }

  @override
  String ownedLabel(String name, String n) {
    return '$name, $n owned';
  }

  @override
  String bloodGateWarning(String name) {
    return '$name is needed for your next stage breakthrough. Keep it for the gate.';
  }

  @override
  String trainGroundLabel(String ground, String mult) {
    return 'Training Ground: $ground, $mult Tempering. Opens the map with the Train filter';
  }

  @override
  String get trainHeroTapLabel => 'Your cultivator. Tap to train faster';

  @override
  String injuriesLabel(String n) {
    return 'Injuries ×$n. Tap for every stack and its timer';
  }

  @override
  String get chBack => 'Back';

  @override
  String get chClose => 'Close';

  @override
  String get chNavOverview => 'Overview';

  @override
  String get chNavEquipment => 'Equipment';

  @override
  String get chNavTechniques => 'Techniques';

  @override
  String get chNavBag => 'Bag';

  @override
  String get chNavPets => 'Pets';

  @override
  String get chNavCosmetics => 'Cosmetics';

  @override
  String chComingLater(String system) {
    return '$system: coming soon';
  }

  @override
  String get chEquipmentTitle => 'Equipment';

  @override
  String get chCharacterTitle => 'Character';

  @override
  String get chTechniquesTitle => 'Techniques';

  @override
  String get chBagTitle => 'Bag';

  @override
  String get chPavilionTitle => 'Sword Pavilion';

  @override
  String get chPowerWord => 'power';

  @override
  String chPowerLabel(String power) {
    return 'Combat power $power';
  }

  @override
  String get chLoadoutMeditate => 'Meditate';

  @override
  String get chLoadoutBattle => 'Battle';

  @override
  String get chLoadoutTribulation => 'Tribulation';

  @override
  String chLoadoutActive(String name) {
    return '$name loadout, active';
  }

  @override
  String chLoadoutLocked(String name, String at) {
    return '$name loadout, locked until $at';
  }

  @override
  String chLoadoutLabel(String name) {
    return '$name loadout, tap to wear, long-press to rename or overwrite';
  }

  @override
  String chLoadoutWorn(String name) {
    return '$name loadout';
  }

  @override
  String chLoadoutNew(String name) {
    return '$name set · Auto-equip fills it';
  }

  @override
  String chLoadoutSheetTitle(String name) {
    return '$name loadout';
  }

  @override
  String get chLoadoutName => 'Name';

  @override
  String chLoadoutNameHint(String name) {
    return '$name';
  }

  @override
  String get chLoadoutWornNote => 'Worn now: it holds whatever you equip.';

  @override
  String chLoadoutHolds(String n, String prio) {
    return 'Holds $n of 7 pieces · Prioritise $prio';
  }

  @override
  String get chLoadoutEmpty =>
      'Not used yet: the first tap copies what you wear.';

  @override
  String get chLoadoutOverwrite => 'Save what I wear here';

  @override
  String get chLoadoutSaved => 'Loadout saved';

  @override
  String get chLoadoutWear => 'Wear this set';

  @override
  String get chLoadoutAuto => 'Prepared Mind · wear it while';

  @override
  String get chLoadoutAutoOff =>
      'The Karma perk Prepared Mind swaps sets by activity.';

  @override
  String get chLoadoutDone => 'Done';

  @override
  String chLoadoutsLater(String at) {
    return 'Loadouts open at $at';
  }

  @override
  String get chDamageCaps => 'DAMAGE';

  @override
  String get chSlotEmpty => 'Empty';

  @override
  String chSlotEmptyLabel(String slot) {
    return '$slot: empty';
  }

  @override
  String chSwordSlotLabel(String name, String rarity, String enh, String mult) {
    return 'Sword: $name, $rarity rarity $enh, Damage $mult';
  }

  @override
  String chArmorSlotLabel(String slot, String name, String enh, String stats) {
    return '$slot: $name $enh, $stats';
  }

  @override
  String chArmorRobeLine(String hp, String def) {
    return '+$hp HP · +$def DEF';
  }

  @override
  String chArmorBracersLine(String atk, String crit) {
    return '+$atk ATK · +$crit Crit';
  }

  @override
  String chArmorBootsLine(String spd, String dodge) {
    return '+$spd SPD · +$dodge Dodge';
  }

  @override
  String get chAccessories => 'Accessories';

  @override
  String chAccessoryLabel(String slot, String meta, String stats) {
    return '$slot: $meta, $stats';
  }

  @override
  String get chAccessoryEmpty => 'Empty · accessories drop in battle';

  @override
  String chPendantSlotOpens(String realm) {
    return 'Pendant slot: $realm 1';
  }

  @override
  String chStatsOf(String n, String max) {
    return '$n of $max stats';
  }

  @override
  String chTierShort(String tier) {
    return 'T$tier';
  }

  @override
  String chItemLevel(String level) {
    return 'Lv $level';
  }

  @override
  String chStatsCount(String n) {
    return '$n stats';
  }

  @override
  String get chPrioritise => 'Prioritise';

  @override
  String get chPrioQi => 'Qi';

  @override
  String get chPrioBody => 'Body';

  @override
  String get chPrioDamage => 'Damage';

  @override
  String get chPrioStones => 'Stones';

  @override
  String chPrioritiseLabel(String name) {
    return 'Prioritise $name when auto-equipping';
  }

  @override
  String get chAutoEquipBest => 'Auto-equip best';

  @override
  String chAutoEquipLabel(String name) {
    return 'Auto-equip the best gear for $name';
  }

  @override
  String chCompareLabel(String name) {
    return '$name: item card and comparison';
  }

  @override
  String get chNewTag => 'NEW';

  @override
  String chDroppedJustNow(String src) {
    return '$src · just now';
  }

  @override
  String chReqOk(String realm) {
    return 'Requires $realm · you can wear it';
  }

  @override
  String chReqBlocked(String realm) {
    return 'Requires $realm · not yet';
  }

  @override
  String chRolledStats(String rarity) {
    return 'Rolled stats · where each landed in the $rarity range';
  }

  @override
  String get chNoRolledStats => 'Fixed stats only';

  @override
  String get chComparedWithEquipped => 'Compared with equipped';

  @override
  String get chThisIsEquipped => 'This piece is equipped';

  @override
  String get chNothingEquipped => 'Nothing equipped';

  @override
  String chDeltaNew(String v) {
    return '$v new';
  }

  @override
  String chDeltaLost(String v) {
    return '$v lost';
  }

  @override
  String chVerdictLoadout(String group) {
    return '$group loadout:';
  }

  @override
  String chVerdictHp(String hp) {
    return '$hp Max HP';
  }

  @override
  String chVerdictQiUp(String pct) {
    return 'faster Qi by $pct';
  }

  @override
  String chVerdictQiDown(String pct) {
    return 'slower Qi by $pct';
  }

  @override
  String chVerdictTemperUp(String pct) {
    return 'faster Tempering by $pct';
  }

  @override
  String chVerdictTemperDown(String pct) {
    return 'slower Tempering by $pct';
  }

  @override
  String chVerdictPower(String power) {
    return '$power combat power';
  }

  @override
  String get chVerdictSame => 'no change';

  @override
  String chVerdictBetterFor(String acts) {
    return 'Better for $acts.';
  }

  @override
  String chVerdictWorseFor(String acts) {
    return 'Worse for $acts.';
  }

  @override
  String chVerdictMixed(String better, String worse) {
    return 'Better for $better, not for $worse.';
  }

  @override
  String get chActBattle => 'Battle';

  @override
  String get chActTrain => 'Train';

  @override
  String get chActMeditate => 'Meditate';

  @override
  String get chListAnd => ' and ';

  @override
  String get chListOr => ' or ';

  @override
  String get chEquip => 'Equip';

  @override
  String get chUnequip => 'Unequip';

  @override
  String get chEnhanceOne => 'Enhance +1';

  @override
  String chEnhanceLabel(String stones) {
    return 'Enhance +1 for $stones Spirit Stones';
  }

  @override
  String chEnhanceSuccess(String level) {
    return 'Enhanced to +$level';
  }

  @override
  String chEnhanceFail(String level) {
    return 'Strike failed · +$level';
  }

  @override
  String get chEnhanceShort => 'Not enough stones';

  @override
  String get chSalvage => 'Salvage';

  @override
  String chSalvageLabel(String stones) {
    return 'Salvage for $stones Spirit Stones';
  }

  @override
  String chSalvageRefining(String n) {
    return '· $n Refining';
  }

  @override
  String get chSalvageEquipped => 'Unequip it first';

  @override
  String get chSalvageLocked => 'Locked items are never salvaged';

  @override
  String get chLockItemLabel =>
      'Lock this item (locked items are never salvaged)';

  @override
  String get chReforgeLabel => 'Reforge one stat (Reforge I)';

  @override
  String get chReforgeAtForge => 'Reforge at the Forge';

  @override
  String get chCombatPower => 'Combat Power';

  @override
  String get chTitleCaps => 'Title';

  @override
  String get chNoTitle => 'No title yet';

  @override
  String chTitleRowLabel(String title) {
    return 'Title: $title. Change title';
  }

  @override
  String get chTitlesLater =>
      'Titles are earned from tribulations and achievements';

  @override
  String get chStatsTitle => 'Stats';

  @override
  String get chMultipliersTitle => 'Multipliers';

  @override
  String get chStatHp => 'HP';

  @override
  String get chStatQi => 'Qi';

  @override
  String get chStatAtk => 'ATK';

  @override
  String get chStatDef => 'DEF';

  @override
  String get chStatSpd => 'SPD';

  @override
  String get chStatCrit => 'Crit';

  @override
  String get chStatDodge => 'Dodge';

  @override
  String get chStatCritDmg => 'Crit Dmg';

  @override
  String get chElementWord => 'Element';

  @override
  String chBeatsElement(String element) {
    return 'Beats $element';
  }

  @override
  String get chMultQi => 'Qi rate';

  @override
  String get chMultTemper => 'Tempering';

  @override
  String get chMultDamage => 'Damage';

  @override
  String get chMultStones => 'Spirit Stones';

  @override
  String get chMultLife => 'Life skills';

  @override
  String chSrcMethod(String pct) {
    return 'Method +$pct';
  }

  @override
  String chSrcSchool(String pct) {
    return 'School +$pct';
  }

  @override
  String chSrcSchoolPartial(String n, String of, String element) {
    return 'School: $n of $of $element';
  }

  @override
  String chSrcTitle(String pct) {
    return 'Title +$pct';
  }

  @override
  String chSrcInjury(String mult) {
    return 'Injuries $mult';
  }

  @override
  String chSrcRebirth(String mult) {
    return 'Rebirth $mult';
  }

  @override
  String get chSrcNone => 'No bonus';

  @override
  String get chSrcNoPendantStones => 'No Pendant Spirit Stones stat';

  @override
  String get chSrcNoPendantLife => 'No Pendant life-skill stat';

  @override
  String get chNoInjuries => 'No injuries · all multipliers at full strength';

  @override
  String chInjuriesLine(String n) {
    return 'Injuries ×$n · the weakened rows show it in red';
  }

  @override
  String chComprehensionLabel(String n) {
    return 'Comprehension $n';
  }

  @override
  String chFragmentsLabel(String n, String per) {
    return 'Manual Fragments $n of $per: $per make a manual';
  }

  @override
  String chFragmentsNeed(String per) {
    return 'Needs $per Manual Fragments';
  }

  @override
  String chManualCombined(String name) {
    return 'New manual: $name';
  }

  @override
  String get chMethodCaps => 'Cultivation method';

  @override
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  ) {
    return 'Cultivation method: $name, $element, tier $tier, Comprehension level $level. Change method';
  }

  @override
  String chQiBonusChip(String pct) {
    return '+$pct Qi';
  }

  @override
  String chLevelShort(String level) {
    return 'Lv $level';
  }

  @override
  String chToNextLevel(String have, String need, String next) {
    return '$have/$need to Lv $next';
  }

  @override
  String get chMaxLevel => 'Max level';

  @override
  String chMethodSlot2(String at) {
    return 'Slot 2 · $at';
  }

  @override
  String get chArtSlotsLabel => 'Combat art slots, cast in this order';

  @override
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  ) {
    return 'Slot $n: $name, $element, level $level, $cost Qi, $cd second cooldown. Long-press to change its mode';
  }

  @override
  String chArtSlotEmpty(String n) {
    return 'Slot $n: empty. Select an art, then tap here';
  }

  @override
  String chArtSlotLocked(String n, String at) {
    return 'Slot $n opens at $at';
  }

  @override
  String chSlotN(String n) {
    return 'Slot $n';
  }

  @override
  String get chSlotEmptyHint => 'Tap to fill';

  @override
  String chReachAt(String at) {
    return 'Reach $at';
  }

  @override
  String chSecondsShort(String s) {
    return '$s s';
  }

  @override
  String get chModeBoss => 'Hold for Boss';

  @override
  String get chModeOff => 'Off';

  @override
  String chSchoolOf(String element) {
    return '$element school';
  }

  @override
  String chNOfM(String n, String m) {
    return '$n of $m';
  }

  @override
  String chSchoolEquipOnly(String element) {
    return ': equip only $element arts for ';
  }

  @override
  String chSchoolBonusText(String pct) {
    return '+$pct damage and Qi';
  }

  @override
  String get chSchoolNone => 'Equip an elemental method to start a school';

  @override
  String chShowElement(String element) {
    return 'Show $element';
  }

  @override
  String get chShowAll => 'Show all';

  @override
  String get chTabArts => 'Arts';

  @override
  String get chTabMethods => 'Methods';

  @override
  String chLearnedOf(String n, String total) {
    return '$n of $total learned';
  }

  @override
  String get chLibraryLabel => 'Manual library';

  @override
  String get chEquippedShort => 'E';

  @override
  String chTileLabel(String name, String level) {
    return '$name, Lv $level';
  }

  @override
  String chTileLocked(String name, String source) {
    return '$name, locked: $source';
  }

  @override
  String chSelectedLabel(String name) {
    return 'Selected: $name';
  }

  @override
  String chLevelCd(String level, String pct) {
    return 'Lv $level · −$pct CD';
  }

  @override
  String chQiCostChip(String pct, String qi) {
    return '$pct · $qi Qi';
  }

  @override
  String chCooldownChip(String s) {
    return 'CD $s s';
  }

  @override
  String chLevelCost(String level, String comp) {
    return 'Lv $level · $comp';
  }

  @override
  String chLevelUpLabel(String level, String comp, String stones) {
    return 'Level up to $level for $comp Comprehension and $stones Spirit Stones';
  }

  @override
  String chNeedComprehension(String n) {
    return '$n more Comprehension needed';
  }

  @override
  String chNeedStones(String n) {
    return '$n more Spirit Stones needed';
  }

  @override
  String chNeedJade(String n) {
    return '$n more Jade needed';
  }

  @override
  String get chMethodEquipped => 'Equipped';

  @override
  String get chEquipMethod => 'Equip';

  @override
  String chBagSlotsLabel(String used, String cap) {
    return 'Bag $used of $cap slots. Tap to buy more slots';
  }

  @override
  String chSlotsOf(String cap) {
    return '$cap slots';
  }

  @override
  String chSortLabel(String by) {
    return 'Sort: $by';
  }

  @override
  String chSortedBy(String by) {
    return 'Sorted by $by';
  }

  @override
  String get chSortNewest => 'newest';

  @override
  String get chSortRarity => 'rarity';

  @override
  String get chSortSlot => 'slot';

  @override
  String get chTabGear => 'Gear';

  @override
  String get chTabMaterials => 'Materials';

  @override
  String get chTabPills => 'Pills';

  @override
  String get chTabEggs => 'Eggs';

  @override
  String chGridLabel(String n) {
    return '$n items';
  }

  @override
  String chEggsEmpty(String at) {
    return 'No eggs yet. Spirit-beast eggs hatch with Pets from $at.';
  }

  @override
  String get chBagEmpty => 'Empty. Gear and materials drop in Battle.';

  @override
  String get chEmptySlot => 'Empty slot';

  @override
  String chCellLabel(String name, String enh, String equipped, String locked) {
    return '$name$enh$equipped$locked';
  }

  @override
  String get chEquippedWord => ', equipped';

  @override
  String get chLockedWord => 'Locked';

  @override
  String get chAutoSalvage => 'Auto-salvage';

  @override
  String chAutoSalvageLabel(String state) {
    return 'Auto-salvage rules, $state. Tap to switch';
  }

  @override
  String chAutoSalvageRule(String rarity, String tiers) {
    return '$rarity and below · $tiers · keeps set pieces and locked items';
  }

  @override
  String chAutoSalvageLockedLine(String left, String done, String need) {
    return 'Salvage $left more by hand to unlock ($done/$need)';
  }

  @override
  String get chTiersAll => 'all tiers';

  @override
  String get chTiersNone => 'below your tier';

  @override
  String get chOn => 'On';

  @override
  String get chOff => 'Off';

  @override
  String get chVsEquipped => 'vs equipped';

  @override
  String get chEquippedNote => 'equipped';

  @override
  String get chDetails => 'Details';

  @override
  String get chMaterialHint =>
      'Used in crafting, enhancement and breakthroughs.';

  @override
  String get chUseItem => 'Use';

  @override
  String get chCannotUseNow => 'Nothing to restore';

  @override
  String get chBagExpandTitle => 'Expand the bag';

  @override
  String chBagExpandBody(String n, String cap) {
    return '+$n gear slots ($cap in all).';
  }

  @override
  String get chBagFullyExpanded =>
      'Your bag is fully expanded. It grows by 10 with each major realm.';

  @override
  String chBagExpandAction(String n) {
    return '+$n slots';
  }

  @override
  String chBagExpandBuy(String price) {
    return 'Buy 10 bag slots for $price Jade';
  }

  @override
  String chPavilionLocked(String at) {
    return 'The Sword Pavilion opens at $at.';
  }

  @override
  String get chPavilionInfo =>
      'Twin Swords, Flying Swords and legendary blades can\'t be bought: defeat bosses and clear dungeons to find them. Stock turns every 6 h.';

  @override
  String get chNoSwordEquipped => 'No sword equipped';

  @override
  String get chPricesOnly => 'Deltas compare to an empty hand';

  @override
  String chEquippedSword(String name) {
    return 'Equipped · $name';
  }

  @override
  String chBaselineLine(String rarity, String mult) {
    return '$rarity · $mult Damage · deltas below compare to it';
  }

  @override
  String get chAlwaysInStock => 'Always in stock';

  @override
  String get chRotatingStock => 'Rotating stock';

  @override
  String chRotatingLocked(String at) {
    return 'Rotating stock opens at $at.';
  }

  @override
  String get chNewStockIn => 'New stock in';

  @override
  String chHoursMinutes(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String chRefreshPrice(String jade) {
    return 'Refresh · $jade';
  }

  @override
  String chRefreshesLeft(String left, String per) {
    return '$left/$per today';
  }

  @override
  String chRefreshLabel(String jade, String left, String per) {
    return 'Refresh now for $jade Jade, $left of $per left today';
  }

  @override
  String get chRefreshNoneLeft => 'No refreshes left today';

  @override
  String chDamageMult(String mult) {
    return '$mult Damage';
  }

  @override
  String chTraitLine(String type, String trait) {
    return '$type: $trait';
  }

  @override
  String chShortLine(String short, String where) {
    return '$short short · $where ›';
  }

  @override
  String chFarmAt(String where) {
    return 'Farm at $where';
  }

  @override
  String get chBossWord => 'Boss';

  @override
  String get chCompare => 'Compare';

  @override
  String chCompareWith(String name) {
    return 'Compare $name with your sword';
  }

  @override
  String get chSoldOut => 'Sold';

  @override
  String chBuyFor(String price) {
    return 'Buy for $price Spirit Stones';
  }

  @override
  String chStonesShort(String short) {
    return '$short Spirit Stones short';
  }

  @override
  String get chBagFullBuy => 'Your bag is full';

  @override
  String chBoughtItem(String name) {
    return 'Bought $name';
  }

  @override
  String get chSwitchSwordType => 'Switch sword type';

  @override
  String chStatShort(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'hp': 'HP',
      'hpPct': 'HP',
      'temperMult': 'Temp',
      'temperPct': 'Temp',
      'qiMult': 'Qi',
      'maxQiPct': 'Max Qi',
      'def': 'DEF',
      'defPct': 'DEF',
      'atk': 'ATK',
      'atkPct': 'ATK',
      'spd': 'SPD',
      'crit': 'Crit',
      'critPct': 'Crit',
      'critDmg': 'Crit Dmg',
      'critDmgPct': 'Crit Dmg',
      'dodge': 'Dodge',
      'dodgePct': 'Dodge',
      'dmg': 'Dmg',
      'dmgMult': 'Dmg',
      'stonesMult': 'Stones',
      'healPct': 'Heal',
      'btChance': 'BT',
      'lifeMult': 'Life',
      'dropRarity': 'Drops',
      'artCostPct': 'Art Qi',
      'injuryPct': 'Injury',
      'piercePct': 'Pierce',
      'elemPct': 'Element',
      'other': 'Stat',
    });
    return '$_temp0';
  }

  @override
  String get chLockedSuffix => ', locked';

  @override
  String get bvLoot => 'Loot';

  @override
  String bvKills(String n, String zone) {
    return '$n kills · Zone $zone';
  }

  @override
  String bvKillsDungeon(String n) {
    return '$n kills';
  }

  @override
  String get bvPerMin => '/min';

  @override
  String get bvPerHour => '/h';

  @override
  String get bvRetreat => 'Retreat';

  @override
  String bvKpmLabel(String v) {
    return '$v kills per minute in this zone';
  }

  @override
  String bvSphLabel(String v) {
    return '$v Spirit Stones per hour';
  }

  @override
  String bvDphLabel(String v) {
    return '$v drops per hour';
  }

  @override
  String bvRetreatLabel(String eta) {
    return 'Retreat in $eta: estimated time until your retreat point';
  }

  @override
  String bvTimeLeftLabel(String t) {
    return '$t left in this run';
  }

  @override
  String get bvSettingsLabel =>
      'Combat settings: retreat point, resume point, Qi floor';

  @override
  String bvMapPillLabel(String map) {
    return '$map: open the stage map';
  }

  @override
  String bvRailZone(String zone, String name, String wins, String max) {
    return 'Zone $zone $name, $wins of $max wins';
  }

  @override
  String bvRailCleared(String list) {
    return 'Zone $list cleared';
  }

  @override
  String get bvBossLocked => 'boss locked';

  @override
  String get bvBossOpen => 'boss open';

  @override
  String get bvBossBeaten => 'boss defeated';

  @override
  String get bvBossAwaits => 'Boss awaits';

  @override
  String bvMapCleared(String map) {
    return '$map cleared';
  }

  @override
  String bvWaveOf(String wave, String max) {
    return 'Wave $wave/$max';
  }

  @override
  String get bvWaveBoss => 'Boss wave';

  @override
  String get bvBossTag => 'BOSS';

  @override
  String get bvChallenge => 'Challenge';

  @override
  String get bvFighting => 'Fighting';

  @override
  String bvBossBtnLocked(String boss) {
    return '$boss: clear Zone 3 first';
  }

  @override
  String bvBossBtnReady(String boss) {
    return 'Challenge the $boss';
  }

  @override
  String bvBossBtnFighting(String boss) {
    return 'Fighting the $boss';
  }

  @override
  String bvBossBtnCooling(String boss, String time) {
    return '$boss returns in $time';
  }

  @override
  String bvArtReady(String name, String cost) {
    return '$name, ready, costs $cost Max Qi';
  }

  @override
  String bvArtCooling(String name, String secs, String cost) {
    return '$name, cooling down, $secs s, costs $cost Max Qi';
  }

  @override
  String bvArtNoQi(String name, String cost) {
    return '$name, not enough Qi, costs $cost Max Qi';
  }

  @override
  String bvArtSlotLocked(String slot, String realm) {
    return 'Combat art slot $slot, unlocks at $realm';
  }

  @override
  String get bvArtEmpty => 'Empty';

  @override
  String bvArtEmptyLabel(String slot) {
    return 'Combat art slot $slot, empty';
  }

  @override
  String get bvMiss => 'Miss';

  @override
  String get bvDodge => 'Dodge';

  @override
  String get bvSubmerges => 'Submerges…';

  @override
  String get bvEmerges => 'Emerges · Freeze!';

  @override
  String get bvPhase2 => 'Phase 2';

  @override
  String get bvShieldBroken => 'Shield broken!';

  @override
  String get bvInterrupted => 'Interrupted!';

  @override
  String get bvEnraged => 'Enraged!';

  @override
  String bvBossSkill(String skill, String status) {
    return '$skill · $status';
  }

  @override
  String bvChannel(String skill) {
    return '$skill…';
  }

  @override
  String get bvAbsoluteZero => 'Absolute Zero';

  @override
  String bvChannelLeft(String skill, String secs) {
    return '$skill ${secs}s';
  }

  @override
  String get bvAdds => 'Adds';

  @override
  String bvWave(String wave) {
    return 'Wave $wave';
  }

  @override
  String get bvElite => 'Elite!';

  @override
  String get bvMiniBoss => 'Mini-boss!';

  @override
  String get bvDungeonBoss => 'Boss!';

  @override
  String get bvStSlow => 'Slow';

  @override
  String get bvStStun => 'Stun';

  @override
  String get bvStFreeze => 'Freeze';

  @override
  String get bvStArmorBreak => 'Armor Break';

  @override
  String get bvStPoison => 'Poison';

  @override
  String get bvStBurn => 'Burn';

  @override
  String get bvStBleed => 'Bleed';

  @override
  String get bvStShield => 'Shield';

  @override
  String get bvStGuard => 'Guard';

  @override
  String get bvStRoot => 'Root';

  @override
  String get bvStEnrage => 'Enrage';

  @override
  String get bvStRooted => 'Rooted';

  @override
  String get bvStFrozen => 'Frozen';

  @override
  String get bvStStunned => 'Stunned';

  @override
  String get bvSettingsTitle => 'Combat settings';

  @override
  String bvSettingsSub(String map) {
    return '$map · applies to every map';
  }

  @override
  String get bvClose => 'Close';

  @override
  String get bvRetreatPoint => 'Retreat point';

  @override
  String get bvRetreatHint =>
      'Retreat point: the HP % where your cultivator stops fighting to avoid dying.';

  @override
  String get bvResumePoint => 'Resume point';

  @override
  String get bvResumeHint =>
      'Resume point: with a Routine, your cultivator Trains back up to this HP before fighting again.';

  @override
  String get bvQiFloor => 'Qi floor';

  @override
  String get bvQiFloorHint =>
      'Combat arts stop below this Qi. Set to 100% to never spend Qi in battle.';

  @override
  String get bvHealPill => 'Healing Pill auto-use';

  @override
  String get bvLabyrinthPaths => 'Labyrinth paths';

  @override
  String get bvPathsAuto => 'Auto-pick';

  @override
  String get bvPathsChoose => 'Choose myself';

  @override
  String bvHealPillRestores(String pct) {
    return 'Restores $pct% Max HP.';
  }

  @override
  String bvInPouch(String n) {
    return '$n in your pouch';
  }

  @override
  String get bvRefillAlchemy => 'refill at the Alchemy furnace.';

  @override
  String bvPctHp(String pct) {
    return '$pct HP';
  }

  @override
  String bvPctQi(String pct) {
    return '$pct Qi';
  }

  @override
  String bvBelowHp(String pct) {
    return 'below $pct HP';
  }

  @override
  String get bvHealerNone => 'Healer pet: none yet';

  @override
  String get bvHealerHint =>
      'Pets unlock at Nascent Soul 1. A healer pet shows \"Pet heals ~X HP/min\" here and pushes your retreat back.';

  @override
  String bvSettingsEstimate(String eta, String kpm) {
    return 'Retreat in $eta · $kpm kills/min at these settings';
  }

  @override
  String get mpBack => 'Back';

  @override
  String get mpPlane => 'Plane';

  @override
  String get mpMortalPlane => 'Mortal Plane';

  @override
  String get mpImmortal => 'Immortal';

  @override
  String get mpImmortalLocked => 'Immortal Plane, locked';

  @override
  String mpMoreRegions(String n) {
    return '$n more regions beyond the clouds';
  }

  @override
  String mpYouAreHere(String band) {
    return '$band · you are here';
  }

  @override
  String mpReach(String realm) {
    return 'Reach $realm';
  }

  @override
  String mpRegionHere(String name, String realm) {
    return '$name, $realm, you are here';
  }

  @override
  String mpRegionCleared(String name, String realm) {
    return '$name, $realm, cleared';
  }

  @override
  String mpRegionOpen(String name, String realm) {
    return '$name, $realm';
  }

  @override
  String mpRegionLocked(String name, String realm, String reach) {
    return '$name, $realm, locked: $reach';
  }

  @override
  String get mpBackToPlane => 'Back to the Mortal Plane';

  @override
  String get mpAbout => 'About this region';

  @override
  String get mpShow => 'Show';

  @override
  String get mpFilterAll => 'All';

  @override
  String get mpFilterBattle => 'Battle';

  @override
  String get mpFilterMeditate => 'Meditate';

  @override
  String get mpFilterTrain => 'Train';

  @override
  String mpMapsCount(String n) {
    return '$n maps';
  }

  @override
  String get mpCave => 'Cave';

  @override
  String get mpTomb => 'Tomb';

  @override
  String get mpValley => 'Valley';

  @override
  String get mpGarden => 'Garden';

  @override
  String get mpLabyrinth => 'Labyrinth';

  @override
  String get mpTower => 'Tower';

  @override
  String mpSitesHere(String n) {
    return 'Meditation sites · $n here';
  }

  @override
  String mpGroundsHere(String n) {
    return 'Training grounds · $n here';
  }

  @override
  String mpBest(String name, String mult, String region) {
    return 'Your best: $name $mult · $region';
  }

  @override
  String mpBestNoRegion(String name, String mult) {
    return 'Your best: $name $mult';
  }

  @override
  String mpBestSiteLabel(String name, String mult, String region) {
    return 'Your best Meditation Site: $name, $mult, in $region';
  }

  @override
  String mpBestGroundLabel(String name, String mult, String region) {
    return 'Your best Training Ground: $name, $mult, in $region';
  }

  @override
  String mpZoneProgress(String zone, String wins, String max) {
    return 'Zone $zone · $wins/$max';
  }

  @override
  String get mpBossDefeated => 'Boss defeated';

  @override
  String mpDungeonEntries(String n, String max) {
    return 'Dungeon · $n/$max entries';
  }

  @override
  String mpTowerFloor(String n) {
    return 'Floor $n';
  }

  @override
  String get mpComingSoon => 'Coming soon';

  @override
  String mpComingSoonLabel(String name) {
    return '$name, coming soon';
  }

  @override
  String mpIsland(String name, String elem, String range, String zone) {
    return '$name, $elem, $range, zone $zone';
  }

  @override
  String mpIslandLocked(String name, String elem, String range, String lock) {
    return '$name, $elem, $range, locked: $lock';
  }

  @override
  String mpDungeonLabel(String name, String n, String max) {
    return '$name, dungeon, $n of $max entries today';
  }

  @override
  String get mpSite => 'Meditation Site';

  @override
  String get mpGround => 'Training Ground';

  @override
  String mpSiteKind(String elem) {
    return 'Meditation Site · $elem';
  }

  @override
  String mpGroundPin(String name, String kind, String mult) {
    return '$name, $kind $mult';
  }

  @override
  String mpGroundPinSealed(String name, String kind, String mult, String lock) {
    return '$name, $kind $mult, sealed: $lock';
  }

  @override
  String mpRequires(String realm) {
    return 'Requires $realm';
  }

  @override
  String mpZoneLine(String zone, String name, String wins, String max) {
    return 'Zone $zone · $name · $wins/$max wins';
  }

  @override
  String get mpBoss => 'Boss';

  @override
  String get mpDefeatUnlocks => 'Defeat unlocks';

  @override
  String get mpAnd => 'and';

  @override
  String get mpUnlocked => 'Next land and ground unlocked';

  @override
  String get mpEnter => 'Enter';

  @override
  String mpEnterLabel(String map) {
    return 'Enter $map';
  }

  @override
  String mpKpm(String kpm) {
    return '~$kpm kills/min';
  }

  @override
  String mpPreviewLabel(String map) {
    return '$map preview';
  }

  @override
  String mpSealedDefeat(String boss, String map) {
    return 'Sealed · defeat $boss in $map';
  }

  @override
  String get mpUnlockedBy => 'Unlocked by';

  @override
  String get mpMinRealm => 'Min realm';

  @override
  String get mpUpkeep => 'Upkeep';

  @override
  String mpYou(String realm) {
    return '· you $realm';
  }

  @override
  String get mpFree => 'Free';

  @override
  String mpUpkeepPerHour(String stones) {
    return '$stones stones/h';
  }

  @override
  String get mpBase => 'Base';

  @override
  String mpElemMatch(String elem) {
    return '$elem match';
  }

  @override
  String get mpFocus => 'Focus';

  @override
  String get mpEffective => 'Effective';

  @override
  String mpOverBest(String name, String mult) {
    return 'over your best, $name ($mult)';
  }

  @override
  String mpUnderBest(String name, String mult) {
    return 'under your best, $name ($mult)';
  }

  @override
  String get mpYourBestSite => 'Your best Meditation Site';

  @override
  String get mpYourBestGround => 'Your best Training Ground';

  @override
  String get mpMeditateHere => 'Meditate here';

  @override
  String get mpTrainHere => 'Train here';

  @override
  String get mpMeditatingHere => 'Meditating here';

  @override
  String get mpTrainingHere => 'Training here';

  @override
  String mpGoTo(String map) {
    return 'Go to $map';
  }

  @override
  String mpBackTo(String region) {
    return 'Back to $region';
  }

  @override
  String mpLiesBeyond(String map) {
    return '$map lies beyond';
  }

  @override
  String get mpCleared => 'cleared';

  @override
  String get mpLocked => 'locked';

  @override
  String get mpSealed => 'sealed';

  @override
  String get mpClearZone3 => 'Clear Zone 3 to challenge';

  @override
  String get mpChallenge => 'Ready to challenge';

  @override
  String get mpBossReady => 'Boss ready';

  @override
  String mpRespawnsIn(String time) {
    return 'Respawns in $time';
  }

  @override
  String mpLairLocked(String boss) {
    return 'Boss lair: $boss, locked, clear Zone 3 to challenge';
  }

  @override
  String mpLairOpen(String boss, String state) {
    return 'Boss lair: $boss, $state';
  }

  @override
  String mpSealedUntil(String boss) {
    return 'sealed until $boss falls';
  }

  @override
  String mpMoreWins(String n) {
    return '$n more wins to open';
  }

  @override
  String mpZoneHere(String zone, String name, String wins, String max) {
    return 'Zone $zone, $name, you are here, $wins of $max wins';
  }

  @override
  String mpZoneCleared(String zone, String name) {
    return 'Zone $zone, $name, cleared';
  }

  @override
  String mpZoneLocked(String zone, String name, String n, String prev) {
    return 'Zone $zone, $name, opens after $n more wins in Zone $prev';
  }

  @override
  String mpZoneTitle(String zone, String name) {
    return 'Zone $zone · $name';
  }

  @override
  String mpZoneCardLabel(String zone, String name) {
    return 'Zone $zone $name';
  }

  @override
  String mpWins(String wins, String max) {
    return '$wins/$max wins';
  }

  @override
  String mpGearTier(String tier) {
    return 'Gear T$tier';
  }

  @override
  String get mpKillsPerMin => 'kills/min';

  @override
  String get mpStonesPerHour => 'stones/h';

  @override
  String get mpDropsPerHour => 'drops/h';

  @override
  String get mpBattleHere => 'Battle here';

  @override
  String mpBattleHereLabel(String zone) {
    return 'Battle here, Zone $zone';
  }

  @override
  String get mpAddRoutine => '+ Routine';

  @override
  String mpAddRoutineLabel(String zone) {
    return 'Add Zone $zone to a Routine';
  }

  @override
  String mpBossDefeatedName(String boss) {
    return '$boss defeated';
  }

  @override
  String get mpGroundUnlocked => 'Ground unlocked';

  @override
  String mpMapComplete(String map) {
    return '$map complete';
  }

  @override
  String get mpUnlockedBang => 'Unlocked!';

  @override
  String get mpNewLand => 'New land revealed';

  @override
  String mpNewLandLabel(String name) {
    return 'New land revealed: $name';
  }

  @override
  String mpNewLandLine(String range, String elem, String boss) {
    return '$range · $elem · Boss: $boss';
  }

  @override
  String get mpFirstClearReward => 'First-clear reward';

  @override
  String mpSignatureDrop(String pct) {
    return 'Signature drop · $pct%';
  }

  @override
  String get mpTravelThere => 'Travel there';

  @override
  String get mpKeepFarming => 'Keep farming';

  @override
  String get dnTitle => 'Dungeons';

  @override
  String get dnBack => 'Back';

  @override
  String dnRegionLine(String region, String n) {
    return '$region · Region $n';
  }

  @override
  String get dnThisWeek => 'this week';

  @override
  String dnSurgeMonsters(String elem) {
    return '$elem monsters';
  }

  @override
  String dnPlusAtk(String pct) {
    return '+$pct% ATK';
  }

  @override
  String get dnSweepsToo => '(sweeps too)';

  @override
  String dnAds(String n, String max) {
    return 'ads $n/$max';
  }

  @override
  String dnJadeEntry(String jade, String n, String max) {
    return '+1 entry $jade · $n/$max';
  }

  @override
  String dnBoss(String name) {
    return 'Boss · $name';
  }

  @override
  String dnD1Desc(String waves, String mins, String elite) {
    return '$waves waves + boss · $mins min · elite at wave $elite';
  }

  @override
  String get dnD2Desc => 'Sword intent lingers · copies your best art once';

  @override
  String get dnD3Loot => 'Spirit Beast Eggs · Beast Cores';

  @override
  String dnSurgeChip(String pct) {
    return 'Surge +$pct% ATK';
  }

  @override
  String get dnComingSoon => 'Opens in a coming update';

  @override
  String get dnCondTomb => 'Tomb Tier II cleared';

  @override
  String dnCondCave(String tier) {
    return 'Cave Tier $tier cleared';
  }

  @override
  String dnFlyingChance(String pct) {
    return 'Flying Sword $pct%';
  }

  @override
  String get dnD3Desc => 'Calls cubs every 15 s · fury per cub';

  @override
  String get dnTechniqueManual => 'Technique manual';

  @override
  String dnCondReach(String realm) {
    return 'Reach $realm';
  }

  @override
  String dnCondValley(String tier) {
    return 'Valley Tier $tier cleared';
  }

  @override
  String dnCondGarden(String tier) {
    return 'Garden Tier $tier cleared';
  }

  @override
  String get dnD4Loot => 'Soul Lotus · Blood Ginseng · Seeds';

  @override
  String get dnD5Loot => 'Dao Pattern Stones · Void Stone';

  @override
  String get dnD4Desc => 'Heals while flowers bloom · spores in phase 2';

  @override
  String get dnD5Desc => 'Paths fork after waves 3 and 6 · the Weaver blinks';

  @override
  String get dnForkTitle => 'The path forks';

  @override
  String dnForkAuto(String secs) {
    return 'Auto in $secs s';
  }

  @override
  String get dnPathTreasure => 'Treasure';

  @override
  String dnPathTreasureSub(String pct) {
    return '+$pct% loot · harder wave';
  }

  @override
  String get dnPathRest => 'Rest';

  @override
  String dnPathRestSub(String pct) {
    return '+$pct% HP and Qi';
  }

  @override
  String get dnPathShortcut => 'Shortcut';

  @override
  String dnPathShortcutSub(String pct) {
    return 'Skip a wave · −$pct% loot';
  }

  @override
  String dnEggChance(String pct) {
    return 'egg $pct%';
  }

  @override
  String get dnLoot => 'Loot';

  @override
  String dnLootAt(String tier) {
    return 'Loot at Tier $tier';
  }

  @override
  String dnLootMult(String mult) {
    return '×$mult loot';
  }

  @override
  String get dnFirstClear => 'first clear';

  @override
  String dnTierFirst(String tier) {
    return 'Tier $tier first';
  }

  @override
  String get dnTierGroup => 'Difficulty tier';

  @override
  String dnTierDone(String tier, String stars) {
    return 'Tier $tier, cleared, $stars stars';
  }

  @override
  String dnTierSelectedDone(String tier, String stars) {
    return 'Tier $tier, selected, cleared with $stars stars';
  }

  @override
  String dnTierSelected(String tier, String mult) {
    return 'Tier $tier, selected, not yet cleared, $mult';
  }

  @override
  String dnTierOpen(String tier) {
    return 'Tier $tier';
  }

  @override
  String dnTierLocked(String tier, String req) {
    return 'Tier $tier, unlocks at $req';
  }

  @override
  String dnEntriesLeft(String n, String max) {
    return '$n of $max entries left';
  }

  @override
  String get dnAdEntry => 'Watch an ad for +1 entry';

  @override
  String get dnSweep => 'Sweep';

  @override
  String dnSweepOnce(String tier) {
    return 'Sweep Tier $tier once, instant full rewards';
  }

  @override
  String dnSweepHighest(String tier) {
    return 'Sweep Tier $tier, your highest cleared tier';
  }

  @override
  String get dnEnter => 'Enter';

  @override
  String dnTier(String tier) {
    return 'Tier $tier';
  }

  @override
  String dnEnterTier(String tier) {
    return 'Enter Tier $tier';
  }

  @override
  String dnCardLabel(String name, String realm, String n, String max) {
    return '$name, $realm, $n of $max entries';
  }

  @override
  String dnLockedLabel(String name, String conditions) {
    return '$name, locked, $conditions';
  }

  @override
  String get dnPoolsLabel => 'Runs use your current pools';

  @override
  String get dnHp => 'HP';

  @override
  String get dnQi => 'Qi';

  @override
  String get dnTrainFirst => 'Train first';

  @override
  String get dnMeditateFirst => 'Meditate first';

  @override
  String dnResetLine(String time) {
    return 'Entries reset $time · Secret Realm Weekend Sat–Sun: +1 free entry each';
  }

  @override
  String get dnCleared => 'Dungeon Cleared';

  @override
  String get dnRunEnded => 'Run Ended';

  @override
  String get dnBackToDungeons => 'Back to Dungeons';

  @override
  String dnRunTimeLabel(String time) {
    return 'Run time $time';
  }

  @override
  String dnStarsLabel(String n) {
    return '$n stars';
  }

  @override
  String get dnWaves => 'Waves';

  @override
  String get dnUnder90 => 'Under 90 s';

  @override
  String get dnOverHalf => 'Over 50% left';

  @override
  String dnWavesBoss(String n) {
    return '$n + boss';
  }

  @override
  String dnWavesOf(String n, String max) {
    return '$n/$max';
  }

  @override
  String dnApplied(String bonus) {
    return '$bonus applied';
  }

  @override
  String get dnSpiritStones => 'Spirit Stones';

  @override
  String get dnJadeFirstClear => 'Jade · first clear';

  @override
  String dnFirstClearTier(String tier) {
    return 'First clear · Tier $tier';
  }

  @override
  String dnFirstClearLabel(String tier) {
    return 'First clear bonus for Tier $tier';
  }

  @override
  String get dnGuaranteedRare => 'Guaranteed rare from the exclusive table:';

  @override
  String get dnAfterRun => 'After the run';

  @override
  String get dnPoolsAfter => 'Your pools after the run';

  @override
  String dnLeft(String n) {
    return '$n left';
  }

  @override
  String get dnSweepNote => 'Sweep = full rewards, no bonus';

  @override
  String get dnAgain => 'Again';

  @override
  String get dnAgainLabel => 'Run again, 1 entry';

  @override
  String get dnOneEntry => '1 entry';

  @override
  String get injuriesTitle => 'Injuries';

  @override
  String injQiDeviation(String n) {
    return 'Qi Deviation ×$n';
  }

  @override
  String injQiDeviationEffect(String mult, String pct) {
    return 'Qi rate ×$mult · ATK −$pct%';
  }

  @override
  String injInternal(String n) {
    return 'Internal Injury ×$n';
  }

  @override
  String injInternalEffect(String mult, String pct) {
    return 'Tempering ×$mult · DEF −$pct%';
  }

  @override
  String injUseMending(String n) {
    return 'Use Meridian Mending Pill ($n)';
  }

  @override
  String get goalOpenMeridians => 'Open your\nmeridians';

  @override
  String goalUnlockAt(String at, String name) {
    return 'Reach $at\nto unlock $name';
  }

  @override
  String boostFull(String max) {
    return 'Already stacked to $max';
  }

  @override
  String get cosTitle => 'Cosmetics';

  @override
  String get cosTabRobes => 'Robes';

  @override
  String get cosTabAuras => 'Auras';

  @override
  String get cosTabPets => 'Pet skins';

  @override
  String get cosMale => 'Male';

  @override
  String get cosFemale => 'Female';

  @override
  String cosBodySelected(String body) {
    return '$body, selected';
  }

  @override
  String get cosWearing => 'Wearing';

  @override
  String cosAuraOf(String realm) {
    return '$realm aura';
  }

  @override
  String get cosRealmNote => 'Robes change with each realm; the dye stays.';

  @override
  String get cosPlace => '云海峰 · Cloud Sea Peak';

  @override
  String cosHeroLabel(String name, String dye) {
    return '$name in the $dye robe';
  }

  @override
  String get cosDyes => 'Robe dyes';

  @override
  String cosDyesOwned(int n, int m) {
    return '$n of $m owned · Jade dyes are yours for every life';
  }

  @override
  String get cosEquip => 'Equip';

  @override
  String get cosEquipped => 'Equipped';

  @override
  String get cosAuras => 'Auras';

  @override
  String get cosAurasNote => 'Your realm aura is always free';

  @override
  String get cosSeeAll => 'See all';

  @override
  String cosAwakened(String elem) {
    return 'Awakened $elem';
  }

  @override
  String get cosSets => 'Robe sets';

  @override
  String get cosSetsNote => 'Over the realm robe · dyes don\'t apply';

  @override
  String get cosTrails => 'Sword trails';

  @override
  String get cosTrailsNote => 'Your slash and Flying Sword';

  @override
  String get cosFrames => 'Frames';

  @override
  String get cosFramesNote => 'Portrait frame + name plate';

  @override
  String get cosNeverReturns => 'NEVER RETURNS';

  @override
  String cosOwnedNow(String name) {
    return '$name is yours';
  }

  @override
  String get cosPetsLocked => 'Opens at Nascent Soul 1';

  @override
  String cosSemWorn(String name) {
    return '$name; wearing';
  }

  @override
  String cosSemOwned(String name) {
    return '$name; owned';
  }

  @override
  String cosSemPrice(String name, int price) {
    return '$name; $price Jade';
  }

  @override
  String get evShort => 'Mountain Gate';

  @override
  String evDayOf(int day, int days) {
    return 'Day $day of $days';
  }

  @override
  String evEnds(String left) {
    return 'Ends $left';
  }

  @override
  String get evEndedShort => 'Ended';

  @override
  String get evEnded => 'Event ended';

  @override
  String get evExSetName => 'Opening Ceremony';

  @override
  String get evExSetDesc => 'Robe set · M and F';

  @override
  String get evExFrameName => 'Founder\'s frame';

  @override
  String get evExFrameDesc => 'Portrait frame + name plate';

  @override
  String get evExAuraName => 'Dawn of the Sect';

  @override
  String get evExAuraDesc => 'Aura · a sunrise around you';

  @override
  String get evExTrailName => 'Opening Firework';

  @override
  String get evExTrailDesc => 'Sword trail · firework bursts';

  @override
  String evExLabel(String name, String desc) {
    return '$name, $desc, never returns';
  }

  @override
  String evShopCost(String n) {
    return '$n · event shop';
  }

  @override
  String evWheelSure(String n) {
    return 'Wheel · sure by spin $n';
  }

  @override
  String evWheelSure2(String a, String b) {
    return 'Wheel · spin $a or $b';
  }

  @override
  String get evOwned => 'Owned';

  @override
  String get evEarnTitle => 'Earn Lanterns';

  @override
  String get evEarnNote => 'about 300 a day';

  @override
  String evToday(int n) {
    return 'Today +$n';
  }

  @override
  String get evBattle => 'Battle';

  @override
  String evBattleLine(int n, int wins) {
    return '+$n · $wins wins';
  }

  @override
  String get evDailies => 'Dailies';

  @override
  String evDailiesLine(int n, int done) {
    return '+$n · $done/5 done';
  }

  @override
  String get evOffline => 'Offline';

  @override
  String evOfflineLine(int n, int h) {
    return '+$n · $h h';
  }

  @override
  String evSetIn(String have, String cost, int days) {
    return '$have / $cost · robe set in about $days days';
  }

  @override
  String evSetReady(String have, String cost) {
    return '$have / $cost · robe set ready';
  }

  @override
  String get evShopTitle => 'Event shop';

  @override
  String get evShopNote => 'paid in Lanterns · also Shop → Events';

  @override
  String get evTileSet => 'Robe\nset';

  @override
  String get evTileFrame => 'Founder\'s\nframe';

  @override
  String get evTileToken => 'Wheel\ntoken';

  @override
  String get evTileMats => 'Materials\nyour tier';

  @override
  String get evTileStones => 'Spirit\nStones';

  @override
  String evMore(String n) {
    return '$n more';
  }

  @override
  String get evOnce => 'once';

  @override
  String evPerDay(int n, int m) {
    return '$n/$m today';
  }

  @override
  String evTileLabel(String name, String cost, String lim) {
    return '$name, $cost Lanterns, $lim';
  }

  @override
  String evWheelLabel(int tokens, int spins, int target) {
    return 'Fortune Wheel: $tokens free tokens, spin $spins of $target';
  }

  @override
  String evWheelLine(int tokens, int spins, int target, String to) {
    return 'Tokens $tokens · spin $spins / $target $to';
  }

  @override
  String get evToTheAura => 'to the aura';

  @override
  String get evToTheOther => 'to the other one';

  @override
  String evEndRules(String left) {
    return '<g>Ends in $left.</g> Unused Lanterns turn into Spirit Stones; unused wheel tokens count as 150 Lanterns each.';
  }

  @override
  String evTopUpRule(String days, String jade, String lanterns, String n) {
    return 'Last $days days only: $jade Jade → $lanterns Lanterns, max $n a day.';
  }

  @override
  String evTopUpLabel(int jade, int lanterns) {
    return '$jade Jade for $lanterns Lanterns';
  }

  @override
  String evTopUpLocked(String days) {
    return 'Top-ups: last $days days';
  }

  @override
  String get evFooter =>
      'All four exclusives are cosmetic. Never power, never sold again.';

  @override
  String get evShortLanterns => 'Not enough Lanterns';

  @override
  String get evSoldOut => 'Sold out';

  @override
  String get evLanterns => 'Lanterns';

  @override
  String get evStones => 'Spirit Stones';

  @override
  String get evJade => 'Jade';

  @override
  String shBoostLive(String what, String left) {
    return '$what · $left left';
  }

  @override
  String shPer30m(String min) {
    return ' / $min m';
  }

  @override
  String get skNote =>
      'Pay Jade instead of watching. Same daily caps as the ad, shared with it.';

  @override
  String get skOffline => '2× offline collection';

  @override
  String get skBt => '+10% breakthrough chance';

  @override
  String get skDungeon => '+1 dungeon entry';

  @override
  String get skQiSurge => 'Qi Surge · 2× Qi for 2 h';

  @override
  String get skSpeedup => '−30 min on a worker job';

  @override
  String get skChest => 'Daily chest';

  @override
  String skLeft(int n, int m) {
    return '$n of $m left today';
  }

  @override
  String skWhere(String where) {
    return 'Offered $where';
  }

  @override
  String get skWhereOffline => 'on the welcome-back screen';

  @override
  String get skWhereBt => 'at a breakthrough';

  @override
  String get skWhereDungeon => 'on the Dungeons screen';

  @override
  String get whTitle => 'Fortune Wheel';

  @override
  String get whEventLine => 'Mountain Gate event';

  @override
  String get whTokens => 'TOKENS';

  @override
  String whWheelLabel(String list) {
    return 'Fortune Wheel, 8 prizes with their odds: $list';
  }

  @override
  String get whAura => 'Aura';

  @override
  String get whTrail => 'Trail';

  @override
  String whLanternsX(int n) {
    return 'Lanterns ×$n';
  }

  @override
  String whStonesX(String n) {
    return 'Stones ×$n';
  }

  @override
  String whMaterialsX(int n) {
    return 'Materials ×$n';
  }

  @override
  String whJadeX(int n) {
    return 'Jade ×$n';
  }

  @override
  String get whSpin1 => 'Spin ×1';

  @override
  String get whSpin10 => 'Spin ×10';

  @override
  String whNTokens(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tokens',
      one: '1 token',
    );
    return '$_temp0';
  }

  @override
  String whJadeCost(int n) {
    return '$n Jade';
  }

  @override
  String get whNoTokens => 'no tokens';

  @override
  String whJadeLine(int per, int used, int cap) {
    return 'Out of tokens: $per Jade a spin · Jade spins today $used / $cap';
  }

  @override
  String get whRegionLine => 'Free tokens only in your region';

  @override
  String get whRegionNoJade => 'No Jade spins in your region: free tokens only';

  @override
  String whCapped(String n) {
    return '$n Jade spins today: back tomorrow';
  }

  @override
  String get whMilestones => 'Milestones';

  @override
  String get whMilestonesNote => 'every spin counts, free or Jade';

  @override
  String whSpinOf(int n, int m) {
    return 'Spin $n / $m';
  }

  @override
  String whM10(String n) {
    return '$n Lanterns';
  }

  @override
  String whM25(int n) {
    return '$n Jade';
  }

  @override
  String whM25b(String n) {
    return '+ $n Stones';
  }

  @override
  String get whM50 => 'Aura or trail';

  @override
  String get whM50b => 'your choice';

  @override
  String get whM100 => 'The other one';

  @override
  String whM100b(String n) {
    return '≤ $n Jade';
  }

  @override
  String get whClaimed => 'claimed';

  @override
  String whAtSpin(int n) {
    return 'at spin $n';
  }

  @override
  String whChoiceLabel(String spin, String name) {
    return 'Spin $spin gives $name; tap to switch';
  }

  @override
  String whChoiceSet(String spin, String name) {
    return 'Spin $spin will give $name';
  }

  @override
  String get whOdds => 'Odds';

  @override
  String get whOddsTitle => 'Odds · every prize';

  @override
  String whGuarantee(String n) {
    return 'Guaranteed by spin $n';
  }

  @override
  String whGuaranteeLine(String n) {
    return 'max $n Jade from zero tokens';
  }

  @override
  String get whEveryPrize => 'Every prize, every chance';

  @override
  String whSum(String pct) {
    return 'adds up to $pct';
  }

  @override
  String whFooter(String n) {
    return 'Never power, Qi, realms or Karma. A chase item you already own lands as $n Lanterns.';
  }

  @override
  String whOddsRules(String m10, int m25, String dup, int per, int cap) {
    return 'Every spin, free or Jade, counts toward the milestones: 10 → $m10 Lanterns, 25 → $m25 Jade + Spirit Stones, 50 → the chase item you pick, 100 → the other one. A chase item you already own lands as $dup Lanterns. Jade only tops up once free tokens run out: $per Jade a spin, at most $cap a day, none in Belgium or the Netherlands. Prizes are never power gear, Qi, realms or Karma.';
  }

  @override
  String get kmTitle => 'Past-Life Perks';

  @override
  String kmSub(String earned, String spent, String life) {
    return 'Karma · earned $earned · spent $spent · Life $life';
  }

  @override
  String get kmKarma => 'Karma';

  @override
  String kmKarmaLabel(String n) {
    return '$n Karma available';
  }

  @override
  String get kmDao => 'Dao';

  @override
  String get kmBody => 'Body';

  @override
  String get kmFortune => 'Fortune';

  @override
  String get kmBranches => 'Perk branches';

  @override
  String kmBranchLabel(String branch) {
    return '$branch branch';
  }

  @override
  String kmRanks(String n) {
    return '$n ranks';
  }

  @override
  String get kmRank1 => '1 rank';

  @override
  String kmBranchTotal(String branch, String n, String k) {
    return '$branch · $n perks\n$k Karma in all';
  }

  @override
  String kmRankOf(String r, String m) {
    return 'Rank <w>$r</w> / $m';
  }

  @override
  String kmNeeds(String name, String r) {
    return 'needs $name $r';
  }

  @override
  String kmNeedsOne(String name) {
    return 'needs $name';
  }

  @override
  String kmLearn(String n) {
    return 'Learn · $n';
  }

  @override
  String get kmLearned => 'Learned';

  @override
  String get kmLocked => 'Locked';

  @override
  String kmLearnLabel(String name, String n) {
    return 'Learn $name for $n Karma';
  }

  @override
  String kmNotEnough(String n) {
    return '$n more Karma needed';
  }

  @override
  String kmLearnedToast(String name, String r) {
    return '$name · rank $r';
  }

  @override
  String kmRespecFree(String jade) {
    return 'Respec · <j>free</j> once, then $jade Jade';
  }

  @override
  String kmRespecJade(String jade) {
    return 'Respec · $jade Jade';
  }

  @override
  String get kmRespecToken => 'Respec · Rebirth Token';

  @override
  String get kmRespecConfirm => 'Tap again to respec';

  @override
  String kmRespecDone(String n) {
    return 'Perks refunded · +$n Karma';
  }

  @override
  String get kmRespecNone => 'No perks to refund';

  @override
  String get kmRespecShort => 'Not enough Jade';

  @override
  String kmNextRebirth(String n) {
    return 'Next rebirth +$n Karma';
  }

  @override
  String kmFooter(String list) {
    return 'Karma never resets and Jade never buys it · Owned perks: $list';
  }

  @override
  String get kmFooterNone => 'Karma never resets and Jade never buys it';

  @override
  String kmOwnedGroup(String list, String branch) {
    return '$list ($branch)';
  }

  @override
  String kmOpens(String r, String name, String what) {
    return 'Rank $r opens <l>$name</l>: $what';
  }

  @override
  String kmTotalNote(String m, String k) {
    return '$m ranks · $k Karma in all';
  }

  @override
  String kmTotalNote1(String k) {
    return 'One rank · $k Karma';
  }

  @override
  String kmNodeLabel(String name, String r, String m, String cost) {
    return '$name, rank $r of $m, $cost Karma per rank';
  }

  @override
  String kmNodeLocked(String name, String need, String cost) {
    return '$name, locked, $need, $cost Karma';
  }

  @override
  String kmSelected(String name) {
    return 'Selected perk: $name';
  }

  @override
  String get kmDLingeringQi =>
      '<j>+5% Qi rate</j> per rank, in every activity and every life.';

  @override
  String get kmWLingeringQi => 'faster Qi';

  @override
  String get kmDSteadyPalm =>
      '<j>+25% tap gain</j> per rank: each tap on your cultivator gives 1.25 s of rate, up to <g>2 s at rank 4</g>. Works on Qi and Tempering.';

  @override
  String get kmWSteadyPalm => 'stronger taps';

  @override
  String get kmDStillWaters =>
      'Refill is faster: <j>+15% Qi rate and Tempering</j> per rank while the pool is <g>below max</g>. Growth is unaffected.';

  @override
  String get kmWStillWaters => 'faster refill';

  @override
  String get kmDDaoHeart =>
      '<j>+5% Qi breakthrough chance</j> per rank on every realm gate roll.';

  @override
  String get kmWDaoHeart => '+5% breakthrough chance';

  @override
  String get kmDReincarnatedProdigy =>
      'Start new lives at <j>Qi Sea 9</j>, skipping the opening realms, with <g>full pools</g>.';

  @override
  String get kmWReincarnatedProdigy => 'start at Qi Sea 9';

  @override
  String get kmDTribulationScar => '<j>−10% tribulation damage</j> per rank.';

  @override
  String get kmWTribulationScar => 'softer tribulations';

  @override
  String get kmDBornAtFoundation =>
      'Start new lives at <j>Foundation Establishment 1</j> (replaces Reincarnated Prodigy), with <g>full pools</g>.';

  @override
  String get kmWBornAtFoundation => 'start at Foundation';

  @override
  String get kmDHeavensFavor =>
      '<j>+10% to future rebirth gains</j> per rank: the Qi and Body multipliers of every later rebirth.';

  @override
  String get kmWHeavensFavor => 'bigger rebirth gains';

  @override
  String get kmDMuscleMemory =>
      '<j>+5% mastery XP</j> per rank on every exercise.';

  @override
  String get kmWMuscleMemory => 'faster mastery';

  @override
  String get kmDIronWill => '<j>+5% Tempering</j> per rank.';

  @override
  String get kmWIronWill => 'faster Tempering';

  @override
  String get kmDBattleInstinct => '<j>+5% ATK and DEF</j> in combat per rank.';

  @override
  String get kmWBattleInstinct => 'stronger in combat';

  @override
  String get kmDQuickRecovery =>
      'Each injury stack lasts <j>1 min less</j> per rank (5 → 4 → 3 min).';

  @override
  String get kmWQuickRecovery => 'shorter injuries';

  @override
  String get kmDBloodlineAwakening => 'Beast Blood bursts <j>+50%</j>.';

  @override
  String get kmWBloodlineAwakening => 'stronger Beast Blood';

  @override
  String get kmDSecondTrainingSlot =>
      'Run <j>2 exercises at once</j> while you Train.';

  @override
  String get kmWSecondTrainingSlot => '2 exercises at once';

  @override
  String get kmDRebornBody =>
      'Start new lives with <j>Copper Skin complete</j>: Iron Bone layer 1, with the <g>HP pool full</g>.';

  @override
  String get kmWRebornBody => 'start at Iron Bone';

  @override
  String get kmDMerchantsMemory =>
      'Keep <j>+5% more Spirit Stones</j> per rank on rebirth (10% → up to <g>35%</g>).';

  @override
  String get kmWMerchantsMemory => 'keep more stones';

  @override
  String get kmDDisciplinedRoutine =>
      '<j>+1 Routine step</j> (3 → 4, then 5) and unlocks <g>timer / HP / Qi conditions</g> on every step, so your loop can say \"Train until HP full, Meditate for 1 h\".';

  @override
  String get kmWDisciplinedRoutine => 'more Routine steps';

  @override
  String get kmDLuckyStar =>
      '<j>+3% rare drop chance</j> per rank on map monsters.';

  @override
  String get kmWLuckyStar => 'more rare drops';

  @override
  String get kmDMapMemory =>
      'Map unlocks and their <j>Meditation Sites and Training Grounds</j> persist through rebirth. Each ground still needs its <g>minimum realm</g>; upkeep still applies.';

  @override
  String get kmWMapMemory => 'maps stay open';

  @override
  String get kmDLongMeditation =>
      '<j>+2 h offline cap</j>: seclusion keeps paying for longer.';

  @override
  String get kmWLongMeditation => '+2 h offline';

  @override
  String get kmDDungeonSweeper =>
      'Dungeon tiers cleared in past lives can be <j>swept immediately</j>.';

  @override
  String get kmWDungeonSweeper => 'sweep past tiers';

  @override
  String get kmDBondedWeapon =>
      'Your equipped weapon <j>ignores its realm requirement</j>.';

  @override
  String get kmWBondedWeapon => 'weapons ignore realm';

  @override
  String get kmDExtraHands => '<j>+1 worker slot</j> for your life skills.';

  @override
  String get kmWExtraHands => '+1 worker slot';

  @override
  String get kmDBiggerQueue => 'The life-skill job queue grows to <j>5</j>.';

  @override
  String get kmWBiggerQueue => 'a 5-job queue';

  @override
  String get kmDPreparedMind =>
      'Your <j>loadout switches automatically</j> when the activity changes (Battle / Meditate / Train).';

  @override
  String get kmWPreparedMind => 'loadouts swap by activity';

  @override
  String get twTitle => 'Trial Tower';

  @override
  String twYouFloor(String floor) {
    return 'You, floor $floor';
  }

  @override
  String get twReset => 'Reset';

  @override
  String twResetLabel(String t) {
    return 'Weekly reset in $t';
  }

  @override
  String get twFloor => 'FLOOR';

  @override
  String get twBestWeek => 'Best this week';

  @override
  String get twCheckpoint => 'Checkpoint';

  @override
  String twFloorPower(String m) {
    return 'Floor power $m each';
  }

  @override
  String get twNext => 'Next · ';

  @override
  String twFloorN(String n) {
    return 'Floor $n';
  }

  @override
  String twFoes(String type, String elem, String n) {
    return '$type · $elem · $n foes';
  }

  @override
  String twFoe1(String type, String elem) {
    return '$type · $elem · 1 foe';
  }

  @override
  String twBossFoe(String elem) {
    return 'Boss · $elem · 1 foe';
  }

  @override
  String twPreviewLabel(String n, String name, String k) {
    return 'Next floor preview: Floor $n, $name times $k';
  }

  @override
  String twRecommended(String n) {
    return 'Recommended <g>$n</g> power';
  }

  @override
  String twYoursLow(String n) {
    return 'Yours <r>$n</r>';
  }

  @override
  String twYoursOk(String n) {
    return 'Yours <j>$n</j>';
  }

  @override
  String get twSafe => 'Safe';

  @override
  String get twRisky => 'Risky';

  @override
  String twBossChip(String f, String name) {
    return '$f · $name';
  }

  @override
  String get twChest => 'Weekly chest';

  @override
  String get twChestSub => 'by highest floor · claim on reset';

  @override
  String get twChestLabel => 'Weekly chest by highest floor this week';

  @override
  String twJade(String n) {
    return '$n Jade';
  }

  @override
  String twFrag(String n) {
    return '$n Frag.';
  }

  @override
  String get twEgg => 'Egg';

  @override
  String get twClaimed => 'Claimed';

  @override
  String twBoard(String realm) {
    return 'Leaderboard · $realm bracket';
  }

  @override
  String get twBoardSub =>
      'Top 10 of 100 win the Tower Lord frame · ties by fastest clear';

  @override
  String twBoardLabel(String realm) {
    return 'Leaderboard: the $realm bracket';
  }

  @override
  String get twLeaderboards => 'Leaderboards';

  @override
  String get twPoolsLabel => 'You climb with your current pools';

  @override
  String get twMeditateFirst => 'Meditate first';

  @override
  String get twTrainFirst => 'Train first';

  @override
  String get twChallenge => 'Challenge';

  @override
  String twChallengeSub(String n) {
    return 'Floor $n · one fight';
  }

  @override
  String get twClimb => 'Climb';

  @override
  String get twClimbSub => 'until a loss';

  @override
  String get twClimbLabel =>
      'Climb: auto-fight floor by floor until the first loss';

  @override
  String twFooter(
    String every,
    String pct,
    String min,
    String f,
    String jade,
    String n,
  ) {
    return 'Every ${every}th floor restores $pct% HP and Qi · a loss gives Internal Injury ($min min) · first clear of floor $f: $jade Jade + Refining Stone ×$n';
  }

  @override
  String twCleared(String n) {
    return 'Floor $n cleared';
  }

  @override
  String twClimbed(String a, String b) {
    return 'Floors $a–$b cleared';
  }

  @override
  String twLost(String n) {
    return 'Floor $n beat you · Internal Injury';
  }

  @override
  String twStones(String n) {
    return '+$n Spirit Stones';
  }

  @override
  String get mfTitle => 'Memory Fragments';

  @override
  String get mfSub => 'Past Life journal · one memory per realm';

  @override
  String mfCount(String n, String m) {
    return '$n / $m';
  }

  @override
  String get mfRemembered => 'Remembered';

  @override
  String mfNext(String realm) {
    return 'Next: reach <w>$realm</w>';
  }

  @override
  String get mfAll => 'Every memory remembered';

  @override
  String mfFragment(String n) {
    return 'Fragment $n';
  }

  @override
  String mfNewest(String n, String realm) {
    return 'Fragment $n · $realm · newest';
  }

  @override
  String mfOpenLabel(String n, String realm) {
    return 'Fragment $n · $realm';
  }

  @override
  String mfRememberedAt(String realm) {
    return 'Remembered at the $realm breakthrough';
  }

  @override
  String get mfReplay => 'Replay memory';

  @override
  String mfPath(String n) {
    return 'The Path quest <b>Chapter $n</b> follows this memory.';
  }

  @override
  String mfLocked(String realm) {
    return 'Reach $realm to remember';
  }

  @override
  String mfLockedLabel(String n, String realm) {
    return 'Fragment $n, locked: reach $realm';
  }

  @override
  String get mfLast => 'The last memory waits beyond Ascension';

  @override
  String get mfUnwritten => 'The memory is still blurred.';

  @override
  String get inSkip => 'Skip';

  @override
  String get inLine1 => '\"Once, I stood above all under heaven…\"';

  @override
  String get inLine2 => '\"…until the one I trusted most struck from behind.\"';

  @override
  String get inLine3a => '\"This body… so weak.\"';

  @override
  String get inLine3b => '\"But I remember everything.\"';

  @override
  String get inTapContinue => 'Tap to continue';

  @override
  String get inPlace => 'Morning · a village hut · Meridian Opening 1';

  @override
  String get inPastTitle => '[PAST-LIFE TITLE]';

  @override
  String get inGame => 'Idle Cultivation';

  @override
  String get inTagline => 'BECOME THE STRONGEST AGAIN';

  @override
  String get inTapMeridians => 'Tap to open your meridians';

  @override
  String get ptTitle => 'Pets';

  @override
  String get ptActiveChip => 'Active · fights beside you';

  @override
  String get ptPassiveSlots => 'Passive slots';

  @override
  String ptSlotN(String n) {
    return 'Slot $n';
  }

  @override
  String ptReach(String at) {
    return 'Reach $at';
  }

  @override
  String get ptEmpty => 'Empty';

  @override
  String get ptRoster => 'Roster';

  @override
  String ptOfTotal(String total) {
    return 'of $total';
  }

  @override
  String get ptIncubator => 'Incubator';

  @override
  String get ptIncubatorPlace => 'Place egg';

  @override
  String ptLv(String n) {
    return 'Lv $n';
  }

  @override
  String ptStageEl(String stage, String element) {
    return 'Stage $stage · $element';
  }

  @override
  String ptBond(String n) {
    return 'Bond $n';
  }

  @override
  String get ptHealer => 'Healer';

  @override
  String ptAssistStage(String mult, String stage) {
    return 'Assist $mult · Stage $stage';
  }

  @override
  String ptEvery(String s) {
    return 'every $s s';
  }

  @override
  String ptHeals(String pct, String perMin) {
    return 'Heals <j>$pct Max HP</j> ≈ <j>$perMin HP/min</j> in battle.';
  }

  @override
  String ptHealsYou(String pct, String perMin) {
    return 'Heals you <j>$pct Max HP</j> ≈ <j>$perMin HP/min</j> in battle';
  }

  @override
  String get ptPushesBack => ' Pushes back your retreat point.';

  @override
  String ptShieldLine(String pct) {
    return 'Taunts and shields you for <j>$pct Max HP</j> (8 s).';
  }

  @override
  String get ptRootLine => 'Roots the enemy for 3 s.';

  @override
  String ptRoarLine(String pct) {
    return 'Your ATK <j>+$pct</j> for 5 s.';
  }

  @override
  String get ptPoisonLine =>
      'Poisons the enemy: 2% of its Max HP a second for 6 s.';

  @override
  String ptDefDownLine(String pct) {
    return 'The enemy <j>−$pct DEF</j> for 6 s.';
  }

  @override
  String ptDmgLine(String pct, String power, String status) {
    return 'Deals <j>$pct</j> of its assist power (<j>$power</j>)$status.';
  }

  @override
  String get ptPlusBurn => ' + Burn';

  @override
  String get ptPlusSlow => ' + Slow';

  @override
  String get ptPlusFreeze => ' + Freeze chance';

  @override
  String ptPity(String boss) {
    return 'Capture pity · $boss';
  }

  @override
  String ptDoubleAt(String n) {
    return '×2 at $n';
  }

  @override
  String get ptTagActive => 'Active';

  @override
  String get ptTagPassive => 'Passive';

  @override
  String get ptTagEvolve => 'Evolve!';

  @override
  String get ptNoPets =>
      'No pets yet. Hatch an egg in the Incubator or capture one from a boss.';

  @override
  String get ptNoActive => 'No active pet. Open a pet and pick Active.';

  @override
  String get ptNoRestingPets => 'Every pet already has a slot.';

  @override
  String get ptNoEggs => 'Eggs drop in Beast Valley';

  @override
  String get ptLockedToast => 'Pets open at Nascent Soul 1';

  @override
  String ptIncubatorBody(String tier, String time) {
    return 'A T$tier egg hatches in <b>$time</b>.';
  }

  @override
  String ptIncubatorLabel(String tier, String time) {
    return 'Incubator: a tier $tier Spirit Beast Egg hatches in $time';
  }

  @override
  String get ptSpeedAd => 'Watch an ad · −30 min';

  @override
  String ptSpeedJade(String n) {
    return '$n Jade · −30 min';
  }

  @override
  String ptAdsLeft(String n) {
    return '$n left today';
  }

  @override
  String ptActiveLabel(String name, String level) {
    return 'Active pet: $name, level $level. Open details';
  }

  @override
  String ptSlotLockedLabel(String n, String at) {
    return 'Passive slot $n: locked, unlocks at $at';
  }

  @override
  String ptSlotEmptyLabel(String n) {
    return 'Passive slot $n: empty, pick a pet';
  }

  @override
  String ptPassiveLabel(String slot, String name, String level, String line) {
    return 'Passive slot $slot: $name, level $level, $line';
  }

  @override
  String ptTileLabel(String name, String level, String rarity) {
    return '$name, level $level, $rarity';
  }

  @override
  String ptUndiscoveredLabel(String name, String source) {
    return '$name, undiscovered: $source';
  }

  @override
  String get ptStatQi => 'Qi';

  @override
  String get ptStatHp => 'HP';

  @override
  String get ptStatAtk => 'ATK';

  @override
  String get ptStatDef => 'DEF';

  @override
  String get ptStatSpd => 'SPD';

  @override
  String get ptStatDodge => 'Dodge';

  @override
  String get ptStatCrit => 'Crit';

  @override
  String get ptStatCritDmg => 'Crit Dmg';

  @override
  String get ptStatTemper => 'Tempering';

  @override
  String get ptStatFarming => 'Farming speed';

  @override
  String get ptStatMining => 'Mining speed';

  @override
  String get ptStatFishing => 'Fishing speed';

  @override
  String get ptStatAlchemy => 'Alchemy speed';

  @override
  String get ptStatMaxQi => 'Max Qi';

  @override
  String get ptStatOffline => 'offline combat efficiency';

  @override
  String get ptStatStones => 'Spirit Stone gain';

  @override
  String get ptStatAll => 'all stats';

  @override
  String get ptStatLightning => 'Lightning Resist';

  @override
  String get ptBackToPets => 'Back to Pets';

  @override
  String get ptNotOwned => 'You don\'t have this pet yet.';

  @override
  String get ptLine => 'Line';

  @override
  String ptStageOf(String n) {
    return 'Stage $n of 3';
  }

  @override
  String ptLineOf(String name) {
    return '$name line';
  }

  @override
  String ptFrom(String tier, String source) {
    return 'T$tier · $source';
  }

  @override
  String get ptSrcEgg => 'from a Beast Valley egg';

  @override
  String ptSrcCapture(String boss) {
    return 'captured from the $boss';
  }

  @override
  String get ptSrcD6 => 'from the Dragon Palace';

  @override
  String ptBondOf(String n, String max) {
    return 'Bond $n / $max';
  }

  @override
  String ptBondPassive(String pct) {
    return '+$pct% passive';
  }

  @override
  String ptStageLabel(String stage, String name, String state) {
    return 'Stage $stage: $name, $state';
  }

  @override
  String get ptCurrent => 'current';

  @override
  String get ptDone => 'done';

  @override
  String get ptLocked => 'locked';

  @override
  String get ptRoleActive => 'Active';

  @override
  String get ptRolePassive => 'Passive';

  @override
  String get ptRoleRest => 'Rest';

  @override
  String get ptNoSlot => 'No open passive slot';

  @override
  String ptXpOf(String a, String b) {
    return '$a / $b XP';
  }

  @override
  String ptXpToLv(String xp, String level) {
    return '$xp XP to Lv $level';
  }

  @override
  String ptStageCap(String level) {
    return 'Stage cap Lv $level';
  }

  @override
  String get ptAtCap => 'Stage cap';

  @override
  String get ptEvolveToGrow => 'Evolve to keep growing';

  @override
  String ptAssistRole(String role) {
    return 'Assist · $role';
  }

  @override
  String get ptPassive => 'Passive';

  @override
  String ptPassiveFrom(String mult, String levels) {
    return 'Stage $mult · +$levels% from levels';
  }

  @override
  String get ptAnySlot => 'works from any slot';

  @override
  String get ptRestNote => 'slot it to use it';

  @override
  String get ptFeed => 'Feed';

  @override
  String ptFeedLine(String food, String n, String xp, String level) {
    return '$food ×$n → <j>+$xp XP</j> · reaches <b>Lv $level</b>';
  }

  @override
  String get ptCapMark => ' (cap)';

  @override
  String get ptFoodRule =>
      'Food above the pet\'s tier: +50% XP · cores give 25% of same-tier food';

  @override
  String ptFoodRuleBonus(String food, String pet) {
    return 'T$food food on a T$pet pet: +50% XP · cores give 25% of same-tier food';
  }

  @override
  String ptFoodLabel(String food, String n, String xp) {
    return '$food, $n owned, +$xp XP';
  }

  @override
  String get ptFewer => 'Fewer';

  @override
  String get ptMore => 'More';

  @override
  String ptEvolveTo(String name) {
    return 'Evolve → $name';
  }

  @override
  String ptStageN(String n) {
    return 'Stage $n';
  }

  @override
  String ptReqLevel(String n) {
    return 'Pet level $n';
  }

  @override
  String ptReqStones(String n) {
    return 'Spirit Stones $n';
  }

  @override
  String ptStage3Later(String name, String n) {
    return 'Stage 3 later: $name ×$n';
  }

  @override
  String get ptEvolveBtn => 'Evolve';

  @override
  String ptEvolveLocked(String level) {
    return 'Evolve · Lv $level';
  }

  @override
  String get ptEvolveNeeds => 'Requirements not met';

  @override
  String get ptMaxStage => 'Final stage';

  @override
  String ptFeedLabel(String n, String food) {
    return 'Feed $n $food';
  }

  @override
  String get ptMax => 'Max';

  @override
  String get ptMaxLabel => 'Feed as much as it takes to reach the next level';

  @override
  String get ptAtCapToast => 'Stage cap · evolve';

  @override
  String ptNoFood(String food) {
    return 'No $food left';
  }

  @override
  String get fdTitle => 'Spirit Fields';

  @override
  String get fdResidue => 'Residue';

  @override
  String get fdSeeds => 'seeds';

  @override
  String fdFarming(String n) {
    return 'Farming $n';
  }

  @override
  String get fdHarvestTag => 'Harvest!';

  @override
  String get fdPlant => 'Plant';

  @override
  String get fdEmpty => 'Empty';

  @override
  String get fdLocked => 'Locked';

  @override
  String fdCross(
    String plot,
    String beside,
    String chance,
    String target,
    String soil,
  ) {
    return 'Harvesting plot $plot beside the $beside: <b>$chance</b> chance of a <b>$target seed</b> ($soil soil).';
  }

  @override
  String fdCrossNext(String soil, String level, String chance) {
    return ' $soil soil at Farming $level makes it $chance.';
  }

  @override
  String get fdCrossIdle =>
      'Grow different herbs side by side: a harvest can drop a seed of the next herb up.';

  @override
  String get fdStore => 'Store';

  @override
  String get fdNeverWither => 'crops never wither';

  @override
  String get fdPouch => 'Seed pouch · tap a seed, then a plot';

  @override
  String get fdSeedTag => 'seed';

  @override
  String get fdSeedReturn => 'Every harvest returns a seed, 20% chance of two.';

  @override
  String get fdPlantAll => 'Plant all';

  @override
  String get fdTendAll => 'Tend all';

  @override
  String get fdHarvest => 'Harvest';

  @override
  String get fdFertilize => 'Fertilize';

  @override
  String get fdPlantAllLabel => 'Plant all empty plots with the selected seed';

  @override
  String get fdTendAllLabel => 'Tend all growing plots: minus 10% grow time';

  @override
  String fdHarvestLabel(String n) {
    return 'Harvest $n ready plots';
  }

  @override
  String get fdFertilizeLabel =>
      'Fertilize: bury Pill Residue in a plot, plus 15% yield';

  @override
  String get fdNoSeeds => 'No seeds in the pouch';

  @override
  String get fdNoEmpty => 'No empty plot';

  @override
  String get fdNothingRipe => 'Nothing is ripe yet';

  @override
  String get fdNothingToTend => 'All plots tended';

  @override
  String get fdNoResidue => 'No Pill Residue';

  @override
  String get fdNothingToFertilize => 'No plot to fertilize';

  @override
  String fdPlotN(String n) {
    return 'Plot $n';
  }

  @override
  String fdPlotBuyBody(String level, String price) {
    return 'Needs Farming $level · <b>$price</b> Spirit Stones';
  }

  @override
  String fdBuyPlot(String price) {
    return 'Buy · $price';
  }

  @override
  String fdPlotBody(String time, String soil) {
    return 'Ripe in <b>$time</b> · $soil soil';
  }

  @override
  String get fdTend => 'Tend (water)';

  @override
  String get fdTendNote => '−10% remaining grow time, once a cycle';

  @override
  String get fdBuryCore => 'Bury a Beast Core';

  @override
  String fdCoreNote(String core) {
    return '$core: +25% yield';
  }

  @override
  String fdCoreNeed(String tier) {
    return 'Needs a Beast Core of T$tier or higher';
  }

  @override
  String get fdBuryResidue => 'Bury Pill Residue';

  @override
  String get fdResidueNote => '+15% yield, −10% grow time';

  @override
  String get fdSpeedAd => 'Watch an ad · −30 min';

  @override
  String fdSoilUp(String soil) {
    return '$soil soil';
  }

  @override
  String fdSoilCost(String stones) {
    return '$stones Spirit Stones + materials';
  }

  @override
  String fdSeedLocked(String level) {
    return 'Needs Farming $level';
  }

  @override
  String fdSeedLabel(String herb, String n) {
    return '$herb seed, $n';
  }

  @override
  String fdSeedLockedLabel(String herb, String level) {
    return '$herb seed, needs Farming $level';
  }

  @override
  String fdPlotReadyLabel(String n, String herb) {
    return 'Plot $n: $herb, ready to harvest';
  }

  @override
  String fdPlotGrowingLabel(String n, String herb, String time) {
    return 'Plot $n: $herb, $time left';
  }

  @override
  String fdPlotEmptyLabel(String n) {
    return 'Plot $n: empty, plant a seed';
  }

  @override
  String fdPlotLockedLabel(String n, String level, String price) {
    return 'Plot $n: locked, needs Farming $level and $price Spirit Stones';
  }

  @override
  String lfSourceFields(String level) {
    return 'Spirit Fields · Farming $level';
  }

  @override
  String lfKarmaSplit(String qi, String body) {
    return '$qi Qi · $body Body';
  }

  @override
  String bvHealerPet(String name) {
    return 'Healer pet: $name';
  }

  @override
  String bvHealerHeals(String perMin) {
    return 'Pet heals ~$perMin HP/min in battle and pushes your retreat back.';
  }

  @override
  String get bvHealerNoneYet =>
      'Put a healer (Jade Rabbit, Star Whale Calf) in the active slot: it heals in battle and pushes your retreat back.';

  @override
  String get bvRetreatToast => 'Low HP · retreating';

  @override
  String get bvRetreatToastLabel => 'Low HP, retreating to recover';

  @override
  String get pvRecovering => 'Recovering';

  @override
  String get pvResting => 'Resting';

  @override
  String get pvToBattle => 'To battle!';

  @override
  String rcBackAt(String pct) {
    return 'Back to battle at $pct%';
  }

  @override
  String get rcReady => 'Back to battle!';

  @override
  String rcLabel(String now, String pct) {
    return 'Recovering, HP $now%, back to battle at $pct%';
  }

  @override
  String rcResume(String pct) {
    return 'Resume $pct%';
  }

  @override
  String biBossOf(String place) {
    return 'Boss of $place';
  }

  @override
  String biGuardianOf(String place) {
    return 'Guardian of $place';
  }

  @override
  String get biTapSkip => 'Tap to skip';

  @override
  String biLabel(String boss, String title) {
    return '$boss appears. $title';
  }

  @override
  String get seCloudGuest => 'Guest · link to keep your progress';

  @override
  String get seCloudOffline => 'offline';

  @override
  String seCloudLinked(String ago) {
    return 'Linked · Google · $ago';
  }

  @override
  String get seCloudNow => 'just now';

  @override
  String seCloudMin(int n) {
    return '$n min ago';
  }

  @override
  String get seCloudWaiting => 'saving soon';

  @override
  String get seLinked => 'Linked';

  @override
  String get seLinkDone => 'Linked to Google';

  @override
  String get seLinkFailed => 'Google sign-in failed';

  @override
  String get seCloudFoundTitle => 'Cloud save found';

  @override
  String seCloudFoundBody(String realm, String hours) {
    return 'This Google account already has a cultivator: $realm · $hours h played. Load it? It replaces the progress on this device.';
  }

  @override
  String get seLoadCloud => 'Load cloud save';

  @override
  String get seKeepDevice => 'Keep this device';

  @override
  String get seKeepDeviceNote =>
      'Keeping this device\'s progress overwrites the cloud save.';

  @override
  String get seDelete => 'Delete account';

  @override
  String get seDeleteSub => 'permanent';

  @override
  String get seDeleteTitle => 'Delete account?';

  @override
  String get seDeleteBody =>
      'Your cultivator, your cloud save and your account are deleted for good. Purchases stay with your Google Play account and can be restored. This cannot be undone.';

  @override
  String get seDeleteConfirm => 'Delete forever';

  @override
  String get seDeleteFailed =>
      'Could not reach the server. Try again when online.';

  @override
  String get seCancel => 'Cancel';

  @override
  String get shAdNone => 'No ad available right now. Try again soon.';

  @override
  String get sePrivacyBody =>
      'Read how we handle your data, or change which ad purposes you allow.';

  @override
  String get seAdChoices => 'Ad privacy choices';

  @override
  String get seReadPolicy => 'Read the policy';

  @override
  String get seOpenFailed => 'Could not open the page';

  @override
  String get btBreaking => 'Breaking through';

  @override
  String get btHalfway => 'Halfway!';

  @override
  String get btFlavor1 => 'Qi gathers in the dantian…';

  @override
  String get btFlavor2 => 'Meridians strain…';

  @override
  String get btFlavor3 => 'The barrier thins…';

  @override
  String get btFlavor4 => 'The barrier trembles!';

  @override
  String get btFlavor5 => 'NOW!';

  @override
  String get btFlavorB1 => 'Blood surges through the body…';

  @override
  String get btFlavorB2 => 'Bones and sinews strain…';

  @override
  String get btYourQi => 'Your Qi';

  @override
  String get btYourHp => 'Your HP';

  @override
  String get btHoldStop => 'hold to stop';

  @override
  String get btRunSuccess => 'Breakthrough!';

  @override
  String get btContinue => 'Continue';

  @override
  String get btAgain => 'Again';

  @override
  String get btRecover => 'Recover';

  @override
  String get btGainAtk => 'ATK';

  @override
  String get btGainQi => 'Qi rate';

  @override
  String get btGainHp => 'HP';

  @override
  String get btGainDef => 'DEF';

  @override
  String get btGainTemper => 'Temper';

  @override
  String get btFailQiLbl => 'The Qi ran dry';

  @override
  String get btFailQiTitle => 'Qi Deviation';

  @override
  String get btFailQiLine =>
      'The barrier held. Your Qi is spent and your meridians ache.';

  @override
  String get btFailHpLbl => 'The body gave out';

  @override
  String get btFailHpTitle => 'Internal Injury';

  @override
  String get btFailHpLine => 'The body gave out before the barrier did.';

  @override
  String get btRollLbl => 'The barrier is broken';

  @override
  String get btRollTitle => 'Heaven\'s judgement…';

  @override
  String get btRollFailLbl => 'Heaven\'s judgement';

  @override
  String get btRollFailTitle => 'The Heavens refused';

  @override
  String get btRollFailLine =>
      'Half of the Qi was lost. Insight makes the next roll likelier.';

  @override
  String get btRollFailChip => '+1 Insight · chance pills spent';

  @override
  String get btPillSwift => 'Swift Breath\n×2 speed';

  @override
  String get btPillSurge => 'Surging Qi\n+1 node';

  @override
  String get btPillDragon => 'Dragon Pulse\n×3 speed';

  @override
  String get btPillMinorQi => 'Minor Qi\n+25% Qi';

  @override
  String get btPillQi => 'Qi Recovery\n+50% Qi';

  @override
  String get btPillHeal => 'Healing\n+30% HP';

  @override
  String get btPillGreaterHeal => 'Greater Heal\n+60% HP';

  @override
  String btFailChip(String name, String n, String min) {
    return '$name ×$n · lasts $min min';
  }

  @override
  String get ntChannelOffline => 'Offline gains';

  @override
  String get ntChannelOfflineDesc =>
      'When your time away reaches the offline cap';

  @override
  String get ntChannelRoutine => 'Routine';

  @override
  String get ntChannelRoutineDesc =>
      'When your Routine stops while you are away';

  @override
  String get ntChannelDungeon => 'Dungeons';

  @override
  String get ntChannelDungeonDesc =>
      'When your daily dungeon entries come back';

  @override
  String get ntCapTitle => 'Your gains are full';

  @override
  String ntCapBody(String hours) {
    return '$hours h of cultivation gathered. Come back and collect it.';
  }

  @override
  String get ntRoutineTitle => 'Routine stopped';

  @override
  String ntRoutineBody(String name) {
    return '$name has run its course. Your cultivator awaits new orders.';
  }

  @override
  String get ntDungeonTitle => 'Dungeon entries refreshed';

  @override
  String ntDungeonBody(String name) {
    return 'Fresh entries wait at $name.';
  }

  @override
  String get seNotifyDungeon => 'Dungeon entries refreshed';

  @override
  String get tuTipNotify => 'Your Routine runs while away';

  @override
  String get tuNotifyMe => 'Alert me';

  @override
  String mpAboutLine(String band, String n) {
    return '$band · $n maps';
  }

  @override
  String mpAboutBoss(String boss, String state) {
    return 'Boss $boss · $state';
  }

  @override
  String mpAboutGround(String kind, String name, String mult, String sealed) {
    return '$kind: $name $mult$sealed';
  }

  @override
  String get mpAboutRule =>
      'A boss\'s first defeat opens the next land and a cultivation ground. Each ground works from its minimum realm.';

  @override
  String get mpAddedRoutine => 'Added to your Routine';

  @override
  String get mpRoutineFull => 'No free Routine step';

  @override
  String get hpGrowQ => 'How do I grow stronger?';

  @override
  String get hpGrowA =>
      'Cultivate to gather Qi, Train to temper your body, and Battle for Spirit Stones and gear. Your Routine can switch between them for you.';

  @override
  String get hpTapQ => 'Does tapping help?';

  @override
  String get hpTapA =>
      'Yes. Each tap on your cultivator gives one second of your current rate, up to 10 taps a second.';

  @override
  String get hpBreakQ => 'How do breakthroughs work?';

  @override
  String get hpBreakA =>
      'Tap the plaque under your name to see the next cost, paid from your Qi (or HP for the body). You can chain several in a row.';

  @override
  String get hpBattleQ => 'What is the retreat point?';

  @override
  String get hpBattleA =>
      'The HP % where your cultivator stops fighting and trains back up. Set it in Combat settings. Retreating keeps your zone progress; losing a fight resets it to 0/20.';

  @override
  String get hpAwayQ => 'What happens while I am away?';

  @override
  String hpAwayA(String hours) {
    return 'Your activity or Routine keeps running for up to $hours hours. Come back to collect what it gathered.';
  }

  @override
  String get hpInjuryQ => 'Why am I injured?';

  @override
  String get hpInjuryA =>
      'A failed breakthrough or a lost fight can leave Qi Deviation or Internal Injury. Each stack slows your Qi or Tempering by 20% until it heals. A Meridian Mending Pill cures them.';

  @override
  String get hpRebirthQ => 'When should I rebirth?';

  @override
  String get hpRebirthA =>
      'From Golden Core you can start a new life with lasting Qi and body multipliers. Rebirth when progress slows to a crawl.';

  @override
  String get hpSaveQ => 'How do I keep my progress?';

  @override
  String get hpSaveA =>
      'Link Google in Settings › Account. Your save then follows you to a new phone.';

  @override
  String get spBody =>
      'Stuck, found a bug or lost progress? Write to us and keep your player ID in the message.';

  @override
  String spPlayerId(String id) {
    return 'Player ID $id';
  }

  @override
  String get spEmail => 'Email us';

  @override
  String get spCopyId => 'Copy player ID';

  @override
  String spNoMail(String email) {
    return 'No email app found. Write to $email.';
  }

  @override
  String get crGame => 'Idle Cultivation';

  @override
  String get crBy => 'A game by Aimtera Labs';

  @override
  String get crEngine => 'Made with Flutter and Flame.';

  @override
  String get crAudio => 'Music and sound synthesised in-house.';

  @override
  String get crFonts =>
      'Fonts: Baloo 2, Nunito, Ma Shan Zheng, Noto Sans SC and ZCOOL KuaiLe, under the SIL Open Font License.';

  @override
  String get crLicences => 'Licences';

  @override
  String get seLanguageDevice => 'Device language';

  @override
  String get seLanguageNote => 'More languages are on the way.';

  @override
  String get lfFiltersBody =>
      'Select all picks these rarities. Locked and equipped pieces are never picked.';

  @override
  String lfFilterRarityLabel(String rarity, String n, String state) {
    return '$rarity, $n pieces, $state';
  }

  @override
  String get btSealed => 'sealed';

  @override
  String btSealedLine(String realm, String peak) {
    return '<b>$realm is sealed.</b> $peak is the peak of this version.';
  }

  @override
  String btIfSucceedsMirror(String trib, String pct) {
    return '<r>If it succeeds: Tribulation $trib</r> follows: a mirror of you at $pct of your stats, no lightning. It copies your <b>current HP</b>.';
  }

  @override
  String btParalysisFrom(String n, String p) {
    return ' (from strike $n, Paralysis cuts healing by $p)';
  }

  @override
  String btGateItem(String name, String n, String source) {
    return '<b>$name ×$n</b> <s>$source</s>';
  }

  @override
  String bsSealedChanges(String stage) {
    return '$stage is the peak of the body in this version.';
  }

  @override
  String get bsVisualJade => 'A green-white sheen shows on the skin.';

  @override
  String get bsVisualGolden => 'The skin glows gold while training.';

  @override
  String bsSourceMiningOnly(String lvl) {
    return 'Mining $lvl';
  }

  @override
  String get ruResist => 'Resist';

  @override
  String get tribDemonEye => 'heart demon';

  @override
  String get tribDemonEyeLabel =>
      'Heart Demon Trial: a mirror of yourself, no lightning';

  @override
  String get tribDemonGlyph => '心魔';

  @override
  String tribParalysisA(String range) {
    return 'Strikes $range · Paralysis';
  }

  @override
  String tribParalysisB(String p) {
    return '−$p healing to the end';
  }

  @override
  String tribParalysisLine(String range, String p) {
    return 'Strikes $range leave Paralysis: −$p healing until the end of the fight';
  }

  @override
  String get tribDemonLabel => 'Your stats against your heart demon';

  @override
  String get tribDemonAsks => 'Your heart demon';

  @override
  String get tribDemonYou => 'You';

  @override
  String get tribDemonIt => 'It';

  @override
  String tribDemonWardOn(String p) {
    return 'Heart Demon Ward: its HP −$p';
  }

  @override
  String tribDemonWardNone(String p) {
    return 'no Ward Pill (−$p its HP)';
  }

  @override
  String tribDemonTimes(String win, String fall) {
    return 'you break it in $win, it breaks you in $fall';
  }

  @override
  String get tribNever => 'never';

  @override
  String get f22Paralysis => 'Paralysis';

  @override
  String f22ParalysisSub(String p) {
    return '−$p healing';
  }

  @override
  String f22ParalysisLabel(String p) {
    return 'Paralysis: healing −$p until the end of the fight';
  }

  @override
  String get f22Demon => 'Heart Demon';

  @override
  String get f22DemonLabel => 'Your heart demon, a dark mirror of you';

  @override
  String f22HeroDuelLabel(String name) {
    return '$name faces the heart demon';
  }

  @override
  String f22DemonBarLabel(String hp, String max, String phase, String of) {
    return 'Heart demon HP $hp of $max, bar $phase of $of';
  }

  @override
  String get f22Phase => 'Bar';

  @override
  String get f22PhaseSeal => '破';

  @override
  String f22PhaseBeat(String n, String of) {
    return 'Bar $n of $of';
  }

  @override
  String get f22BarBroken => 'broken';

  @override
  String get f22BarNow => 'now';

  @override
  String get f22BarAhead => 'ahead';

  @override
  String get f22WardShort => 'Ward Pill';

  @override
  String f22WardSub(String p) {
    return 'its HP −$p';
  }

  @override
  String f22DemonTimes(String win, String fall) {
    return 'it breaks in <v>$win</v> · you in $fall';
  }

  @override
  String f22WonDemon(String realm) {
    return 'Your heart is unshaken · $realm opens';
  }

  @override
  String f22FooterDemon(String realm) {
    return 'Break your heart demon and $realm opens · heaven judges you alone, pets wait below';
  }

  @override
  String get f22Dodge => 'Dodge';

  @override
  String exerciseAtChip(String stage) {
    return '$stage';
  }

  @override
  String get exercisePrev => 'Previous exercises';

  @override
  String get exerciseNext => 'More exercises';

  @override
  String chMethod2Locked(String realm, String share) {
    return 'Second method slot ($share effect), locked until $realm 1';
  }

  @override
  String chMethod2Empty(String share) {
    return 'Second method slot, $share effect, empty: pick a method';
  }

  @override
  String chMethod2Label(String name, String share) {
    return 'Second method slot: $name at $share effect';
  }

  @override
  String get chMethod2NoneKnown => 'Learn a second method to fill this slot';

  @override
  String chMethod2Put(String share) {
    return 'Slot 2 · $share';
  }

  @override
  String get chMethod2In => 'In slot 2';

  @override
  String get chMethod2Remove => 'Take it out of slot 2';

  @override
  String tribResistStages(String n, String p) {
    return 'Body stages ×$n $p';
  }

  @override
  String get tribSurvivalNow =>
      'Survival from your <r>current</r> HP. Full HP would not raise it.';

  @override
  String get lgDialog => 'Login rewards';

  @override
  String get lgReady => 'Login rewards, today\'s gift ready';

  @override
  String get lgNewcomerTitle => 'Newcomer’s Welcome';

  @override
  String get lgMonthlyTitle => 'Monthly Sign-in';

  @override
  String lgNewcomerSub(String d) {
    return 'SEVEN DAYS OF GIFTS · DAY $d OF 7';
  }

  @override
  String lgMonthlySub(String c, String d) {
    return 'CYCLE $c · DAY $d OF 28';
  }

  @override
  String get lgNewcomerLine =>
      'One gift for each day you log in. A missed day waits for you.';

  @override
  String get lgMonthlyLine =>
      'One day per login. Missing a day never resets it.';

  @override
  String lgChoiceLine(String n) {
    return 'The month’s last day: choose one, with Jade ×$n.';
  }

  @override
  String lgDay(String d) {
    return 'Day $d';
  }

  @override
  String get lgToday => 'Today';

  @override
  String get lgClaimed => 'Claimed';

  @override
  String get lgGrandGift => 'GRAND GIFT';

  @override
  String lgDay7Line(String n) {
    return 'Earth Jian of your tier and $n Jade';
  }

  @override
  String lgClaimDay(String d) {
    return 'Claim Day $d';
  }

  @override
  String lgNextIn(String t) {
    return 'Next gift in $t';
  }

  @override
  String get lgNewcomerFoot =>
      'After day 7 the 28-day Monthly calendar begins.\nAlso in Quests, from the calendar button.';

  @override
  String get lgMonthlyFoot =>
      'Days 7, 14, 21 and 28 are big days. Day 28: pick a\nSpirit Beast Egg or a robe you don’t own yet.';

  @override
  String get lgChoiceFoot =>
      'The robe is the first Jade dye or robe set you don’t own.\nTomorrow a new cycle starts at day 1.';

  @override
  String lgTodayDay(String d) {
    return 'TODAY · DAY $d';
  }

  @override
  String lgTomorrowDay(String d) {
    return 'TOMORROW · DAY $d';
  }

  @override
  String lgNextBig(String d, String r) {
    return 'Next big day: Day $d · $r';
  }

  @override
  String get lgBigToday => 'A big day: days 7, 14, 21 and 28 give the most.';

  @override
  String get lgPick => 'Pick';

  @override
  String get lgOr => 'or';

  @override
  String get lgChoiceGroup => 'Day 28 choice';

  @override
  String lgDyeName(String name) {
    return '$name dye';
  }

  @override
  String get lgStonesPills => 'Stones, Qi Pills';

  @override
  String get lgSpiritBoots => 'Spirit Boots';

  @override
  String get lgEarthJian => 'Earth Jian';

  @override
  String get lgInsight => 'Insight';

  @override
  String get lgJade => 'Jade';

  @override
  String get bfTitle => 'Active buffs';

  @override
  String bfChipLabel(int n, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n active buffs',
      one: '1 active buff',
    );
    return '$_temp0, the next ends in $time. Show them';
  }

  @override
  String bfEffect(String v, String stat) {
    String _temp0 = intl.Intl.selectLogic(stat, {
      'qi': 'Qi rate',
      'atk': 'ATK',
      'def': 'DEF',
      'spd': 'SPD',
      'hp': 'Max HP',
      'all': 'all stats',
      'critDmg': 'Crit DMG',
      'gather': 'gathering',
      'fire': 'Fire DMG',
      'temper': 'Tempering',
      'stones': 'battle Stones',
      'life': 'life-skill speed',
      'other': 'bonus',
    });
    return '$v $_temp0';
  }

  @override
  String bfSource(String src) {
    String _temp0 = intl.Intl.selectLogic(src, {
      'pill': 'Pill',
      'meal': 'Meal',
      'boost': 'Boost',
      'bath': 'Bath',
      'card': 'Card',
      'other': 'Buff',
    });
    return '$_temp0';
  }

  @override
  String get bfNone => 'No buffs running.';

  @override
  String bfRowLabel(String name, String effect, String time) {
    return '$name: $effect, $time left';
  }

  @override
  String get bfHeals => 'heals';

  @override
  String get bfLeftShort => 'left';

  @override
  String get nameTalisman => 'Name Talisman';

  @override
  String get rnFree => 'Your first rename is free';

  @override
  String rnUses(String n) {
    return 'Uses 1 Name Talisman · you have $n';
  }

  @override
  String get rnNeed => 'Needs 1 Name Talisman · you have none';

  @override
  String get rnBuy => 'Buy';

  @override
  String rnBuyLabel(String price) {
    return 'Buy a Name Talisman for $price Jade';
  }

  @override
  String get shNameDesc => 'One rename · the first is free';

  @override
  String shNameLim(String n) {
    return 'You have $n · no limit';
  }

  @override
  String get shSecOther => 'Other';

  @override
  String get shHintOther => 'kept through every rebirth';

  @override
  String tuD(String n) {
    return '${n}d';
  }

  @override
  String tuH(String n) {
    return '${n}h';
  }

  @override
  String tuM(String n) {
    return '${n}m';
  }

  @override
  String tuS(String n) {
    return '${n}s';
  }

  @override
  String tuSec(String n) {
    return '$n s';
  }

  @override
  String tuDH(String d, String h) {
    return '${d}d ${h}h';
  }

  @override
  String tuHM(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String tuMS(String m, String s) {
    return '${m}m ${s}s';
  }

  @override
  String ucLoadouts(String n) {
    return 'Loadouts ×$n';
  }

  @override
  String ucArtSlot(String n) {
    return 'Art slot $n';
  }

  @override
  String get ucWorker2 => '2nd worker';

  @override
  String get ucWorker3 => '3rd worker slot';

  @override
  String get ucPavilion => 'Pavilion stock';

  @override
  String ucPetSlot(String n) {
    return 'Pet slot $n';
  }

  @override
  String ucMethodSlot(String n) {
    return 'Method slot $n';
  }

  @override
  String get ucReforge2 => 'Reforge II';

  @override
  String mpRealmRange(String a, String b) {
    return '$a to $b';
  }

  @override
  String lfLifeBeginsDetail(String qi, String body) {
    return 'Qi rate $qi · Body $body';
  }

  @override
  String dnSurgeOf(String elem) {
    return '$elem Surge';
  }

  @override
  String dnHpPct(String pct) {
    return '$pct% HP';
  }

  @override
  String gnInsight(String n) {
    return '+$n Insight';
  }

  @override
  String gnKarma(String n) {
    return '+$n Karma';
  }

  @override
  String gnItem(String n, String name) {
    return '+$n $name';
  }
}
