// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class L10nZh extends L10n {
  L10nZh([String locale = 'zh']) : super(locale);

  @override
  String get lcTitle => '放置修仙';

  @override
  String get lcTagline => '再登巅峰';

  @override
  String get lcBanner => '聚气 · 灵气汇聚';

  @override
  String get lcStatusSave => '追忆道途…';

  @override
  String get lcStatusScene => '打通经脉…';

  @override
  String get lcStatusScreen => '运转灵气…';

  @override
  String get lcStatusSound => '调弦古琴…';

  @override
  String get lcStatusDone => '灵气已聚';

  @override
  String get lcStatusSlow => '仍在聚气…网络较慢';

  @override
  String get lcStatusFailed => '无法连接宗门';

  @override
  String get lcRetry => '重试';

  @override
  String lcLoadingLabel(String pct) {
    return '加载中，百分之$pct';
  }

  @override
  String get lcTipSeal => '诀';

  @override
  String get lcTip1 => '每点一次，便是打坐一秒。勤点多练，修炼更快。';

  @override
  String get lcTip2 => '胜 20 场即可肃清一个区域。肃清区域 3 后，首领现身。';

  @override
  String get lcTip3 => '战败会将区域进度重置为 0/20。撤退则保留进度。';

  @override
  String lcTip4(String h, String cave) {
    return '离开游戏后，你仍可继续修炼最多 $h 小时（拥有仙府则 $cave 小时）。';
  }

  @override
  String get lcTip5 => '突破失败会获得感悟，下次突破更易成功。';

  @override
  String get lcTip6 => '更好的修炼地能成倍提升灵气。去地图上挑选吧。';

  @override
  String get lcTip7 => '炼体淬炼肉身：每破一重，气血皆有提升。';

  @override
  String get lcTip8 => '设好日程，你的修士便会自行战斗、炼体与休息。';

  @override
  String get lcEnterGlyph => '入定';

  @override
  String get lcEnter => '点击进入';

  @override
  String get lcEnterLabel => '点击进入游戏';

  @override
  String lcVersion(String version) {
    return 'v$version';
  }

  @override
  String get lfBack => '返回';

  @override
  String get lfAdviceCeiling => '时机极佳 · 你已立于本版本之巅';

  @override
  String get lfBackWorkers => '返回杂役';

  @override
  String lfMinutes(String n) {
    return '$n 分钟';
  }

  @override
  String lfHoursMinutes(String h, String m) {
    return '$h小时$m分';
  }

  @override
  String lfHours(String n) {
    return '$n 小时';
  }

  @override
  String lfLv(String n) {
    return '$n级';
  }

  @override
  String get lfWorkersTitle => '杂役';

  @override
  String lfBusyCount(String busy, String total) {
    return '$busy / $total';
  }

  @override
  String get lfBusy => '忙碌';

  @override
  String get lfOffline => '离线';

  @override
  String get lfCap => '上限';

  @override
  String get lfLifeSkills => '生活技能';

  @override
  String get lfWorkersFooter => '无论你在做什么，杂役都会持续劳作。点击技能可选择采集点或配方。';

  @override
  String get lfImmortalCave => '仙府';

  @override
  String lfReachRealm(String realm) {
    return '达到$realm';
  }

  @override
  String lfWorkerLockedLabel(String n, String realm) {
    return '杂役 $n：未解锁，$realm解锁';
  }

  @override
  String lfWorkerLockedCaveLabel(String n, String realm) {
    return '杂役 $n：未解锁，$realm解锁，或通过仙府提前解锁';
  }

  @override
  String lfWorkerN(String n) {
    return '杂役 $n';
  }

  @override
  String get lfWorker2Desc => '多一双手，负责采集点或配方';

  @override
  String get lfWorker3Desc => '再添一双手，负责采集点或配方';

  @override
  String get lfWorker4Desc => '仙府可在任意境界增加一名杂役';

  @override
  String get lfOrImmortalCave => '或仙府 ›';

  @override
  String get lfWorkerIdleDesc => '空闲 · 选择采集点或配方';

  @override
  String get lfWorkerIdleOut => '点击为此杂役安排活计';

  @override
  String lfQueueOf(String n, String max) {
    return '队列 $n/$max';
  }

  @override
  String get lfRareYield => '稀有产出';

  @override
  String get lfMainYield => '主要产出';

  @override
  String lfPerHourOut(String n, String item, String xp) {
    return '≈$n $item/时 · $xp 经验/时';
  }

  @override
  String lfFurnaceTime(String mult) {
    return '丹炉 $mult';
  }

  @override
  String lfNextJob(String name) {
    return '下一项 $name';
  }

  @override
  String lfPillsOut(String n, String xp, String pct) {
    return '≈$n 丹药/时 · $xp 经验/时 · 成功率 $pct%';
  }

  @override
  String lfCraftsOut(String n, String xp) {
    return '≈$n/时 · $xp 经验/时';
  }

  @override
  String lfWorkerBusyLabel(String n, String job, String out) {
    return '杂役 $n：$job，$out。点击重新分配';
  }

  @override
  String lfWorkerIdleLabel(String n) {
    return '杂役 $n：空闲。点击分配活计';
  }

  @override
  String get lfFarming => '种植';

  @override
  String lfFieldsReady(String n) {
    return '灵田 · $n 块可收';
  }

  @override
  String get lfIdle => '空闲';

  @override
  String lfOpensLater(String name) {
    return '$name将于 v1.0 开放';
  }

  @override
  String lfSkillRowLabel(String name, String level, String status) {
    return '$name，等级 $level，$status';
  }

  @override
  String get lfMiningTitle => '采矿';

  @override
  String lfXpOf(String into, String next) {
    return '$into / $next 经验';
  }

  @override
  String lfXpPerSwing(String xp) {
    return '+$xp / 镐';
  }

  @override
  String get lfMastery => '熟练度';

  @override
  String lfPerksAt(String a, String b, String c, String d) {
    return '特性解锁：$a · $b · $c · $d';
  }

  @override
  String get lfFocus => '专注';

  @override
  String get lfFocusMainLabel => '专注切换为主要产出';

  @override
  String get lfFocusRareLabel => '专注切换为稀有产出';

  @override
  String get lfFocusNeedsJob => '请先分配杂役';

  @override
  String get lfMiningNow => '采矿中…';

  @override
  String get lfMine => '采矿';

  @override
  String lfMiningBigLabel(String node, String n) {
    return '杂役 $n 正在开采$node。点击停止';
  }

  @override
  String lfMineBigLabel(String node) {
    return '开始开采$node';
  }

  @override
  String get lfQueue => '队列';

  @override
  String lfQueueLabel(String n, String max) {
    return '任务队列，$n/$max';
  }

  @override
  String get lfQueueEmpty => '队列为空';

  @override
  String lfQueueList(String n, String max, String jobs) {
    return '队列 $n/$max：$jobs';
  }

  @override
  String lfStonesN(String n) {
    return '$n 灵石';
  }

  @override
  String lfActiveNodeLabel(String node, String n) {
    return '当前矿点：$node，杂役 $n';
  }

  @override
  String lfActiveNodeIdleLabel(String node) {
    return '最佳矿点：$node，无杂役';
  }

  @override
  String lfNodeLevel(String n) {
    return '$n级矿点';
  }

  @override
  String lfSwingLine(String base, String now, String tool) {
    return '使用$tool，挥镐 $base → <b>$now</b>';
  }

  @override
  String lfOrePerHour(String n, String ore) {
    return '≈$n $ore / 时';
  }

  @override
  String lfRareChance(String item, String pct) {
    return '$item $pct';
  }

  @override
  String lfXpPerHour(String n) {
    return '$n 经验 / 时';
  }

  @override
  String get lfRareSwitchLabel => '稀有产出：稀有掉落 ×2，矿石 −40%';

  @override
  String get lfRareYieldCap => '稀有产出';

  @override
  String get lfMainYieldCap => '主要产出';

  @override
  String lfFocusRule(String mult, String cut) {
    return '稀有 ×$mult · 矿石 −$cut%';
  }

  @override
  String lfNextTool(String n) {
    return '下一件：锻造 $n';
  }

  @override
  String get lfMiningNowChip => '采矿中';

  @override
  String get lfQueuedChip => '已排队';

  @override
  String lfQueuedN(String n) {
    return '已排队 ×$n';
  }

  @override
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  ) {
    return '$lv级 · $secs · $xp 经验 · 稀有：$rare $pct';
  }

  @override
  String lfNodeMetaLocked(String ore, String secs, String xp) {
    return '$ore · $secs · $xp 经验';
  }

  @override
  String lfPerHourShort(String n) {
    return '≈$n / 时';
  }

  @override
  String lfMiningLevel(String n) {
    return '采矿 $n';
  }

  @override
  String lfNodeLabel(
    String node,
    String lv,
    String secs,
    String n,
    String ore,
  ) {
    return '$node，$lv级，$secs，每小时约 $n $ore';
  }

  @override
  String lfNodeLockedLabel(String node, String lv) {
    return '$node，未解锁，需要采矿 $lv';
  }

  @override
  String lfQueuedToast(String node) {
    return '$node ×200 已排队';
  }

  @override
  String lfQueueFull(String max) {
    return '队列已满（$max）';
  }

  @override
  String lfPerkDouble(String pct) {
    return '双倍矿石 $pct%';
  }

  @override
  String lfPerkBonus(String pct) {
    return '额外灵石 $pct%';
  }

  @override
  String lfPerkFast(String pct) {
    return '挥镐时间 −$pct%';
  }

  @override
  String lfPerkReached(String lv, String perk) {
    return '$lv · $perk';
  }

  @override
  String get lfMealChip => '膳食';

  @override
  String get lfWoodcuttingTitle => '伐木';

  @override
  String get lfFishingTitle => '垂钓';

  @override
  String get lfCookingTitle => '烹饪';

  @override
  String lfXpPerChop(String xp) {
    return '+$xp / 斧';
  }

  @override
  String lfXpPerCast(String xp) {
    return '+$xp / 竿';
  }

  @override
  String lfXpPerDish(String xp) {
    return '+$xp / 道';
  }

  @override
  String get lfChop => '伐木';

  @override
  String get lfChopping => '伐木中…';

  @override
  String get lfFish => '垂钓';

  @override
  String get lfFishingNow => '垂钓中…';

  @override
  String lfGatherOnLabel(String node, String n) {
    return '$node，杂役 $n 劳作中。点击停止';
  }

  @override
  String lfGatherStartLabel(String node) {
    return '开始：$node';
  }

  @override
  String lfTreeLevel(String n) {
    return '$n级灵木';
  }

  @override
  String lfSpotLevel(String n) {
    return '$n级钓点';
  }

  @override
  String lfChopLine(String base, String now, String tool) {
    return '使用$tool，伐木 $base → <b>$now</b>';
  }

  @override
  String lfCastLine(String base, String now, String tool) {
    return '使用$tool，抛竿 $base → <b>$now</b>';
  }

  @override
  String get lfRareSwitchLabelAny => '稀有产出：稀有掉落 ×2，主要产出 −40%';

  @override
  String lfFocusRuleWood(String mult, String cut) {
    return '稀有 ×$mult · 木材 −$cut%';
  }

  @override
  String lfFocusRuleFish(String mult, String cut) {
    return '稀有 ×$mult · 灵鱼 −$cut%';
  }

  @override
  String get lfChoppingNowChip => '伐木中';

  @override
  String get lfFishingNowChip => '垂钓中';

  @override
  String lfWoodcuttingLevel(String n) {
    return '伐木 $n';
  }

  @override
  String lfFishingLevel(String n) {
    return '垂钓 $n';
  }

  @override
  String lfCookingLevel(String n) {
    return '烹饪 $n';
  }

  @override
  String lfNodeLockedSkillLabel(String node, String skill, String lv) {
    return '$node，未解锁，需要$skill $lv';
  }

  @override
  String lfPerkDoubleLogs(String pct) {
    return '双倍木材 $pct%';
  }

  @override
  String lfPerkSeasoned(String pct) {
    return '陈年灵木燃料 +$pct%';
  }

  @override
  String lfPerkFastAction(String pct) {
    return '动作时间 −$pct%';
  }

  @override
  String lfPerkPearls(String pct) {
    return '灵珠 +$pct%';
  }

  @override
  String lfPerkDoubleCatch(String pct) {
    return '双倍渔获 $pct%';
  }

  @override
  String lfPerkCookTwo(String pct) {
    return '一锅两份 · $pct%';
  }

  @override
  String lfPerkMealTime(String pct) {
    return '膳食时长 +$pct%';
  }

  @override
  String lfPerkCookFast(String pct) {
    return '烹饪时间 −$pct%';
  }

  @override
  String get lfAxe => '斧头';

  @override
  String get lfRod => '鱼竿';

  @override
  String lfToolTraitChop(String pct) {
    return '伐木时间 −$pct%';
  }

  @override
  String lfToolTraitCast(String pct) {
    return '抛竿时间 −$pct%';
  }

  @override
  String lfBurnShort(String pct) {
    return '烧焦 $pct';
  }

  @override
  String lfSkillOpensAt(String name, String when) {
    return '$name · $when';
  }

  @override
  String get lfMeals => '膳食';

  @override
  String get lfPetFood => '灵宠食';

  @override
  String get lfNoMeal => '无膳食';

  @override
  String get lfNoMealLabel => '当前未享用膳食';

  @override
  String lfMealNowLabel(String name, String left) {
    return '当前膳食：$name，剩余 $left';
  }

  @override
  String get lfEat => '食用';

  @override
  String lfEatLabel(String name) {
    return '食用$name';
  }

  @override
  String get lfNoMealToEat => '背包中没有膳食 · 先做一份';

  @override
  String get lfCook => '烹饪';

  @override
  String get lfCookingNow => '烹饪中…';

  @override
  String lfCookOnLabel(String name, String n) {
    return '杂役 $n 正在烹饪$name。点击停止';
  }

  @override
  String lfCookStartLabel(String name) {
    return '烹饪$name，直至食材用尽';
  }

  @override
  String lfCookMissing(String n, String item) {
    return '缺少 $n $item';
  }

  @override
  String lfPetXp(String n) {
    return '+$n 灵宠经验';
  }

  @override
  String lfRecipeLevel(String n) {
    return '$n级食谱';
  }

  @override
  String lfCookLine(String base, String now, String burn) {
    return '烹饪 $base → <b>$now</b> · 烧焦 $burn';
  }

  @override
  String lfCookMeta(String lv, String secs, String gives) {
    return '$lv级 · $secs · $gives';
  }

  @override
  String get lfOpensLaterShort => '稍后开放';

  @override
  String lfOwnedN(String n) {
    return '×$n';
  }

  @override
  String get lfCookingNowChip => '烹饪中';

  @override
  String lfCookRowLabel(String name, String lv, String gives, String n) {
    return '$name，$lv级，$gives，拥有 $n 份';
  }

  @override
  String lfCookRowLockedLabel(String name, String lv) {
    return '$name，未解锁，需要烹饪 $lv';
  }

  @override
  String get lfAlchemyTitle => '炼丹';

  @override
  String lfFurnaceLabel(
    String name,
    String success,
    String shift,
    String time,
  ) {
    return '$name：成功率 +$success%，品质 +$shift%，耗时 $time';
  }

  @override
  String lfFurnaceUpgradeLabel(String name, String stones) {
    return '花费 $stones 灵石升级为$name';
  }

  @override
  String get lfFurnaceIdle => '丹炉空闲';

  @override
  String lfBrewingLabel(String name, String done, String target, String left) {
    return '正在炼制：$name，$done/$target，剩余 $left';
  }

  @override
  String get lfFuel => '燃料';

  @override
  String lfFuelBonus(String success, String shift) {
    return '+$success% / +$shift%';
  }

  @override
  String lfFuelLabel(String state, String wood, String n) {
    return '自动添柴$state：每炉 $wood ×$n';
  }

  @override
  String get lfOn => '开';

  @override
  String get lfOff => '关';

  @override
  String get lfNoFuel => '背包中没有柴薪';

  @override
  String lfFuelLine(String wood, String n, String left) {
    return '每炉 $wood ×$n · 剩余 $left';
  }

  @override
  String lfRecipeLabel(String name, String n) {
    return '$name，拥有 $n';
  }

  @override
  String lfRecipeLockedLabel(String name, String level) {
    return '$name，需要炼丹 $level';
  }

  @override
  String get lfBrewingTag => '炼制中';

  @override
  String lfSelectedRecipeLabel(String name) {
    return '已选丹方：$name';
  }

  @override
  String lfGateTag(String from, String to) {
    return '关口 · $from 9 → $to';
  }

  @override
  String lfXpPlus(String n) {
    return '+$n 经验';
  }

  @override
  String get lfSuccess => '成功率';

  @override
  String lfSrcBase(String n) {
    return '基础 $n';
  }

  @override
  String lfSrcLevel(String n) {
    return '等级 $n';
  }

  @override
  String lfSrcFurnace(String n) {
    return '丹炉 +$n';
  }

  @override
  String lfSrcFuel(String n) {
    return '燃料 +$n';
  }

  @override
  String get lfQuality => '品质';

  @override
  String lfQualityLabel(String low, String mid, String high, String perfect) {
    return '品质概率：下品 $low%，中品 $mid%，上品 $high%，极品 $perfect%';
  }

  @override
  String lfLow(String n) {
    return '下品 $n';
  }

  @override
  String lfMid(String n) {
    return '中品 $n';
  }

  @override
  String lfHigh(String n) {
    return '上品 $n';
  }

  @override
  String lfPerfect(String n) {
    return '极品 $n';
  }

  @override
  String get lfKindGate => '破关丹';

  @override
  String get lfKindChance => '突破丹';

  @override
  String get lfKindBuff => '灵气丹';

  @override
  String get lfKindCombat => '战斗丹';

  @override
  String get lfKindRestore => '恢复丹';

  @override
  String get lfKindBody => '炼体丹';

  @override
  String lfSourceBoss(String boss, String map, String region) {
    return '<b>$boss</b>，$map 地域$region';
  }

  @override
  String lfSourceMap(String map, String region) {
    return '$map 地域$region';
  }

  @override
  String lfSourceNode(String node, String level) {
    return '$node · 采矿 $level';
  }

  @override
  String lfSourceRecipe(String level) {
    return '炼丹 $level';
  }

  @override
  String lfNeedLine(String n, String item, String where) {
    return '需要 <r>$n $item</r> · $where';
  }

  @override
  String lfMissingLabel(String n, String item, String where) {
    return '需要 $n $item：$where。点击前往';
  }

  @override
  String lfQueueStripLabel(String n, String max) {
    return '队列，$n/$max 项任务';
  }

  @override
  String lfQueueOfMax(String n, String max) {
    return '队列 $n/$max';
  }

  @override
  String lfEndsIn(String time) {
    return '$time后结束';
  }

  @override
  String get lfFewer => '减少';

  @override
  String get lfMore => '增加';

  @override
  String lfBatchOf(String n, String max) {
    return '批量 $n/$max';
  }

  @override
  String lfBatchMax(String furnace, String n) {
    return '$furnace：每炉 $n 份';
  }

  @override
  String get lfBrew => '炼制';

  @override
  String lfBrewLabel(String name) {
    return '炼制$name';
  }

  @override
  String lfBrewLockedLabel(String level) {
    return '炼制：需要炼丹 $level';
  }

  @override
  String lfBrewMissingLabel(String n) {
    return '炼制：无法进行，缺少 $n 种材料';
  }

  @override
  String lfNeedsAlchemy(String level) {
    return '需要炼丹 $level';
  }

  @override
  String get lfMissingOne => '缺少 1 种材料';

  @override
  String lfMissingMany(String n) {
    return '缺少 $n 种材料';
  }

  @override
  String get lfRepeat => '重复';

  @override
  String get lfRepeatLabel => '重复炼制，直至材料用尽';

  @override
  String get lfAllBusy => '杂役全部忙碌';

  @override
  String lfAlreadyBrewing(String name) {
    return '已在炼制$name';
  }

  @override
  String lfQueuedToastShort(String name) {
    return '$name已排队';
  }

  @override
  String get lfForgeTitle => '锻造';

  @override
  String lfForgingLv(String n) {
    return '锻造 $n';
  }

  @override
  String get lfTabCraft => '打造';

  @override
  String get lfTabEnhance => '强化';

  @override
  String get lfTabReforge => '重铸';

  @override
  String get lfTabSalvage => '分解';

  @override
  String lfGearPickLabel(String name, String enh) {
    return '$name +$enh';
  }

  @override
  String lfXpAStrike(String xp) {
    return '每锤 +$xp 经验';
  }

  @override
  String get lfNothingEquipped => '装备一件装备后即可强化。';

  @override
  String get lfDamage => '伤害';

  @override
  String lfEnhanceFromTo(String from, String to) {
    return '从 +$from 强化至 +$to';
  }

  @override
  String lfPipsLabel(String lvl, String next, String cap) {
    return '强化 +$lvl/15，下一级 +$next，上限 +$cap';
  }

  @override
  String lfCapAtPrev(String n, String realm) {
    return '$realm上限 +$n';
  }

  @override
  String lfCapAt(String n, String realm) {
    return '$realm上限 +$n';
  }

  @override
  String lfSelectedLabel(String name) {
    return '已选：$name';
  }

  @override
  String lfRarityTier(String rarity, String tier) {
    return '$rarity · T$tier';
  }

  @override
  String lfEnhanceInfo(String pct, String share) {
    return '每 +1 使剑的伤害倍率加成提高 $pct%。强化失败不掉级：精炼石照常消耗，灵石返还一半。转移可将强化等级移至新装备，花费为原成本的 $share%。';
  }

  @override
  String get lfEnhanceInfoLabel => '强化说明';

  @override
  String lfPerMiss(String pct) {
    return '每次失败 +$pct%';
  }

  @override
  String lfFailKeeps(String n) {
    return '失败保留 +$n · 返还半数灵石';
  }

  @override
  String get lfEquippedEnhance => '已装备 · 点击强化';

  @override
  String get lfNext => '下一级';

  @override
  String lfMilestoneCap(String n, String value) {
    return '+$n $value · 上限';
  }

  @override
  String lfMilestoneGlow(String n, String value) {
    return '+$n $value · 光效';
  }

  @override
  String lfEnhanceRule(String pct, String n) {
    return '每 +1 使伤害倍率提高 <b>$pct%</b>。失败保留 +$n，消耗精炼石并返还半数灵石。';
  }

  @override
  String lfToPlus(String n) {
    return '至 +$n';
  }

  @override
  String lfToPlusLabel(String n) {
    return '连续锻打直至 +$n 或精炼石耗尽';
  }

  @override
  String get lfStrike => '锻打';

  @override
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  ) {
    return '锻打：花费 $stones 灵石和 $ref 精炼石将$name强化至 +$to，成功率 $pct%';
  }

  @override
  String get lfTransfer => '转移';

  @override
  String lfTransferLabel(String n, String pct) {
    return '将此 +$n 转移至另一件装备，花费为其成本的 $pct%';
  }

  @override
  String get lfStrikeShort => '灵石不足';

  @override
  String lfStrikeOk(String name) {
    return '成功！$name';
  }

  @override
  String lfStrikeFail(String n) {
    return '锻打失败 · +$n';
  }

  @override
  String lfStrikesMade(String n, String lvl) {
    return '锻打 $n 次 · 现为 +$lvl';
  }

  @override
  String get lfTransferTitle => '强化转移';

  @override
  String lfTransferBody(String n, String pct) {
    return '将此 +$n 转移至同部位的另一件装备，花费为其成本的 $pct%。原装备降为 +0。';
  }

  @override
  String lfTransferNone(String slot) {
    return '背包中没有低于此等级的其他$slot。';
  }

  @override
  String lfTransferTo(String name, String stones) {
    return '花费 $stones 灵石转移至$name';
  }

  @override
  String lfTransferDone(String name, String n) {
    return '$name现为 +$n';
  }

  @override
  String get lfCatSwords => '剑';

  @override
  String get lfCatArmor => '护甲';

  @override
  String get lfCatAccessories => '饰品';

  @override
  String get lfCatTools => '工具';

  @override
  String get lfPickaxe => '矿镐';

  @override
  String lfToolTrait(String pct) {
    return '挥镐时间 −$pct%';
  }

  @override
  String get lfArmorTrait => '随机生成主属性与词条';

  @override
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  ) {
    return '已选图纸：$name，$tier阶$type，锻造耗时 $time，获得 $xp 锻造经验';
  }

  @override
  String lfTierType(String tier, String type) {
    return 'T$tier · $type';
  }

  @override
  String lfCraftLockedLabel(String name, String tier, String level) {
    return '$name，$tier阶，锻造 $level 解锁';
  }

  @override
  String lfCraftRecipeLabel(String name, String tier) {
    return '$name，$tier阶';
  }

  @override
  String get lfOwned => '已拥有';

  @override
  String lfCraftCardLabel(String name) {
    return '图纸：$name';
  }

  @override
  String lfTierForging(String tier, String level) {
    return 'T$tier · 锻造 $level';
  }

  @override
  String get lfNeeds => '所需';

  @override
  String lfNeedsLabel(String list) {
    return '材料，所需 / 拥有：$list';
  }

  @override
  String get lfRarityOdds => '品阶概率';

  @override
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h) {
    return '锻造 $lvl 级的品阶概率：凡品 $m%，灵品 $s%，地品 $e%，天品 $h%';
  }

  @override
  String get lfForgeIdle => '暂无打造进行';

  @override
  String lfTierLocked(String tier, String level) {
    return 'T$tier · 锻造 $level';
  }

  @override
  String get lfCraftRule => '伤害倍率在品阶范围内随机；锻造等级越高，概率越好。仙品无法打造。';

  @override
  String lfCraftQueueLabel(String n, String max) {
    return '打造队列：$n/$max 栏位占用。将此打造加入队列';
  }

  @override
  String get lfForge => '锻造';

  @override
  String lfForgeLabel(String name, String stones) {
    return '花费 $stones 灵石锻造一件$name';
  }

  @override
  String get lfForgeRepeatLabel => '重复：持续锻造此图纸，直至材料用尽';

  @override
  String lfForgeMissing(String n, String item) {
    return '缺少 $n $item';
  }

  @override
  String get lfSpiritStones => '灵石';

  @override
  String lfForgingStarted(String name) {
    return '正在锻造$name…';
  }

  @override
  String get lfNoAffixes => '没有可重铸的词条';

  @override
  String lfRerollHeadLabel(String stat, String value, String range) {
    return '重洗$stat：当前 $value，范围 $range';
  }

  @override
  String get lfNewAffix => '新词条';

  @override
  String get lfRerollValue => '重洗数值';

  @override
  String get lfRerollType => '重洗类型';

  @override
  String get lfReforgeInfo =>
      '选择一条词条。重洗数值保留其类型，并在该阶范围内重新随机数值；重洗类型从该部位的词条池中抽取新词条。品阶、套装、主属性、强化等级和属性数量都不会改变。';

  @override
  String get lfReforgeInfoLabel => '重铸说明';

  @override
  String lfReforgeCardLabel(String name, String n) {
    return '已选：$name，$n 条词条';
  }

  @override
  String lfStatsN(String n) {
    return '$n 条属性';
  }

  @override
  String lfEnhAffixes(String enh, String n) {
    return '+$enh · $n 条词条';
  }

  @override
  String get lfEquippedReforge => '已装备 · 点击重铸';

  @override
  String lfReforge2At(String realm) {
    return '重铸 II · $realm 1';
  }

  @override
  String get lfLastRolls => '最近结果';

  @override
  String get lfNoRolls => '尚无记录';

  @override
  String lfRollNow(String value) {
    return '$value · 当前';
  }

  @override
  String get lfReforgeRule => '不会改变品阶、套装、主属性或词条数量。重洗类型会抽取新词条。';

  @override
  String get lfHistory => '记录';

  @override
  String get lfHistoryLabel => '此装备的重铸记录';

  @override
  String lfHistoryToast(String rolls) {
    return '最近结果：$rolls';
  }

  @override
  String get lfReforge => '重铸';

  @override
  String lfReforgeLabel(String stat, String dao, String stones) {
    return '重铸：花费 $dao 道纹石和 $stones 灵石重洗$stat';
  }

  @override
  String get lfLock => '锁定';

  @override
  String lfLockLabel(String realm) {
    return '锁定词条：属于重铸 II，需达到$realm 1';
  }

  @override
  String lfAffixLabel(String stat, String value, String range) {
    return '$stat，$value，范围 $range';
  }

  @override
  String lfReforged(String stat, String value) {
    return '$stat → $value';
  }

  @override
  String lfHeapLabel(String n, String stones, String ref) {
    return '已选 $n 件：返还 $stones 灵石和 $ref 精炼石';
  }

  @override
  String get lfPickToSalvage => '点击装备以选择';

  @override
  String get lfBagPick => '背包 · 装备 · 点击选择';

  @override
  String lfBagSlots(String n, String used, String cap) {
    return '$n 件 · $used / $cap 格';
  }

  @override
  String lfReturnsLabel(String n) {
    return '所选 $n 件的返还';
  }

  @override
  String get lfYouGetBack => '可返还';

  @override
  String lfItemsN(String n) {
    return '$n 件';
  }

  @override
  String get lfSalvageInfo =>
      '分解按品阶和阶数返还灵石；地品额外返还 1 块同阶矿石；强化过的装备返还一半精炼石；天品有 10% 概率得道纹石，仙品必得 1 块。已锁定和已装备的无法选择。';

  @override
  String get lfSalvageInfoLabel => '分解返还说明';

  @override
  String lfTierOre(String n) {
    return 'T$n 矿石';
  }

  @override
  String get lfConfirmEarth => '地品+确认';

  @override
  String lfConfirmEarthLabel(String state) {
    return '分解地品及以上前确认：$state';
  }

  @override
  String get lfAutoSalvage => '自动分解';

  @override
  String lfAutoSalvageLabel(String state) {
    return '自动分解：$state';
  }

  @override
  String lfAutoSalvageCount(String n, String max) {
    return '自动分解 $n/$max';
  }

  @override
  String lfAutoSalvageLockedLabel(String max, String n) {
    return '自动分解，未解锁：手动分解 $max 件可获得「囤积之悔」（$n/$max）';
  }

  @override
  String get lfPerItem => '每件';

  @override
  String lfSalvageRule(String pct) {
    return '强化过的装备返还一半精炼石。天品：$pct% 道纹石，仙品：1 块。';
  }

  @override
  String get lfSelectAll => '全选';

  @override
  String get lfSelectAllLabel => '选择所有未锁定的灵品及以下装备';

  @override
  String lfSalvageN(String n) {
    return '分解 ×$n';
  }

  @override
  String lfSalvageLabel(String n, String stones, String ref) {
    return '分解所选 $n 件，获得 $stones 灵石和 $ref 精炼石';
  }

  @override
  String get lfFilters => '筛选';

  @override
  String get lfFiltersLabel => '筛选：全选时包含的品阶';

  @override
  String lfSalvageLockedLabel(String name) {
    return '$name，已锁定：不会被分解';
  }

  @override
  String lfSalvagePickLabel(String name, String rarity, String tier) {
    return '$name，$rarity，$tier阶';
  }

  @override
  String get lfConfirmEarthToast => '地品装备 · 再点一次';

  @override
  String lfSalvaged(String n) {
    return '已分解 $n 件';
  }

  @override
  String get lfRebirthTitle => '轮回';

  @override
  String get lfMortalBody => '凡体';

  @override
  String lfReincarnateQ(String realm, String body) {
    return '转世？· $realm · $body';
  }

  @override
  String lfLifeLabel(String n, String days) {
    return '第 $n 世，$days 天';
  }

  @override
  String lfLifeN(String n) {
    return '第 $n 世';
  }

  @override
  String lfDaysShort(String n) {
    return '$n 天';
  }

  @override
  String lfDays(String n) {
    return '$n 天';
  }

  @override
  String lfAdviceGreat(String time) {
    return '时机极佳 · 再升一层需 $time';
  }

  @override
  String lfAdviceGood(String time) {
    return '时机尚可 · 再升一层需 $time';
  }

  @override
  String lfAdviceEarly(String pct) {
    return '为时尚早 · 灵气速率仅多 +$pct%';
  }

  @override
  String get lfYouWillGain => '你将获得';

  @override
  String get lfQiRateX => '灵气速率 ×';

  @override
  String get lfBodyX => '炼体 ×';

  @override
  String get lfKarma => '因果';

  @override
  String lfKarmaBalance(String n) {
    return '余额 → $n';
  }

  @override
  String lfProjectionLabel(String realm, String next, String now) {
    return '约 $next 可重回$realm；此世用时 $now';
  }

  @override
  String get lfThisLife => '此世';

  @override
  String get lfNextLife => '来世';

  @override
  String lfBackIn(String realm, String time) {
    return '约 $time 重回<g>$realm</g>';
  }

  @override
  String lfBackInTease(String realm, String time, String next, String gain) {
    return '约 $time 重回<g>$realm</g> · <l>$next</l>可得 +$gain×';
  }

  @override
  String get lfSoulKeeps => '魂魄留存';

  @override
  String get lfKeep1 => '装备、剑、物品';

  @override
  String get lfKeep2 => '功法、灵宠、灵田';

  @override
  String get lfKeep3 => '生活技能、熟练度';

  @override
  String get lfKeep4 => '仙玉、成就、称号';

  @override
  String get lfKeep5 => '日程、撤退点';

  @override
  String lfKeepStones(String pct) {
    return '<g>$pct%</g> 灵石';
  }

  @override
  String get lfLeftBehind => '随身而去';

  @override
  String get lfLose1 => '境界、层数、两种灵池';

  @override
  String get lfLose2 => '炼体阶段、重数';

  @override
  String lfLoseStones(String pct) {
    return '$pct% 灵石';
  }

  @override
  String get lfLose4 => '地图、修炼地、秘境';

  @override
  String get lfLose5 => '增益、试炼塔层数';

  @override
  String get lfInjuriesCleared => '伤势清除';

  @override
  String get lfNotYet => '暂不';

  @override
  String get lfClaim => '领取 ›';

  @override
  String get lfHoldFooter => '长按 2 秒 · 填充显示进度 · 新一世开局灵池满盈';

  @override
  String get lfHoldLabel => '长按 2 秒以转世，开启下一世';

  @override
  String get lfHoldToReincarnate => '长按转世';

  @override
  String lfBeginNextLife(String n) {
    return '开启下一世 · 第 $n 世';
  }

  @override
  String lfLifeBegins(String n) {
    return '第 $n 世，开始。';
  }

  @override
  String lfLifeBeginsToast(String n) {
    return '第 $n 世开始';
  }

  @override
  String get lfSkip => '点击跳过';

  @override
  String lfQuestWarning(String n) {
    return '$n 个任务奖励未领取';
  }

  @override
  String get lfRoutineTitle => '日程';

  @override
  String get lfRoutineName => '日程名称';

  @override
  String lfRenameLabel(String name) {
    return '日程名称：$name，点击重命名';
  }

  @override
  String get lfSteps => '步骤';

  @override
  String lfOfUnlocked(String n) {
    return '已解锁 $n';
  }

  @override
  String get lfStartFromPreset => '从预设开始';

  @override
  String lfStepN(String n) {
    return '步骤 $n';
  }

  @override
  String get lfStep4Label => '步骤 4 未解锁：通过因果天赋「自律日程」解锁';

  @override
  String get lfKarmaPerk => '因果天赋';

  @override
  String get lfDisciplinedRoutine => '自律日程';

  @override
  String lfLoopLabel(String state) {
    return '从步骤 1 重复：$state';
  }

  @override
  String get lfRepeatFrom1 => '从步骤 1 重复';

  @override
  String get lfLoopOn => '循环 · 开';

  @override
  String get lfLoopOff => '循环 · 关';

  @override
  String get lfUpkeepPerLoop => '每轮消耗';

  @override
  String get lfFree => '免费';

  @override
  String lfStonesPerHour(String n) {
    return '$n 灵石 / 时';
  }

  @override
  String get lfReadsAs => '释义';

  @override
  String get lfSafety1 => '日程绝不会自动突破，也绝不会引发天劫。';

  @override
  String lfSafety2(String pct) {
    return '突破后，战斗会等气血恢复到续战点（$pct%）再开始。';
  }

  @override
  String get lfNoLoopYet => '尚未完成一轮';

  @override
  String lfLastLoop(String time) {
    return '上一轮 · $time';
  }

  @override
  String lfMaxQiPlus(String n) {
    return '+$n 灵气上限';
  }

  @override
  String lfMaxHpPlus(String n) {
    return '+$n 气血上限';
  }

  @override
  String lfKillsN(String n) {
    return '击杀 $n';
  }

  @override
  String get lfPause => '暂停';

  @override
  String get lfStartRoutine => '启动日程';

  @override
  String lfRoutinesLocked(String realm) {
    return '日程于$realm开放';
  }

  @override
  String lfRunningLoop(String n) {
    return '运行中 · 第 $n 轮';
  }

  @override
  String get lfNotSaved => '未启动';

  @override
  String get lfPaused => '已暂停';

  @override
  String get lfPresetGrind => '历练成长';

  @override
  String get lfPresetBody => '专修炼体';

  @override
  String get lfPresetPure => '一心修炼';

  @override
  String lfPresetLabel(String name) {
    return '从预设「$name」开始';
  }

  @override
  String get lfActBattle => '战斗';

  @override
  String get lfActTrain => '炼体';

  @override
  String get lfActMeditate => '打坐';

  @override
  String lfStepActLabel(String n, String act) {
    return '步骤 $n：$act。点击更换活动';
  }

  @override
  String get lfFor => '持续';

  @override
  String get lfUntil => '直到';

  @override
  String lfReorderLabel(String n) {
    return '调整步骤 $n 的顺序（长按删除）';
  }

  @override
  String get lfOneStepMin => '至少保留一个步骤';

  @override
  String get lfAddStep => '添加步骤';

  @override
  String lfLocationLabel(String place) {
    return '地点：$place。点击更换';
  }

  @override
  String lfHpBelow(String pct) {
    return '气血低于 $pct%';
  }

  @override
  String get lfHpFull => '气血已满';

  @override
  String get lfQiFull => '灵气已满';

  @override
  String get lfOneHour => '1 小时';

  @override
  String get lfRetreatPoint => '= 撤退点';

  @override
  String get lfResumePoint => '= 续战点';

  @override
  String get lfOrQiMax => '或：直到灵气 = 上限';

  @override
  String lfUntilLabel(String cond) {
    return '直到：$cond。点击更换';
  }

  @override
  String lfReadsHpBelow(String pct) {
    return '直到气血 < $pct%';
  }

  @override
  String get lfReadsHpFull => '直到气血满';

  @override
  String get lfReadsQiFull => '直到灵气满';

  @override
  String lfReadsFor(String time) {
    return '持续 $time';
  }

  @override
  String lfReadsFight(String place, String until) {
    return '在<b>$place</b>战斗，$until';
  }

  @override
  String lfReadsTrain(String place, String until) {
    return '在<b>$place</b>炼体，$until';
  }

  @override
  String lfReadsMeditate(String place, String until) {
    return '在<b>$place</b>打坐，$until';
  }

  @override
  String get lfReadsThen => '，然后';

  @override
  String get lfReadsRepeat => '循环往复。';

  @override
  String get lfWelcomeBack => '出关归来';

  @override
  String lfAwayFor(String time) {
    return '你离开了 <g>$time</g>';
  }

  @override
  String lfAwayRoutine(String time, String routine) {
    return '你离开了 <g>$time</g> · 日程：<j>$routine</j>';
  }

  @override
  String get lfHowTimeBurned => '光阴所耗';

  @override
  String get lfMaxQiGrew => '灵气上限提升';

  @override
  String get lfMaxHpGrew => '气血上限提升';

  @override
  String lfSpoilsKills(String n, String map) {
    return '战利品 · $map<b>击杀 $n</b>';
  }

  @override
  String get lfSpoils => '战利品';

  @override
  String get lfNoSpoils => '此次一无所获。';

  @override
  String get lfQiPoolFull => '你的灵池已满';

  @override
  String get lfQiPool => '你的灵池';

  @override
  String get lfInternalInjury => '内伤';

  @override
  String get lfQiDeviation => '走火入魔';

  @override
  String lfInjuriesHealed(String n, String type, String ago) {
    return '<j>$n 处伤势已愈</j>（$type，$ago前结束）';
  }

  @override
  String lfCapReached(String cap, String away) {
    return '已达 <b>$cap</b> 离线上限 · 离开 $away';
  }

  @override
  String lfCapWithin(String cap, String unused) {
    return '未超 <b>$cap</b> 离线上限 · 剩余 $unused · 无消耗';
  }

  @override
  String get lfCollect => '收取';

  @override
  String get lfCollect2 => '收取 ×2';

  @override
  String get lfCollect2Label => '观看广告，收取双倍战利品';

  @override
  String get lfAd => '广告';

  @override
  String get lfAdCapped => '今日 ×2 次数已用完';

  @override
  String get lfAdLocked => '暂时无法使用 ×2';

  @override
  String get lfOfflineFooter => '战利品存入背包 · 离线期间绝不自动购买等级';

  @override
  String lfRetreatedLine(String n, String pct) {
    return '气血 $pct% 时撤退 ×$n · 炼体后续战';
  }

  @override
  String get shTitle => '商店';

  @override
  String get shTabFeatured => '精选';

  @override
  String get shTabJade => '仙玉';

  @override
  String get shTabNoAds => '免广告';

  @override
  String get shTabCosmetics => '外观';

  @override
  String get shTabJadeShop => '仙玉商店';

  @override
  String get shTabEvents => '活动';

  @override
  String get shPromise => '仙玉只购买外观与便利。金钱永远买不到境界或永久战力。';

  @override
  String get shRestore => '恢复购买';

  @override
  String shBilled(String currency, String store) {
    return '价格单位 $currency · 经由 $store 结算';
  }

  @override
  String get shPerDay => ' / 天';

  @override
  String get shForDays => '每月';

  @override
  String get shMostPopular => '最受欢迎';

  @override
  String get shMonthlyTitle => '仙玉月卡';

  @override
  String shMonthlyDesc(String n, String total, String pct) {
    return '每个登录日领 $n 仙玉，按月续订。\n每月共 $total 仙玉 · 生效期间<c>灵气 +$pct%</c>。';
  }

  @override
  String shJadeTotal(String n) {
    return '共 $n 仙玉';
  }

  @override
  String get shPerMonth => ' / 月';

  @override
  String shDaysLeft(int n) {
    return '生效中 · 剩 $n 天';
  }

  @override
  String get shActive => '生效中';

  @override
  String get shOneTime => '限购一次';

  @override
  String get shPermanent => '永久';

  @override
  String get shFreeToday => '今日免费';

  @override
  String get shStarterName => '新手礼包';

  @override
  String shStarterDesc(String pills, String jade) {
    return '灵品套装 · $pills 枚灵气丹 · $jade 仙玉';
  }

  @override
  String get shCaveName => '仙府';

  @override
  String shCaveDesc(String base, String h) {
    return '离线 $base → <j>$h</j> · +1 杂役 · 永久';
  }

  @override
  String shHours(int n) {
    return '$n 小时';
  }

  @override
  String get shNoAdsName => '免广告';

  @override
  String get shNoAdsDesc => '所有广告奖励即刻到手。永无广告。';

  @override
  String get shChestName => '每日宝箱';

  @override
  String get shChestDesc => '额外灵石与材料，每日一次。';

  @override
  String get shFreeAd => '免费 · 广告';

  @override
  String get shChestLabel => '观看广告，开启每日宝箱';

  @override
  String get shChestTomorrow => '明日';

  @override
  String get shChestSoon => '第 2 天起';

  @override
  String get shOwnedBtn => '已拥有';

  @override
  String get shNoAdsLine => '所有广告奖励，即刻到手，永久有效。';

  @override
  String get shFirstBuyRibbon => '每档礼包首充 ×2';

  @override
  String get shFirstBuyTag => '首充 ×2';

  @override
  String get shJadeWord => '仙玉';

  @override
  String shBonus(String n) {
    return '+$n 赠送';
  }

  @override
  String shPackLabel(String n, String price) {
    return '$price 购买 $n 仙玉';
  }

  @override
  String get shAdRewards => '广告奖励';

  @override
  String get shAdRewardsHint => '免广告可加速以下内容';

  @override
  String get shPerAttempt => '每次挑战 1 次';

  @override
  String shPerDay2(int n) {
    return '每日 $n 次';
  }

  @override
  String get shAdsNote => '购买免广告后，以上奖励全部即刻到手，无需看视频。每日次数上限不变。';

  @override
  String get shAdsOwnedNote => '你已拥有免广告：以上奖励全部即刻到手，无需看视频。每日次数上限不变。';

  @override
  String get shAutoBtTitle => '自动突破';

  @override
  String get shAutoBtDesc => '灵池足够时，自动为你突破 1–8 层。不破关口，不降成本，也不提高成功率。';

  @override
  String get shAutoBtDesc2 => '灵池足够时，自动为你突破 1–8 层。不破关口。不降成本，也不提高成功率。';

  @override
  String shAutoBtLabel(int n) {
    return '自动突破，永久，$n 仙玉';
  }

  @override
  String get shOnOffSettings => '可在设置中开关';

  @override
  String shJadePrice(int n) {
    return '$n 仙玉';
  }

  @override
  String get shSecPermanent => '永久';

  @override
  String get shHintPermanent => '一次购买 · 历经轮回永久保留';

  @override
  String shBagTitle(int n) {
    return '背包 +$n 格';
  }

  @override
  String shBagDesc(String a, String b) {
    return '$a → <j>$b</j> 格 · 世世保留';
  }

  @override
  String shBagStep(int k, int n) {
    return '第 $k/$n 档';
  }

  @override
  String shThen(String price) {
    return '之后 $price';
  }

  @override
  String get shLastStep => '最后一档';

  @override
  String shBagDone(int n) {
    return '$n 档已全部购买';
  }

  @override
  String get shMaxed => '已满';

  @override
  String get shKarmaTitle => '因果重置';

  @override
  String get shKarmaDesc => '重置所有因果天赋';

  @override
  String shKarmaLim(String n) {
    return '首次免费 · 之后 $n 仙玉';
  }

  @override
  String get shComing => '敬请期待';

  @override
  String get shSecDaily => '每日';

  @override
  String shHintDaily(String time) {
    return '$time 重置 · 与广告共享次数';
  }

  @override
  String get shEntryTitle => '额外秘境次数';

  @override
  String get shEntryDesc => '今日再挑战一次秘境';

  @override
  String shToday(int a, int b) {
    return '今日 $a / $b';
  }

  @override
  String shByAd(int n) {
    return '广告 +$n';
  }

  @override
  String get shPavTitle => '剑阁刷新';

  @override
  String get shPavDesc => '立即换上三把新剑';

  @override
  String get shAdSkipTitle => '以仙玉代替广告';

  @override
  String shAdSkipDesc(String n) {
    return '跳过任意奖励广告（加速：$n）';
  }

  @override
  String get shSameCap => '与广告次数相同';

  @override
  String get shSecBoosts => '增益';

  @override
  String shHintBoosts(String h, String max, String n) {
    return '每次 $h，最多叠加 $max · 每日 $n 次，与广告共享';
  }

  @override
  String get shQiSurge => '灵气涌动';

  @override
  String get shQiSurgeDesc => '灵气 ×2';

  @override
  String get shTemperSurge => '淬体涌动';

  @override
  String get shTemperSurgeDesc => '淬体 ×2';

  @override
  String get shFortune => '福运符';

  @override
  String get shFortuneDesc => '战斗灵石 ×2';

  @override
  String get shArtisan => '匠心专注';

  @override
  String get shArtisanDesc => '生活技能速度 ×2';

  @override
  String get shSecInstant => '即时';

  @override
  String get shHintInstant => '不限次数 · 下一步选择计时';

  @override
  String shSpeedTitle(String min) {
    return '加速 −$min 分钟';
  }

  @override
  String get shSpeedDesc => '杂役活计';

  @override
  String get shNoJob => '无活计';

  @override
  String get shFinishTitle => '立即完成';

  @override
  String shFinishDesc(String n, String min) {
    return '剩余每 $min 分钟 $n 仙玉';
  }

  @override
  String get shCureTitle => '治愈伤势';

  @override
  String shCureDesc(String min) {
    return '或等待 $min 分钟';
  }

  @override
  String get shJadeFooter => '以仙玉支付 · 免费玩家每月约可获得 1,300 仙玉';

  @override
  String shJadeGained(String n) {
    return '+$n 仙玉';
  }

  @override
  String shStonesGained(String n) {
    return '+$n 灵石';
  }

  @override
  String get shThanks => '购买成功';

  @override
  String get shPending => '购买处理中…';

  @override
  String get shFailed => '购买失败';

  @override
  String get shOwned => '已拥有';

  @override
  String get shRestored => '购买已恢复';

  @override
  String get shAdCapped => '今日已达上限';

  @override
  String get shAdLater => '暂不可用';

  @override
  String get shShortJade => '仙玉不足';

  @override
  String get shCantBuy => '暂时无法购买';

  @override
  String get soDialog => '新手礼包优惠';

  @override
  String get soOneTime => '限购一次';

  @override
  String get soLine => '年轻修士出谷闯荡所需的一切。';

  @override
  String get soRobe => '灵品法袍';

  @override
  String get soBracers => '护腕';

  @override
  String get soBoots => '靴子';

  @override
  String get soPills => '灵气丹';

  @override
  String soDetail(String tier, String n) {
    return '与你同阶（T$tier）的灵品装备 · $n 枚聚气丹';
  }

  @override
  String get soIncludes => '内含';

  @override
  String soIncludesLine(String jade, String n) {
    return '$jade 仙玉 · $n 件物品';
  }

  @override
  String get soNotNow => '暂不';

  @override
  String get soFoot => '每日最多展示一次，绝不打扰。一次购买，历经轮回永久保留。';

  @override
  String get muSub => '设置、帮助及更多';

  @override
  String get muAccount => '账号';

  @override
  String get muLocalSave => '已保存在本设备';

  @override
  String get muSettings => '设置';

  @override
  String get muSettingsSub => '声音 · 提醒 · 账号';

  @override
  String get muHelp => '帮助';

  @override
  String get muHelpSub => '常见问题 · 指南';

  @override
  String get muSupport => '客服';

  @override
  String get muSupportSub => '致信长老';

  @override
  String get muJournal => '日志';

  @override
  String get muJournalSub => '记忆日志';

  @override
  String get muCosmetics => '外观';

  @override
  String get muCosmeticsSub => '法袍与染色';

  @override
  String get muPavilion => '剑阁';

  @override
  String muPavilionSub(String t) {
    return '$t后刷新';
  }

  @override
  String muOpensAt(String at) {
    return '$at开放';
  }

  @override
  String get muSect => '宗门';

  @override
  String get muSectSub => '未解锁 · 敬请期待';

  @override
  String get muEvents => '活动';

  @override
  String get muEventsSub => '当前暂无活动';

  @override
  String get muId => 'ID';

  @override
  String get muIdCopied => '玩家 ID 已复制';

  @override
  String muIdLabel(String id) {
    return '玩家 ID $id，点击复制';
  }

  @override
  String muVersion(String v, String b) {
    return 'v$v ($b)';
  }

  @override
  String get muDebug => '调试';

  @override
  String get muLegal => '隐私 · 条款 · 制作人员';

  @override
  String get muFooter => '隐私 · 条款 · 制作人员 · 放置修仙 © 2026';

  @override
  String get seTitle => '设置';

  @override
  String get seSound => '声音';

  @override
  String get seMusic => '音乐';

  @override
  String get seEffects => '音效';

  @override
  String get seAmbience => '环境音';

  @override
  String get seNotifications => '通知';

  @override
  String get seMax2 => '每日最多 2 条';

  @override
  String seNotifyCap(int h) {
    return '离线收益已达上限（$h 小时）';
  }

  @override
  String get seNotifyCapLabel => '已达离线上限';

  @override
  String get seNotifyRoutine => '日程已停止';

  @override
  String get seQuiet => '免打扰时段';

  @override
  String get seOff => '关';

  @override
  String get seCultivation => '修炼';

  @override
  String get seAutoBt => '自动突破';

  @override
  String get seOwned => '已拥有';

  @override
  String seAutoBtGet(int n) {
    return '$n 仙玉';
  }

  @override
  String get seDisplay => '显示与舒适';

  @override
  String get seLanguage => '语言';

  @override
  String get seEnglish => '简体中文';

  @override
  String get seReduceMotion => '减少动效';

  @override
  String get seHoldTap => '长按自动点击 · 每秒 5 次';

  @override
  String get seAccount => '账号';

  @override
  String get seCloud => '云存档';

  @override
  String get seCloudSoon => '即将推出';

  @override
  String get seLink => '绑定';

  @override
  String get seExport => '导出存档码';

  @override
  String get seExportBody => '整个存档化为一串代码。请妥善保管，或发送给客服。';

  @override
  String seExportSize(String size) {
    return '$size · gzip 压缩存档的 base64';
  }

  @override
  String get seCopy => '复制代码';

  @override
  String get seCopied => '存档码已复制';

  @override
  String get seRestore => '恢复购买';

  @override
  String get seCheck => '检查';

  @override
  String get sePrivacy => '隐私政策';

  @override
  String get seTerms => '服务条款';

  @override
  String get seCredits => '制作人员';

  @override
  String get crTitle => '你的新躯体';

  @override
  String get crSub => '重生为凡人 · 前尘往事尽在心头';

  @override
  String get crChoose => '选择你的躯体';

  @override
  String get crMale => '男';

  @override
  String get crFemale => '女';

  @override
  String crSelected(String name) {
    return '$name，已选';
  }

  @override
  String get crRobeDye => '法袍染色';

  @override
  String get crRobeHint => '法袍随境界提升而变化';

  @override
  String get crDyeHint => '为法袍换色 · 更多染色见外观';

  @override
  String get crDyeMoon => '月白青蓝';

  @override
  String get crDyeVermilion => '朱红';

  @override
  String get crDyeJade => '翠玉';

  @override
  String get crDyeInk => '墨黑';

  @override
  String get crDyeGold => '落日金';

  @override
  String get crDyeViolet => '紫罗兰';

  @override
  String get crDyePlum => '梅紫';

  @override
  String get crName => '名号';

  @override
  String get crBrushName => '笔墨名号';

  @override
  String get crNameLabel => '名号，点击编辑';

  @override
  String get crRandom => '随机名号';

  @override
  String get crBegin => '启程';

  @override
  String crFoot(String place, String realm) {
    return '你的旅程始于$place，$realm';
  }

  @override
  String get tuSkip => '跳过教程';

  @override
  String tuCounter(int n, int total) {
    return '教程 · $n/$total';
  }

  @override
  String get tuGotIt => '明白了';

  @override
  String get tu1Label => '初息';

  @override
  String get tu1Title => '点击以打通经脉';

  @override
  String get tu1Body => '点击你的修士，聚气更快。丹田唯有<b>灵气已满</b>且正在<b>打坐</b>时才会扩充。';

  @override
  String get tu1Foot => '每点一次得 1 秒灵气 · 数秒即可首次升层';

  @override
  String get tu2Label => '突破';

  @override
  String get tu2Title => '耗费灵气，节节攀升';

  @override
  String get tu2Body => '你的灵池已够支付首次突破。点击<b>突破</b>：消耗当前灵气，灵气上限不变。';

  @override
  String get tu2Foot => '突破会消耗灵气。补满之后，再度成长。';

  @override
  String get tu3Label => '无上限';

  @override
  String get tu3Title => '灵气上限永无止境';

  @override
  String get tu3Body => '灵池够大，便可连续突破数次，但只有尝试时才会看到消耗。';

  @override
  String get tu4Label => '战斗';

  @override
  String get tu4Title => '战斗已开放';

  @override
  String tu4Body(String place) {
    return '点击<b>战斗</b>。你的修士将在$place自行战斗。';
  }

  @override
  String tu4Foot(String at) {
    return '$at解锁';
  }

  @override
  String get tu5Label => '战斗';

  @override
  String get tu5Title => '留意你的灵池';

  @override
  String tu5Body(String pct) {
    return '战斗中，气血与灵气消耗远快于缓慢的恢复，且战斗时毫无成长。到达<b>撤退点</b>（气血 $pct%）时，你的修士会停止战斗以免身死。';
  }

  @override
  String get tu5Foot => '可在战斗设置中调整';

  @override
  String get tu6Label => '肉身';

  @override
  String get tu6Title => '炼体已开放';

  @override
  String get tu6Body => '炼体恢复气血的速度是基础恢复的 10 倍。唯有气血全满且正在<b>炼体</b>时，肉身才会变强。';

  @override
  String tu6Foot(String at) {
    return '$at解锁 · 点击可加快炼体';
  }

  @override
  String get tuMemory1 => '记忆碎片 I';

  @override
  String tuMonthlyLogin(int n) {
    return '仙玉月卡 · +$n 仙玉';
  }

  @override
  String get tuOk => '好';

  @override
  String get tuVisit => '前往';

  @override
  String get tuBag => '背包';

  @override
  String get tuTipWorkers => '杂役从不停歇';

  @override
  String get tuTipPavilion => '灵石换剑';

  @override
  String get tuTipBag => '背包将满';

  @override
  String get tuTipLosses => '试试简单些的区域';

  @override
  String get tuTipTribHp => '先补满气血';

  @override
  String get tuTipAccessory => '看看你的新饰品';

  @override
  String get mClose => '关闭';

  @override
  String get mBack => '返回';

  @override
  String get mLater => '稍后';

  @override
  String get mHp => '气血';

  @override
  String get mQi => '灵气';

  @override
  String mAlchemyN(String lvl) {
    return '炼丹 $lvl';
  }

  @override
  String mDungeonN(String n) {
    return '秘境 $n';
  }

  @override
  String mRegionN(String n) {
    return '地域 $n';
  }

  @override
  String get mWardPill => '避雷丹';

  @override
  String mWaitMin(String m) {
    return '约 $m 分钟';
  }

  @override
  String mWaitMinShort(String m) {
    return '约$m分';
  }

  @override
  String mWaitHm(String h, String m) {
    return '约 $h小时$m分';
  }

  @override
  String get mWaitNever => '—';

  @override
  String get mRatingLow => '低';

  @override
  String get mRatingFair => '一般';

  @override
  String get mRatingGood => '良好';

  @override
  String get mRatingCertain => '稳妥';

  @override
  String mOrdinal(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': '第一',
      '2': '第二',
      '3': '第三',
      '4': '第四',
      '5': '第五',
      '6': '第六',
      '7': '第七',
      '8': '第八',
      '9': '第九',
      'other': '最后一',
    });
    return '$_temp0';
  }

  @override
  String get btRealmBreakthrough => '境界突破';

  @override
  String btFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String get btStep1Vessel => '第一步 · 破关丹';

  @override
  String btQiCovers(String cost) {
    return '<b>灵气足以支付</b> <s>· 消耗 $cost</s>';
  }

  @override
  String btQiShort(String cost) {
    return '<b>灵气不足</b> <s>· 消耗 $cost</s>';
  }

  @override
  String btQiHaveOk(String qi) {
    return '灵气 $qi ✓';
  }

  @override
  String btQiHave(String qi) {
    return '灵气 $qi';
  }

  @override
  String btGatePill(String name, String grade) {
    return '<b>破关丹 · $name</b> <s>$grade</s>';
  }

  @override
  String btGrade(String grade) {
    return '$grade';
  }

  @override
  String get btPillMissing => '未拥有';

  @override
  String btOwned(String n) {
    return '拥有 ×$n';
  }

  @override
  String get btStep2Roll => '第二步 · 天道判定';

  @override
  String get btSuccess => '成功率';

  @override
  String get btNoRoll => '此关口无需判定：灵气足够即可必定突破。';

  @override
  String get btAdWatched => '已看广告';

  @override
  String get btWatchAd => '观看广告';

  @override
  String get btIfFails =>
      '<b>若判定失败：</b>投入的灵气损失一半，<j>感悟 +1</j>助你下次突破。丹药保留，不受内伤。';

  @override
  String btIfSucceedsRealm(String target) {
    return '<b>若成功：</b>你将踏入$target。';
  }

  @override
  String btIfSucceedsTrib(String trib, String last) {
    return '<r>若成功：天劫 $trib</r>随即降临$last。需以<b>当前气血</b>迎劫。';
  }

  @override
  String btLastStrike(String n, String mult) {
    return '（第 $n 道天雷威力 $mult）';
  }

  @override
  String btHpLine(String hp, String max, String pct) {
    return '气血 $hp / $max · $pct';
  }

  @override
  String get btMayPostpone => '你可暂缓渡劫，先去炼体。';

  @override
  String get btAttempt => '尝试突破';

  @override
  String get btAdLabel => '观看广告，成功率 +10%';

  @override
  String get btAdDone => '✓ +10%';

  @override
  String get btChanceFooter => '每次尝试可用 2 枚突破丹 · 破关丹不计入';

  @override
  String get btBaseChance => '基础成功率';

  @override
  String btInsightN(String n) {
    return '感悟 ×$n';
  }

  @override
  String btBodyPart(String stage) {
    return '肉身 · $stage';
  }

  @override
  String get btAffix => '饰品词条';

  @override
  String btPillInUseLabel(String name, String bonus, String n) {
    return '正在使用$name，$bonus，拥有 $n 枚。点击更换丹药';
  }

  @override
  String get btInUse => '使用中';

  @override
  String get btPillAddLabel => '突破丹栏位为空。点击添加丹药';

  @override
  String get btAddPill => '添加丹药';

  @override
  String btPillLockedLabel(String name, String bonus, String lvl) {
    return '$name，$bonus，未拥有。炼丹等级 $lvl';
  }

  @override
  String get neTitleQi => '灵气不足';

  @override
  String get neTitleHp => '气血不足';

  @override
  String get neSeal => '危险';

  @override
  String get neWillFail => '此次尝试必将失败。';

  @override
  String neCostsQi(String action, String dest, String cost, String have) {
    return '$action → $dest 需消耗 <b>$cost 灵气</b>。你只有 $have。';
  }

  @override
  String neCostsHp(String action, String dest, String cost, String have) {
    return '$action → $dest 需消耗 <b>$cost 气血</b>。你只有 $have。';
  }

  @override
  String get neCurrentVsRequired => '当前与所需';

  @override
  String neMax(String max) {
    return '上限 $max';
  }

  @override
  String neHave(String v) {
    return '现有 $v';
  }

  @override
  String neCost(String v) {
    return '消耗 $v';
  }

  @override
  String get neWhatYouLose => '你将失去';

  @override
  String neDrainedQi(String have) {
    return '<b>灵气归零。</b> <m>现有的 $have 尽数散去；灵气上限与层数不变。</m>';
  }

  @override
  String neDrainedHp(String have) {
    return '<b>气血降至 1。</b> <m>现有的 $have 尽数散去；气血上限与重数不变。</m>';
  }

  @override
  String neStackQi(String rate, String atk, String time) {
    return '<c>走火入魔 +1 层</c> <m>·</m> <b>灵气速率 $rate · 攻击 $atk</b> <m>· $time</m>';
  }

  @override
  String neStackHp(String rate, String def, String time) {
    return '<r>内伤 +1 层</r> <m>·</m> <b>淬体 $rate · 防御 $def</b> <m>· $time</m>';
  }

  @override
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  ) {
    return '你已身负 <b>×$n</b>（剩余 $left）→ 合计 <r>×$total：灵气速率 $rate · 攻击 $atk</r>';
  }

  @override
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  ) {
    return '你已身负 <b>×$n</b>（剩余 $left）→ 合计 <r>×$total：淬体 $rate · 防御 $def</r>';
  }

  @override
  String get neRefillFirst => '先补满';

  @override
  String neMeditateLabel(String wait) {
    return '打坐补满，约需 $wait';
  }

  @override
  String neTrainLabel(String wait) {
    return '炼体补满，约需 $wait';
  }

  @override
  String get neMeditateRefill => '打坐补满';

  @override
  String get neTrainRefill => '炼体补满';

  @override
  String neQiPillLabel(String gain, String n) {
    return '服用回气丹，恢复 50% 灵气上限（$gain），拥有 $n 枚';
  }

  @override
  String neHealPillLabel(String gain, String n) {
    return '服用疗伤丹，恢复 30% 气血上限（$gain），拥有 $n 枚';
  }

  @override
  String get neUseQiPill => '服用回气丹';

  @override
  String get neUseHealPill => '服用疗伤丹';

  @override
  String nePlusQi(String v) {
    return '+$v 灵气';
  }

  @override
  String nePlusHp(String v) {
    return '+$v 气血';
  }

  @override
  String get neTryLabelQi => '仍要尝试：必定失败，并叠加一层走火入魔';

  @override
  String get neTryLabelHp => '仍要尝试：必定失败，并叠加一层内伤';

  @override
  String get neTryAnyway => '仍要尝试';

  @override
  String get neTryNoteQi => '必败，灵气耗尽，叠加一层。\n不建议。';

  @override
  String get neTryNoteHp => '必败，气血降至 1，叠加一层。\n不建议。';

  @override
  String get bsTitle => '炼体境界突破';

  @override
  String bsStep1(String cost) {
    return '第一步 · 气血检定 · 消耗 $cost';
  }

  @override
  String bsHpCovers(String cost) {
    return '<b>气血足以支付</b> <s>· 消耗 $cost</s>';
  }

  @override
  String bsHpShort(String cost) {
    return '<b>气血不足</b> <s>· 消耗 $cost</s>';
  }

  @override
  String bsHave(String v) {
    return '现有 $v';
  }

  @override
  String bsHpPct(String p) {
    return '气血 $p';
  }

  @override
  String get bsBlood => '精血';

  @override
  String get bsPill => '丹药';

  @override
  String get bsStep2 => '第一步 · 突破材料';

  @override
  String get bsStep3 => '第二步 · 变化';

  @override
  String bsDefMult(String m) {
    return '防御 ×$m';
  }

  @override
  String get bsMaxHp => '气血上限';

  @override
  String get bsVisualSilver => '炼体时银脉流光。';

  @override
  String get bsLeftStays => '扣除消耗后剩余的气血仍留在池中。';

  @override
  String bsNoRoll(String rate, String def, String min) {
    return '<b>无需判定。</b>材料齐备则必定成功，只要气血撑过整个突破。气血耗尽：<r>气血降至 1，内伤 +1</r>（$rate 淬体，$def 防御，$min 分钟）。材料保留。';
  }

  @override
  String get bsTemper => '突破';

  @override
  String bsTemperNotReady(String reasons) {
    return '突破：尚未就绪。$reasons';
  }

  @override
  String bsHealLabel(String n) {
    return '使用疗伤丹：恢复 30% 气血上限，持有 $n 枚';
  }

  @override
  String bsHealTag(String p) {
    return '+$p 气血上限';
  }

  @override
  String bsTrainLabel(String wait) {
    return '炼体补满，约需 $wait';
  }

  @override
  String bsTrainTag(String wait) {
    return '炼体 $wait';
  }

  @override
  String bsGoBossLabel(String map, String boss) {
    return '前往$map击败$boss';
  }

  @override
  String get bsAllReady => '万事俱备 · 淬体突破';

  @override
  String bsFixFooter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '补齐红色各项，牌匾即亮',
      two: '补齐两项红色，牌匾即亮',
      one: '补齐红色一项，牌匾即亮',
    );
    return '$_temp0';
  }

  @override
  String bsSourceMining(String lvl, String map) {
    return '采矿 $lvl · $map';
  }

  @override
  String bsSourceBoss(String boss, String map) {
    return '$boss，$map首领';
  }

  @override
  String bsSourceMarrow(String lvl) {
    return '炼丹 $lvl · 唯一的炼体丹药';
  }

  @override
  String bsNeedMore(String n, String source) {
    return '还需 $n：$source';
  }

  @override
  String bsGoLabel(String map) {
    return '前往$map';
  }

  @override
  String get ruRealmReached => '境界达成';

  @override
  String get ruBodyReached => '体境达成';

  @override
  String ruFromToTrib(String from, String to, String n) {
    return '$from → $to · 第$n重天劫已渡';
  }

  @override
  String get ruQiRate => '灵气速率';

  @override
  String get ruMaxQi => '灵气上限';

  @override
  String get ruMaxHp => '气血上限';

  @override
  String get ruTempering => '淬体';

  @override
  String get ruExercise => '锻炼';

  @override
  String get ruBath => '药浴';

  @override
  String get ruTribRewards => '天劫奖励：';

  @override
  String ruEssence(String n) {
    return '雷精 ×$n';
  }

  @override
  String ruJade(String n) {
    return '仙玉 ×$n';
  }

  @override
  String get ruNewPaths => '新路已开';

  @override
  String ruMemory(String n) {
    return '记忆碎片 $n';
  }

  @override
  String ruMemoryLabel(String n) {
    return '记忆碎片 $n，打开前世手记';
  }

  @override
  String get ruConsolidating => '稳固境界中…';

  @override
  String ruNewPoolQi(String a, String b) {
    return '新池 $a / $b · 灵气补满后才会再增长';
  }

  @override
  String ruNewPoolHp(String a, String b) {
    return '新池 $a / $b · 气血补满后才会再增长';
  }

  @override
  String get ruContinue => '继续';

  @override
  String get qdSeal => '走火';

  @override
  String get iiSeal => '内伤';

  @override
  String get qdTitle => '走火入魔';

  @override
  String get iiTitle => '内伤';

  @override
  String get qdSub => '灵气未及突破便已失控。';

  @override
  String get iiSub => '肉身未及突破便已崩溃。';

  @override
  String get qdHadVsNeeded => '现有与所需';

  @override
  String qdHad(String v) {
    return '原有 $v';
  }

  @override
  String qdNow(String v) {
    return '· 现为 $v';
  }

  @override
  String qdNeeded(String v) {
    return '需要 $v';
  }

  @override
  String qdStack(String n) {
    return '走火入魔 · $n 层';
  }

  @override
  String iiStack(String n) {
    return '内伤 · $n 层';
  }

  @override
  String qdRate(String r) {
    return '灵气速率 $r';
  }

  @override
  String qdAtk(String a) {
    return ' · 攻击 $a';
  }

  @override
  String iiRate(String r) {
    return '淬体 $r';
  }

  @override
  String iiDef(String d) {
    return ' · 防御 $d';
  }

  @override
  String qdHeals(String time) {
    return '$time后自愈 · 层数无上限';
  }

  @override
  String qdLeftLabel(String time) {
    return '剩余 $time';
  }

  @override
  String qdSafe(String max) {
    return '<j>你的层数与灵气上限无损。</j><m>只失去了当时的灵气。灵气上限 $max 照常增长。</m>';
  }

  @override
  String iiSafe(String max) {
    return '<j>你的重数与气血上限无损。</j><m>只失去了当时的气血。气血上限 $max 照常增长。</m>';
  }

  @override
  String qdNextTime(String pct, String action) {
    return '下次：先补到<b>$pct刻度</b>再点$action。届时会有提示。';
  }

  @override
  String get qdWaysOut => '三条出路';

  @override
  String qdCureLabel(String n) {
    return '用续脉丹治愈，清除所有层数，持有 $n 枚';
  }

  @override
  String get qdCure => '立即治愈';

  @override
  String qdMeditateLabel(String wait) {
    return '打坐补满，以降低后的速率约需 $wait';
  }

  @override
  String iiTrainLabel(String wait) {
    return '炼体补满，以降低后的速率约需 $wait';
  }

  @override
  String qdMeditateTag(String wait) {
    return '打坐 $wait';
  }

  @override
  String iiTrainTag(String wait) {
    return '炼体 $wait';
  }

  @override
  String qdQiPillTag(String p) {
    return '+$p 灵气';
  }

  @override
  String get rfSeal => '未成';

  @override
  String get rfTitle => '天道不允';

  @override
  String get rfSub => '此番未成。根基无损。';

  @override
  String get rfHalfLost => '损失一半消耗';

  @override
  String rfLostQi(String v) {
    return '−$v 灵气';
  }

  @override
  String rfQiCost(String qi, String cost) {
    return '灵气 $qi · 消耗 $cost';
  }

  @override
  String rfNeeds(String v) {
    return '需 $v 方可再试';
  }

  @override
  String rfInsight(String n) {
    return '+1 感悟 → ×$n';
  }

  @override
  String rfInsightNext(String p) {
    return '下次判定<b>$p</b> · 成功时消耗';
  }

  @override
  String rfKept(String pill) {
    return '未受伤 · $pill保留';
  }

  @override
  String get rfKeptNote => '关口丹药保留。';

  @override
  String get rfKeptSpentNote => '关口丹药保留；增益丹药已在判定中消耗。';

  @override
  String rfNextRoll(String a, String b) {
    return '下次判定 <j>$a</j><m> · 服新增益丹药则为 $b</m>';
  }

  @override
  String get rfTryAgain => '再试';

  @override
  String rfTryLabel(String need) {
    return '再试：尚不可，需 $need 灵气';
  }

  @override
  String rfQiChip(String qi) {
    return '灵气 $qi';
  }

  @override
  String rfQiPillTag(String p) {
    return '+$p 灵气上限';
  }

  @override
  String get tribSeal => '天劫';

  @override
  String get tribTitle => '天劫';

  @override
  String tribSub(String num, String name, String from, String into) {
    return '$num · $name · $from → $into';
  }

  @override
  String tribStrikesLabel(String n) {
    return '$n 道天雷';
  }

  @override
  String get tribStrikes => '道天雷';

  @override
  String tribHeroLabel(String name) {
    return '$name静候山巅';
  }

  @override
  String tribRealmBody(String realm, String body) {
    return '$realm · $body';
  }

  @override
  String get tribPending => '待突破';

  @override
  String get tribAsksLabel => '推荐数值与你的属性对比';

  @override
  String get tribAsks => '天道所求';

  @override
  String get tribNeeded => '所需';

  @override
  String get tribYours => '你的';

  @override
  String get tribMaxHp => '气血上限';

  @override
  String get tribResist => '雷抗';

  @override
  String tribDamageOnly(String dmg) {
    return '预计共受 $dmg 伤害';
  }

  @override
  String tribResistLine(String parts, String dmg) {
    return '抗性：$parts · 预计共受 $dmg 伤害';
  }

  @override
  String get tribPoolsLabel => '渡劫使用你当前的气血与灵气';

  @override
  String get tribNotFull => '未满';

  @override
  String get tribSpentGate => '已用于关口';

  @override
  String tribSurvival(String rating, String pct) {
    return '按<r>当前</r>气血计算的存活率。先炼体补满可升至<j>$rating · $pct</j>。';
  }

  @override
  String get tribSurvivalFull => '按<j>满</j>气血计算的存活率。';

  @override
  String get tribReward => '奖励';

  @override
  String tribRewardLine(String e, String j) {
    return '精华 ×$e · $j 仙玉';
  }

  @override
  String get tribFace => '迎接天劫';

  @override
  String tribFaceSub(String hp, String rating) {
    return '气血 $hp · $rating';
  }

  @override
  String tribRetryIn(String time) {
    return '$time后再试 · 或观看广告';
  }

  @override
  String get tribFaceLabel => '迎接天劫：立即开始渡劫';

  @override
  String get tribPostponeLabel => '推迟并补满：一键日程，先炼体补满再打坐补满';

  @override
  String get tribPostpone => '推迟补满';

  @override
  String get tribPostponeSub => '日程：炼体至满 → 打坐至满';

  @override
  String tribHealLabel(String n) {
    return '立即使用疗伤丹，持有 $n 枚';
  }

  @override
  String tribLossRule(String min, String retry) {
    return '失败：仅受内伤（$min 分钟）· 境界保持待突破 · $retry 分钟后或看广告再试';
  }

  @override
  String f22HeroLabel(String name, String n) {
    return '$name硬接第 $n 道天雷';
  }

  @override
  String f22StrikeOf(String a, String n) {
    return '第 $a / $n 道天雷';
  }

  @override
  String get f22Strike => '天雷';

  @override
  String f22Of(String n) {
    return '/ $n';
  }

  @override
  String f22HudLabel(String name, String hp, String max, String qi) {
    return '$name，气血 $hp / $max，灵气 $qi';
  }

  @override
  String f22Qi(String p) {
    return '灵气 $p';
  }

  @override
  String f22HealAuto(String p) {
    return '疗伤丹于 $p 自动服用';
  }

  @override
  String f22Won(String realm) {
    return '天道退让 · $realm已开';
  }

  @override
  String get f22Survival => '存活率';

  @override
  String get f22AtRisk => '危险';

  @override
  String get f22OnTrack => '稳妥';

  @override
  String f22Rest(String range, String dmg, String last) {
    return '第 $range 道 预计 <v>$dmg</v>$last';
  }

  @override
  String f22LastX(String m) {
    return '（最后一道 $m）';
  }

  @override
  String get f22Falls => '气血将归零 · 速速疗伤';

  @override
  String f22Ends(String hp) {
    return '结束时约剩 $hp 气血';
  }

  @override
  String f22HealFires(String p, String v) {
    return '低于 $p 时自动服疗伤丹（+$v）';
  }

  @override
  String f22HealLabel(String n, String p) {
    return '立即使用疗伤丹，持有 $n 枚，气血 $p 时自动服用';
  }

  @override
  String f22Footer(String ord, String realm) {
    return '撑过$ord道天雷，$realm即开 · 天道只审你一人，灵宠在山下等候';
  }

  @override
  String get f22Lost => '被天雷击落';

  @override
  String f22LostSub(String time) {
    return '内伤 · 境界保持待突破 · $time后再试';
  }

  @override
  String unDialogLabel(String name) {
    return '$name已解锁';
  }

  @override
  String get unSeal => '解锁';

  @override
  String unNew(String name) {
    return '新：$name';
  }

  @override
  String unAt(String realm, String level) {
    return '解锁于 $realm $level';
  }

  @override
  String get unGoThere => '前往';

  @override
  String unAlso(String at) {
    return '同时解锁于 $at';
  }

  @override
  String get unDescRoutines => '将战斗、炼体与打坐串成循环，离开时也会持续运转。';

  @override
  String get unDescCombat => '在地图上与妖兽交战，获取灵石、装备与材料。胜二十场即可肃清一个区域。';

  @override
  String get unDescPavilion => '一家剑铺，每 6 小时换一次货。用灵石购买剑与秘籍。';

  @override
  String get unDescBody => '锤炼肉身：炼体时气血增长，每一阶都让防御更坚。';

  @override
  String get unDescAlchemy => '以灵草炼制丹药：疗伤、回灵，以及助你突破的丹药。';

  @override
  String get unDescForging => '在锻炉旁强化、打造与分解装备。';

  @override
  String get unDescDungeon => '肃清灵脉洞的各波妖兽与首领，获取矿石、晶石与装备。';

  @override
  String get unDescRebirth => '时机未到。进展放缓时再轮回：带着因果重新开始，换取永久加成。';

  @override
  String get unDescTribulations => '自金丹起，天道以雷霆考验每次突破。气血、防御与抗性决定成败。';

  @override
  String get unFindRoutines => '之后可在战斗 · 修炼 · 炼体旁的 ⟳ 图块找到。';

  @override
  String get unFindCombat => '之后可在战斗图块与地图中找到。';

  @override
  String get unFindShop => '之后可在商店中找到。';

  @override
  String get unFindBody => '之后可在修炼旁的炼体图块找到。';

  @override
  String get unFindAlchemy => '之后可在左侧的炼丹图标找到。';

  @override
  String get unFindForge => '之后可在装备界面找到。';

  @override
  String get unFindMap => '之后可在地图中找到。';

  @override
  String get unFindRebirth => '之后可在右侧的轮回图标找到。';

  @override
  String get unFindTribulations => '在境界关口判定成功后到来。';

  @override
  String get unDescWoodcutting => '砍伐灵树获取灵木：炼丹燃料、锻造配方与稀有灵草。';

  @override
  String get unDescFishing => '在灵水中垂钓，钓得灵鱼可烹饪，稀有灵珠可制饰品。';

  @override
  String get unDescCooking => '将灵鱼与五谷烹成增强体魄的膳食，以及灵宠的口粮。';

  @override
  String get unFindWorkers => '之后可在炼丹图标 → 杂役中找到。';

  @override
  String get unPreset => '预设 · 刷怪成长';

  @override
  String unUntilHp(String p) {
    return '直到气血 < $p';
  }

  @override
  String get unUntilFull => '直到气血满';

  @override
  String get unFor1h => '持续 1 小时';

  @override
  String get unMeditate => '打坐';

  @override
  String get unRepeats => '循环 · 不会突破，也不会引发天劫';

  @override
  String get grToast => '修炼地已解锁';

  @override
  String grToastSub(String name, String verb, String mult) {
    return '$name · $verb $mult';
  }

  @override
  String get grMeditate => '打坐';

  @override
  String get grTrain => '炼体';

  @override
  String grDialogLabel(String name) {
    return '$name已解锁';
  }

  @override
  String get grMeditationSite => '静修地';

  @override
  String get grTrainingGround => '演武场';

  @override
  String grKindElement(String kind, String el) {
    return '$kind · $el';
  }

  @override
  String grKindFocus(String kind, String ex) {
    return '$kind · $ex';
  }

  @override
  String get grMinRealm => '最低境界';

  @override
  String get grUpkeep => '维护费';

  @override
  String get grFree => '免费';

  @override
  String grPerHour(String v) {
    return '$v/时';
  }

  @override
  String get grAffinity => '亲和';

  @override
  String grAffinityValue(String el, String p) {
    return '$el $p';
  }

  @override
  String get grFocus => '专精';

  @override
  String grFocusValue(String p) {
    return '$p 经验';
  }

  @override
  String get grCompared => '与你当前修炼地相比';

  @override
  String grRate(String v) {
    return '$v/秒';
  }

  @override
  String grQiWhile(String a, String b) {
    return '打坐时灵气 · $a → $b';
  }

  @override
  String grHpWhile(String a, String b) {
    return '炼体时淬体 · $a → $b';
  }

  @override
  String grHintNone(String method, String el, String p) {
    return '你的心法<b>$method</b>没有属性。修习$el属性心法，此处可再加 $p。';
  }

  @override
  String grHintMatch(String method, String p) {
    return '你的心法<b>$method</b>与此地相合：已含 $p。';
  }

  @override
  String grHintOther(String method, String mel, String el, String p) {
    return '你的心法<b>$method</b>（$mel）与此地不合。$el属性心法在此可加 $p。';
  }

  @override
  String grHintFocus(String ex, String p) {
    return '在此修练<b>$ex</b>，熟练度经验 $p。';
  }

  @override
  String get grUseNow => '立即使用';

  @override
  String get grUseNowNote => '立即使用会打开地图并筛选打坐地点。';

  @override
  String get grUseNowNoteTrain => '立即使用会打开地图并筛选炼体地点。';

  @override
  String toastBtDetail(String m) {
    return '突破 · 攻击 $m';
  }

  @override
  String toastTemperDetail(String m) {
    return '突破 · 防御 $m';
  }

  @override
  String get toastAuto => '自动';

  @override
  String get tipBetterSite => '更好的静修地已解锁';

  @override
  String get tipBetterGround => '更好的演武场已解锁';

  @override
  String get tipSwitch => '切换';

  @override
  String get tipBodyWeak => '肉身落后 · 先炼体';

  @override
  String get toastQuestDone => '任务完成';

  @override
  String get toastClaim => '领取';

  @override
  String toastUnlocked(String name) {
    return '$name已解锁';
  }

  @override
  String get toastHonourDone => '荣誉达成';

  @override
  String toastQuestLabel(String quest) {
    return '$quest已完成，点击领取';
  }

  @override
  String lfFurnaceToast(String name, String success) {
    return '$name · 成功率 +$success%';
  }

  @override
  String lfLockToast(String realm) {
    return '$realm 1 开启';
  }

  @override
  String lfAutoSalvageToast(String n, String max) {
    return '手动分解 $n/$max';
  }

  @override
  String get lfLockedToast => '已锁定 · 永不分解';

  @override
  String get lfStep4Toast => '需因果天赋：自律日程';

  @override
  String get qsTitle => '任务';

  @override
  String qsResetsIn(String t) {
    return '$t后重置';
  }

  @override
  String get qsTabDaily => '每日';

  @override
  String get qsTabWeekly => '每周';

  @override
  String get qsTabPath => '修仙之路';

  @override
  String get qsTabHonours => '荣誉';

  @override
  String get qsDailyMerit => '每日功德';

  @override
  String qsMeritDone(String n, String of) {
    return '已完成 $n / $of';
  }

  @override
  String qsRerollFree(String n) {
    return '刷新 · 免费 $n 次';
  }

  @override
  String get qsRerollAd => '刷新 · 广告';

  @override
  String get qsRerollNone => '无刷新次数';

  @override
  String get qsRerollPick => '点击 › 刷新';

  @override
  String get qsRerollCancel => '已取消刷新';

  @override
  String get qsOpen => '开启！';

  @override
  String qsMerit5(String jade) {
    return '5/5 · +$jade 仙玉 · +1 点';
  }

  @override
  String get qsMerit3 => '3/5';

  @override
  String get qsOpenChest3 => '打开 3 任务宝箱';

  @override
  String get qsOpenChest5 => '打开 5 任务宝箱';

  @override
  String get qsWeeklyChest => '每周宝箱';

  @override
  String qsWeeklyNext(String pts, String reward) {
    return '$pts 点时：$reward · 每完成一整天得 1 点';
  }

  @override
  String get qsWeeklyAll => '宝箱已全部达成 · 每完成一整天得 1 点';

  @override
  String qsWeeklyReady(String pts) {
    return '$pts 点宝箱可开 · 点击开启';
  }

  @override
  String qsChestTier(String pts) {
    return '$pts 点';
  }

  @override
  String qsPathLabel(String c, String i, String n) {
    return '修仙之路 · 第 $c 章 · $i/$n';
  }

  @override
  String get qsPathDone => '修仙之路 · 全部章节已完成';

  @override
  String get qsPathDoneLine => '仙路漫漫，破虚之外仍有前路';

  @override
  String qsChapter(String n, String name) {
    return '第 $n 章 · $name';
  }

  @override
  String get qsChapterReward => '章节奖励';

  @override
  String qsStepReward(String n) {
    return '每步：仙玉 ×$n';
  }

  @override
  String get qsClaimAll => '全部领取';

  @override
  String get qsClaim => '领取奖励';

  @override
  String qsGoTo(String where) {
    return '前往$where';
  }

  @override
  String qsLockedDaily(String at) {
    return '每日任务于 $at 开启';
  }

  @override
  String qsLockedHonours(String at) {
    return '荣誉于 $at 开启';
  }

  @override
  String get qsLockedNote => '在此之前达成的成就都会保留。';

  @override
  String get qsClaimed => '已领取';

  @override
  String qsGot(String what) {
    return '已领取：$what';
  }

  @override
  String qsDqQi3(String n) {
    return '突破 $n 层灵气';
  }

  @override
  String qsDqTap(String n) {
    return '点击你的修士 $n 次';
  }

  @override
  String qsDqKill(String n) {
    return '击败 $n 只妖兽';
  }

  @override
  String qsDqBoss(String n) {
    return '击败任意地图首领 $n 次';
  }

  @override
  String get qsDqOffline => '领取一次离线收益';

  @override
  String qsDqMine(String n) {
    return '开采 $n 矿石';
  }

  @override
  String qsDqPills(String n) {
    return '炼制 $n 枚丹药';
  }

  @override
  String qsDqBody(String n) {
    return '炼体提升一重或获得 $n 熟练度';
  }

  @override
  String get qsDqBath => '使用一次药浴';

  @override
  String qsDqEnhance(String n) {
    return '强化装备 $n 次';
  }

  @override
  String qsDqSalvage(String n) {
    return '分解 $n 件物品';
  }

  @override
  String qsDqWood(String n) {
    return '砍伐 $n 灵木';
  }

  @override
  String qsDqDungeon(String n) {
    return '挑战秘境 $n 次';
  }

  @override
  String qsDqFish(String n) {
    return '钓到 $n 条灵鱼';
  }

  @override
  String qsDqCook(String n) {
    return '烹饪 $n 份膳食';
  }

  @override
  String qsDqTower(String n) {
    return '攀登试炼塔 $n 层';
  }

  @override
  String qsDqPet(String n) {
    return '喂养灵宠 $n 次';
  }

  @override
  String qsDqField(String n) {
    return '收获 $n 块灵田';
  }

  @override
  String get qsDqAttempt => '尝试一次关口或天劫';

  @override
  String get qsDqSect => '为宗门贡献一次';

  @override
  String qsDqRestore(String n) {
    return '服用 $n 枚恢复丹药';
  }

  @override
  String qpReach(String realm) {
    return '达到$realm';
  }

  @override
  String qpKillsOn(String n, String map) {
    return '在$map击败 $n 只妖兽';
  }

  @override
  String get qpEquipSword => '购买或装备一把剑';

  @override
  String qpExercise(String exercise) {
    return '开始修练$exercise';
  }

  @override
  String qpMine(String n, String ore) {
    return '开采 $n $ore';
  }

  @override
  String qpBoss(String boss) {
    return '击败$boss';
  }

  @override
  String qpCraftFirst(String pill) {
    return '炼制你的第一枚$pill';
  }

  @override
  String qpCraft(String pill) {
    return '炼制一枚$pill';
  }

  @override
  String get qpForge => '锻造一件物品';

  @override
  String qpDungeon(String dungeon) {
    return '通关$dungeon一次';
  }

  @override
  String qpBody(String stage) {
    return '完成$stage';
  }

  @override
  String qpTrib(String n) {
    return '渡过第$n重天劫';
  }

  @override
  String qpSkill(String skill, String n) {
    return '$skill达到 $n';
  }

  @override
  String qpTower(String n) {
    return '通关试炼塔第 $n 层';
  }

  @override
  String get qpViewRebirth => '查看轮回界面';

  @override
  String get hnFromAch => '来自成就';

  @override
  String hnQiTotal(String pct) {
    return '+$pct% 灵气';
  }

  @override
  String hnAll(String n, String of) {
    return '全部 · $n/$of';
  }

  @override
  String hnCatCount(String name, String n, String of) {
    return '$name $n/$of';
  }

  @override
  String get hnCatCultivation => '修炼';

  @override
  String get hnCatBody => '炼体';

  @override
  String get hnCatRebirth => '轮回';

  @override
  String get hnCatCombat => '战斗';

  @override
  String get hnCatGear => '装备';

  @override
  String get hnCatSkills => '技艺';

  @override
  String get hnCatCollection => '收藏';

  @override
  String get hnCatSocial => '社交';

  @override
  String get hnDone => '达成！';

  @override
  String hnActive(String bonus) {
    return '$bonus 生效中';
  }

  @override
  String get hnFooter => '成就加成永久有效，轮回后依然保留。全部合计可达 +300% 灵气。';

  @override
  String hnClaimLabel(String bonus) {
    return '领取：$bonus';
  }

  @override
  String get hnKindPermanent => '永久';

  @override
  String get hnKindBreakthrough => '突破';

  @override
  String get hnKindOnce => '一次性';

  @override
  String get hnKindUnlock => '解锁';

  @override
  String get hnTitles => '称号';

  @override
  String get hnTitleNone => '无称号';

  @override
  String get hnTitleOn => '佩戴中';

  @override
  String hnTitleEarned(String title) {
    return '新称号：$title';
  }

  @override
  String hnAchDone(String name) {
    return '成就：$name';
  }

  @override
  String get rkTitle => '排行';

  @override
  String get rkGlobal => '全服';

  @override
  String get rkTabRealm => '境界';

  @override
  String get rkTabPower => '战力';

  @override
  String get rkTabTower => '试炼塔';

  @override
  String rkSeason(String n) {
    return '第 $n 赛季';
  }

  @override
  String rkEndsIn(String time) {
    return '· $time后结束';
  }

  @override
  String get rkThisWeek => '本周';

  @override
  String rkResetsIn(String time) {
    return '· $time后重置';
  }

  @override
  String get rkAllTime => '历史';

  @override
  String get rkAllTimeSub => '· 曾达最高境界';

  @override
  String get rkOfflineTag => '· 离线';

  @override
  String rkRewards(String a, String b) {
    return '前 100：称号头像框 + <j>仙玉 ×$a</j> · 前 1,000：<j>仙玉 ×$b</j>';
  }

  @override
  String get rkRewardsRealm => '前 100：称号头像框';

  @override
  String get rkRewardsTower => '前 10：<j>塔主头像框</j> · 前 100：塔主称号';

  @override
  String get rkYou => '你';

  @override
  String rkToday(String n) {
    return '今日 ▲$n';
  }

  @override
  String get rkNoTitle => '无称号';

  @override
  String get rkFooter => '排名仅采用云端校验过的存档。好友筛选将随宗门开放。';

  @override
  String get rkLoading => '正在读取天榜…';

  @override
  String get rkLoadingSub => '你的成绩在下方。';

  @override
  String get rkOffline => '排行需要联网';

  @override
  String get rkOfflineSub => '你的成绩在下方。联网后即可加载榜单。';

  @override
  String get rkEmpty => '尚无人上榜';

  @override
  String get rkEmptySub => '下次云存档后你便会登上此榜。';

  @override
  String get rkEmptyTowerSub => '本周通关一层，下次云存档即可上榜。';

  @override
  String get rkPending => '正在核验你的最新进度';

  @override
  String get rkNameHidden => '名字已隐藏 · 点击修改';

  @override
  String rkYouLabel(String rank, String score) {
    return '你的排名：$rank，$score。点击修改你在榜上的名字。';
  }

  @override
  String get rkNameTitle => '你在榜上的名字';

  @override
  String get rkNameSub => '你的修士之名，显示在每个榜单上：2 到 16 个字符（可含空格、\' 和 -）。';

  @override
  String get rkNameField => '名字';

  @override
  String get rkNameSave => '保存';

  @override
  String get rkNameCancel => '取消';

  @override
  String get rkNameErrLength => '请输入 2 到 16 个字符';

  @override
  String get rkNameErrChars => '只能使用文字、空格、\' 和 -';

  @override
  String get rkNameErrBlocked => '此名字无法在排行榜上显示';

  @override
  String get rkNameErrOffline => '无法连通天道。请稍后再试。';

  @override
  String rkFloor(String n) {
    return '$n层';
  }

  @override
  String rkRowLabel(String rank, String name, String score) {
    return '第 $rank 名：$name，$score';
  }

  @override
  String get mlTitle => '邮件';

  @override
  String mlStatus(String u, String c) {
    return '$u 封未读 · $c 封待领';
  }

  @override
  String mlFrom(String who, String when) {
    return '来自$who · $when';
  }

  @override
  String mlAttachments(String n) {
    return '附件 · $n';
  }

  @override
  String mlExpiresIn(String t) {
    return '$t后过期';
  }

  @override
  String get mlVanish => '未领取的信件会连同礼物一起消失。';

  @override
  String get mlClaim => '领取';

  @override
  String mlClaimedAgo(String t) {
    return '$t领取';
  }

  @override
  String mlPage(String i, String n) {
    return '— $i / $n —';
  }

  @override
  String get mlEmpty => '暂无信件';

  @override
  String get mlEmptySub => '长老的馈赠、任务余奖与活动奖励都会送到这里。';

  @override
  String mlDaysAgo(String n) {
    return '$n 天前';
  }

  @override
  String get mlDayAgo => '1 天前';

  @override
  String mlHoursAgo(String n) {
    return '$n 小时前';
  }

  @override
  String get mlJustNow => '刚刚';

  @override
  String get mlUnread => '未读';

  @override
  String mlOpenLetter(String title) {
    return '打开信件：$title';
  }

  @override
  String get mlStones => '灵石';

  @override
  String mlJade(String n) {
    return '仙玉 ×$n';
  }

  @override
  String mlInsight(String n) {
    return '感悟 ×$n';
  }

  @override
  String get mlTemper => '淬体爆发';

  @override
  String get mlEarthGear => '地品装备一件';

  @override
  String get mlHeavenGear => '天品装备一件';

  @override
  String get mlSpiritSword => '灵品剑';

  @override
  String get mlEarthTalisman => '地品符箓';

  @override
  String mlKarma(String n) {
    return '因果 ×$n';
  }

  @override
  String qsRebirthUnclaimed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 份任务奖励未领取',
      one: '1 份任务奖励未领取',
    );
    return '$_temp0';
  }

  @override
  String get tapToGatherQi => '点击聚集灵气';

  @override
  String get tapToTrainFaster => '点击加速炼体';

  @override
  String get breakthrough => '突破';

  @override
  String get temperThrough => '突破';

  @override
  String toDestination(String target) {
    return '→ $target';
  }

  @override
  String zoneReset(String zone, int wins) {
    return '战败 · $zone重置为 0/$wins';
  }

  @override
  String get menu => '菜单';

  @override
  String get buyJade => '购买仙玉';

  @override
  String profileOpen(String name, String realm) {
    return '$name，$realm。打开角色总览';
  }

  @override
  String get railMap => '地图';

  @override
  String get railAlchemy => '炼丹';

  @override
  String get railGear => '装备';

  @override
  String get railPets => '灵宠';

  @override
  String get railMail => '邮件';

  @override
  String get railStarter => '新手礼';

  @override
  String get railQuests => '任务';

  @override
  String get railShop => '商店';

  @override
  String get railEvent => '活动';

  @override
  String get railRebirth => '轮回';

  @override
  String get railRanks => '排行';

  @override
  String get tagBestValue => '超值！';

  @override
  String get tagFree => '免费';

  @override
  String realmShort(String realm, String level) {
    return '$realm $level';
  }

  @override
  String lockedUntil(String system, String when) {
    return '$system，$when解锁';
  }

  @override
  String get comingSoonBody => '将在后续更新中开放。';

  @override
  String get nextGoal => '下个目标';

  @override
  String get goalGo => '出发！';

  @override
  String goalDefeatBoss(String boss) {
    return '击败\n$boss';
  }

  @override
  String goalClearZone(String zone, String map) {
    return '肃清$map\n$zone';
  }

  @override
  String goalReachBattle(String target) {
    return '达到$target\n即可开战';
  }

  @override
  String goalReachRealm(String realm) {
    return '达到\n$realm';
  }

  @override
  String goalReward(String n) {
    return '×$n';
  }

  @override
  String goalLabel(String goal, String progress) {
    return '下个目标：$goal，$progress。出发';
  }

  @override
  String qiPerSecond(String rate) {
    return '+$rate 灵气/秒';
  }

  @override
  String poolOfMax(String max) {
    return '/ $max';
  }

  @override
  String qiGaugeLabel(String current, String max) {
    return '灵气 $current，上限 $max';
  }

  @override
  String hpGaugeLabel(String current, String max) {
    return '气血 $current，上限 $max';
  }

  @override
  String meditateGroundLabel(String ground, String rate, String mult) {
    return '静修地：$ground，每秒 $rate 灵气，$mult。打开地图并筛选打坐地点';
  }

  @override
  String get breakthroughGlyph => '突破';

  @override
  String breakthroughLabel(String target) {
    return '突破至$target';
  }

  @override
  String get auto => '自动';

  @override
  String get autoOff => '自动关';

  @override
  String autoLabel(String state) {
    return '日程：$state';
  }

  @override
  String get routineOn => '运行中';

  @override
  String get routineOff => '已关闭';

  @override
  String get heroTapLabel => '你的修士。点击聚集灵气';

  @override
  String get tileBattle => '战斗';

  @override
  String get tileCultivate => '修炼';

  @override
  String get tileTrain => '炼体';

  @override
  String zoneChip(String map, String zone) {
    return '$map 区$zone';
  }

  @override
  String bossChip(String map) {
    return '$map首领';
  }

  @override
  String tileBattleLabel(String where) {
    return '战斗：$where';
  }

  @override
  String tileCultivateLabel(String ground, String mult) {
    return '修炼：$ground $mult';
  }

  @override
  String tileTrainLabel(String ground, String mult) {
    return '炼体：$ground $mult';
  }

  @override
  String get temperGlyph => '炼体';

  @override
  String temperLabel(String target) {
    return '突破至$target';
  }

  @override
  String layerOfNine(String n) {
    return '第 $n / 9 重';
  }

  @override
  String layerOfNineLabel(String n) {
    return '第 $n 重，共 9 重';
  }

  @override
  String temperRate(String rate) {
    return '+$rate/秒';
  }

  @override
  String temperRateLabel(String rate) {
    return '每秒淬体 $rate。点击查看来源明细';
  }

  @override
  String stageTempered(String stage) {
    return '$stage，已淬炼';
  }

  @override
  String stageCurrent(String stage) {
    return '$stage，当前阶段';
  }

  @override
  String stageNextLocked(String stage) {
    return '$stage，下一阶段，未解锁';
  }

  @override
  String get mortalBody => '凡体';

  @override
  String masteryChip(String level) {
    return '熟练$level';
  }

  @override
  String exerciseLabel(String name, String level) {
    return '$name，熟练度 $level';
  }

  @override
  String exerciseActiveLabel(String name, String level) {
    return '$name，修练中，熟练度 $level';
  }

  @override
  String get exerciseFocusSuffix => '此地专精此项锻炼：熟练度经验 +50%';

  @override
  String exerciseLocked(String name, String stage) {
    return '$name，$stage解锁';
  }

  @override
  String bathActiveChip(String mult, String min) {
    return '×$mult · $min分';
  }

  @override
  String bathActiveLabel(String name, String mult, String min) {
    return '$name生效中：淬体 ×$mult，剩余 $min 分钟';
  }

  @override
  String ownedChip(String n) {
    return '×$n';
  }

  @override
  String ownedLabel(String name, String n) {
    return '$name，持有 $n';
  }

  @override
  String bloodGateWarning(String name) {
    return '$name是下一阶突破所需之物。请留给关口。';
  }

  @override
  String trainGroundLabel(String ground, String mult) {
    return '演武场：$ground，淬体 $mult。打开地图并筛选炼体地点';
  }

  @override
  String get trainHeroTapLabel => '你的修士。点击加速炼体';

  @override
  String injuriesLabel(String n) {
    return '伤势 ×$n。点击查看每层及其计时';
  }

  @override
  String get chBack => '返回';

  @override
  String get chClose => '关闭';

  @override
  String get chNavOverview => '总览';

  @override
  String get chNavEquipment => '装备';

  @override
  String get chNavTechniques => '功法';

  @override
  String get chNavBag => '背包';

  @override
  String get chNavPets => '灵宠';

  @override
  String get chNavCosmetics => '外观';

  @override
  String chComingLater(String system) {
    return '$system：即将开放';
  }

  @override
  String get chEquipmentTitle => '装备';

  @override
  String get chCharacterTitle => '角色';

  @override
  String get chTechniquesTitle => '功法';

  @override
  String get chBagTitle => '背包';

  @override
  String get chPavilionTitle => '剑阁';

  @override
  String get chPowerWord => '战力';

  @override
  String chPowerLabel(String power) {
    return '战力 $power';
  }

  @override
  String get chLoadoutMeditate => '打坐';

  @override
  String get chLoadoutBattle => '战斗';

  @override
  String get chLoadoutTribulation => '天劫';

  @override
  String chLoadoutActive(String name) {
    return '$name配装，使用中';
  }

  @override
  String chLoadoutLocked(String name, String at) {
    return '$name配装，$at解锁';
  }

  @override
  String chLoadoutLabel(String name) {
    return '$name配装，点击换上，长按重命名或覆盖';
  }

  @override
  String chLoadoutWorn(String name) {
    return '$name配装';
  }

  @override
  String chLoadoutNew(String name) {
    return '$name已设 · 自动装备会填满';
  }

  @override
  String chLoadoutSheetTitle(String name) {
    return '$name配装';
  }

  @override
  String get chLoadoutName => '名称';

  @override
  String chLoadoutNameHint(String name) {
    return '$name';
  }

  @override
  String get chLoadoutWornNote => '正在穿戴：会随你装备的物品而变。';

  @override
  String chLoadoutHolds(String n, String prio) {
    return '存有 7 件中的 $n 件 · 优先$prio';
  }

  @override
  String get chLoadoutEmpty => '尚未使用：首次点击会复制当前穿戴。';

  @override
  String get chLoadoutOverwrite => '存入当前穿戴';

  @override
  String get chLoadoutSaved => '配装已保存';

  @override
  String get chLoadoutWear => '换上此套';

  @override
  String get chLoadoutAuto => '有备无患 · 用于';

  @override
  String get chLoadoutAutoOff => '因果天赋「有备无患」可按活动自动换套。';

  @override
  String get chLoadoutDone => '完成';

  @override
  String chLoadoutsLater(String at) {
    return '配装于 $at 开启';
  }

  @override
  String get chDamageCaps => '伤害';

  @override
  String get chSlotEmpty => '空';

  @override
  String chSlotEmptyLabel(String slot) {
    return '$slot：空';
  }

  @override
  String chSwordSlotLabel(String name, String rarity, String enh, String mult) {
    return '剑：$name，$rarity $enh，伤害 $mult';
  }

  @override
  String chArmorSlotLabel(String slot, String name, String enh, String stats) {
    return '$slot：$name $enh，$stats';
  }

  @override
  String chArmorRobeLine(String hp, String def) {
    return '+$hp 气血 · +$def 防御';
  }

  @override
  String chArmorBracersLine(String atk, String crit) {
    return '+$atk 攻击 · +$crit 暴击';
  }

  @override
  String chArmorBootsLine(String spd, String dodge) {
    return '+$spd 速度 · +$dodge 闪避';
  }

  @override
  String get chAccessories => '饰品';

  @override
  String chAccessoryLabel(String slot, String meta, String stats) {
    return '$slot：$meta，$stats';
  }

  @override
  String get chAccessoryEmpty => '空 · 饰品在战斗中掉落';

  @override
  String chPendantSlotOpens(String realm) {
    return '玉佩栏：$realm 1';
  }

  @override
  String chStatsOf(String n, String max) {
    return '$n / $max 条属性';
  }

  @override
  String chTierShort(String tier) {
    return 'T$tier';
  }

  @override
  String chItemLevel(String level) {
    return '$level级';
  }

  @override
  String chStatsCount(String n) {
    return '$n 条属性';
  }

  @override
  String get chPrioritise => '优先';

  @override
  String get chPrioQi => '灵气';

  @override
  String get chPrioBody => '炼体';

  @override
  String get chPrioDamage => '伤害';

  @override
  String get chPrioStones => '灵石';

  @override
  String chPrioritiseLabel(String name) {
    return '自动装备时优先$name';
  }

  @override
  String get chAutoEquipBest => '一键最佳';

  @override
  String chAutoEquipLabel(String name) {
    return '按$name自动装备最佳装备';
  }

  @override
  String chCompareLabel(String name) {
    return '$name：物品卡与对比';
  }

  @override
  String get chNewTag => '新';

  @override
  String chDroppedJustNow(String src) {
    return '$src · 刚刚';
  }

  @override
  String chReqOk(String realm) {
    return '需要$realm · 可以穿戴';
  }

  @override
  String chReqBlocked(String realm) {
    return '需要$realm · 尚不可';
  }

  @override
  String chRolledStats(String rarity) {
    return '随机属性 · 各项在$rarity区间中的位置';
  }

  @override
  String get chNoRolledStats => '仅固定属性';

  @override
  String get chComparedWithEquipped => '与已装备对比';

  @override
  String get chThisIsEquipped => '此件已装备';

  @override
  String get chNothingEquipped => '未装备';

  @override
  String chDeltaNew(String v) {
    return '新增 $v';
  }

  @override
  String chDeltaLost(String v) {
    return '失去 $v';
  }

  @override
  String chVerdictLoadout(String group) {
    return '$group配装：';
  }

  @override
  String chVerdictHp(String hp) {
    return '气血上限 $hp';
  }

  @override
  String chVerdictQiUp(String pct) {
    return '灵气加快 $pct';
  }

  @override
  String chVerdictQiDown(String pct) {
    return '灵气减慢 $pct';
  }

  @override
  String chVerdictTemperUp(String pct) {
    return '淬体加快 $pct';
  }

  @override
  String chVerdictTemperDown(String pct) {
    return '淬体减慢 $pct';
  }

  @override
  String chVerdictPower(String power) {
    return '战力 $power';
  }

  @override
  String get chVerdictSame => '无变化';

  @override
  String chVerdictBetterFor(String acts) {
    return '更利于$acts。';
  }

  @override
  String chVerdictWorseFor(String acts) {
    return '不利于$acts。';
  }

  @override
  String chVerdictMixed(String better, String worse) {
    return '利于$better，不利于$worse。';
  }

  @override
  String get chActBattle => '战斗';

  @override
  String get chActTrain => '炼体';

  @override
  String get chActMeditate => '打坐';

  @override
  String get chListAnd => '、';

  @override
  String get chListOr => '或';

  @override
  String get chEquip => '装备';

  @override
  String get chUnequip => '卸下';

  @override
  String get chEnhanceOne => '强化 +1';

  @override
  String chEnhanceLabel(String stones) {
    return '花费 $stones 灵石强化 +1';
  }

  @override
  String chEnhanceSuccess(String level) {
    return '已强化至 +$level';
  }

  @override
  String chEnhanceFail(String level) {
    return '锻打失败 · +$level';
  }

  @override
  String get chEnhanceShort => '灵石不足';

  @override
  String get chSalvage => '分解';

  @override
  String chSalvageLabel(String stones) {
    return '分解获得 $stones 灵石';
  }

  @override
  String chSalvageRefining(String n) {
    return '· $n 精炼石';
  }

  @override
  String get chSalvageEquipped => '请先卸下';

  @override
  String get chSalvageLocked => '已锁定的物品不会被分解';

  @override
  String get chLockItemLabel => '锁定此物品（锁定后不会被分解）';

  @override
  String get chReforgeLabel => '重铸一条属性（重铸 I）';

  @override
  String get chReforgeAtForge => '请到锻造处重铸';

  @override
  String get chCombatPower => '战力';

  @override
  String get chTitleCaps => '称号';

  @override
  String get chNoTitle => '尚无称号';

  @override
  String chTitleRowLabel(String title) {
    return '称号：$title。更换称号';
  }

  @override
  String get chTitlesLater => '称号可从天劫与成就中获得';

  @override
  String get chStatsTitle => '属性';

  @override
  String get chMultipliersTitle => '倍率';

  @override
  String get chStatHp => '气血';

  @override
  String get chStatQi => '灵气';

  @override
  String get chStatAtk => '攻击';

  @override
  String get chStatDef => '防御';

  @override
  String get chStatSpd => '速度';

  @override
  String get chStatCrit => '暴击';

  @override
  String get chStatDodge => '闪避';

  @override
  String get chStatCritDmg => '暴伤';

  @override
  String get chElementWord => '属性';

  @override
  String chBeatsElement(String element) {
    return '克$element';
  }

  @override
  String get chMultQi => '灵气速率';

  @override
  String get chMultTemper => '淬体';

  @override
  String get chMultDamage => '伤害';

  @override
  String get chMultStones => '灵石';

  @override
  String get chMultLife => '生活技能';

  @override
  String chSrcMethod(String pct) {
    return '心法 +$pct';
  }

  @override
  String chSrcSchool(String pct) {
    return '流派 +$pct';
  }

  @override
  String chSrcSchoolPartial(String n, String of, String element) {
    return '流派：$element $n / $of';
  }

  @override
  String chSrcTitle(String pct) {
    return '称号 +$pct';
  }

  @override
  String chSrcInjury(String mult) {
    return '伤势 $mult';
  }

  @override
  String chSrcRebirth(String mult) {
    return '轮回 $mult';
  }

  @override
  String get chSrcNone => '无加成';

  @override
  String get chSrcNoPendantStones => '玉佩无灵石属性';

  @override
  String get chSrcNoPendantLife => '玉佩无生活技能属性';

  @override
  String get chNoInjuries => '无伤势 · 所有倍率全效';

  @override
  String chInjuriesLine(String n) {
    return '伤势 ×$n · 受削弱的行以红色显示';
  }

  @override
  String chComprehensionLabel(String n) {
    return '领悟 $n';
  }

  @override
  String chFragmentsLabel(String n, String per) {
    return '秘籍残页 $n / $per：$per 页合成一本秘籍';
  }

  @override
  String chFragmentsNeed(String per) {
    return '需要 $per 张秘籍残页';
  }

  @override
  String chManualCombined(String name) {
    return '新秘籍：$name';
  }

  @override
  String get chMethodCaps => '修炼心法';

  @override
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  ) {
    return '修炼心法：$name，$element，$tier 阶，领悟等级 $level。更换心法';
  }

  @override
  String chQiBonusChip(String pct) {
    return '+$pct 灵气';
  }

  @override
  String chLevelShort(String level) {
    return '$level级';
  }

  @override
  String chToNextLevel(String have, String need, String next) {
    return '$have/$need 升至 $next 级';
  }

  @override
  String get chMaxLevel => '已满级';

  @override
  String chMethodSlot2(String at) {
    return '栏位 2 · $at';
  }

  @override
  String get chArtSlotsLabel => '武技栏，按此顺序施放';

  @override
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  ) {
    return '栏位 $n：$name，$element，$level 级，$cost 灵气，冷却 $cd 秒。长按切换模式';
  }

  @override
  String chArtSlotEmpty(String n) {
    return '栏位 $n：空。先选一门武技，再点此处';
  }

  @override
  String chArtSlotLocked(String n, String at) {
    return '栏位 $n 于 $at 开启';
  }

  @override
  String chSlotN(String n) {
    return '栏位 $n';
  }

  @override
  String get chSlotEmptyHint => '点击放入';

  @override
  String chReachAt(String at) {
    return '达到$at';
  }

  @override
  String chSecondsShort(String s) {
    return '$s 秒';
  }

  @override
  String get chModeBoss => '留给首领';

  @override
  String get chModeOff => '关闭';

  @override
  String chSchoolOf(String element) {
    return '$element系流派';
  }

  @override
  String chNOfM(String n, String m) {
    return '$n / $m';
  }

  @override
  String chSchoolEquipOnly(String element) {
    return '：只装备$element系武技，可得 ';
  }

  @override
  String chSchoolBonusText(String pct) {
    return '+$pct 伤害与灵气';
  }

  @override
  String get chSchoolNone => '装备带属性的心法即可开启流派';

  @override
  String chShowElement(String element) {
    return '显示$element';
  }

  @override
  String get chShowAll => '显示全部';

  @override
  String get chTabArts => '武技';

  @override
  String get chTabMethods => '心法';

  @override
  String chLearnedOf(String n, String total) {
    return '已学 $n / $total';
  }

  @override
  String get chLibraryLabel => '秘籍库';

  @override
  String get chEquippedShort => '装';

  @override
  String chTileLabel(String name, String level) {
    return '$name，$level级';
  }

  @override
  String chTileLocked(String name, String source) {
    return '$name，未解锁：$source';
  }

  @override
  String chSelectedLabel(String name) {
    return '已选：$name';
  }

  @override
  String chLevelCd(String level, String pct) {
    return '$level级 · 冷却 −$pct';
  }

  @override
  String chQiCostChip(String pct, String qi) {
    return '$pct · $qi 灵气';
  }

  @override
  String chCooldownChip(String s) {
    return '冷却 $s 秒';
  }

  @override
  String chLevelCost(String level, String comp) {
    return '$level级 · $comp';
  }

  @override
  String chLevelUpLabel(String level, String comp, String stones) {
    return '花费 $comp 领悟与 $stones 灵石升至 $level 级';
  }

  @override
  String chNeedComprehension(String n) {
    return '还需 $n 领悟';
  }

  @override
  String chNeedStones(String n) {
    return '还需 $n 灵石';
  }

  @override
  String chNeedJade(String n) {
    return '还需 $n 仙玉';
  }

  @override
  String get chMethodEquipped => '已装备';

  @override
  String get chEquipMethod => '装备';

  @override
  String chBagSlotsLabel(String used, String cap) {
    return '背包已用 $used / $cap 格。点击购买更多格子';
  }

  @override
  String chSlotsOf(String cap) {
    return '$cap 格';
  }

  @override
  String chSortLabel(String by) {
    return '排序：$by';
  }

  @override
  String chSortedBy(String by) {
    return '已按$by排序';
  }

  @override
  String get chSortNewest => '最新';

  @override
  String get chSortRarity => '品质';

  @override
  String get chSortSlot => '部位';

  @override
  String get chTabGear => '装备';

  @override
  String get chTabMaterials => '材料';

  @override
  String get chTabPills => '丹药';

  @override
  String get chTabEggs => '灵兽蛋';

  @override
  String chGridLabel(String n) {
    return '$n 件物品';
  }

  @override
  String chEggsEmpty(String at) {
    return '暂无灵兽蛋。$at开放灵宠后，灵兽蛋即可孵化。';
  }

  @override
  String get chBagEmpty => '空空如也。装备与材料会在战斗中掉落。';

  @override
  String get chEmptySlot => '空格';

  @override
  String chCellLabel(String name, String enh, String equipped, String locked) {
    return '$name$enh$equipped$locked';
  }

  @override
  String get chEquippedWord => '，已装备';

  @override
  String get chLockedWord => '已锁定';

  @override
  String get chAutoSalvage => '自动分解';

  @override
  String chAutoSalvageLabel(String state) {
    return '自动分解规则，$state。点击切换';
  }

  @override
  String chAutoSalvageRule(String rarity, String tiers) {
    return '$rarity及以下 · $tiers · 保留套装与锁定物品';
  }

  @override
  String chAutoSalvageLockedLine(String left, String done, String need) {
    return '再手动分解 $left 件即可解锁（$done/$need）';
  }

  @override
  String get chTiersAll => '所有阶';

  @override
  String get chTiersNone => '低于你的阶';

  @override
  String get chOn => '开';

  @override
  String get chOff => '关';

  @override
  String get chVsEquipped => '对比已装备';

  @override
  String get chEquippedNote => '已装备';

  @override
  String get chDetails => '详情';

  @override
  String get chMaterialHint => '用于制作、强化与突破。';

  @override
  String get chUseItem => '使用';

  @override
  String get chCannotUseNow => '无需恢复';

  @override
  String get chBagExpandTitle => '扩充背包';

  @override
  String chBagExpandBody(String n, String cap) {
    return '+$n 装备格（共 $cap 格）。';
  }

  @override
  String get chBagFullyExpanded => '背包已扩至上限。每突破一个大境界增加 10 格。';

  @override
  String chBagExpandAction(String n) {
    return '+$n 格';
  }

  @override
  String chBagExpandBuy(String price) {
    return '花费 $price 仙玉购买 10 个背包格';
  }

  @override
  String chPavilionLocked(String at) {
    return '剑阁于 $at 开放。';
  }

  @override
  String get chPavilionInfo => '双剑、飞剑与传说之剑无法购买：击败首领、通关秘境方能寻得。每 6 小时换货。';

  @override
  String get chNoSwordEquipped => '未装备剑';

  @override
  String get chPricesOnly => '差值以空手为基准';

  @override
  String chEquippedSword(String name) {
    return '已装备 · $name';
  }

  @override
  String chBaselineLine(String rarity, String mult) {
    return '$rarity · $mult 伤害 · 下方差值以此为基准';
  }

  @override
  String get chAlwaysInStock => '常驻货品';

  @override
  String get chRotatingStock => '轮换货品';

  @override
  String chRotatingLocked(String at) {
    return '轮换货品于 $at 开放。';
  }

  @override
  String get chNewStockIn => '距下次换货';

  @override
  String chHoursMinutes(String h, String m) {
    return '$h时$m分';
  }

  @override
  String chRefreshPrice(String jade) {
    return '刷新 · $jade';
  }

  @override
  String chRefreshesLeft(String left, String per) {
    return '今日 $left/$per';
  }

  @override
  String chRefreshLabel(String jade, String left, String per) {
    return '花费 $jade 仙玉立即刷新，今日剩余 $left/$per 次';
  }

  @override
  String get chRefreshNoneLeft => '今日刷新次数已用完';

  @override
  String chDamageMult(String mult) {
    return '$mult 伤害';
  }

  @override
  String chTraitLine(String type, String trait) {
    return '$type：$trait';
  }

  @override
  String chShortLine(String short, String where) {
    return '差 $short · $where ›';
  }

  @override
  String chFarmAt(String where) {
    return '前往$where刷取';
  }

  @override
  String get chBossWord => '首领';

  @override
  String get chCompare => '对比';

  @override
  String chCompareWith(String name) {
    return '将$name与你的剑对比';
  }

  @override
  String get chSoldOut => '已售';

  @override
  String chBuyFor(String price) {
    return '花费 $price 灵石购买';
  }

  @override
  String chStonesShort(String short) {
    return '灵石还差 $short';
  }

  @override
  String get chBagFullBuy => '背包已满';

  @override
  String chBoughtItem(String name) {
    return '已购买$name';
  }

  @override
  String get chSwitchSwordType => '切换剑类';

  @override
  String chStatShort(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'hp': '气血',
      'hpPct': '气血',
      'temperMult': '淬体',
      'temperPct': '淬体',
      'qiMult': '灵气',
      'maxQiPct': '灵气上限',
      'def': '防御',
      'defPct': '防御',
      'atk': '攻击',
      'atkPct': '攻击',
      'spd': '速度',
      'crit': '暴击',
      'critPct': '暴击',
      'critDmg': '暴伤',
      'critDmgPct': '暴伤',
      'dodge': '闪避',
      'dodgePct': '闪避',
      'dmg': '伤害',
      'dmgMult': '伤害',
      'stonesMult': '灵石',
      'healPct': '治疗',
      'btChance': '突破',
      'lifeMult': '生活',
      'dropRarity': '掉落',
      'artCostPct': '武技耗气',
      'injuryPct': '伤势',
      'piercePct': '破甲',
      'elemPct': '属性',
      'other': '属性',
    });
    return '$_temp0';
  }

  @override
  String get chLockedSuffix => '，已锁定';

  @override
  String get bvLoot => '战利品';

  @override
  String bvKills(String n, String zone) {
    return '击杀 $n · 区域 $zone';
  }

  @override
  String bvKillsDungeon(String n) {
    return '击杀 $n';
  }

  @override
  String get bvPerMin => '/分';

  @override
  String get bvPerHour => '/时';

  @override
  String get bvRetreat => '撤退';

  @override
  String bvKpmLabel(String v) {
    return '本区域每分钟击杀 $v';
  }

  @override
  String bvSphLabel(String v) {
    return '每小时 $v 灵石';
  }

  @override
  String bvDphLabel(String v) {
    return '每小时掉落 $v 件';
  }

  @override
  String bvRetreatLabel(String eta) {
    return '$eta后撤退：预计到达撤退点的时间';
  }

  @override
  String bvTimeLeftLabel(String t) {
    return '本轮剩余 $t';
  }

  @override
  String get bvSettingsLabel => '战斗设置：撤退点、续战点、灵气底线';

  @override
  String bvMapPillLabel(String map) {
    return '$map：打开关卡地图';
  }

  @override
  String bvRailZone(String zone, String name, String wins, String max) {
    return '区域 $zone $name，胜 $wins / $max';
  }

  @override
  String bvRailCleared(String list) {
    return '区域 $list 已肃清';
  }

  @override
  String get bvBossLocked => '首领未解锁';

  @override
  String get bvBossOpen => '首领已开启';

  @override
  String get bvBossBeaten => '首领已击败';

  @override
  String get bvBossAwaits => '首领候战';

  @override
  String bvMapCleared(String map) {
    return '$map已肃清';
  }

  @override
  String bvWaveOf(String wave, String max) {
    return '第 $wave/$max 波';
  }

  @override
  String get bvWaveBoss => '首领波';

  @override
  String get bvBossTag => '首领';

  @override
  String get bvChallenge => '挑战';

  @override
  String get bvFighting => '交战中';

  @override
  String bvBossBtnLocked(String boss) {
    return '$boss：先肃清区域 3';
  }

  @override
  String bvBossBtnReady(String boss) {
    return '挑战$boss';
  }

  @override
  String bvBossBtnFighting(String boss) {
    return '正在与$boss交战';
  }

  @override
  String bvBossBtnCooling(String boss, String time) {
    return '$boss于 $time后归来';
  }

  @override
  String bvArtReady(String name, String cost) {
    return '$name，就绪，消耗 $cost 灵气上限';
  }

  @override
  String bvArtCooling(String name, String secs, String cost) {
    return '$name，冷却中，$secs 秒，消耗 $cost 灵气上限';
  }

  @override
  String bvArtNoQi(String name, String cost) {
    return '$name，灵气不足，消耗 $cost 灵气上限';
  }

  @override
  String bvArtSlotLocked(String slot, String realm) {
    return '武技栏 $slot，$realm解锁';
  }

  @override
  String get bvArtEmpty => '空';

  @override
  String bvArtEmptyLabel(String slot) {
    return '武技栏 $slot，空';
  }

  @override
  String get bvMiss => '落空';

  @override
  String get bvDodge => '闪避';

  @override
  String get bvSubmerges => '潜入水中…';

  @override
  String get bvEmerges => '破水而出 · 冰冻！';

  @override
  String get bvPhase2 => '第二阶段';

  @override
  String get bvShieldBroken => '护盾已破！';

  @override
  String get bvInterrupted => '已打断！';

  @override
  String get bvEnraged => '狂暴了！';

  @override
  String bvBossSkill(String skill, String status) {
    return '$skill · $status';
  }

  @override
  String bvChannel(String skill) {
    return '$skill…';
  }

  @override
  String get bvAbsoluteZero => '绝对零度';

  @override
  String bvChannelLeft(String skill, String secs) {
    return '$skill $secs秒';
  }

  @override
  String get bvAdds => '援兵';

  @override
  String bvWave(String wave) {
    return '第 $wave 波';
  }

  @override
  String get bvElite => '精锐！';

  @override
  String get bvMiniBoss => '精英！';

  @override
  String get bvDungeonBoss => '首领！';

  @override
  String get bvStSlow => '减速';

  @override
  String get bvStStun => '眩晕';

  @override
  String get bvStFreeze => '冰冻';

  @override
  String get bvStArmorBreak => '碎甲';

  @override
  String get bvStPoison => '中毒';

  @override
  String get bvStBurn => '灼烧';

  @override
  String get bvStBleed => '流血';

  @override
  String get bvStShield => '护盾';

  @override
  String get bvStGuard => '守御';

  @override
  String get bvStRoot => '定身';

  @override
  String get bvStEnrage => '狂暴';

  @override
  String get bvStRooted => '定身';

  @override
  String get bvStFrozen => '冰冻';

  @override
  String get bvStStunned => '眩晕';

  @override
  String get bvSettingsTitle => '战斗设置';

  @override
  String bvSettingsSub(String map) {
    return '$map · 适用于所有地图';
  }

  @override
  String get bvClose => '关闭';

  @override
  String get bvRetreatPoint => '撤退点';

  @override
  String get bvRetreatHint => '撤退点：修士停止战斗以免陨落的气血百分比。';

  @override
  String get bvResumePoint => '续战点';

  @override
  String get bvResumeHint => '续战点：配合日程，修士会先炼体回到此气血再继续战斗。';

  @override
  String get bvQiFloor => '灵气底线';

  @override
  String get bvQiFloorHint => '灵气低于此值时停用武技。设为 100% 则战斗中从不消耗灵气。';

  @override
  String get bvHealPill => '疗伤丹自动服用';

  @override
  String get bvLabyrinthPaths => '迷宫岔路';

  @override
  String get bvPathsAuto => '自动选择';

  @override
  String get bvPathsChoose => '亲自选择';

  @override
  String bvHealPillRestores(String pct) {
    return '恢复 $pct% 气血上限。';
  }

  @override
  String bvInPouch(String n) {
    return '囊中 $n 枚';
  }

  @override
  String get bvRefillAlchemy => '可在丹炉补充。';

  @override
  String bvPctHp(String pct) {
    return '$pct 气血';
  }

  @override
  String bvPctQi(String pct) {
    return '$pct 灵气';
  }

  @override
  String bvBelowHp(String pct) {
    return '气血低于 $pct';
  }

  @override
  String get bvHealerNone => '治疗灵宠：暂无';

  @override
  String get bvHealerHint => '灵宠于元婴 1 解锁。治疗灵宠会在此显示「灵宠每分钟治疗约 X 气血」，并推迟你的撤退。';

  @override
  String bvSettingsEstimate(String eta, String kpm) {
    return '$eta后撤退 · 此设置下每分钟击杀 $kpm';
  }

  @override
  String get mpBack => '返回';

  @override
  String get mpPlane => '界域';

  @override
  String get mpMortalPlane => '凡界';

  @override
  String get mpImmortal => '仙界';

  @override
  String get mpImmortalLocked => '仙界，未解锁';

  @override
  String mpMoreRegions(String n) {
    return '云外尚有 $n 处地域';
  }

  @override
  String mpYouAreHere(String band) {
    return '$band · 你在此处';
  }

  @override
  String mpReach(String realm) {
    return '达到$realm';
  }

  @override
  String mpRegionHere(String name, String realm) {
    return '$name，$realm，你在此处';
  }

  @override
  String mpRegionCleared(String name, String realm) {
    return '$name，$realm，已肃清';
  }

  @override
  String mpRegionOpen(String name, String realm) {
    return '$name，$realm';
  }

  @override
  String mpRegionLocked(String name, String realm, String reach) {
    return '$name，$realm，未解锁：$reach';
  }

  @override
  String get mpBackToPlane => '返回凡界';

  @override
  String get mpAbout => '关于此地域';

  @override
  String get mpShow => '显示';

  @override
  String get mpFilterAll => '全部';

  @override
  String get mpFilterBattle => '战斗';

  @override
  String get mpFilterMeditate => '打坐';

  @override
  String get mpFilterTrain => '炼体';

  @override
  String mpMapsCount(String n) {
    return '$n 张地图';
  }

  @override
  String get mpCave => '洞窟';

  @override
  String get mpTomb => '古墓';

  @override
  String get mpValley => '山谷';

  @override
  String get mpGarden => '药园';

  @override
  String get mpLabyrinth => '迷宫';

  @override
  String get mpTower => '塔';

  @override
  String mpSitesHere(String n) {
    return '静修地 · 此处 $n 处';
  }

  @override
  String mpGroundsHere(String n) {
    return '演武场 · 此处 $n 处';
  }

  @override
  String mpBest(String name, String mult, String region) {
    return '你的最佳：$name $mult · $region';
  }

  @override
  String mpBestNoRegion(String name, String mult) {
    return '你的最佳：$name $mult';
  }

  @override
  String mpBestSiteLabel(String name, String mult, String region) {
    return '你的最佳静修地：$name，$mult，位于$region';
  }

  @override
  String mpBestGroundLabel(String name, String mult, String region) {
    return '你的最佳演武场：$name，$mult，位于$region';
  }

  @override
  String mpZoneProgress(String zone, String wins, String max) {
    return '区域 $zone · $wins/$max';
  }

  @override
  String get mpBossDefeated => '首领已击败';

  @override
  String mpDungeonEntries(String n, String max) {
    return '秘境 · $n/$max 次';
  }

  @override
  String mpTowerFloor(String n) {
    return '第 $n 层';
  }

  @override
  String get mpComingSoon => '敬请期待';

  @override
  String mpComingSoonLabel(String name) {
    return '$name，敬请期待';
  }

  @override
  String mpIsland(String name, String elem, String range, String zone) {
    return '$name，$elem，$range，区域 $zone';
  }

  @override
  String mpIslandLocked(String name, String elem, String range, String lock) {
    return '$name，$elem，$range，未解锁：$lock';
  }

  @override
  String mpDungeonLabel(String name, String n, String max) {
    return '$name，秘境，今日剩余 $n/$max 次';
  }

  @override
  String get mpSite => '静修地';

  @override
  String get mpGround => '演武场';

  @override
  String mpSiteKind(String elem) {
    return '静修地 · $elem';
  }

  @override
  String mpGroundPin(String name, String kind, String mult) {
    return '$name，$kind $mult';
  }

  @override
  String mpGroundPinSealed(String name, String kind, String mult, String lock) {
    return '$name，$kind $mult，已封印：$lock';
  }

  @override
  String mpRequires(String realm) {
    return '需达$realm';
  }

  @override
  String mpZoneLine(String zone, String name, String wins, String max) {
    return '区域 $zone · $name · $wins/$max 胜';
  }

  @override
  String get mpBoss => '首领';

  @override
  String get mpDefeatUnlocks => '击败解锁';

  @override
  String get mpAnd => '和';

  @override
  String get mpUnlocked => '新地域与修炼地已解锁';

  @override
  String get mpEnter => '进入';

  @override
  String mpEnterLabel(String map) {
    return '进入$map';
  }

  @override
  String mpKpm(String kpm) {
    return '约 $kpm 杀/分';
  }

  @override
  String mpPreviewLabel(String map) {
    return '$map预览';
  }

  @override
  String mpSealedDefeat(String boss, String map) {
    return '已封印 · 需在$map击败$boss';
  }

  @override
  String get mpUnlockedBy => '解锁条件';

  @override
  String get mpMinRealm => '最低境界';

  @override
  String get mpUpkeep => '维持';

  @override
  String mpYou(String realm) {
    return '· 你 $realm';
  }

  @override
  String get mpFree => '免费';

  @override
  String mpUpkeepPerHour(String stones) {
    return '$stones 灵石/时';
  }

  @override
  String get mpBase => '基础';

  @override
  String mpElemMatch(String elem) {
    return '$elem属性契合';
  }

  @override
  String get mpFocus => '专精';

  @override
  String get mpEffective => '实际';

  @override
  String mpOverBest(String name, String mult) {
    return '高于你的最佳：$name（$mult）';
  }

  @override
  String mpUnderBest(String name, String mult) {
    return '低于你的最佳：$name（$mult）';
  }

  @override
  String get mpYourBestSite => '你的最佳静修地';

  @override
  String get mpYourBestGround => '你的最佳演武场';

  @override
  String get mpMeditateHere => '在此打坐';

  @override
  String get mpTrainHere => '在此炼体';

  @override
  String get mpMeditatingHere => '正在此打坐';

  @override
  String get mpTrainingHere => '正在此炼体';

  @override
  String mpGoTo(String map) {
    return '前往$map';
  }

  @override
  String mpBackTo(String region) {
    return '返回$region';
  }

  @override
  String mpLiesBeyond(String map) {
    return '前方：$map';
  }

  @override
  String get mpCleared => '已通关';

  @override
  String get mpLocked => '未解锁';

  @override
  String get mpSealed => '已封印';

  @override
  String get mpClearZone3 => '通关区域 3 方可挑战';

  @override
  String get mpChallenge => '可以挑战';

  @override
  String get mpBossReady => '首领已现身';

  @override
  String mpRespawnsIn(String time) {
    return '$time后重生';
  }

  @override
  String mpLairLocked(String boss) {
    return '首领巢穴：$boss，未解锁，通关区域 3 方可挑战';
  }

  @override
  String mpLairOpen(String boss, String state) {
    return '首领巢穴：$boss，$state';
  }

  @override
  String mpSealedUntil(String boss) {
    return '封印中，直到$boss被击败';
  }

  @override
  String mpMoreWins(String n) {
    return '再胜 $n 场开启';
  }

  @override
  String mpZoneHere(String zone, String name, String wins, String max) {
    return '区域 $zone，$name，你在此处，$wins/$max 胜';
  }

  @override
  String mpZoneCleared(String zone, String name) {
    return '区域 $zone，$name，已通关';
  }

  @override
  String mpZoneLocked(String zone, String name, String n, String prev) {
    return '区域 $zone，$name，在区域 $prev 再胜 $n 场后开启';
  }

  @override
  String mpZoneTitle(String zone, String name) {
    return '区域 $zone · $name';
  }

  @override
  String mpZoneCardLabel(String zone, String name) {
    return '区域 $zone $name';
  }

  @override
  String mpWins(String wins, String max) {
    return '$wins/$max 胜';
  }

  @override
  String mpGearTier(String tier) {
    return '装备 T$tier';
  }

  @override
  String get mpKillsPerMin => '杀/分';

  @override
  String get mpStonesPerHour => '灵石/时';

  @override
  String get mpDropsPerHour => '掉落/时';

  @override
  String get mpBattleHere => '在此战斗';

  @override
  String mpBattleHereLabel(String zone) {
    return '在此战斗，区域 $zone';
  }

  @override
  String get mpAddRoutine => '+ 日程';

  @override
  String mpAddRoutineLabel(String zone) {
    return '将区域 $zone 加入日程';
  }

  @override
  String mpBossDefeatedName(String boss) {
    return '已击败$boss';
  }

  @override
  String get mpGroundUnlocked => '修炼地已解锁';

  @override
  String mpMapComplete(String map) {
    return '$map已通关';
  }

  @override
  String get mpUnlockedBang => '已解锁！';

  @override
  String get mpNewLand => '新地域显现';

  @override
  String mpNewLandLabel(String name) {
    return '新地域显现：$name';
  }

  @override
  String mpNewLandLine(String range, String elem, String boss) {
    return '$range · $elem · 首领：$boss';
  }

  @override
  String get mpFirstClearReward => '首通奖励';

  @override
  String mpSignatureDrop(String pct) {
    return '专属掉落 · $pct%';
  }

  @override
  String get mpTravelThere => '前往';

  @override
  String get mpKeepFarming => '继续刷怪';

  @override
  String get dnTitle => '秘境';

  @override
  String get dnBack => '返回';

  @override
  String dnRegionLine(String region, String n) {
    return '$region · 第 $n 地域';
  }

  @override
  String get dnThisWeek => '本周';

  @override
  String dnSurgeMonsters(String elem) {
    return '$elem属性妖兽';
  }

  @override
  String dnPlusAtk(String pct) {
    return '攻击 +$pct%';
  }

  @override
  String get dnSweepsToo => '（扫荡亦生效）';

  @override
  String dnAds(String n, String max) {
    return '广告 $n/$max';
  }

  @override
  String dnJadeEntry(String jade, String n, String max) {
    return '+1 次 $jade · $n/$max';
  }

  @override
  String dnBoss(String name) {
    return '首领 · $name';
  }

  @override
  String dnD1Desc(String waves, String mins, String elite) {
    return '$waves 波 + 首领 · $mins 分钟 · 第 $elite 波精英';
  }

  @override
  String get dnD2Desc => '剑意犹存 · 复制你最强的武技一次';

  @override
  String get dnD3Loot => '灵兽蛋 · 兽核';

  @override
  String dnSurgeChip(String pct) {
    return '激涌 攻击 +$pct%';
  }

  @override
  String get dnComingSoon => '将在后续更新开放';

  @override
  String get dnCondTomb => '剑圣古墓 第二阶已通关';

  @override
  String dnCondCave(String tier) {
    return '灵脉洞 第 $tier 阶已通关';
  }

  @override
  String dnFlyingChance(String pct) {
    return '飞剑 $pct%';
  }

  @override
  String get dnD3Desc => '每 15 秒召唤幼兽 · 每只幼兽叠加狂怒';

  @override
  String get dnTechniqueManual => '功法秘籍';

  @override
  String dnCondReach(String realm) {
    return '达到$realm';
  }

  @override
  String dnCondValley(String tier) {
    return '万兽谷 第 $tier 阶已通关';
  }

  @override
  String dnCondGarden(String tier) {
    return '药王园 第 $tier 阶已通关';
  }

  @override
  String get dnD4Loot => '魂莲 · 血参 · 种子';

  @override
  String get dnD5Loot => '道纹石 · 虚空石';

  @override
  String get dnD4Desc => '花开时回血 · 二阶段孢子毒云';

  @override
  String get dnD5Desc => '第 3、6 波后岔路 · 织者瞬移';

  @override
  String get dnForkTitle => '前路分岔';

  @override
  String dnForkAuto(String secs) {
    return '$secs 秒后自动';
  }

  @override
  String get dnPathTreasure => '宝藏';

  @override
  String dnPathTreasureSub(String pct) {
    return '战利品 +$pct% · 下一波更强';
  }

  @override
  String get dnPathRest => '休整';

  @override
  String dnPathRestSub(String pct) {
    return '气血与灵气 +$pct%';
  }

  @override
  String get dnPathShortcut => '捷径';

  @override
  String dnPathShortcutSub(String pct) {
    return '跳过一波 · 战利品 −$pct%';
  }

  @override
  String dnEggChance(String pct) {
    return '灵兽蛋 $pct%';
  }

  @override
  String get dnLoot => '战利品';

  @override
  String dnLootAt(String tier) {
    return '第 $tier 阶战利品';
  }

  @override
  String dnLootMult(String mult) {
    return '战利品 ×$mult';
  }

  @override
  String get dnFirstClear => '首通';

  @override
  String dnTierFirst(String tier) {
    return '第 $tier 阶首通';
  }

  @override
  String get dnTierGroup => '难度阶';

  @override
  String dnTierDone(String tier, String stars) {
    return '第 $tier 阶，已通关，$stars 星';
  }

  @override
  String dnTierSelectedDone(String tier, String stars) {
    return '第 $tier 阶，已选中，以 $stars 星通关';
  }

  @override
  String dnTierSelected(String tier, String mult) {
    return '第 $tier 阶，已选中，尚未通关，$mult';
  }

  @override
  String dnTierOpen(String tier) {
    return '第 $tier 阶';
  }

  @override
  String dnTierLocked(String tier, String req) {
    return '第 $tier 阶，$req解锁';
  }

  @override
  String dnEntriesLeft(String n, String max) {
    return '剩余 $n/$max 次';
  }

  @override
  String get dnAdEntry => '观看广告 +1 次';

  @override
  String get dnSweep => '扫荡';

  @override
  String dnSweepOnce(String tier) {
    return '扫荡第 $tier 阶一次，立即获得全部奖励';
  }

  @override
  String dnSweepHighest(String tier) {
    return '扫荡第 $tier 阶，你已通关的最高阶';
  }

  @override
  String get dnEnter => '进入';

  @override
  String dnTier(String tier) {
    return '第 $tier 阶';
  }

  @override
  String dnEnterTier(String tier) {
    return '进入第 $tier 阶';
  }

  @override
  String dnCardLabel(String name, String realm, String n, String max) {
    return '$name，$realm，剩余 $n/$max 次';
  }

  @override
  String dnLockedLabel(String name, String conditions) {
    return '$name，未解锁，$conditions';
  }

  @override
  String get dnPoolsLabel => '挑战消耗你当前的气血与灵气';

  @override
  String get dnHp => '气血';

  @override
  String get dnQi => '灵气';

  @override
  String get dnTrainFirst => '先去炼体';

  @override
  String get dnMeditateFirst => '先去打坐';

  @override
  String dnResetLine(String time) {
    return '次数于 $time 重置 · 秘境周末（周六至周日）：每个秘境 +1 次免费';
  }

  @override
  String get dnCleared => '秘境通关';

  @override
  String get dnRunEnded => '挑战结束';

  @override
  String get dnBackToDungeons => '返回秘境';

  @override
  String dnRunTimeLabel(String time) {
    return '用时 $time';
  }

  @override
  String dnStarsLabel(String n) {
    return '$n 星';
  }

  @override
  String get dnWaves => '波次';

  @override
  String get dnUnder90 => '90 秒内';

  @override
  String get dnOverHalf => '剩余过半';

  @override
  String dnWavesBoss(String n) {
    return '$n + 首领';
  }

  @override
  String dnWavesOf(String n, String max) {
    return '$n/$max';
  }

  @override
  String dnApplied(String bonus) {
    return '$bonus已生效';
  }

  @override
  String get dnSpiritStones => '灵石';

  @override
  String get dnJadeFirstClear => '仙玉 · 首通';

  @override
  String dnFirstClearTier(String tier) {
    return '首通 · 第 $tier 阶';
  }

  @override
  String dnFirstClearLabel(String tier) {
    return '第 $tier 阶首通奖励';
  }

  @override
  String get dnGuaranteedRare => '必得专属掉落表中的稀有物品：';

  @override
  String get dnAfterRun => '挑战后';

  @override
  String get dnPoolsAfter => '挑战后的气血与灵气';

  @override
  String dnLeft(String n) {
    return '剩余 $n';
  }

  @override
  String get dnSweepNote => '扫荡 = 全部奖励，无额外加成';

  @override
  String get dnAgain => '再来';

  @override
  String get dnAgainLabel => '再次挑战，消耗 1 次';

  @override
  String get dnOneEntry => '1 次';

  @override
  String get injuriesTitle => '伤势';

  @override
  String injQiDeviation(String n) {
    return '走火入魔 ×$n';
  }

  @override
  String injQiDeviationEffect(String mult, String pct) {
    return '灵气速率 ×$mult · 攻击 −$pct%';
  }

  @override
  String injInternal(String n) {
    return '内伤 ×$n';
  }

  @override
  String injInternalEffect(String mult, String pct) {
    return '淬体 ×$mult · 防御 −$pct%';
  }

  @override
  String injUseMending(String n) {
    return '服用续脉丹（$n）';
  }

  @override
  String get goalOpenMeridians => '打通你的\n经脉';

  @override
  String goalUnlockAt(String at, String name) {
    return '达到$at\n解锁$name';
  }

  @override
  String boostFull(String max) {
    return '已叠满 $max';
  }

  @override
  String get cosTitle => '外观';

  @override
  String get cosTabRobes => '法袍';

  @override
  String get cosTabAuras => '光环';

  @override
  String get cosTabPets => '灵宠外观';

  @override
  String get cosMale => '男';

  @override
  String get cosFemale => '女';

  @override
  String cosBodySelected(String body) {
    return '$body，已选中';
  }

  @override
  String get cosWearing => '穿戴中';

  @override
  String cosAuraOf(String realm) {
    return '$realm光环';
  }

  @override
  String get cosRealmNote => '法袍随境界变化，染色保留。';

  @override
  String get cosPlace => '云海峰';

  @override
  String cosHeroLabel(String name, String dye) {
    return '身着$dye法袍的$name';
  }

  @override
  String get cosDyes => '法袍染色';

  @override
  String cosDyesOwned(int n, int m) {
    return '已拥有 $n/$m · 仙玉染色世世保留';
  }

  @override
  String get cosEquip => '装备';

  @override
  String get cosEquipped => '已装备';

  @override
  String get cosAuras => '光环';

  @override
  String get cosAurasNote => '境界光环永久免费';

  @override
  String get cosSeeAll => '查看全部';

  @override
  String cosAwakened(String elem) {
    return '觉醒·$elem';
  }

  @override
  String get cosSets => '法袍套装';

  @override
  String get cosSetsNote => '覆盖境界法袍 · 不受染色影响';

  @override
  String get cosTrails => '剑痕';

  @override
  String get cosTrailsNote => '你的斩击与飞剑';

  @override
  String get cosFrames => '头像框';

  @override
  String get cosFramesNote => '头像框 + 名牌';

  @override
  String get cosNeverReturns => '绝不复刻';

  @override
  String cosOwnedNow(String name) {
    return '$name已归你所有';
  }

  @override
  String get cosPetsLocked => '元婴 1 开放';

  @override
  String cosSemWorn(String name) {
    return '$name；穿戴中';
  }

  @override
  String cosSemOwned(String name) {
    return '$name；已拥有';
  }

  @override
  String cosSemPrice(String name, int price) {
    return '$name；$price 仙玉';
  }

  @override
  String get evShort => '山门大典';

  @override
  String evDayOf(int day, int days) {
    return '第 $day/$days 天';
  }

  @override
  String evEnds(String left) {
    return '$left后结束';
  }

  @override
  String get evEndedShort => '已结束';

  @override
  String get evEnded => '活动已结束';

  @override
  String get evExSetName => '开山庆典';

  @override
  String get evExSetDesc => '法袍套装 · 男女皆有';

  @override
  String get evExFrameName => '开山元老头像框';

  @override
  String get evExFrameDesc => '头像框 + 名牌';

  @override
  String get evExAuraName => '宗门晨曦';

  @override
  String get evExAuraDesc => '光环 · 旭日环身';

  @override
  String get evExTrailName => '开山烟火';

  @override
  String get evExTrailDesc => '剑痕 · 烟火绽放';

  @override
  String evExLabel(String name, String desc) {
    return '$name，$desc，绝不复刻';
  }

  @override
  String evShopCost(String n) {
    return '$n · 活动商店';
  }

  @override
  String evWheelSure(String n) {
    return '转盘 · 第 $n 转必得';
  }

  @override
  String evWheelSure2(String a, String b) {
    return '转盘 · 第 $a 或 $b 转';
  }

  @override
  String get evOwned => '已拥有';

  @override
  String get evEarnTitle => '获取花灯';

  @override
  String get evEarnNote => '每日约 300';

  @override
  String evToday(int n) {
    return '今日 +$n';
  }

  @override
  String get evBattle => '战斗';

  @override
  String evBattleLine(int n, int wins) {
    return '+$n · $wins 胜';
  }

  @override
  String get evDailies => '每日任务';

  @override
  String evDailiesLine(int n, int done) {
    return '+$n · 已完成 $done/5';
  }

  @override
  String get evOffline => '离线';

  @override
  String evOfflineLine(int n, int h) {
    return '+$n · $h 小时';
  }

  @override
  String evSetIn(String have, String cost, int days) {
    return '$have / $cost · 约 $days 天可得法袍套装';
  }

  @override
  String evSetReady(String have, String cost) {
    return '$have / $cost · 法袍套装可兑换';
  }

  @override
  String get evShopTitle => '活动商店';

  @override
  String get evShopNote => '花灯兑换 · 亦可在商店 → 活动';

  @override
  String get evTileSet => '法袍\n套装';

  @override
  String get evTileFrame => '开派元老\n头像框';

  @override
  String get evTileToken => '转盘\n代币';

  @override
  String get evTileMats => '本阶\n材料';

  @override
  String get evTileStones => '灵石';

  @override
  String evMore(String n) {
    return '还差 $n';
  }

  @override
  String get evOnce => '限一次';

  @override
  String evPerDay(int n, int m) {
    return '今日 $n/$m';
  }

  @override
  String evTileLabel(String name, String cost, String lim) {
    return '$name，$cost 花灯，$lim';
  }

  @override
  String evWheelLabel(int tokens, int spins, int target) {
    return '福运转盘：免费代币 $tokens，第 $spins/$target 转';
  }

  @override
  String evWheelLine(int tokens, int spins, int target, String to) {
    return '代币 $tokens · 第 $spins/$target 转 $to';
  }

  @override
  String get evToTheAura => '可得光环';

  @override
  String get evToTheOther => '可得另一件';

  @override
  String evEndRules(String left) {
    return '<g>$left后结束。</g>未用的花灯将转为灵石；未用的转盘代币每枚折算 150 花灯。';
  }

  @override
  String evTopUpRule(String days, String jade, String lanterns, String n) {
    return '仅限最后 $days 天：$jade 仙玉 → $lanterns 花灯，每日最多 $n 次。';
  }

  @override
  String evTopUpLabel(int jade, int lanterns) {
    return '$jade 仙玉兑换 $lanterns 花灯';
  }

  @override
  String evTopUpLocked(String days) {
    return '兑换：最后 $days 天';
  }

  @override
  String get evFooter => '四件绝版奖励均为外观。绝不加战力，绝不复售。';

  @override
  String get evShortLanterns => '花灯不足';

  @override
  String get evSoldOut => '已售罄';

  @override
  String get evLanterns => '花灯';

  @override
  String get evStones => '灵石';

  @override
  String get evJade => '仙玉';

  @override
  String shBoostLive(String what, String left) {
    return '$what · 剩余 $left';
  }

  @override
  String shPer30m(String min) {
    return ' / $min 分钟';
  }

  @override
  String get skNote => '用仙玉代替观看广告。每日上限与广告相同且共用。';

  @override
  String get skOffline => '离线收益 2×';

  @override
  String get skBt => '突破几率 +10%';

  @override
  String get skDungeon => '秘境次数 +1';

  @override
  String get skQiSurge => '灵气激涌 · 2 小时内灵气 2×';

  @override
  String get skSpeedup => '杂役任务 −30 分钟';

  @override
  String get skChest => '每日宝箱';

  @override
  String skLeft(int n, int m) {
    return '今日剩余 $n/$m';
  }

  @override
  String skWhere(String where) {
    return '出现于$where';
  }

  @override
  String get skWhereOffline => '回归界面';

  @override
  String get skWhereBt => '突破时';

  @override
  String get skWhereDungeon => '秘境界面';

  @override
  String get whTitle => '福运转盘';

  @override
  String get whEventLine => '山门大典活动';

  @override
  String get whTokens => '代币';

  @override
  String whWheelLabel(String list) {
    return '福运转盘，8 种奖品及其概率：$list';
  }

  @override
  String get whAura => '光环';

  @override
  String get whTrail => '剑痕';

  @override
  String whLanternsX(int n) {
    return '花灯 ×$n';
  }

  @override
  String whStonesX(String n) {
    return '灵石 ×$n';
  }

  @override
  String whMaterialsX(int n) {
    return '材料 ×$n';
  }

  @override
  String whJadeX(int n) {
    return '仙玉 ×$n';
  }

  @override
  String get whSpin1 => '转 ×1';

  @override
  String get whSpin10 => '转 ×10';

  @override
  String whNTokens(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 枚代币',
      one: '1 枚代币',
    );
    return '$_temp0';
  }

  @override
  String whJadeCost(int n) {
    return '$n 仙玉';
  }

  @override
  String get whNoTokens => '无代币';

  @override
  String whJadeLine(int per, int used, int cap) {
    return '代币用尽：每转 $per 仙玉 · 今日仙玉转 $used/$cap';
  }

  @override
  String get whRegionLine => '你所在地区仅限免费代币';

  @override
  String get whRegionNoJade => '你所在地区不可用仙玉转：仅限免费代币';

  @override
  String whCapped(String n) {
    return '今日已用仙玉转 $n 次：明日再来';
  }

  @override
  String get whMilestones => '里程碑';

  @override
  String get whMilestonesNote => '每一转都计入，免费或仙玉皆可';

  @override
  String whSpinOf(int n, int m) {
    return '第 $n/$m 转';
  }

  @override
  String whM10(String n) {
    return '$n 花灯';
  }

  @override
  String whM25(int n) {
    return '$n 仙玉';
  }

  @override
  String whM25b(String n) {
    return '+ $n 灵石';
  }

  @override
  String get whM50 => '光环或剑痕';

  @override
  String get whM50b => '任选其一';

  @override
  String get whM100 => '另一件';

  @override
  String whM100b(String n) {
    return '≤ $n 仙玉';
  }

  @override
  String get whClaimed => '已领取';

  @override
  String whAtSpin(int n) {
    return '第 $n 转';
  }

  @override
  String whChoiceLabel(String spin, String name) {
    return '第 $spin 转获得$name；点击切换';
  }

  @override
  String whChoiceSet(String spin, String name) {
    return '第 $spin 转将获得$name';
  }

  @override
  String get whOdds => '概率';

  @override
  String get whOddsTitle => '概率 · 全部奖品';

  @override
  String whGuarantee(String n) {
    return '第 $n 转保底';
  }

  @override
  String whGuaranteeLine(String n) {
    return '从零代币起最多 $n 仙玉';
  }

  @override
  String get whEveryPrize => '全部奖品与概率';

  @override
  String whSum(String pct) {
    return '合计 $pct';
  }

  @override
  String whFooter(String n) {
    return '绝不含战力、灵气、境界或因果。已拥有的大奖将折为 $n 花灯。';
  }

  @override
  String whOddsRules(String m10, int m25, String dup, int per, int cap) {
    return '每一转（免费或仙玉）都计入里程碑：10 转 → $m10 花灯，25 转 → $m25 仙玉 + 灵石，50 转 → 你选的大奖，100 转 → 另一件。已拥有的大奖将折为 $dup 花灯。免费代币用尽后才可用仙玉：每转 $per 仙玉，每日最多 $cap 次，比利时与荷兰不可用。奖品绝不含战力装备、灵气、境界或因果。';
  }

  @override
  String get kmTitle => '前世天赋';

  @override
  String kmSub(String earned, String spent, String life) {
    return '因果 · 获得 $earned · 花费 $spent · 第 $life 世';
  }

  @override
  String get kmKarma => '因果';

  @override
  String kmKarmaLabel(String n) {
    return '可用因果 $n';
  }

  @override
  String get kmDao => '道';

  @override
  String get kmBody => '体';

  @override
  String get kmFortune => '福缘';

  @override
  String get kmBranches => '天赋分支';

  @override
  String kmBranchLabel(String branch) {
    return '$branch分支';
  }

  @override
  String kmRanks(String n) {
    return '$n 级';
  }

  @override
  String get kmRank1 => '1 级';

  @override
  String kmBranchTotal(String branch, String n, String k) {
    return '$branch · $n 项天赋\n共 $k 因果';
  }

  @override
  String kmRankOf(String r, String m) {
    return '等级 <w>$r</w> / $m';
  }

  @override
  String kmNeeds(String name, String r) {
    return '需$name $r';
  }

  @override
  String kmNeedsOne(String name) {
    return '需$name';
  }

  @override
  String kmLearn(String n) {
    return '领悟 · $n';
  }

  @override
  String get kmLearned => '已领悟';

  @override
  String get kmLocked => '未解锁';

  @override
  String kmLearnLabel(String name, String n) {
    return '花费 $n 因果领悟$name';
  }

  @override
  String kmNotEnough(String n) {
    return '还需 $n 因果';
  }

  @override
  String kmLearnedToast(String name, String r) {
    return '$name · $r 级';
  }

  @override
  String kmRespecFree(String jade) {
    return '重置 · 首次<j>免费</j>，之后 $jade 仙玉';
  }

  @override
  String kmRespecJade(String jade) {
    return '重置 · $jade 仙玉';
  }

  @override
  String get kmRespecToken => '重置 · 轮回令';

  @override
  String get kmRespecConfirm => '再次点击确认重置';

  @override
  String kmRespecDone(String n) {
    return '天赋已返还 · +$n 因果';
  }

  @override
  String get kmRespecNone => '没有可返还的天赋';

  @override
  String get kmRespecShort => '仙玉不足';

  @override
  String kmNextRebirth(String n) {
    return '下次轮回 +$n 因果';
  }

  @override
  String kmFooter(String list) {
    return '因果永不重置，仙玉无法购买 · 已有天赋：$list';
  }

  @override
  String get kmFooterNone => '因果永不重置，仙玉无法购买';

  @override
  String kmOwnedGroup(String list, String branch) {
    return '$list（$branch）';
  }

  @override
  String kmOpens(String r, String name, String what) {
    return '$r 级开启<l>$name</l>：$what';
  }

  @override
  String kmTotalNote(String m, String k) {
    return '$m 级 · 共 $k 因果';
  }

  @override
  String kmTotalNote1(String k) {
    return '仅 1 级 · $k 因果';
  }

  @override
  String kmNodeLabel(String name, String r, String m, String cost) {
    return '$name，$r/$m 级，每级 $cost 因果';
  }

  @override
  String kmNodeLocked(String name, String need, String cost) {
    return '$name，未解锁，$need，$cost 因果';
  }

  @override
  String kmSelected(String name) {
    return '已选天赋：$name';
  }

  @override
  String get kmDLingeringQi => '每级<j>灵气速率 +5%</j>，适用于所有活动与每一世。';

  @override
  String get kmWLingeringQi => '灵气更快';

  @override
  String get kmDSteadyPalm =>
      '每级<j>点击收益 +25%</j>：每次点击你的修士可获得 1.25 秒的速率，<g>4 级时达 2 秒</g>。对灵气和淬体均有效。';

  @override
  String get kmWSteadyPalm => '点击更强';

  @override
  String get kmDStillWaters =>
      '回满更快：池子<g>未满</g>时，每级<j>灵气速率与淬体 +15%</j>。成长不受影响。';

  @override
  String get kmWStillWaters => '回满更快';

  @override
  String get kmDDaoHeart => '每次境界关口判定，每级<j>灵气突破几率 +5%</j>。';

  @override
  String get kmWDaoHeart => '突破几率 +5%';

  @override
  String get kmDReincarnatedProdigy => '新一世从<j>气海 9</j>起步，跳过开局境界，且<g>池子全满</g>。';

  @override
  String get kmWReincarnatedProdigy => '从气海 9 起步';

  @override
  String get kmDTribulationScar => '每级<j>天劫伤害 −10%</j>。';

  @override
  String get kmWTribulationScar => '天劫更温和';

  @override
  String get kmDBornAtFoundation => '新一世从<j>筑基 1</j>起步（取代转世天骄），且<g>池子全满</g>。';

  @override
  String get kmWBornAtFoundation => '从筑基起步';

  @override
  String get kmDHeavensFavor => '每级<j>今后轮回收益 +10%</j>：即之后每次轮回的灵气与炼体倍率。';

  @override
  String get kmWHeavensFavor => '轮回收益更高';

  @override
  String get kmDMuscleMemory => '每级所有练功<j>熟练度经验 +5%</j>。';

  @override
  String get kmWMuscleMemory => '熟练更快';

  @override
  String get kmDIronWill => '每级<j>淬体 +5%</j>。';

  @override
  String get kmWIronWill => '淬体更快';

  @override
  String get kmDBattleInstinct => '每级战斗中<j>攻击与防御 +5%</j>。';

  @override
  String get kmWBattleInstinct => '战斗更强';

  @override
  String get kmDQuickRecovery => '每级每层伤势持续时间<j>减少 1 分钟</j>（5 → 4 → 3 分钟）。';

  @override
  String get kmWQuickRecovery => '伤势更短';

  @override
  String get kmDBloodlineAwakening => '兽血爆发<j>+50%</j>。';

  @override
  String get kmWBloodlineAwakening => '兽血更强';

  @override
  String get kmDSecondTrainingSlot => '炼体时可<j>同时进行 2 项练功</j>。';

  @override
  String get kmWSecondTrainingSlot => '同时 2 项练功';

  @override
  String get kmDRebornBody => '新一世起步即<j>铜皮圆满</j>：铁骨第 1 重，且<g>气血全满</g>。';

  @override
  String get kmWRebornBody => '从铁骨起步';

  @override
  String get kmDMerchantsMemory => '轮回时每级<j>多保留 5% 灵石</j>（10% → 最多<g>35%</g>）。';

  @override
  String get kmWMerchantsMemory => '保留更多灵石';

  @override
  String get kmDDisciplinedRoutine =>
      '<j>日程 +1 步</j>（3 → 4，再到 5），并为每一步解锁<g>计时 / 气血 / 灵气条件</g>，你的循环便可设为“炼体至气血全满，打坐 1 小时”。';

  @override
  String get kmWDisciplinedRoutine => '更多日程步骤';

  @override
  String get kmDLuckyStar => '每级地图妖兽<j>稀有掉落几率 +3%</j>。';

  @override
  String get kmWLuckyStar => '更多稀有掉落';

  @override
  String get kmDMapMemory =>
      '地图解锁及其<j>静修地与演武场</j>在轮回后保留。每处修炼地仍需<g>最低境界</g>；维持费照常。';

  @override
  String get kmWMapMemory => '地图保持开放';

  @override
  String get kmDLongMeditation => '<j>离线上限 +2 小时</j>：闭关收益更持久。';

  @override
  String get kmWLongMeditation => '离线 +2 小时';

  @override
  String get kmDDungeonSweeper => '前世已通关的秘境阶数可<j>立即扫荡</j>。';

  @override
  String get kmWDungeonSweeper => '扫荡前世阶数';

  @override
  String get kmDBondedWeapon => '你装备的武器<j>无视境界要求</j>。';

  @override
  String get kmWBondedWeapon => '武器无视境界';

  @override
  String get kmDExtraHands => '生活技能<j>杂役位 +1</j>。';

  @override
  String get kmWExtraHands => '杂役位 +1';

  @override
  String get kmDBiggerQueue => '生活技能任务队列增至<j>5</j>。';

  @override
  String get kmWBiggerQueue => '5 项任务队列';

  @override
  String get kmDPreparedMind => '活动切换时（战斗 / 打坐 / 炼体）<j>自动切换配装</j>。';

  @override
  String get kmWPreparedMind => '配装随活动切换';

  @override
  String get twTitle => '试炼塔';

  @override
  String twYouFloor(String floor) {
    return '你，第 $floor 层';
  }

  @override
  String get twReset => '重置';

  @override
  String twResetLabel(String t) {
    return '$t后每周重置';
  }

  @override
  String get twFloor => '层';

  @override
  String get twBestWeek => '本周最佳';

  @override
  String get twCheckpoint => '存档点';

  @override
  String twFloorPower(String m) {
    return '每层战力 $m';
  }

  @override
  String get twNext => '下一层 · ';

  @override
  String twFloorN(String n) {
    return '第 $n 层';
  }

  @override
  String twFoes(String type, String elem, String n) {
    return '$type · $elem · $n 个敌人';
  }

  @override
  String twFoe1(String type, String elem) {
    return '$type · $elem · 1 个敌人';
  }

  @override
  String twBossFoe(String elem) {
    return '首领 · $elem · 1 个敌人';
  }

  @override
  String twPreviewLabel(String n, String name, String k) {
    return '下一层预览：第 $n 层，$name ×$k';
  }

  @override
  String twRecommended(String n) {
    return '推荐战力 <g>$n</g>';
  }

  @override
  String twYoursLow(String n) {
    return '你的 <r>$n</r>';
  }

  @override
  String twYoursOk(String n) {
    return '你的 <j>$n</j>';
  }

  @override
  String get twSafe => '稳妥';

  @override
  String get twRisky => '危险';

  @override
  String twBossChip(String f, String name) {
    return '$f · $name';
  }

  @override
  String get twChest => '每周宝箱';

  @override
  String get twChestSub => '按最高层 · 重置时领取';

  @override
  String get twChestLabel => '按本周最高层发放的每周宝箱';

  @override
  String twJade(String n) {
    return '$n 仙玉';
  }

  @override
  String twFrag(String n) {
    return '$n 残页';
  }

  @override
  String get twEgg => '灵兽蛋';

  @override
  String get twClaimed => '已领取';

  @override
  String twBoard(String realm) {
    return '排行榜 · $realm组';
  }

  @override
  String get twBoardSub => '100 人中前 10 名获塔主头像框 · 同层按最快通关排名';

  @override
  String twBoardLabel(String realm) {
    return '排行榜：$realm组';
  }

  @override
  String get twLeaderboards => '排行榜';

  @override
  String get twPoolsLabel => '以当前的气血与灵气攀登';

  @override
  String get twMeditateFirst => '先去打坐';

  @override
  String get twTrainFirst => '先去炼体';

  @override
  String get twChallenge => '挑战';

  @override
  String twChallengeSub(String n) {
    return '第 $n 层 · 一战';
  }

  @override
  String get twClimb => '攀登';

  @override
  String get twClimbSub => '直到落败';

  @override
  String get twClimbLabel => '攀登：逐层自动战斗，直到首次落败';

  @override
  String twFooter(
    String every,
    String pct,
    String min,
    String f,
    String jade,
    String n,
  ) {
    return '每 $every 层恢复 $pct% 气血与灵气 · 落败会受内伤（$min 分钟）· 首通第 $f 层：$jade 仙玉 + 精炼石 ×$n';
  }

  @override
  String twCleared(String n) {
    return '第 $n 层已通关';
  }

  @override
  String twClimbed(String a, String b) {
    return '第 $a–$b 层已通关';
  }

  @override
  String twLost(String n) {
    return '败于第 $n 层 · 内伤';
  }

  @override
  String twStones(String n) {
    return '+$n 灵石';
  }

  @override
  String get mfTitle => '记忆碎片';

  @override
  String get mfSub => '前世手记 · 每个境界一段记忆';

  @override
  String mfCount(String n, String m) {
    return '$n / $m';
  }

  @override
  String get mfRemembered => '已忆起';

  @override
  String mfNext(String realm) {
    return '下一段：达到<w>$realm</w>';
  }

  @override
  String get mfAll => '所有记忆均已忆起';

  @override
  String mfFragment(String n) {
    return '碎片 $n';
  }

  @override
  String mfNewest(String n, String realm) {
    return '碎片 $n · $realm · 最新';
  }

  @override
  String mfOpenLabel(String n, String realm) {
    return '碎片 $n · $realm';
  }

  @override
  String mfRememberedAt(String realm) {
    return '于$realm突破时忆起';
  }

  @override
  String get mfReplay => '重温记忆';

  @override
  String mfPath(String n) {
    return '修仙之路任务<b>第 $n 章</b>承接这段记忆。';
  }

  @override
  String mfLocked(String realm) {
    return '达到$realm后忆起';
  }

  @override
  String mfLockedLabel(String n, String realm) {
    return '碎片 $n，未解锁：需达到$realm';
  }

  @override
  String get mfLast => '最后的记忆在飞升之后';

  @override
  String get mfUnwritten => '这段记忆仍然模糊。';

  @override
  String get inSkip => '跳过';

  @override
  String get inLine1 => '“昔日，我曾立于天下之巅……”';

  @override
  String get inLine2 => '“……直到最信任之人从背后出手。”';

  @override
  String get inLine3a => '“这具身体……如此孱弱。”';

  @override
  String get inLine3b => '“但我记得一切。”';

  @override
  String get inTapContinue => '点击继续';

  @override
  String get inPlace => '清晨 · 山村茅屋 · 开脉 1';

  @override
  String get inPastTitle => '[前世称号]';

  @override
  String get inGame => '放置修仙';

  @override
  String get inTagline => '再登巅峰';

  @override
  String get inTapMeridians => '点击打通经脉';

  @override
  String get ptTitle => '灵宠';

  @override
  String get ptActiveChip => '出战 · 与你并肩作战';

  @override
  String get ptPassiveSlots => '辅助位';

  @override
  String ptSlotN(String n) {
    return '$n 号位';
  }

  @override
  String ptReach(String at) {
    return '达到$at';
  }

  @override
  String get ptEmpty => '空';

  @override
  String get ptRoster => '图鉴';

  @override
  String ptOfTotal(String total) {
    return '/ $total';
  }

  @override
  String get ptIncubator => '孵化炉';

  @override
  String get ptIncubatorPlace => '放入灵兽蛋';

  @override
  String ptLv(String n) {
    return '$n 级';
  }

  @override
  String ptStageEl(String stage, String element) {
    return '$stage 阶 · $element';
  }

  @override
  String ptBond(String n) {
    return '羁绊 $n';
  }

  @override
  String get ptHealer => '治疗';

  @override
  String ptAssistStage(String mult, String stage) {
    return '援护 $mult · $stage 阶';
  }

  @override
  String ptEvery(String s) {
    return '每 $s 秒';
  }

  @override
  String ptHeals(String pct, String perMin) {
    return '战斗中治疗<j>$pct气血上限</j>，约<j>$perMin 气血/分</j>。';
  }

  @override
  String ptHealsYou(String pct, String perMin) {
    return '战斗中为你治疗<j>$pct气血上限</j>，约<j>$perMin 气血/分</j>';
  }

  @override
  String get ptPushesBack => '推后你的撤退线。';

  @override
  String ptShieldLine(String pct) {
    return '嘲讽并为你提供<j>$pct气血上限</j>的护盾（8 秒）。';
  }

  @override
  String get ptRootLine => '使敌人定身 3 秒。';

  @override
  String ptRoarLine(String pct) {
    return '你的攻击<j>+$pct</j>，持续 5 秒。';
  }

  @override
  String get ptPoisonLine => '使敌人中毒：每秒损失 2% 气血上限，持续 6 秒。';

  @override
  String ptDefDownLine(String pct) {
    return '敌人<j>防御 −$pct</j>，持续 6 秒。';
  }

  @override
  String ptDmgLine(String pct, String power, String status) {
    return '造成其援护战力（<j>$power</j>）<j>$pct</j>的伤害$status。';
  }

  @override
  String get ptPlusBurn => ' + 灼烧';

  @override
  String get ptPlusSlow => ' + 减速';

  @override
  String get ptPlusFreeze => ' + 冰冻几率';

  @override
  String ptPity(String boss) {
    return '捕获保底 · $boss';
  }

  @override
  String ptDoubleAt(String n) {
    return '$n 时 ×2';
  }

  @override
  String get ptTagActive => '出战';

  @override
  String get ptTagPassive => '辅助';

  @override
  String get ptTagEvolve => '可进化！';

  @override
  String get ptNoPets => '尚无灵宠。在孵化炉孵化灵兽蛋，或从首领处捕获。';

  @override
  String get ptNoActive => '没有出战灵宠。打开一只灵宠并选择出战。';

  @override
  String get ptNoRestingPets => '每只灵宠都已有位置。';

  @override
  String get ptNoEggs => '灵兽蛋掉落于万兽谷';

  @override
  String get ptLockedToast => '灵宠于元婴 1 开放';

  @override
  String ptIncubatorBody(String tier, String time) {
    return 'T$tier 灵兽蛋将在<b>$time</b>后孵化。';
  }

  @override
  String ptIncubatorLabel(String tier, String time) {
    return '孵化炉：一枚 $tier 阶灵兽蛋将在 $time 后孵化';
  }

  @override
  String get ptSpeedAd => '观看广告 · −30 分钟';

  @override
  String ptSpeedJade(String n) {
    return '$n 仙玉 · −30 分钟';
  }

  @override
  String ptAdsLeft(String n) {
    return '今日剩余 $n';
  }

  @override
  String ptActiveLabel(String name, String level) {
    return '出战灵宠：$name，$level 级。打开详情';
  }

  @override
  String ptSlotLockedLabel(String n, String at) {
    return '辅助位 $n：未解锁，$at解锁';
  }

  @override
  String ptSlotEmptyLabel(String n) {
    return '辅助位 $n：空，选择一只灵宠';
  }

  @override
  String ptPassiveLabel(String slot, String name, String level, String line) {
    return '辅助位 $slot：$name，$level 级，$line';
  }

  @override
  String ptTileLabel(String name, String level, String rarity) {
    return '$name，$level 级，$rarity';
  }

  @override
  String ptUndiscoveredLabel(String name, String source) {
    return '$name，未发现：$source';
  }

  @override
  String get ptStatQi => '灵气';

  @override
  String get ptStatHp => '气血';

  @override
  String get ptStatAtk => '攻击';

  @override
  String get ptStatDef => '防御';

  @override
  String get ptStatSpd => '速度';

  @override
  String get ptStatDodge => '闪避';

  @override
  String get ptStatCrit => '暴击';

  @override
  String get ptStatCritDmg => '暴伤';

  @override
  String get ptStatTemper => '淬体';

  @override
  String get ptStatFarming => '种植速度';

  @override
  String get ptStatMining => '采矿速度';

  @override
  String get ptStatFishing => '垂钓速度';

  @override
  String get ptStatAlchemy => '炼丹速度';

  @override
  String get ptStatMaxQi => '灵气上限';

  @override
  String get ptStatOffline => '离线战斗效率';

  @override
  String get ptStatStones => '灵石收益';

  @override
  String get ptStatAll => '全属性';

  @override
  String get ptStatLightning => '雷抗';

  @override
  String get ptBackToPets => '返回灵宠';

  @override
  String get ptNotOwned => '你尚未拥有这只灵宠。';

  @override
  String get ptLine => '血脉';

  @override
  String ptStageOf(String n) {
    return '第 $n/3 阶';
  }

  @override
  String ptLineOf(String name) {
    return '$name血脉';
  }

  @override
  String ptFrom(String tier, String source) {
    return 'T$tier · $source';
  }

  @override
  String get ptSrcEgg => '来自万兽谷灵兽蛋';

  @override
  String ptSrcCapture(String boss) {
    return '捕获自$boss';
  }

  @override
  String get ptSrcD6 => '来自龙宫';

  @override
  String ptBondOf(String n, String max) {
    return '羁绊 $n / $max';
  }

  @override
  String ptBondPassive(String pct) {
    return '辅助 +$pct%';
  }

  @override
  String ptStageLabel(String stage, String name, String state) {
    return '$stage 阶：$name，$state';
  }

  @override
  String get ptCurrent => '当前';

  @override
  String get ptDone => '已完成';

  @override
  String get ptLocked => '未解锁';

  @override
  String get ptRoleActive => '出战';

  @override
  String get ptRolePassive => '辅助';

  @override
  String get ptRoleRest => '休息';

  @override
  String get ptNoSlot => '没有空闲辅助位';

  @override
  String ptXpOf(String a, String b) {
    return '$a / $b 经验';
  }

  @override
  String ptXpToLv(String xp, String level) {
    return '距 $level 级还需 $xp 经验';
  }

  @override
  String ptStageCap(String level) {
    return '本阶上限 $level 级';
  }

  @override
  String get ptAtCap => '本阶上限';

  @override
  String get ptEvolveToGrow => '进化以继续成长';

  @override
  String ptAssistRole(String role) {
    return '援护 · $role';
  }

  @override
  String get ptPassive => '辅助';

  @override
  String ptPassiveFrom(String mult, String levels) {
    return '阶数 $mult · 等级 +$levels%';
  }

  @override
  String get ptAnySlot => '任意位置皆生效';

  @override
  String get ptRestNote => '放入位置方可生效';

  @override
  String get ptFeed => '喂养';

  @override
  String ptFeedLine(String food, String n, String xp, String level) {
    return '$food ×$n → <j>+$xp 经验</j> · 升至<b>$level 级</b>';
  }

  @override
  String get ptCapMark => '（上限）';

  @override
  String get ptFoodRule => '高于灵宠阶数的食物：经验 +50% · 兽核按同阶食物的 25% 计';

  @override
  String ptFoodRuleBonus(String food, String pet) {
    return 'T$food 食物喂 T$pet 灵宠：经验 +50% · 兽核按同阶食物的 25% 计';
  }

  @override
  String ptFoodLabel(String food, String n, String xp) {
    return '$food，拥有 $n，+$xp 经验';
  }

  @override
  String get ptFewer => '减少';

  @override
  String get ptMore => '增加';

  @override
  String ptEvolveTo(String name) {
    return '进化 → $name';
  }

  @override
  String ptStageN(String n) {
    return '$n 阶';
  }

  @override
  String ptReqLevel(String n) {
    return '灵宠等级 $n';
  }

  @override
  String ptReqStones(String n) {
    return '灵石 $n';
  }

  @override
  String ptStage3Later(String name, String n) {
    return '之后 3 阶：$name ×$n';
  }

  @override
  String get ptEvolveBtn => '进化';

  @override
  String ptEvolveLocked(String level) {
    return '进化 · $level 级';
  }

  @override
  String get ptEvolveNeeds => '条件未满足';

  @override
  String get ptMaxStage => '最终阶';

  @override
  String ptFeedLabel(String n, String food) {
    return '喂养 $n 个$food';
  }

  @override
  String get ptMax => '最大';

  @override
  String get ptMaxLabel => '喂养到升至下一级所需的数量';

  @override
  String get ptAtCapToast => '已达本阶上限 · 请进化';

  @override
  String ptNoFood(String food) {
    return '$food已用完';
  }

  @override
  String get fdTitle => '灵田';

  @override
  String get fdResidue => '丹渣';

  @override
  String get fdSeeds => '种子';

  @override
  String fdFarming(String n) {
    return '种植 $n';
  }

  @override
  String get fdHarvestTag => '可收获！';

  @override
  String get fdPlant => '播种';

  @override
  String get fdEmpty => '空地';

  @override
  String get fdLocked => '未解锁';

  @override
  String fdCross(
    String plot,
    String beside,
    String chance,
    String target,
    String soil,
  ) {
    return '收获$beside旁的 $plot 号田：<b>$chance</b>几率获得<b>$target种子</b>（$soil土壤）。';
  }

  @override
  String fdCrossNext(String soil, String level, String chance) {
    return '种植 $level 时$soil土壤可提升至 $chance。';
  }

  @override
  String get fdCrossIdle => '将不同灵草相邻种植：收获时可能掉落更高一级灵草的种子。';

  @override
  String get fdStore => '仓库';

  @override
  String get fdNeverWither => '作物永不枯萎';

  @override
  String get fdPouch => '种子袋 · 先点种子，再点田地';

  @override
  String get fdSeedTag => '种子';

  @override
  String get fdSeedReturn => '每次收获返还一颗种子，20% 几率返还两颗。';

  @override
  String get fdPlantAll => '全部播种';

  @override
  String get fdTendAll => '全部照料';

  @override
  String get fdHarvest => '收获';

  @override
  String get fdFertilize => '施肥';

  @override
  String get fdPlantAllLabel => '用所选种子播种所有空地';

  @override
  String get fdTendAllLabel => '照料所有生长中的田地：生长时间减少 10%';

  @override
  String fdHarvestLabel(String n) {
    return '收获 $n 块成熟的田地';
  }

  @override
  String get fdFertilizeLabel => '施肥：将药渣埋入田地，产量增加 15%';

  @override
  String get fdNoSeeds => '种子袋里没有种子';

  @override
  String get fdNoEmpty => '没有空地';

  @override
  String get fdNothingRipe => '尚无成熟作物';

  @override
  String get fdNothingToTend => '所有田地均已照料';

  @override
  String get fdNoResidue => '没有药渣';

  @override
  String get fdNothingToFertilize => '没有可施肥的田地';

  @override
  String fdPlotN(String n) {
    return '$n 号田';
  }

  @override
  String fdPlotBuyBody(String level, String price) {
    return '需种植 $level · <b>$price</b> 灵石';
  }

  @override
  String fdBuyPlot(String price) {
    return '购买 · $price';
  }

  @override
  String fdPlotBody(String time, String soil) {
    return '<b>$time</b>后成熟 · $soil土壤';
  }

  @override
  String get fdTend => '照料（浇水）';

  @override
  String get fdTendNote => '剩余生长时间 −10%，每轮一次';

  @override
  String get fdBuryCore => '埋入兽核';

  @override
  String fdCoreNote(String core) {
    return '$core：产量 +25%';
  }

  @override
  String fdCoreNeed(String tier) {
    return '需 T$tier 或更高阶兽核';
  }

  @override
  String get fdBuryResidue => '埋入药渣';

  @override
  String get fdResidueNote => '产量 +15%，生长时间 −10%';

  @override
  String get fdSpeedAd => '观看广告 · −30 分钟';

  @override
  String fdSoilUp(String soil) {
    return '$soil土壤';
  }

  @override
  String fdSoilCost(String stones) {
    return '$stones 灵石 + 材料';
  }

  @override
  String fdSeedLocked(String level) {
    return '需种植 $level';
  }

  @override
  String fdSeedLabel(String herb, String n) {
    return '$herb种子，$n';
  }

  @override
  String fdSeedLockedLabel(String herb, String level) {
    return '$herb种子，需种植 $level';
  }

  @override
  String fdPlotReadyLabel(String n, String herb) {
    return '$n 号田：$herb，可收获';
  }

  @override
  String fdPlotGrowingLabel(String n, String herb, String time) {
    return '$n 号田：$herb，剩余 $time';
  }

  @override
  String fdPlotEmptyLabel(String n) {
    return '$n 号田：空地，请播种';
  }

  @override
  String fdPlotLockedLabel(String n, String level, String price) {
    return '$n 号田：未解锁，需种植 $level 及 $price 灵石';
  }

  @override
  String lfSourceFields(String level) {
    return '灵田 · 种植 $level';
  }

  @override
  String lfKarmaSplit(String qi, String body) {
    return '$qi 灵气 · $body 炼体';
  }

  @override
  String bvHealerPet(String name) {
    return '治疗灵宠：$name';
  }

  @override
  String bvHealerHeals(String perMin) {
    return '灵宠战斗中治疗约 $perMin 气血/分，并推后你的撤退线。';
  }

  @override
  String get bvHealerNoneYet => '将治疗灵宠（玉兔、星鲸幼崽）放入出战位：战斗中可治疗并推后你的撤退线。';

  @override
  String get bvRetreatToast => '气血不足 · 撤退';

  @override
  String get bvRetreatToastLabel => '气血不足，撤退调养';

  @override
  String get pvRecovering => '调养中';

  @override
  String get pvResting => '休息中';

  @override
  String get pvToBattle => '再战！';

  @override
  String rcBackAt(String pct) {
    return '气血 $pct% 时重返战斗';
  }

  @override
  String get rcReady => '重返战斗！';

  @override
  String rcLabel(String now, String pct) {
    return '调养中，气血 $now%，$pct% 时重返战斗';
  }

  @override
  String rcResume(String pct) {
    return '重返 $pct%';
  }

  @override
  String biBossOf(String place) {
    return '$place之主';
  }

  @override
  String biGuardianOf(String place) {
    return '$place守护者';
  }

  @override
  String get biTapSkip => '点击跳过';

  @override
  String biLabel(String boss, String title) {
    return '$boss现身。$title';
  }

  @override
  String get seCloudGuest => '游客 · 绑定以保留进度';

  @override
  String get seCloudOffline => '离线';

  @override
  String seCloudLinked(String ago) {
    return '已绑定 · Google · $ago';
  }

  @override
  String get seCloudNow => '刚刚';

  @override
  String seCloudMin(int n) {
    return '$n 分钟前';
  }

  @override
  String get seCloudWaiting => '即将保存';

  @override
  String get seLinked => '已绑定';

  @override
  String get seLinkDone => '已绑定 Google';

  @override
  String get seLinkFailed => 'Google 登录失败';

  @override
  String get seCloudFoundTitle => '发现云存档';

  @override
  String seCloudFoundBody(String realm, String hours) {
    return '此 Google 账号已有一位修士：$realm · 已玩 $hours 小时。要载入吗？这将覆盖本设备上的进度。';
  }

  @override
  String get seLoadCloud => '载入云存档';

  @override
  String get seKeepDevice => '保留本设备';

  @override
  String get seKeepDeviceNote => '保留本设备的进度将覆盖云存档。';

  @override
  String get seDelete => '删除账号';

  @override
  String get seDeleteSub => '永久';

  @override
  String get seDeleteTitle => '删除账号？';

  @override
  String get seDeleteBody =>
      '你的修士、云存档和账号将被永久删除。购买记录保留在你的 Google Play 账号中，可以恢复。此操作无法撤销。';

  @override
  String get seDeleteConfirm => '永久删除';

  @override
  String get seDeleteFailed => '无法连接服务器。请联网后重试。';

  @override
  String get seCancel => '取消';

  @override
  String get shAdNone => '暂无可用广告。请稍后再试。';

  @override
  String get sePrivacyBody => '了解我们如何处理你的数据，或更改你允许的广告用途。';

  @override
  String get seAdChoices => '广告隐私选项';

  @override
  String get seReadPolicy => '阅读隐私政策';

  @override
  String get seOpenFailed => '无法打开页面';

  @override
  String get btBreaking => '正在突破';

  @override
  String get btHalfway => '已过半！';

  @override
  String get btFlavor1 => '灵气汇聚丹田……';

  @override
  String get btFlavor2 => '经脉紧绷……';

  @override
  String get btFlavor3 => '壁障渐薄……';

  @override
  String get btFlavor4 => '壁障震颤！';

  @override
  String get btFlavor5 => '就是现在！';

  @override
  String get btFlavorB1 => '气血奔涌全身……';

  @override
  String get btFlavorB2 => '筋骨紧绷……';

  @override
  String get btYourQi => '你的灵气';

  @override
  String get btYourHp => '你的气血';

  @override
  String get btHoldStop => '长按停止';

  @override
  String get btRunSuccess => '突破成功！';

  @override
  String get btContinue => '继续';

  @override
  String get btAgain => '再来';

  @override
  String get btRecover => '调养';

  @override
  String get btGainAtk => '攻击';

  @override
  String get btGainQi => '灵气速率';

  @override
  String get btGainHp => '气血';

  @override
  String get btGainDef => '防御';

  @override
  String get btGainTemper => '淬体';

  @override
  String get btFailQiLbl => '灵气耗尽';

  @override
  String get btFailQiTitle => '走火入魔';

  @override
  String get btFailQiLine => '壁障未破。你的灵气耗尽，经脉隐隐作痛。';

  @override
  String get btFailHpLbl => '肉身不支';

  @override
  String get btFailHpTitle => '内伤';

  @override
  String get btFailHpLine => '壁障未破，肉身先垮。';

  @override
  String get btRollLbl => '壁障已破';

  @override
  String get btRollTitle => '天道裁决……';

  @override
  String get btRollFailLbl => '天道裁决';

  @override
  String get btRollFailTitle => '天道不允';

  @override
  String get btRollFailLine => '损失一半灵气。感悟可提高下次判定的成功率。';

  @override
  String get btRollFailChip => '+1 感悟 · 几率丹药已消耗';

  @override
  String get btPillSwift => '疾息\n速度 ×2';

  @override
  String get btPillSurge => '涌气\n+1 节点';

  @override
  String get btPillDragon => '龙脉\n速度 ×3';

  @override
  String get btPillMinorQi => '小回气\n灵气 +25%';

  @override
  String get btPillQi => '回气\n灵气 +50%';

  @override
  String get btPillHeal => '疗伤\n气血 +30%';

  @override
  String get btPillGreaterHeal => '大疗伤\n气血 +60%';

  @override
  String btFailChip(String name, String n, String min) {
    return '$name ×$n · 持续 $min 分钟';
  }

  @override
  String get ntChannelOffline => '离线收益';

  @override
  String get ntChannelOfflineDesc => '离开时间达到离线上限时';

  @override
  String get ntChannelRoutine => '日程';

  @override
  String get ntChannelRoutineDesc => '你离开期间日程停止时';

  @override
  String get ntChannelDungeon => '秘境';

  @override
  String get ntChannelDungeonDesc => '每日秘境次数恢复时';

  @override
  String get ntCapTitle => '收益已满';

  @override
  String ntCapBody(String hours) {
    return '已积累 $hours 小时的修炼成果。快回来领取吧。';
  }

  @override
  String get ntRoutineTitle => '日程已停止';

  @override
  String ntRoutineBody(String name) {
    return '$name已执行完毕。你的修士正等待新的指令。';
  }

  @override
  String get ntDungeonTitle => '秘境次数已刷新';

  @override
  String ntDungeonBody(String name) {
    return '$name的新挑战次数已就绪。';
  }

  @override
  String get seNotifyDungeon => '秘境次数已刷新';

  @override
  String get tuTipNotify => '离开时日程照常运行';

  @override
  String get tuNotifyMe => '提醒我';

  @override
  String mpAboutLine(String band, String n) {
    return '$band · $n 张地图';
  }

  @override
  String mpAboutBoss(String boss, String state) {
    return '首领 $boss · $state';
  }

  @override
  String mpAboutGround(String kind, String name, String mult, String sealed) {
    return '$kind：$name $mult$sealed';
  }

  @override
  String get mpAboutRule => '首次击败首领将开启下一片地域和一处修炼地。每处修炼地需达到其最低境界方可使用。';

  @override
  String get mpAddedRoutine => '已加入日程';

  @override
  String get mpRoutineFull => '日程没有空闲步骤';

  @override
  String get hpGrowQ => '如何变得更强？';

  @override
  String get hpGrowA => '修炼积累灵气，炼体淬炼肉身，战斗获取灵石与装备。日程可以帮你在它们之间自动切换。';

  @override
  String get hpTapQ => '点击有用吗？';

  @override
  String get hpTapA => '有用。每次点击你的修士可获得 1 秒当前速率的收益，每秒最多 10 次。';

  @override
  String get hpBreakQ => '突破如何进行？';

  @override
  String get hpBreakA => '点击名字下方的牌匾查看下一次消耗，由灵气支付（炼体则用气血）。可以连续多次突破。';

  @override
  String get hpBattleQ => '什么是撤退线？';

  @override
  String get hpBattleA =>
      '当气血降至该百分比时，你的修士会停止战斗并去炼体恢复。可在战斗设置中调整。撤退会保留区域进度；战败则重置为 0/20。';

  @override
  String get hpAwayQ => '离开期间会发生什么？';

  @override
  String hpAwayA(String hours) {
    return '你的活动或日程最多持续运行 $hours 小时。回来即可领取收获。';
  }

  @override
  String get hpInjuryQ => '我为什么受伤了？';

  @override
  String get hpInjuryA =>
      '突破失败或战斗失利可能导致走火入魔或内伤。每层会使灵气或淬体速度降低 20%，直至痊愈。续脉丹可以治愈。';

  @override
  String get hpRebirthQ => '何时该轮回？';

  @override
  String get hpRebirthA => '达到金丹后即可开启新的一世，获得永久的灵气与炼体倍率。进度慢如蜗牛时便可轮回。';

  @override
  String get hpSaveQ => '如何保留进度？';

  @override
  String get hpSaveA => '在设置 › 账号中绑定 Google。之后换手机也能继续你的存档。';

  @override
  String get spBody => '卡关、发现漏洞或进度丢失？请给我们写信，并在信中附上你的玩家 ID。';

  @override
  String spPlayerId(String id) {
    return '玩家 ID $id';
  }

  @override
  String get spEmail => '发送邮件';

  @override
  String get spCopyId => '复制玩家 ID';

  @override
  String spNoMail(String email) {
    return '未找到邮件应用。请写信至 $email。';
  }

  @override
  String get crGame => '放置修仙';

  @override
  String get crBy => 'Aimtera Labs 出品';

  @override
  String get crEngine => '使用 Flutter 与 Flame 制作。';

  @override
  String get crAudio => '音乐与音效均为自主合成。';

  @override
  String get crFonts =>
      '字体：Baloo 2、Nunito、Ma Shan Zheng（马善政）、思源黑体（Noto Sans SC）与站酷快乐体，采用 SIL 开放字体许可证。';

  @override
  String get crLicences => '许可证';

  @override
  String get seLanguageDevice => '跟随设备语言';

  @override
  String get seLanguageNote => '更多语言即将推出。';

  @override
  String get lfFiltersBody => '全选会选中这些品质。已锁定和已装备的物品永不被选中。';

  @override
  String lfFilterRarityLabel(String rarity, String n, String state) {
    return '$rarity，$n 件，$state';
  }

  @override
  String get btSealed => '已封印';

  @override
  String btSealedLine(String realm, String peak) {
    return '<b>$realm已封印。</b>$peak是本版本的巅峰。';
  }

  @override
  String btIfSucceedsMirror(String trib, String pct) {
    return '<r>若突破成功，将迎来天劫 $trib</r>：一个拥有你 $pct 属性的镜像，没有雷击。它会复制你的<b>当前气血</b>。';
  }

  @override
  String btParalysisFrom(String n, String p) {
    return '（自第 $n 击起，麻痹使治疗降低 $p）';
  }

  @override
  String btGateItem(String name, String n, String source) {
    return '<b>$name ×$n</b> <s>$source</s>';
  }

  @override
  String bsSealedChanges(String stage) {
    return '$stage是本版本肉身的巅峰。';
  }

  @override
  String get bsVisualJade => '肌肤泛起青白光泽。';

  @override
  String get bsVisualGolden => '炼体时肌肤泛着金光。';

  @override
  String bsSourceMiningOnly(String lvl) {
    return '采矿 $lvl';
  }

  @override
  String get ruResist => '抗性';

  @override
  String get tribDemonEye => '心魔';

  @override
  String get tribDemonEyeLabel => '心魔劫：你自身的镜像，没有雷击';

  @override
  String get tribDemonGlyph => '心魔';

  @override
  String tribParalysisA(String range) {
    return '第 $range 击 · 麻痹';
  }

  @override
  String tribParalysisB(String p) {
    return '治疗 −$p 直至结束';
  }

  @override
  String tribParalysisLine(String range, String p) {
    return '第 $range 击造成麻痹：治疗 −$p，直至战斗结束';
  }

  @override
  String get tribDemonLabel => '你与心魔的属性对比';

  @override
  String get tribDemonAsks => '你的心魔';

  @override
  String get tribDemonYou => '你';

  @override
  String get tribDemonIt => '它';

  @override
  String tribDemonWardOn(String p) {
    return '护心丹：其气血 −$p';
  }

  @override
  String tribDemonWardNone(String p) {
    return '无护心丹（其气血 −$p）';
  }

  @override
  String tribDemonTimes(String win, String fall) {
    return '击破它：$win，被击破：$fall';
  }

  @override
  String get tribNever => '永不';

  @override
  String get f22Paralysis => '麻痹';

  @override
  String f22ParalysisSub(String p) {
    return '治疗 −$p';
  }

  @override
  String f22ParalysisLabel(String p) {
    return '麻痹：治疗 −$p，直至战斗结束';
  }

  @override
  String get f22Demon => '心魔';

  @override
  String get f22DemonLabel => '你的心魔，你的黑暗镜像';

  @override
  String f22HeroDuelLabel(String name) {
    return '$name直面心魔';
  }

  @override
  String f22DemonBarLabel(String hp, String max, String phase, String of) {
    return '心魔气血 $hp/$max，血条 $phase/$of';
  }

  @override
  String get f22Phase => '血条';

  @override
  String get f22PhaseSeal => '破';

  @override
  String f22PhaseBeat(String n, String of) {
    return '血条 $n/$of';
  }

  @override
  String get f22BarBroken => '已破';

  @override
  String get f22BarNow => '当前';

  @override
  String get f22BarAhead => '未至';

  @override
  String get f22WardShort => '护心丹';

  @override
  String f22WardSub(String p) {
    return '其气血 −$p';
  }

  @override
  String f22DemonTimes(String win, String fall) {
    return '破它 <v>$win</v> · 破你 $fall';
  }

  @override
  String f22WonDemon(String realm) {
    return '道心不动 · $realm开启';
  }

  @override
  String f22FooterDemon(String realm) {
    return '击破心魔，$realm开启 · 天道只审你一人，灵宠在下方等候';
  }

  @override
  String get f22Dodge => '闪避';

  @override
  String exerciseAtChip(String stage) {
    return '$stage';
  }

  @override
  String get exercisePrev => '上一页练功';

  @override
  String get exerciseNext => '更多练功';

  @override
  String chMethod2Locked(String realm, String share) {
    return '第二心法位（$share效果），$realm 1 解锁';
  }

  @override
  String chMethod2Empty(String share) {
    return '第二心法位，$share效果，空：选择一部心法';
  }

  @override
  String chMethod2Label(String name, String share) {
    return '第二心法位：$name，$share效果';
  }

  @override
  String get chMethod2NoneKnown => '学会第二部心法以填入此位';

  @override
  String chMethod2Put(String share) {
    return '2 号位 · $share';
  }

  @override
  String get chMethod2In => '已在 2 号位';

  @override
  String get chMethod2Remove => '移出 2 号位';

  @override
  String tribResistStages(String n, String p) {
    return '肉身境界 ×$n $p';
  }

  @override
  String get tribSurvivalNow => '按你<r>当前</r>气血计算的存活率。满气血也不会提高。';

  @override
  String get lgDialog => '签到奖励';

  @override
  String get lgReady => '签到奖励，今日礼物可领取';

  @override
  String get lgNewcomerTitle => '新人见面礼';

  @override
  String get lgMonthlyTitle => '每月签到';

  @override
  String lgNewcomerSub(String d) {
    return '七日礼 · 第 $d / 7 天';
  }

  @override
  String lgMonthlySub(String c, String d) {
    return '第 $c 轮 · 第 $d / 28 天';
  }

  @override
  String get lgNewcomerLine => '每登录一天领一份礼物。错过的天数会一直等你。';

  @override
  String get lgMonthlyLine => '每次登录前进一天，错过也不会重置。';

  @override
  String lgChoiceLine(String n) {
    return '本月最后一天：二选一，另得仙玉 ×$n。';
  }

  @override
  String lgDay(String d) {
    return '第 $d 天';
  }

  @override
  String get lgToday => '今日';

  @override
  String get lgClaimed => '已领取';

  @override
  String get lgGrandGift => '大礼';

  @override
  String lgDay7Line(String n) {
    return '你所在阶的地品剑与 $n 仙玉';
  }

  @override
  String lgClaimDay(String d) {
    return '领取第 $d 天';
  }

  @override
  String lgNextIn(String t) {
    return '下份礼物 $t';
  }

  @override
  String get lgNewcomerFoot => '第 7 天之后开启 28 天的每月签到。\n也可在任务界面的签到按钮打开。';

  @override
  String get lgMonthlyFoot =>
      '第 7、14、21、28 天是大礼日。第 28 天可选\n一枚灵兽蛋，或一件尚未拥有的法袍外观。';

  @override
  String get lgChoiceFoot => '法袍为你尚未拥有的第一件仙玉染色或法袍套装。\n明天开始新一轮，从第 1 天算起。';

  @override
  String lgTodayDay(String d) {
    return '今日 · 第 $d 天';
  }

  @override
  String lgTomorrowDay(String d) {
    return '明日 · 第 $d 天';
  }

  @override
  String lgNextBig(String d, String r) {
    return '下个大礼日：第 $d 天 · $r';
  }

  @override
  String get lgBigToday => '大礼日：第 7、14、21、28 天奖励最丰厚。';

  @override
  String get lgPick => '二选一';

  @override
  String get lgOr => '或';

  @override
  String get lgChoiceGroup => '第 28 天的选择';

  @override
  String lgDyeName(String name) {
    return '$name染色';
  }

  @override
  String get lgStonesPills => '灵石、灵气丹';

  @override
  String get lgSpiritBoots => '灵品靴子';

  @override
  String get lgEarthJian => '地品剑';

  @override
  String get lgInsight => '感悟';

  @override
  String get lgJade => '仙玉';

  @override
  String get bfTitle => '生效增益';

  @override
  String bfChipLabel(int n, String time) {
    return '$n 个增益生效中，最近的 $time 后结束。点击查看';
  }

  @override
  String bfEffect(String v, String stat) {
    String _temp0 = intl.Intl.selectLogic(stat, {
      'qi': '灵气速率',
      'atk': '攻击',
      'def': '防御',
      'spd': '速度',
      'hp': '气血上限',
      'all': '全属性',
      'critDmg': '暴伤',
      'gather': '采集',
      'fire': '火伤',
      'temper': '淬体',
      'stones': '战斗灵石',
      'life': '生活技能速度',
      'other': '加成',
    });
    return '$_temp0 $v';
  }

  @override
  String bfSource(String src) {
    String _temp0 = intl.Intl.selectLogic(src, {
      'pill': '丹药',
      'meal': '膳食',
      'boost': '加速',
      'bath': '药浴',
      'card': '月卡',
      'other': '增益',
    });
    return '$_temp0';
  }

  @override
  String get bfNone => '当前没有增益。';

  @override
  String bfRowLabel(String name, String effect, String time) {
    return '$name：$effect，剩余 $time';
  }

  @override
  String get bfHeals => '后痊愈';

  @override
  String get bfLeftShort => '剩余';

  @override
  String get nameTalisman => '更名符';

  @override
  String get rnFree => '首次改名免费';

  @override
  String rnUses(String n) {
    return '消耗 1 张更名符 · 你有 $n 张';
  }

  @override
  String get rnNeed => '需要 1 张更名符 · 你没有';

  @override
  String get rnBuy => '购买';

  @override
  String rnBuyLabel(String price) {
    return '用 $price 仙玉购买一张更名符';
  }

  @override
  String get shNameDesc => '改名一次 · 首次免费';

  @override
  String shNameLim(String n) {
    return '已有 $n 张 · 不限购';
  }

  @override
  String get shSecOther => '其他';

  @override
  String get shHintOther => '历经轮回保留';

  @override
  String tuD(String n) {
    return '$n天';
  }

  @override
  String tuH(String n) {
    return '$n时';
  }

  @override
  String tuM(String n) {
    return '$n分';
  }

  @override
  String tuS(String n) {
    return '$n秒';
  }

  @override
  String tuSec(String n) {
    return '$n 秒';
  }

  @override
  String tuDH(String d, String h) {
    return '$d天$h时';
  }

  @override
  String tuHM(String h, String m) {
    return '$h时$m分';
  }

  @override
  String tuMS(String m, String s) {
    return '$m分$s秒';
  }

  @override
  String ucLoadouts(String n) {
    return '配装 ×$n';
  }

  @override
  String ucArtSlot(String n) {
    return '武技栏 $n';
  }

  @override
  String get ucWorker2 => '第二杂役';

  @override
  String get ucWorker3 => '第三杂役位';

  @override
  String get ucPavilion => '剑阁轮换';

  @override
  String ucPetSlot(String n) {
    return '灵宠栏 $n';
  }

  @override
  String ucMethodSlot(String n) {
    return '心法位 $n';
  }

  @override
  String get ucReforge2 => '重铸 II';

  @override
  String mpRealmRange(String a, String b) {
    return '$a至$b';
  }

  @override
  String lfLifeBeginsDetail(String qi, String body) {
    return '灵气速率 $qi · 炼体 $body';
  }

  @override
  String dnSurgeOf(String elem) {
    return '$elem涌动';
  }

  @override
  String dnHpPct(String pct) {
    return '气血 $pct%';
  }

  @override
  String gnInsight(String n) {
    return '+$n 感悟';
  }

  @override
  String gnKarma(String n) {
    return '+$n 因果';
  }

  @override
  String gnItem(String n, String name) {
    return '+$n $name';
  }
}
