// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get tapToGatherQi => 'Tap to gather Qi';

  @override
  String get tapToTrainFaster => 'Tap to train faster';

  @override
  String get breakthrough => 'Breakthrough';

  @override
  String get temperThrough => 'Temper Through';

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
    return 'Temper Through to $target';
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
}
