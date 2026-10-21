import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Hub tap hint over the cultivator (F01)
  ///
  /// In en, this message translates to:
  /// **'Tap to gather Qi'**
  String get tapToGatherQi;

  /// Train tap hint (F02)
  ///
  /// In en, this message translates to:
  /// **'Tap to train faster'**
  String get tapToTrainFaster;

  /// Hub plaque title (F01). One word
  ///
  /// In en, this message translates to:
  /// **'Breakthrough'**
  String get breakthrough;

  /// Train plaque title (F02)
  ///
  /// In en, this message translates to:
  /// **'Temper Through'**
  String get temperThrough;

  /// Plaque subtitle: only the destination, never affordability
  ///
  /// In en, this message translates to:
  /// **'→ {target}'**
  String toDestination(String target);

  /// Battle banner when the hero dies: the zone restarts (03-Combat-Maps A8)
  ///
  /// In en, this message translates to:
  /// **'Defeated · {zone} back to 0/{wins}'**
  String zoneReset(String zone, int wins);

  /// Menu fan label, top right (F01/F02)
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// Accessibility label of the + on the Jade bar
  ///
  /// In en, this message translates to:
  /// **'Buy Jade'**
  String get buyJade;

  /// Profile plate accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}. Open the character overview'**
  String profileOpen(String name, String realm);

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get railMap;

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Alchemy'**
  String get railAlchemy;

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get railGear;

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get railPets;

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Mail'**
  String get railMail;

  /// Left rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Starter'**
  String get railStarter;

  /// Right rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get railQuests;

  /// Right rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get railShop;

  /// Right rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get railEvent;

  /// Right rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Rebirth'**
  String get railRebirth;

  /// Right rail (F01)
  ///
  /// In en, this message translates to:
  /// **'Ranks'**
  String get railRanks;

  /// Ribbon tag on the Starter rail icon
  ///
  /// In en, this message translates to:
  /// **'Best Value!'**
  String get tagBestValue;

  /// Tag on the Shop rail icon when the Daily Chest is ready
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get tagFree;

  /// Short realm and level, e.g. NS 1, MO 5 (lock labels)
  ///
  /// In en, this message translates to:
  /// **'{realm} {level}'**
  String realmShort(String realm, String level);

  /// Accessibility label of a locked rail icon or tile
  ///
  /// In en, this message translates to:
  /// **'{system}, locked until {when}'**
  String lockedUntil(String system, String when);

  /// Body of the placeholder sheet for a system not built yet
  ///
  /// In en, this message translates to:
  /// **'This opens in a coming update.'**
  String get comingSoonBody;

  /// Goal bubble ribbon (F01)
  ///
  /// In en, this message translates to:
  /// **'Next Goal'**
  String get nextGoal;

  /// Goal bubble button (F01)
  ///
  /// In en, this message translates to:
  /// **'Go!'**
  String get goalGo;

  /// Main-quest step; keep the line break after 'the' (F01)
  ///
  /// In en, this message translates to:
  /// **'Defeat the\n{boss}'**
  String goalDefeatBoss(String boss);

  /// Main-quest step: win 20 fights in a zone
  ///
  /// In en, this message translates to:
  /// **'Clear {zone}\nin {map}'**
  String goalClearZone(String zone, String map);

  /// Main-quest step before Battle unlocks
  ///
  /// In en, this message translates to:
  /// **'Reach {target}\nto start battling'**
  String goalReachBattle(String target);

  /// Main-quest step: reach the next realm
  ///
  /// In en, this message translates to:
  /// **'Reach\n{realm}'**
  String goalReachRealm(String realm);

  /// Goal reward count
  ///
  /// In en, this message translates to:
  /// **'×{n}'**
  String goalReward(String n);

  /// Goal bubble accessibility label
  ///
  /// In en, this message translates to:
  /// **'Next goal: {goal}, {progress}. Go'**
  String goalLabel(String goal, String progress);

  /// Hub location ribbon rate (F01)
  ///
  /// In en, this message translates to:
  /// **'+{rate} Qi/s'**
  String qiPerSecond(String rate);

  /// Second line under a pool gauge: / max
  ///
  /// In en, this message translates to:
  /// **'/ {max}'**
  String poolOfMax(String max);

  /// Hub Qi gauge accessibility label
  ///
  /// In en, this message translates to:
  /// **'Qi {current} of {max} max'**
  String qiGaugeLabel(String current, String max);

  /// Train HP gauge accessibility label
  ///
  /// In en, this message translates to:
  /// **'HP {current} of {max} max'**
  String hpGaugeLabel(String current, String max);

  /// Hub location ribbon accessibility label
  ///
  /// In en, this message translates to:
  /// **'Meditation Site: {ground}, {rate} Qi per second, {mult}. Opens the map with the Meditate filter'**
  String meditateGroundLabel(String ground, String rate, String mult);

  /// Brush glyph on the Breakthrough plaque (F01)
  ///
  /// In en, this message translates to:
  /// **'突破'**
  String get breakthroughGlyph;

  /// Breakthrough plaque accessibility label
  ///
  /// In en, this message translates to:
  /// **'Breakthrough to {target}'**
  String breakthroughLabel(String target);

  /// Routine button label
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get auto;

  /// Routine button label while the default routine is off
  ///
  /// In en, this message translates to:
  /// **'Auto off'**
  String get autoOff;

  /// Routine button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Routine: {state}'**
  String autoLabel(String state);

  /// Routine state for the accessibility label
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get routineOn;

  /// Routine state for the accessibility label
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get routineOff;

  /// Hub hero accessibility label
  ///
  /// In en, this message translates to:
  /// **'Your cultivator. Tap to gather Qi'**
  String get heroTapLabel;

  /// Activity tile
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get tileBattle;

  /// Activity tile
  ///
  /// In en, this message translates to:
  /// **'Cultivate'**
  String get tileCultivate;

  /// Activity tile
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get tileTrain;

  /// Battle tile chip: map and zone, e.g. Peak Z2
  ///
  /// In en, this message translates to:
  /// **'{map} Z{zone}'**
  String zoneChip(String map, String zone);

  /// Battle tile chip while fighting the boss
  ///
  /// In en, this message translates to:
  /// **'{map} Boss'**
  String bossChip(String map);

  /// Battle tile accessibility label
  ///
  /// In en, this message translates to:
  /// **'Battle: {where}'**
  String tileBattleLabel(String where);

  /// Cultivate tile accessibility label
  ///
  /// In en, this message translates to:
  /// **'Cultivate: {ground} {mult}'**
  String tileCultivateLabel(String ground, String mult);

  /// Train tile accessibility label
  ///
  /// In en, this message translates to:
  /// **'Train: {ground} {mult}'**
  String tileTrainLabel(String ground, String mult);

  /// Brush glyph on the Temper Through plaque (F02)
  ///
  /// In en, this message translates to:
  /// **'炼体'**
  String get temperGlyph;

  /// Temper plaque accessibility label
  ///
  /// In en, this message translates to:
  /// **'Temper Through to {target}'**
  String temperLabel(String target);

  /// Body layer label beside the pips (F02)
  ///
  /// In en, this message translates to:
  /// **'Layer {n} / 9'**
  String layerOfNine(String n);

  /// Layer pips accessibility label
  ///
  /// In en, this message translates to:
  /// **'Layer {n} of 9'**
  String layerOfNineLabel(String n);

  /// Tempering rate chip (F02)
  ///
  /// In en, this message translates to:
  /// **'+{rate}/s'**
  String temperRate(String rate);

  /// Tempering chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Tempering per second, {rate}. Tap for the sources breakdown'**
  String temperRateLabel(String rate);

  /// Body ladder accessibility label
  ///
  /// In en, this message translates to:
  /// **'{stage}, tempered'**
  String stageTempered(String stage);

  /// Body ladder accessibility label
  ///
  /// In en, this message translates to:
  /// **'{stage}, current stage'**
  String stageCurrent(String stage);

  /// Body ladder accessibility label
  ///
  /// In en, this message translates to:
  /// **'{stage}, next stage, locked'**
  String stageNextLocked(String stage);

  /// Body stage before Copper Skin (02-Body)
  ///
  /// In en, this message translates to:
  /// **'Mortal Body'**
  String get mortalBody;

  /// Exercise mastery level chip (F02)
  ///
  /// In en, this message translates to:
  /// **'M{level}'**
  String masteryChip(String level);

  /// Exercise medallion accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, mastery {level}'**
  String exerciseLabel(String name, String level);

  /// Active exercise accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, active, mastery {level}'**
  String exerciseActiveLabel(String name, String level);

  /// Appended when the Training Ground focuses this exercise
  ///
  /// In en, this message translates to:
  /// **'focus exercise here: +50% mastery XP'**
  String get exerciseFocusSuffix;

  /// Locked exercise accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, unlocks at {stage}'**
  String exerciseLocked(String name, String stage);

  /// Bath medallion chip while active (F02)
  ///
  /// In en, this message translates to:
  /// **'×{mult} · {min}m'**
  String bathActiveChip(String mult, String min);

  /// Bath accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name} active: ×{mult} Tempering, {min} minutes left'**
  String bathActiveLabel(String name, String mult, String min);

  /// Owned count chip
  ///
  /// In en, this message translates to:
  /// **'×{n}'**
  String ownedChip(String n);

  /// Consumable medallion accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, {n} owned'**
  String ownedLabel(String name, String n);

  /// Shown instead of consuming a beast blood the gate still needs
  ///
  /// In en, this message translates to:
  /// **'{name} is needed for your next stage breakthrough. Keep it for the gate.'**
  String bloodGateWarning(String name);

  /// Train location ribbon accessibility label
  ///
  /// In en, this message translates to:
  /// **'Training Ground: {ground}, {mult} Tempering. Opens the map with the Train filter'**
  String trainGroundLabel(String ground, String mult);

  /// Train hero accessibility label
  ///
  /// In en, this message translates to:
  /// **'Your cultivator. Tap to train faster'**
  String get trainHeroTapLabel;

  /// Injury chip accessibility label (14-UI-Tutorial §1.9)
  ///
  /// In en, this message translates to:
  /// **'Injuries ×{n}. Tap for every stack and its timer'**
  String injuriesLabel(String n);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
