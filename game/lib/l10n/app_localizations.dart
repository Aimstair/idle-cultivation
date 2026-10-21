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

  /// Back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get lfBack;

  /// F23 advice
  ///
  /// In en, this message translates to:
  /// **'Great time · you stand at this version\'s peak'**
  String get lfAdviceCeiling;

  /// Back
  ///
  /// In en, this message translates to:
  /// **'Back to Workers'**
  String get lfBackWorkers;

  /// Time
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String lfMinutes(String n);

  /// Time
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String lfHoursMinutes(String h, String m);

  /// Time
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String lfHours(String n);

  /// Skill level
  ///
  /// In en, this message translates to:
  /// **'Lv {n}'**
  String lfLv(String n);

  /// F40 title
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get lfWorkersTitle;

  /// F40 header chip
  ///
  /// In en, this message translates to:
  /// **'{busy} / {total}'**
  String lfBusyCount(String busy, String total);

  /// F40 header chip
  ///
  /// In en, this message translates to:
  /// **'busy'**
  String get lfBusy;

  /// F40 header chip
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get lfOffline;

  /// F40 header chip
  ///
  /// In en, this message translates to:
  /// **'cap'**
  String get lfCap;

  /// F40 banner
  ///
  /// In en, this message translates to:
  /// **'Life skills'**
  String get lfLifeSkills;

  /// F40 footer
  ///
  /// In en, this message translates to:
  /// **'Workers keep going whatever you\'re doing. Tap a skill to pick its node or recipe.'**
  String get lfWorkersFooter;

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'Immortal Cave'**
  String get lfImmortalCave;

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'Reach {realm}'**
  String lfReachRealm(String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Worker {n}: locked, unlocks at {realm}'**
  String lfWorkerLockedLabel(String n, String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Worker {n}: locked, unlocks at {realm}, or sooner with the Immortal Cave'**
  String lfWorkerLockedCaveLabel(String n, String realm);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'Worker {n}'**
  String lfWorkerN(String n);

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'A second pair of hands for a node or a recipe'**
  String get lfWorker2Desc;

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'A third pair of hands for a node or a recipe'**
  String get lfWorker3Desc;

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'Immortal Cave adds a worker at any realm'**
  String get lfWorker4Desc;

  /// F40 locked worker
  ///
  /// In en, this message translates to:
  /// **'or Immortal Cave ›'**
  String get lfOrImmortalCave;

  /// F40 idle worker
  ///
  /// In en, this message translates to:
  /// **'Idle · pick a node or a recipe'**
  String get lfWorkerIdleDesc;

  /// F40 idle worker
  ///
  /// In en, this message translates to:
  /// **'Tap to put this worker to work'**
  String get lfWorkerIdleOut;

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'queue {n}/{max}'**
  String lfQueueOf(String n, String max);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'rare yield'**
  String get lfRareYield;

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'main yield'**
  String get lfMainYield;

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'≈{n} {item}/h · {xp} XP/h'**
  String lfPerHourOut(String n, String item, String xp);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'Furnace {mult}'**
  String lfFurnaceTime(String mult);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'next {name}'**
  String lfNextJob(String name);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'≈{n} pills/h · {xp} XP/h · {pct}% success'**
  String lfPillsOut(String n, String xp, String pct);

  /// F40 worker
  ///
  /// In en, this message translates to:
  /// **'≈{n}/h · {xp} XP/h'**
  String lfCraftsOut(String n, String xp);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Worker {n}: {job}, {out}. Tap to reassign'**
  String lfWorkerBusyLabel(String n, String job, String out);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Worker {n}: idle. Tap to give it a job'**
  String lfWorkerIdleLabel(String n);

  /// F40 skill
  ///
  /// In en, this message translates to:
  /// **'Farming'**
  String get lfFarming;

  /// F40 skill chip
  ///
  /// In en, this message translates to:
  /// **'Fields · {n} ready'**
  String lfFieldsReady(String n);

  /// F40 skill chip
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get lfIdle;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{name} opens in v1.0'**
  String lfOpensLater(String name);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, level {level}, {status}'**
  String lfSkillRowLabel(String name, String level, String status);

  /// F41 title
  ///
  /// In en, this message translates to:
  /// **'Mining'**
  String get lfMiningTitle;

  /// Skill XP
  ///
  /// In en, this message translates to:
  /// **'{into} / {next} XP'**
  String lfXpOf(String into, String next);

  /// F41 header
  ///
  /// In en, this message translates to:
  /// **'+{xp} / swing'**
  String lfXpPerSwing(String xp);

  /// F41 mastery
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get lfMastery;

  /// F41 mastery
  ///
  /// In en, this message translates to:
  /// **'perks at {a} · {b} · {c} · {d}'**
  String lfPerksAt(String a, String b, String c, String d);

  /// F41 action
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get lfFocus;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Switch focus to main yield'**
  String get lfFocusMainLabel;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Switch focus to rare yield'**
  String get lfFocusRareLabel;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Put a worker on a node first'**
  String get lfFocusNeedsJob;

  /// F41 action
  ///
  /// In en, this message translates to:
  /// **'Mining…'**
  String get lfMiningNow;

  /// F41 action
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get lfMine;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Mining {node} with Worker {n}. Tap to stop'**
  String lfMiningBigLabel(String node, String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Start mining {node}'**
  String lfMineBigLabel(String node);

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get lfQueue;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Job queue, {n} of {max}'**
  String lfQueueLabel(String n, String max);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get lfQueueEmpty;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Queue {n}/{max}: {jobs}'**
  String lfQueueList(String n, String max, String jobs);

  /// F41 rare drop
  ///
  /// In en, this message translates to:
  /// **'{n} Spirit Stones'**
  String lfStonesN(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Active node: {node}, Worker {n}'**
  String lfActiveNodeLabel(String node, String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Best node: {node}, no worker on it'**
  String lfActiveNodeIdleLabel(String node);

  /// F41 chip
  ///
  /// In en, this message translates to:
  /// **'Lv {n} node'**
  String lfNodeLevel(String n);

  /// F41 card
  ///
  /// In en, this message translates to:
  /// **'Swing {base} → <b>{now}</b> with the {tool}'**
  String lfSwingLine(String base, String now, String tool);

  /// F41 card
  ///
  /// In en, this message translates to:
  /// **'≈{n} {ore} / h'**
  String lfOrePerHour(String n, String ore);

  /// F41 card
  ///
  /// In en, this message translates to:
  /// **'{item} {pct}'**
  String lfRareChance(String item, String pct);

  /// F41 card
  ///
  /// In en, this message translates to:
  /// **'{n} XP / h'**
  String lfXpPerHour(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Rare yield: ×2 rare drops, −40% ore'**
  String get lfRareSwitchLabel;

  /// F41 switch
  ///
  /// In en, this message translates to:
  /// **'Rare yield'**
  String get lfRareYieldCap;

  /// F41 switch
  ///
  /// In en, this message translates to:
  /// **'Main yield'**
  String get lfMainYieldCap;

  /// F41 switch
  ///
  /// In en, this message translates to:
  /// **'rare ×{mult} · ore −{cut}%'**
  String lfFocusRule(String mult, String cut);

  /// F41 chip
  ///
  /// In en, this message translates to:
  /// **'Next: Forging {n}'**
  String lfNextTool(String n);

  /// F41 chip
  ///
  /// In en, this message translates to:
  /// **'Mining now'**
  String get lfMiningNowChip;

  /// F41 chip
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get lfQueuedChip;

  /// F41 chip
  ///
  /// In en, this message translates to:
  /// **'Queued ×{n}'**
  String lfQueuedN(String n);

  /// F41 node
  ///
  /// In en, this message translates to:
  /// **'Lv {lv} · {secs} · {xp} XP · rare: {rare} {pct}'**
  String lfNodeMetaOpen(
    String lv,
    String secs,
    String xp,
    String rare,
    String pct,
  );

  /// F41 node
  ///
  /// In en, this message translates to:
  /// **'{ore} · {secs} · {xp} XP'**
  String lfNodeMetaLocked(String ore, String secs, String xp);

  /// F41 node
  ///
  /// In en, this message translates to:
  /// **'≈{n} / h'**
  String lfPerHourShort(String n);

  /// F41 node
  ///
  /// In en, this message translates to:
  /// **'Mining {n}'**
  String lfMiningLevel(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{node}, level {lv}, {secs}, about {n} {ore} per hour'**
  String lfNodeLabel(String node, String lv, String secs, String n, String ore);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{node}, locked, needs Mining {lv}'**
  String lfNodeLockedLabel(String node, String lv);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{node} ×200 added to the queue'**
  String lfQueuedToast(String node);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'The queue is full ({max} jobs)'**
  String lfQueueFull(String max);

  /// F41 perk
  ///
  /// In en, this message translates to:
  /// **'Double ore {pct}%'**
  String lfPerkDouble(String pct);

  /// F41 perk
  ///
  /// In en, this message translates to:
  /// **'Bonus stones {pct}%'**
  String lfPerkBonus(String pct);

  /// F41 perk
  ///
  /// In en, this message translates to:
  /// **'−{pct}% swing time'**
  String lfPerkFast(String pct);

  /// F41 perk
  ///
  /// In en, this message translates to:
  /// **'{lv} · {perk}'**
  String lfPerkReached(String lv, String perk);

  /// F42 title
  ///
  /// In en, this message translates to:
  /// **'Alchemy'**
  String get lfAlchemyTitle;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}: +{success}% success, +{shift}% quality, {time} time'**
  String lfFurnaceLabel(String name, String success, String shift, String time);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Upgrade to the {name} for {stones} Spirit Stones'**
  String lfFurnaceUpgradeLabel(String name, String stones);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'The furnace is idle'**
  String get lfFurnaceIdle;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Brewing now: {name}, {done} of {target}, {left} left'**
  String lfBrewingLabel(String name, String done, String target, String left);

  /// F42 fuel
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get lfFuel;

  /// F42 fuel
  ///
  /// In en, this message translates to:
  /// **'+{success}% / +{shift}%'**
  String lfFuelBonus(String success, String shift);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Auto-fuel {state}: {wood} ×{n} per brew'**
  String lfFuelLabel(String state, String wood, String n);

  /// State
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get lfOn;

  /// State
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get lfOff;

  /// F42 fuel
  ///
  /// In en, this message translates to:
  /// **'No fuel wood in the bag'**
  String get lfNoFuel;

  /// F42 fuel
  ///
  /// In en, this message translates to:
  /// **'{wood} ×{n} a brew · {left} left'**
  String lfFuelLine(String wood, String n, String left);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {n} owned'**
  String lfRecipeLabel(String name, String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, needs Alchemy {level}'**
  String lfRecipeLockedLabel(String name, String level);

  /// F42 grid tag
  ///
  /// In en, this message translates to:
  /// **'Brewing'**
  String get lfBrewingTag;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Selected recipe: {name}'**
  String lfSelectedRecipeLabel(String name);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Gate · {from} 9 → {to}'**
  String lfGateTag(String from, String to);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'+{n} XP'**
  String lfXpPlus(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'success'**
  String get lfSuccess;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'{n} base'**
  String lfSrcBase(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'{n} lvl'**
  String lfSrcLevel(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'+{n} furnace'**
  String lfSrcFurnace(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'+{n} fuel'**
  String lfSrcFuel(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get lfQuality;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Quality odds: Low {low}%, Mid {mid}%, High {high}%, Perfect {perfect}%'**
  String lfQualityLabel(String low, String mid, String high, String perfect);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Low {n}'**
  String lfLow(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Mid {n}'**
  String lfMid(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'High {n}'**
  String lfHigh(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Perfect {n}'**
  String lfPerfect(String n);

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Gate pill'**
  String get lfKindGate;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Breakthrough pill'**
  String get lfKindChance;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Qi pill'**
  String get lfKindBuff;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Combat pill'**
  String get lfKindCombat;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Restoration pill'**
  String get lfKindRestore;

  /// F42 card
  ///
  /// In en, this message translates to:
  /// **'Body pill'**
  String get lfKindBody;

  /// F42 missing
  ///
  /// In en, this message translates to:
  /// **'<b>{boss}</b>, {map} R{region}'**
  String lfSourceBoss(String boss, String map, String region);

  /// F42 missing
  ///
  /// In en, this message translates to:
  /// **'{map} R{region}'**
  String lfSourceMap(String map, String region);

  /// F42 missing
  ///
  /// In en, this message translates to:
  /// **'{node} · Mining {level}'**
  String lfSourceNode(String node, String level);

  /// F42 missing
  ///
  /// In en, this message translates to:
  /// **'Alchemy {level}'**
  String lfSourceRecipe(String level);

  /// F42 missing
  ///
  /// In en, this message translates to:
  /// **'Need <r>{n} {item}</r> · {where}'**
  String lfNeedLine(String n, String item, String where);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Need {n} {item}: {where}. Tap to go there'**
  String lfMissingLabel(String n, String item, String where);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Queue, {n} of {max} jobs'**
  String lfQueueStripLabel(String n, String max);

  /// F42 queue
  ///
  /// In en, this message translates to:
  /// **'Queue {n}/{max}'**
  String lfQueueOfMax(String n, String max);

  /// F42 queue
  ///
  /// In en, this message translates to:
  /// **'ends in {time}'**
  String lfEndsIn(String time);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get lfFewer;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get lfMore;

  /// F42 batch
  ///
  /// In en, this message translates to:
  /// **'batch {n} of {max}'**
  String lfBatchOf(String n, String max);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'The {furnace} brews {n} at a time'**
  String lfBatchMax(String furnace, String n);

  /// F42 action
  ///
  /// In en, this message translates to:
  /// **'Brew'**
  String get lfBrew;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Brew {name}'**
  String lfBrewLabel(String name);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Brew: needs Alchemy {level}'**
  String lfBrewLockedLabel(String level);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Brew: not possible, {n} ingredients missing'**
  String lfBrewMissingLabel(String n);

  /// F42 action
  ///
  /// In en, this message translates to:
  /// **'needs Alchemy {level}'**
  String lfNeedsAlchemy(String level);

  /// F42 action
  ///
  /// In en, this message translates to:
  /// **'missing 1 ingredient'**
  String get lfMissingOne;

  /// F42 action
  ///
  /// In en, this message translates to:
  /// **'missing {n} ingredients'**
  String lfMissingMany(String n);

  /// Action
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get lfRepeat;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Repeat until the ingredients run out'**
  String get lfRepeatLabel;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Every worker is busy: free one on the Workers screen'**
  String get lfAllBusy;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Already brewing {name}'**
  String lfAlreadyBrewing(String name);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{name} added to the queue'**
  String lfQueuedToastShort(String name);

  /// F43 title
  ///
  /// In en, this message translates to:
  /// **'Forge'**
  String get lfForgeTitle;

  /// F43 header
  ///
  /// In en, this message translates to:
  /// **'Forging {n}'**
  String lfForgingLv(String n);

  /// F43 tab
  ///
  /// In en, this message translates to:
  /// **'Craft'**
  String get lfTabCraft;

  /// F43 tab
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get lfTabEnhance;

  /// F43 tab
  ///
  /// In en, this message translates to:
  /// **'Reforge'**
  String get lfTabReforge;

  /// F43 tab
  ///
  /// In en, this message translates to:
  /// **'Salvage'**
  String get lfTabSalvage;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name} +{enh}'**
  String lfGearPickLabel(String name, String enh);

  /// F43 header
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP a strike'**
  String lfXpAStrike(String xp);

  /// F43 empty
  ///
  /// In en, this message translates to:
  /// **'Equip a piece of gear to enhance it.'**
  String get lfNothingEquipped;

  /// F43 card
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get lfDamage;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Enhance from +{from} to +{to}'**
  String lfEnhanceFromTo(String from, String to);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Enhancement +{lvl} of 15, next +{next}, cap +{cap}'**
  String lfPipsLabel(String lvl, String next, String cap);

  /// F43 track
  ///
  /// In en, this message translates to:
  /// **'+{n} cap at {realm}'**
  String lfCapAtPrev(String n, String realm);

  /// F43 track
  ///
  /// In en, this message translates to:
  /// **'cap +{n} at {realm}'**
  String lfCapAt(String n, String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}'**
  String lfSelectedLabel(String name);

  /// F43 card
  ///
  /// In en, this message translates to:
  /// **'{rarity} · T{tier}'**
  String lfRarityTier(String rarity, String tier);

  /// F43 info
  ///
  /// In en, this message translates to:
  /// **'Every + adds {pct}% to the sword\'s × Damage bonus. A failed strike keeps your level: the Refining Stones are used and half the Spirit Stones come back. Transfer moves the + to a new piece for {share}% of its cost.'**
  String lfEnhanceInfo(String pct, String share);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'How enhancing works'**
  String get lfEnhanceInfoLabel;

  /// F43 card
  ///
  /// In en, this message translates to:
  /// **'+{pct}% per miss'**
  String lfPerMiss(String pct);

  /// F43 card
  ///
  /// In en, this message translates to:
  /// **'Fail keeps +{n} · ½ stones back'**
  String lfFailKeeps(String n);

  /// F43 strip
  ///
  /// In en, this message translates to:
  /// **'Equipped · tap to enhance'**
  String get lfEquippedEnhance;

  /// F43 note
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get lfNext;

  /// F43 note
  ///
  /// In en, this message translates to:
  /// **'+{n} {value} · cap'**
  String lfMilestoneCap(String n, String value);

  /// F43 note
  ///
  /// In en, this message translates to:
  /// **'+{n} {value} · glow'**
  String lfMilestoneGlow(String n, String value);

  /// F43 note
  ///
  /// In en, this message translates to:
  /// **'Each + adds <b>{pct}%</b> to Damage ×. A miss keeps +{n}, uses the Refining Stones and refunds half the Spirit Stones.'**
  String lfEnhanceRule(String pct, String n);

  /// F43 action
  ///
  /// In en, this message translates to:
  /// **'To +{n}'**
  String lfToPlus(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Strike repeatedly until +{n} or out of Refining Stones'**
  String lfToPlusLabel(String n);

  /// F43 action
  ///
  /// In en, this message translates to:
  /// **'Strike'**
  String get lfStrike;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Strike: enhance the {name} to +{to} for {stones} Spirit Stones and {ref} Refining Stones, {pct}% success'**
  String lfStrikeLabel(
    String name,
    String to,
    String stones,
    String ref,
    String pct,
  );

  /// F43 action
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get lfTransfer;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Transfer this +{n} to another piece for {pct}% of its cost'**
  String lfTransferLabel(String n, String pct);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Not enough Spirit Stones or Refining Stones'**
  String get lfStrikeShort;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Success! {name}'**
  String lfStrikeOk(String name);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'The strike failed · still +{n}'**
  String lfStrikeFail(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{n} strikes · now +{lvl}'**
  String lfStrikesMade(String n, String lvl);

  /// F43 transfer
  ///
  /// In en, this message translates to:
  /// **'Enhancement transfer'**
  String get lfTransferTitle;

  /// F43 transfer
  ///
  /// In en, this message translates to:
  /// **'Move this +{n} to another piece of the same slot for {pct}% of its cost. The old piece drops to +0.'**
  String lfTransferBody(String n, String pct);

  /// F43 transfer
  ///
  /// In en, this message translates to:
  /// **'No other {slot} in your Bag below this level.'**
  String lfTransferNone(String slot);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Move to {name} for {stones} Spirit Stones'**
  String lfTransferTo(String name, String stones);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{name} is now +{n}'**
  String lfTransferDone(String name, String n);

  /// F45 category
  ///
  /// In en, this message translates to:
  /// **'Swords'**
  String get lfCatSwords;

  /// F45 category
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get lfCatArmor;

  /// F45 category
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get lfCatAccessories;

  /// F45 category
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get lfCatTools;

  /// F45 type
  ///
  /// In en, this message translates to:
  /// **'Pickaxe'**
  String get lfPickaxe;

  /// F45 trait
  ///
  /// In en, this message translates to:
  /// **'−{pct}% swing time'**
  String lfToolTrait(String pct);

  /// F45 trait
  ///
  /// In en, this message translates to:
  /// **'Rolls its main stat and affixes'**
  String get lfArmorTrait;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Selected recipe: {name}, tier {tier} {type}, forges in {time} for {xp} Forging XP'**
  String lfRecipeHeadLabel(
    String name,
    String tier,
    String type,
    String time,
    String xp,
  );

  /// F45 chip
  ///
  /// In en, this message translates to:
  /// **'T{tier} · {type}'**
  String lfTierType(String tier, String type);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, tier {tier}, locked until Forging {level}'**
  String lfCraftLockedLabel(String name, String tier, String level);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, tier {tier}'**
  String lfCraftRecipeLabel(String name, String tier);

  /// F45 strip
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get lfOwned;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Recipe: {name}'**
  String lfCraftCardLabel(String name);

  /// F45 chip
  ///
  /// In en, this message translates to:
  /// **'T{tier} · Forging {level}'**
  String lfTierForging(String tier, String level);

  /// F45 card
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get lfNeeds;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Ingredients, needed / owned: {list}'**
  String lfNeedsLabel(String list);

  /// F45 card
  ///
  /// In en, this message translates to:
  /// **'Rarity odds'**
  String get lfRarityOdds;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Rarity odds at Forging {lvl}: Mortal {m}%, Spirit {s}%, Earth {e}%, Heaven {h}%'**
  String lfRarityOddsLabel(String lvl, String m, String s, String e, String h);

  /// F45 note
  ///
  /// In en, this message translates to:
  /// **'No craft running'**
  String get lfForgeIdle;

  /// F45 note
  ///
  /// In en, this message translates to:
  /// **'T{tier} · Forging {level}'**
  String lfTierLocked(String tier, String level);

  /// F45 note
  ///
  /// In en, this message translates to:
  /// **'Damage × rolls in the rarity\'s range; a higher Forging level tilts the odds. Immortal never crafts.'**
  String get lfCraftRule;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Craft queue: {n} of {max} slots busy. Add this craft to the queue'**
  String lfCraftQueueLabel(String n, String max);

  /// F45 action
  ///
  /// In en, this message translates to:
  /// **'Forge'**
  String get lfForge;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Forge one {name} for {stones} Spirit Stones'**
  String lfForgeLabel(String name, String stones);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Repeat: forge this recipe until the ingredients run out'**
  String get lfForgeRepeatLabel;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Missing {n} {item}'**
  String lfForgeMissing(String n, String item);

  /// Currency
  ///
  /// In en, this message translates to:
  /// **'Spirit Stones'**
  String get lfSpiritStones;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Forging {name}…'**
  String lfForgingStarted(String name);

  /// F46 card
  ///
  /// In en, this message translates to:
  /// **'This piece has no affix to reforge'**
  String get lfNoAffixes;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Reroll {stat}: now {value}, the range is {range}'**
  String lfRerollHeadLabel(String stat, String value, String range);

  /// F46 headline
  ///
  /// In en, this message translates to:
  /// **'new affix'**
  String get lfNewAffix;

  /// F46 mode
  ///
  /// In en, this message translates to:
  /// **'Reroll value'**
  String get lfRerollValue;

  /// F46 mode
  ///
  /// In en, this message translates to:
  /// **'Reroll type'**
  String get lfRerollType;

  /// F46 info
  ///
  /// In en, this message translates to:
  /// **'Pick one affix. Reroll value keeps its type and rolls a new value in the tier\'s range; Reroll type draws a new affix from the slot\'s pool. Rarity, set, main stat, enhancement level and the number of stats never change.'**
  String get lfReforgeInfo;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'How reforging works'**
  String get lfReforgeInfoLabel;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}, {n} affixes'**
  String lfReforgeCardLabel(String name, String n);

  /// F46 card
  ///
  /// In en, this message translates to:
  /// **'{n} stats'**
  String lfStatsN(String n);

  /// F46 card
  ///
  /// In en, this message translates to:
  /// **'+{enh} · {n} affixes'**
  String lfEnhAffixes(String enh, String n);

  /// F46 strip
  ///
  /// In en, this message translates to:
  /// **'Equipped · tap to reforge'**
  String get lfEquippedReforge;

  /// F46 strip
  ///
  /// In en, this message translates to:
  /// **'Reforge II · {realm} 1'**
  String lfReforge2At(String realm);

  /// F46 note
  ///
  /// In en, this message translates to:
  /// **'Last rolls'**
  String get lfLastRolls;

  /// F46 note
  ///
  /// In en, this message translates to:
  /// **'No rolls yet'**
  String get lfNoRolls;

  /// F46 note
  ///
  /// In en, this message translates to:
  /// **'{value} · now'**
  String lfRollNow(String value);

  /// F46 note
  ///
  /// In en, this message translates to:
  /// **'Never changes rarity, set, main stat or affix count. Reroll type draws a new affix instead.'**
  String get lfReforgeRule;

  /// F46 action
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get lfHistory;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Reforge history for this piece'**
  String get lfHistoryLabel;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Last rolls: {rolls}'**
  String lfHistoryToast(String rolls);

  /// F46 action
  ///
  /// In en, this message translates to:
  /// **'Reforge'**
  String get lfReforge;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Reforge: reroll {stat} for {dao} Dao Pattern Stone and {stones} Spirit Stones'**
  String lfReforgeLabel(String stat, String dao, String stones);

  /// F46 action
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lfLock;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Lock affixes: part of Reforge II, reach {realm} 1'**
  String lfLockLabel(String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{stat}, {value}, range {range}'**
  String lfAffixLabel(String stat, String value, String range);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{stat} → {value}'**
  String lfReforged(String stat, String value);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{n} items picked: {stones} Spirit Stones and {ref} Refining Stones back'**
  String lfHeapLabel(String n, String stones, String ref);

  /// F47 headline
  ///
  /// In en, this message translates to:
  /// **'Tap gear to pick it'**
  String get lfPickToSalvage;

  /// F47 bag
  ///
  /// In en, this message translates to:
  /// **'Bag · gear · tap to pick'**
  String get lfBagPick;

  /// F47 bag
  ///
  /// In en, this message translates to:
  /// **'{n} of {used} / {cap} slots'**
  String lfBagSlots(String n, String used, String cap);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Returns for the {n} selected items'**
  String lfReturnsLabel(String n);

  /// F47 card
  ///
  /// In en, this message translates to:
  /// **'You get back'**
  String get lfYouGetBack;

  /// F47 card
  ///
  /// In en, this message translates to:
  /// **'{n} items'**
  String lfItemsN(String n);

  /// F47 info
  ///
  /// In en, this message translates to:
  /// **'Salvage returns Spirit Stones by rarity and tier; Earth adds 1 ore of its tier; enhanced pieces return half their Refining Stones; Heaven has a 10% Dao Pattern Stone chance, Immortal always gives 1. Locked and equipped pieces can\'t be picked.'**
  String get lfSalvageInfo;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'What salvage returns'**
  String get lfSalvageInfoLabel;

  /// F47 card
  ///
  /// In en, this message translates to:
  /// **'T{n} ore'**
  String lfTierOre(String n);

  /// F47 chip
  ///
  /// In en, this message translates to:
  /// **'Confirm Earth+'**
  String get lfConfirmEarth;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Confirm before salvaging Earth rarity and above: {state}'**
  String lfConfirmEarthLabel(String state);

  /// F47 chip
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage'**
  String get lfAutoSalvage;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage: {state}'**
  String lfAutoSalvageLabel(String state);

  /// F47 chip
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage {n}/{max}'**
  String lfAutoSalvageCount(String n, String max);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage, locked: salvage {max} items by hand for Hoarder\'s Regret ({n} of {max})'**
  String lfAutoSalvageLockedLabel(String max, String n);

  /// F47 note
  ///
  /// In en, this message translates to:
  /// **'Per item'**
  String get lfPerItem;

  /// F47 note
  ///
  /// In en, this message translates to:
  /// **'Enhanced gear returns half its Refining Stones. Heaven: {pct}% Dao Pattern Stone, Immortal: 1.'**
  String lfSalvageRule(String pct);

  /// F47 action
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get lfSelectAll;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Select every unlocked Spirit-or-lower item'**
  String get lfSelectAllLabel;

  /// F47 action
  ///
  /// In en, this message translates to:
  /// **'Salvage ×{n}'**
  String lfSalvageN(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Salvage the {n} selected items for {stones} Spirit Stones and {ref} Refining Stones'**
  String lfSalvageLabel(String n, String stones, String ref);

  /// F47 action
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get lfFilters;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Filters: rarity, tier, slot'**
  String get lfFiltersLabel;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, locked: never salvaged'**
  String lfSalvageLockedLabel(String name);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {rarity}, tier {tier}'**
  String lfSalvagePickLabel(String name, String rarity, String tier);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Earth or better in the pile: tap Salvage again to salvage {n} items'**
  String lfConfirmEarthToast(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Salvaged {n} · +{stones} Spirit Stones · +{ref} Refining Stones'**
  String lfSalvaged(String n, String stones, String ref);

  /// F23 title
  ///
  /// In en, this message translates to:
  /// **'Rebirth'**
  String get lfRebirthTitle;

  /// F23 header
  ///
  /// In en, this message translates to:
  /// **'Mortal Body'**
  String get lfMortalBody;

  /// F23 header
  ///
  /// In en, this message translates to:
  /// **'Reincarnate? · {realm} · {body}'**
  String lfReincarnateQ(String realm, String body);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Life {n}, {days} days'**
  String lfLifeLabel(String n, String days);

  /// F23 chip
  ///
  /// In en, this message translates to:
  /// **'Life {n}'**
  String lfLifeN(String n);

  /// F23 chip
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String lfDaysShort(String n);

  /// F23 projection
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String lfDays(String n);

  /// F23 advice
  ///
  /// In en, this message translates to:
  /// **'Great time · next level takes {time}'**
  String lfAdviceGreat(String time);

  /// F23 advice
  ///
  /// In en, this message translates to:
  /// **'Good time · next level takes {time}'**
  String lfAdviceGood(String time);

  /// F23 advice
  ///
  /// In en, this message translates to:
  /// **'Too early · only +{pct}% more Qi rate'**
  String lfAdviceEarly(String pct);

  /// F23 gain
  ///
  /// In en, this message translates to:
  /// **'You will gain'**
  String get lfYouWillGain;

  /// F23 gain
  ///
  /// In en, this message translates to:
  /// **'Qi rate ×'**
  String get lfQiRateX;

  /// F23 gain
  ///
  /// In en, this message translates to:
  /// **'Body ×'**
  String get lfBodyX;

  /// F23 gain
  ///
  /// In en, this message translates to:
  /// **'Karma'**
  String get lfKarma;

  /// F23 gain
  ///
  /// In en, this message translates to:
  /// **'balance → {n}'**
  String lfKarmaBalance(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Back to {realm} in about {next}; this life took {now}'**
  String lfProjectionLabel(String realm, String next, String now);

  /// F23 projection
  ///
  /// In en, this message translates to:
  /// **'This life'**
  String get lfThisLife;

  /// F23 projection
  ///
  /// In en, this message translates to:
  /// **'Next life'**
  String get lfNextLife;

  /// F23 projection
  ///
  /// In en, this message translates to:
  /// **'Back to <g>{realm}</g> in ~{time}'**
  String lfBackIn(String realm, String time);

  /// F23 projection
  ///
  /// In en, this message translates to:
  /// **'Back to <g>{realm}</g> in ~{time} · <l>{next}</l> would give +{gain}×'**
  String lfBackInTease(String realm, String time, String next, String gain);

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Your soul keeps'**
  String get lfSoulKeeps;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Gear, swords, inventory'**
  String get lfKeep1;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Techniques, pets, fields'**
  String get lfKeep2;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Life skills, mastery'**
  String get lfKeep3;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Jade, achievements, titles'**
  String get lfKeep4;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'Routines, retreat points'**
  String get lfKeep5;

  /// F23 keeps
  ///
  /// In en, this message translates to:
  /// **'<g>{pct}%</g> of Spirit Stones'**
  String lfKeepStones(String pct);

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Left behind'**
  String get lfLeftBehind;

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Realm, level, both pools'**
  String get lfLose1;

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Body stage, layers'**
  String get lfLose2;

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'{pct}% of Spirit Stones'**
  String lfLoseStones(String pct);

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Maps, grounds, dungeons'**
  String get lfLose4;

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Buffs, tower floor'**
  String get lfLose5;

  /// F23 lose
  ///
  /// In en, this message translates to:
  /// **'Injuries cleared'**
  String get lfInjuriesCleared;

  /// F23 action
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get lfNotYet;

  /// F23 action
  ///
  /// In en, this message translates to:
  /// **'Claim ›'**
  String get lfClaim;

  /// F23 footer
  ///
  /// In en, this message translates to:
  /// **'Hold 2 s · the fill shows your progress · new lives start with full starting pools'**
  String get lfHoldFooter;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Hold for 2 seconds to reincarnate and begin the next life'**
  String get lfHoldLabel;

  /// F23 action
  ///
  /// In en, this message translates to:
  /// **'Hold to Reincarnate'**
  String get lfHoldToReincarnate;

  /// F23 action
  ///
  /// In en, this message translates to:
  /// **'Begin the next life · Life {n}'**
  String lfBeginNextLife(String n);

  /// F23 animation
  ///
  /// In en, this message translates to:
  /// **'Life {n} begins.'**
  String lfLifeBegins(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Life {n} begins · Qi rate {qi} · Body {body}'**
  String lfLifeBeginsToast(String n, String qi, String body);

  /// F23 animation
  ///
  /// In en, this message translates to:
  /// **'Tap to skip'**
  String get lfSkip;

  /// F23 warning (fixture)
  ///
  /// In en, this message translates to:
  /// **'{n} quest rewards unclaimed'**
  String lfQuestWarning(String n);

  /// F60 title
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get lfRoutineTitle;

  /// F60 name
  ///
  /// In en, this message translates to:
  /// **'Routine name'**
  String get lfRoutineName;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Routine name: {name}, tap to rename'**
  String lfRenameLabel(String name);

  /// F60 steps
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get lfSteps;

  /// F60 steps
  ///
  /// In en, this message translates to:
  /// **'of {n} unlocked'**
  String lfOfUnlocked(String n);

  /// F60 presets
  ///
  /// In en, this message translates to:
  /// **'Start from a preset'**
  String get lfStartFromPreset;

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String lfStepN(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Step 4 is locked: unlock it with the Karma perk Disciplined Routine'**
  String get lfStep4Label;

  /// F60 step 4
  ///
  /// In en, this message translates to:
  /// **'Karma perk'**
  String get lfKarmaPerk;

  /// F60 step 4
  ///
  /// In en, this message translates to:
  /// **'Disciplined Routine'**
  String get lfDisciplinedRoutine;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Repeat from step 1: {state}'**
  String lfLoopLabel(String state);

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'Repeat from step 1'**
  String get lfRepeatFrom1;

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'Loop · on'**
  String get lfLoopOn;

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'Loop · off'**
  String get lfLoopOff;

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'Upkeep per loop'**
  String get lfUpkeepPerLoop;

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get lfFree;

  /// F60 loop
  ///
  /// In en, this message translates to:
  /// **'{n} stones / h'**
  String lfStonesPerHour(String n);

  /// F60 parchment
  ///
  /// In en, this message translates to:
  /// **'Reads as'**
  String get lfReadsAs;

  /// F60 note
  ///
  /// In en, this message translates to:
  /// **'Routines never break through and never start a tribulation.'**
  String get lfSafety1;

  /// F60 note
  ///
  /// In en, this message translates to:
  /// **'After a breakthrough, Battle waits until HP reaches your resume point ({pct}%).'**
  String lfSafety2(String pct);

  /// F60 last loop
  ///
  /// In en, this message translates to:
  /// **'No loop finished yet'**
  String get lfNoLoopYet;

  /// F60 last loop
  ///
  /// In en, this message translates to:
  /// **'Last loop · {time}'**
  String lfLastLoop(String time);

  /// F60 last loop
  ///
  /// In en, this message translates to:
  /// **'+{n} Max Qi'**
  String lfMaxQiPlus(String n);

  /// F60 last loop
  ///
  /// In en, this message translates to:
  /// **'+{n} Max HP'**
  String lfMaxHpPlus(String n);

  /// F60 last loop
  ///
  /// In en, this message translates to:
  /// **'{n} kills'**
  String lfKillsN(String n);

  /// F60 action
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get lfPause;

  /// F60 action
  ///
  /// In en, this message translates to:
  /// **'Start Routine'**
  String get lfStartRoutine;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Routines open at {realm}'**
  String lfRoutinesLocked(String realm);

  /// F60 header
  ///
  /// In en, this message translates to:
  /// **'Running · loop {n}'**
  String lfRunningLoop(String n);

  /// F60 header
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get lfNotSaved;

  /// F60 header
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get lfPaused;

  /// F60 preset
  ///
  /// In en, this message translates to:
  /// **'Grind & Grow'**
  String get lfPresetGrind;

  /// F60 preset
  ///
  /// In en, this message translates to:
  /// **'Body Focus'**
  String get lfPresetBody;

  /// F60 preset
  ///
  /// In en, this message translates to:
  /// **'Pure Cultivation'**
  String get lfPresetPure;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Start from the preset {name}'**
  String lfPresetLabel(String name);

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get lfActBattle;

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get lfActTrain;

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get lfActMeditate;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Step {n}: {act}. Tap to change the activity'**
  String lfStepActLabel(String n, String act);

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'for'**
  String get lfFor;

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'until'**
  String get lfUntil;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Reorder step {n} (long-press removes it)'**
  String lfReorderLabel(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'A Routine needs at least one step'**
  String get lfOneStepMin;

  /// F60 step
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get lfAddStep;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Location: {place}. Tap to change'**
  String lfLocationLabel(String place);

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'HP below {pct}%'**
  String lfHpBelow(String pct);

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'HP is full'**
  String get lfHpFull;

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'Qi is full'**
  String get lfQiFull;

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get lfOneHour;

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'= retreat point'**
  String get lfRetreatPoint;

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'= resume point'**
  String get lfResumePoint;

  /// F60 until
  ///
  /// In en, this message translates to:
  /// **'or: until Qi = Max'**
  String get lfOrQiMax;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Until: {cond}. Tap to change'**
  String lfUntilLabel(String cond);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'until HP < {pct}%'**
  String lfReadsHpBelow(String pct);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'until HP is full'**
  String get lfReadsHpFull;

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'until Qi is full'**
  String get lfReadsQiFull;

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'for {time}'**
  String lfReadsFor(String time);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'fight in <b>{place}</b> {until}'**
  String lfReadsFight(String place, String until);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'train at <b>{place}</b> {until}'**
  String lfReadsTrain(String place, String until);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'meditate at <b>{place}</b> {until}'**
  String lfReadsMeditate(String place, String until);

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **', then '**
  String get lfReadsThen;

  /// F60 reads
  ///
  /// In en, this message translates to:
  /// **'Repeat.'**
  String get lfReadsRepeat;

  /// F61 title
  ///
  /// In en, this message translates to:
  /// **'Welcome back from seclusion'**
  String get lfWelcomeBack;

  /// F61 subtitle
  ///
  /// In en, this message translates to:
  /// **'You were away <g>{time}</g>'**
  String lfAwayFor(String time);

  /// F61 subtitle
  ///
  /// In en, this message translates to:
  /// **'You were away <g>{time}</g> · Routine: <j>{routine}</j>'**
  String lfAwayRoutine(String time, String routine);

  /// F61 timeline
  ///
  /// In en, this message translates to:
  /// **'How the time burned'**
  String get lfHowTimeBurned;

  /// F61 tile
  ///
  /// In en, this message translates to:
  /// **'Max Qi grew'**
  String get lfMaxQiGrew;

  /// F61 tile
  ///
  /// In en, this message translates to:
  /// **'Max HP grew'**
  String get lfMaxHpGrew;

  /// F61 spoils
  ///
  /// In en, this message translates to:
  /// **'SPOILS · <b>{n} KILLS</b> IN {map}'**
  String lfSpoilsKills(String n, String map);

  /// F61 spoils
  ///
  /// In en, this message translates to:
  /// **'SPOILS'**
  String get lfSpoils;

  /// F61 spoils
  ///
  /// In en, this message translates to:
  /// **'Nothing dropped this time.'**
  String get lfNoSpoils;

  /// F61 ribbon
  ///
  /// In en, this message translates to:
  /// **'Your Qi pool is full'**
  String get lfQiPoolFull;

  /// F61 ribbon
  ///
  /// In en, this message translates to:
  /// **'Your Qi pool'**
  String get lfQiPool;

  /// F61 line
  ///
  /// In en, this message translates to:
  /// **'Internal Injury'**
  String get lfInternalInjury;

  /// F61 line
  ///
  /// In en, this message translates to:
  /// **'Qi Deviation'**
  String get lfQiDeviation;

  /// F61 line
  ///
  /// In en, this message translates to:
  /// **'<j>{n} injury healed</j> ({type}, ended {ago} ago)'**
  String lfInjuriesHealed(String n, String type, String ago);

  /// F61 line
  ///
  /// In en, this message translates to:
  /// **'Stopped at the <b>{cap}</b> offline cap · away {away}'**
  String lfCapReached(String cap, String away);

  /// F61 line
  ///
  /// In en, this message translates to:
  /// **'Within the <b>{cap}</b> offline cap · {unused} unused · no upkeep'**
  String lfCapWithin(String cap, String unused);

  /// F61 action
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get lfCollect;

  /// F61 action
  ///
  /// In en, this message translates to:
  /// **'Collect ×2'**
  String get lfCollect2;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to collect twice the spoils'**
  String get lfCollect2Label;

  /// F61 badge
  ///
  /// In en, this message translates to:
  /// **'ad'**
  String get lfAd;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'No more ×2 today'**
  String get lfAdCapped;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'×2 isn\'t available right now'**
  String get lfAdLocked;

  /// F61 footer
  ///
  /// In en, this message translates to:
  /// **'Spoils go to your Bag · levels are never bought while you\'re away'**
  String get lfOfflineFooter;

  /// F61 timeline
  ///
  /// In en, this message translates to:
  /// **'retreated ×{n} at HP {pct}% · resumed after Train'**
  String lfRetreatedLine(String n, String pct);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get shTabFeatured;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade'**
  String get shTabJade;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'No Ads'**
  String get shTabNoAds;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get shTabCosmetics;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade Shop'**
  String get shTabJadeShop;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get shTabEvents;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade buys cosmetics and convenience only. Money never buys realms or permanent power.'**
  String get shPromise;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get shRestore;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Prices in {currency} · billed through {store}'**
  String shBilled(String currency, String store);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **' / day'**
  String get shPerDay;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'for 30 days'**
  String get shForDays;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'MOST POPULAR'**
  String get shMostPopular;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Monthly Jade Card'**
  String get shMonthlyTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} Jade on every login day, 30 days.\n{total} Jade in all, plus <c>+10% Qi</c> while active.'**
  String shMonthlyDesc(String n, String total);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} Jade total'**
  String shJadeTotal(String n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **' / month'**
  String get shPerMonth;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Active · {n} d left'**
  String shDaysLeft(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shActive;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'ONE-TIME'**
  String get shOneTime;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'PERMANENT'**
  String get shPermanent;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'FREE TODAY'**
  String get shFreeToday;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Starter Pack'**
  String get shStarterName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Spirit gear set · 3 Qi pills · 300 Jade'**
  String get shStarterDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Immortal Cave'**
  String get shCaveName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Offline 8 h → <j>{h}</j> · +1 worker · forever'**
  String shCaveDesc(String h);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String shHours(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get shNoAdsName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'All ad rewards instantly. No ads, ever.'**
  String get shNoAdsDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Daily Chest'**
  String get shChestName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Bonus stones and materials, once a day.'**
  String get shChestDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Free · ad'**
  String get shFreeAd;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Open the Daily Chest, watch an ad'**
  String get shChestLabel;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get shChestTomorrow;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'From day 2'**
  String get shChestSoon;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shOwnedBtn;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'All ad rewards, instantly and forever.'**
  String get shNoAdsLine;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'First purchase of every pack ×2'**
  String get shFirstBuyRibbon;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'×2 FIRST BUY'**
  String get shFirstBuyTag;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade'**
  String get shJadeWord;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'+{n} bonus'**
  String shBonus(String n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} Jade for {price}'**
  String shPackLabel(String n, String price);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Ad rewards'**
  String get shAdRewards;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'what Remove Ads speeds up'**
  String get shAdRewardsHint;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'1 per attempt'**
  String get shPerAttempt;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} a day'**
  String shPerDay2(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'With Remove Ads every reward above arrives at once, no video. The daily limits stay the same.'**
  String get shAdsNote;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Remove Ads is yours: every reward above arrives at once, no video. The daily limits stay the same.'**
  String get shAdsOwnedNote;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Auto-Breakthrough'**
  String get shAutoBtTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Breaks through levels 1–8 for you when your pool already covers the cost. Never gates, never cheaper or more likely.'**
  String get shAutoBtDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Breaks through levels 1–8 for you when your pool already covers the cost. Never gates. Never cheaper or more likely.'**
  String get shAutoBtDesc2;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Auto-Breakthrough, permanent, {n} Jade'**
  String shAutoBtLabel(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'On / off in Settings'**
  String get shOnOffSettings;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} Jade'**
  String shJadePrice(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get shSecPermanent;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'bought once · kept through every rebirth'**
  String get shHintPermanent;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Bag +{n} slots'**
  String shBagTitle(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{a} → <j>{b}</j> slots · every life'**
  String shBagDesc(String a, String b);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Step {k} of {n}'**
  String shBagStep(int k, int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'then {price}'**
  String shThen(String price);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'last one'**
  String get shLastStep;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'All {n} bought'**
  String shBagDone(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Maxed'**
  String get shMaxed;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Karma respec'**
  String get shKarmaTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Reset all Karma perks'**
  String get shKarmaDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'First free · then 200 Jade'**
  String get shKarmaLim;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get shComing;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get shSecDaily;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'resets at {time} · caps shared with the ad'**
  String shHintDaily(String time);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Extra dungeon entry'**
  String get shEntryTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'One more dungeon run today'**
  String get shEntryDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{a} / {b} today'**
  String shToday(int a, int b);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'+{n} by ad'**
  String shByAd(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sword Pavilion refresh'**
  String get shPavTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Three new swords, right now'**
  String get shPavDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade instead of an ad'**
  String get shAdSkipTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Skip any rewarded ad (speed-up: 10)'**
  String get shAdSkipDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'same cap as the ad'**
  String get shSameCap;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Boosts'**
  String get shSecBoosts;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'1 h each, stack to 6 h · 3 a day, shared with the ad'**
  String get shHintBoosts;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Qi Surge'**
  String get shQiSurge;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'×2 Qi'**
  String get shQiSurgeDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tempering Surge'**
  String get shTemperSurge;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'×2 Tempering'**
  String get shTemperSurgeDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Fortune Charm'**
  String get shFortune;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'×2 battle Stones'**
  String get shFortuneDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Artisan\'s Focus'**
  String get shArtisan;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'×2 life-skill speed'**
  String get shArtisanDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Instant'**
  String get shSecInstant;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'no limit · pick the timer next'**
  String get shHintInstant;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Speed-up −30 min'**
  String get shSpeedTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'worker jobs'**
  String get shSpeedDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'No job'**
  String get shNoJob;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Finish now'**
  String get shFinishTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'10 per 30 min left'**
  String get shFinishDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Injury cure'**
  String get shCureTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'or wait 5 min'**
  String get shCureDesc;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Paid in Jade · a free player earns about 1,300 Jade a month'**
  String get shJadeFooter;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'+{n} Jade'**
  String shJadeGained(String n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'+{n} Spirit Stones'**
  String shStonesGained(String n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Thank you! Purchase complete.'**
  String get shThanks;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Purchase pending…'**
  String get shPending;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be granted.'**
  String get shFailed;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'You already own this.'**
  String get shOwned;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Purchases checked · all up to date'**
  String get shRestored;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'No more today · back after the daily reset'**
  String get shAdCapped;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get shAdLater;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Not enough Jade'**
  String get shShortJade;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Can\'t buy that right now'**
  String get shCantBuy;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Starter Pack offer'**
  String get soDialog;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'ONE-TIME OFFER'**
  String get soOneTime;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Everything a young cultivator needs to leave the valley.'**
  String get soLine;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Spirit Robe'**
  String get soRobe;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Bracers'**
  String get soBracers;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get soBoots;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Qi Pills'**
  String get soPills;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Spirit-rarity gear at your tier (T{tier}) · {n} Qi Gathering Pills'**
  String soDetail(String tier, String n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'VALUE'**
  String get soValue;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Worth \$9.99'**
  String get soWorth;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'−90%'**
  String get soDiscount;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get soNotNow;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Shown at most once a day, never more. Buy once, keep it through every rebirth.'**
  String get soFoot;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Settings, help and more'**
  String get muSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get muAccount;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get muLocalSave;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get muSettings;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sound · alerts · account'**
  String get muSettingsSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get muHelp;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'FAQ · guides'**
  String get muHelpSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get muSupport;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Write to the Elders'**
  String get muSupportSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get muJournal;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Memory journal'**
  String get muJournalSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get muCosmetics;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Robes & dyes'**
  String get muCosmeticsSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Codes'**
  String get muCodes;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Redeem a gift code'**
  String get muCodesSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sword Pavilion'**
  String get muPavilion;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Refresh in {t}'**
  String muPavilionSub(String t);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Opens at {at}'**
  String muOpensAt(String at);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sect'**
  String get muSect;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Locked · SF 1 · M3'**
  String get muSectSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get muEvents;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get muEventsSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get muId;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Player ID copied'**
  String get muIdCopied;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Player ID {id}, tap to copy'**
  String muIdLabel(String id);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'v{v} ({b})'**
  String muVersion(String v, String b);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get muDebug;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Privacy · Terms · Credits'**
  String get muLegal;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Privacy · Terms · Credits · Idle Cultivation © 2026'**
  String get muFooter;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get seTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get seSound;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get seMusic;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get seEffects;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get seAmbience;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get seNotifications;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'max 2 a day'**
  String get seMax2;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Offline gains capped ({h} h)'**
  String seNotifyCap(int h);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Offline cap reached'**
  String get seNotifyCapLabel;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Routine stopped'**
  String get seNotifyRoutine;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get seQuiet;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get seOff;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Cultivation'**
  String get seCultivation;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Auto-Breakthrough'**
  String get seAutoBt;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get seOwned;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{n} Jade'**
  String seAutoBtGet(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Display & comfort'**
  String get seDisplay;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get seLanguage;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get seEnglish;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get seReduceMotion;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Hold to auto-tap · 5/s'**
  String get seHoldTap;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get seAccount;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Cloud save'**
  String get seCloud;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'coming soon'**
  String get seCloudSoon;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get seLink;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Export save code'**
  String get seExport;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Your whole save as one code. Keep it somewhere safe or send it to support.'**
  String get seExportBody;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{size} · base64 of the gzipped save'**
  String seExportSize(String size);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get seCopy;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Save code copied'**
  String get seCopied;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get seRestore;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get seCheck;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get sePrivacy;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get seTerms;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get seCredits;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Your new body'**
  String get crTitle;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Reborn as a mortal · you remember everything'**
  String get crSub;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Choose your body'**
  String get crChoose;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get crMale;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get crFemale;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'{name}, selected'**
  String crSelected(String name);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Robe dye'**
  String get crRobeDye;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Realm robes change as you climb'**
  String get crRobeHint;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Recolours the robe · more dyes in Cosmetics'**
  String get crDyeHint;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Moon White & Blue'**
  String get crDyeMoon;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Vermilion'**
  String get crDyeVermilion;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Jade'**
  String get crDyeJade;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Ink Black'**
  String get crDyeInk;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Sunset Gold'**
  String get crDyeGold;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get crDyeViolet;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get crDyePlum;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get crName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Brush name'**
  String get crBrushName;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Name, tap to edit'**
  String get crNameLabel;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Random name'**
  String get crRandom;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get crBegin;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Your journey begins at the {place}, {realm}'**
  String crFoot(String place, String realm);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Skip tutorial'**
  String get tuSkip;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tutorial · {n} of {total}'**
  String tuCounter(int n, int total);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tuGotIt;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'First breath'**
  String get tu1Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tap to open your meridians'**
  String get tu1Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tap your cultivator to gather Qi faster. Your dantian expands only when it is <b>full</b>, and only while you <b>Meditate</b>.'**
  String get tu1Body;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'1 s of Qi per tap · first level-up in seconds'**
  String get tu1Foot;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Break through'**
  String get tu2Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Spend your Qi to rise'**
  String get tu2Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Your pool covers the first cost. Tap <b>Breakthrough</b>: it spends current Qi, and Max Qi stays.'**
  String get tu2Body;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Breaking through spends Qi. Refill, then grow again.'**
  String get tu2Foot;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'No cap'**
  String get tu3Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Max Qi never stops growing'**
  String get tu3Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'A big pool can pay for several breakthroughs in a row, but you\'ll only see the cost when you try.'**
  String get tu3Body;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get tu4Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Battle is open'**
  String get tu4Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Tap <b>Battle</b>. Your cultivator fights on their own in {place}.'**
  String tu4Body(String place);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Unlocked at {at}'**
  String tu4Foot(String at);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get tu5Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Watch your pools'**
  String get tu5Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'In battle, HP and Qi drain much faster than they slowly regenerate, and nothing grows while fighting. At the <b>retreat point</b> ({pct}% HP) your cultivator stops fighting to avoid dying.'**
  String tu5Body(String pct);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Set it in Combat settings'**
  String get tu5Foot;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get tu6Label;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Train is open'**
  String get tu6Title;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Training refills HP 10× faster than base regen. Only a full body grows stronger, and only while you <b>Train</b>.'**
  String get tu6Body;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Unlocked at {at} · tap to train faster'**
  String tu6Foot(String at);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Memory Fragment I · \"Once, I stood above all under heaven.\"'**
  String get tuMemory1;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Monthly Jade Card · +{n} Jade'**
  String tuMonthlyLogin(int n);

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get tuOk;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get tuVisit;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get tuBag;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Workers keep going whatever you\'re doing.'**
  String get tuTipWorkers;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'The Sword Pavilion sells basic swords for Spirit Stones.'**
  String get tuTipPavilion;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Bag nearly full, set up auto-salvage.'**
  String get tuTipBag;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'You\'ve been retreating a lot. Try an easier zone, a healer pet, or Healing Pills.'**
  String get tuTipLosses;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'HP not full, postpone the tribulation and refill.'**
  String get tuTipTribHp;

  /// Shell boards F50-F67
  ///
  /// In en, this message translates to:
  /// **'Accessories roll 1–3 random stats. Check each one.'**
  String get tuTipAccessory;

  /// Round close button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get mClose;

  /// Round back button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mBack;

  /// Dismiss a card for now (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get mLater;

  /// Pool label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get mHp;

  /// Pool label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi'**
  String get mQi;

  /// Alchemy level a pill needs (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Alchemy {lvl}'**
  String mAlchemyN(String lvl);

  /// Dungeon number (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Dungeon {n}'**
  String mDungeonN(String n);

  /// Region number (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Region {n}'**
  String mRegionN(String n);

  /// Lightning Ward Pill, short (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Ward Pill'**
  String get mWardPill;

  /// Refill wait (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'~{m} min'**
  String mWaitMin(String m);

  /// Refill wait in a small tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'~{m}m'**
  String mWaitMinShort(String m);

  /// Refill wait (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'~{h}h {m}m'**
  String mWaitHm(String h, String m);

  /// No refill rate (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get mWaitNever;

  /// Tribulation survival rating (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get mRatingLow;

  /// Tribulation survival rating (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get mRatingFair;

  /// Tribulation survival rating (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get mRatingGood;

  /// Tribulation survival rating (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Certain'**
  String get mRatingCertain;

  /// Ordinal of the last strike (F22 footer) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{n, select, 1{first} 2{second} 3{third} 4{fourth} 5{fifth} 6{sixth} 7{seventh} 8{eighth} 9{ninth} other{last}}'**
  String mOrdinal(String n);

  /// F03 eyebrow (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Realm Breakthrough'**
  String get btRealmBreakthrough;

  /// From level to level (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String btFromTo(String from, String to);

  /// F03 step (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Step 1 · Vessel check'**
  String get btStep1Vessel;

  /// F03 vessel row (markup: <b> bold, <s> small muted) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>Qi covers the cost</b> <s>· cost {cost}</s>'**
  String btQiCovers(String cost);

  /// F03 vessel row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>Qi is short</b> <s>· cost {cost}</s>'**
  String btQiShort(String cost);

  /// F03 current Qi when it covers the cost (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi {qi} ✓'**
  String btQiHaveOk(String qi);

  /// F03 current Qi (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi {qi}'**
  String btQiHave(String qi);

  /// F03 gate pill row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>Gate pill · {name}</b> <s>{grade}</s>'**
  String btGatePill(String name, String grade);

  /// Gate pill quality (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{grade} grade'**
  String btGrade(String grade);

  /// Gate pill missing (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'not owned'**
  String get btPillMissing;

  /// Owned count (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'×{n} owned'**
  String btOwned(String n);

  /// F03 step (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Step 2 · Heaven\'s roll'**
  String get btStep2Roll;

  /// Under the dial % (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'success'**
  String get btSuccess;

  /// Tutorial gates (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'No roll at this gate: with the Qi cost covered it always opens.'**
  String get btNoRoll;

  /// Breakdown row after the ad (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Ad watched'**
  String get btAdWatched;

  /// Breakdown row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get btWatchAd;

  /// F03 consequence (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>If the roll fails:</b> half the Qi is lost ({lost}), <j>+1 Insight</j> for next time. The pill is kept. No injury.'**
  String btIfFails(String lost);

  /// F03 consequence without tribulation (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>If it succeeds:</b> you enter {target}.'**
  String btIfSucceedsRealm(String target);

  /// F03 consequence; last = btLastStrike or empty (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<r>If it succeeds: Tribulation {trib}</r> follows{last}. It is fought with your <b>current HP</b>.'**
  String btIfSucceedsTrib(String trib, String last);

  /// The last strike multiplier (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **' (strike {n} hits {mult})'**
  String btLastStrike(String n, String mult);

  /// F03 HP bar label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'HP {hp} / {max} · {pct}'**
  String btHpLine(String hp, String max, String pct);

  /// F03 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'You may postpone it and Train up first.'**
  String get btMayPostpone;

  /// F03 plaque (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Attempt Breakthrough'**
  String get btAttempt;

  /// F03 ad button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Watch an ad for +10% success chance'**
  String get btAdLabel;

  /// F03 ad tag after watching (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'✓ +10%'**
  String get btAdDone;

  /// F03 footer (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'2 chance pills per attempt · the gate pill does not count'**
  String get btChanceFooter;

  /// Breakdown row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Base chance'**
  String get btBaseChance;

  /// Breakdown row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Insight ×{n}'**
  String btInsightN(String n);

  /// Breakdown row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Body · {stage}'**
  String btBodyPart(String stage);

  /// Breakdown row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Accessory affix'**
  String get btAffix;

  /// Chance pill slot (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} in use, {bonus}, {n} owned. Tap to change pill'**
  String btPillInUseLabel(String name, String bonus, String n);

  /// Chance pill tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get btInUse;

  /// Chance pill slot (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Empty chance-pill slot. Tap to add a pill'**
  String get btPillAddLabel;

  /// Chance pill tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Add pill'**
  String get btAddPill;

  /// Chance pill slot (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name}, {bonus}, none owned. Alchemy level {lvl}'**
  String btPillLockedLabel(String name, String bonus, String lvl);

  /// F04 title (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Not enough Qi'**
  String get neTitleQi;

  /// F04 title (body) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Not enough HP'**
  String get neTitleHp;

  /// F04 seal (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'危险'**
  String get neSeal;

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'This attempt will fail.'**
  String get neWillFail;

  /// F04 cost line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{action} → {dest} costs <b>{cost} Qi</b>. You have {have}.'**
  String neCostsQi(String action, String dest, String cost, String have);

  /// F04 cost line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{action} → {dest} costs <b>{cost} HP</b>. You have {have}.'**
  String neCostsHp(String action, String dest, String cost, String have);

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Current vs required'**
  String get neCurrentVsRequired;

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Max {max}'**
  String neMax(String max);

  /// F04 bar label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'have {v}'**
  String neHave(String v);

  /// F04 bar label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'cost {v}'**
  String neCost(String v);

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'What you would lose'**
  String get neWhatYouLose;

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>Qi drained to 0.</b> <m>The {have} you have is gone; Max Qi and your level stay.</m>'**
  String neDrainedQi(String have);

  /// F04 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>HP drops to 1.</b> <m>The {have} you have is gone; Max HP and your layer stay.</m>'**
  String neDrainedHp(String have);

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<c>+1 Qi Deviation stack</c> <m>·</m> <b>Qi rate {rate} · ATK {atk}</b> <m>· {time}</m>'**
  String neStackQi(String rate, String atk, String time);

  /// F04 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<r>+1 Internal Injury stack</r> <m>·</m> <b>Tempering {rate} · DEF {def}</b> <m>· {time}</m>'**
  String neStackHp(String rate, String def, String time);

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'You already carry <b>×{n}</b> ({left} left) → together <r>×{total}: Qi rate {rate} · ATK {atk}</r>'**
  String neCarryQi(
    String n,
    String left,
    String total,
    String rate,
    String atk,
  );

  /// F04 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'You already carry <b>×{n}</b> ({left} left) → together <r>×{total}: Tempering {rate} · DEF {def}</r>'**
  String neCarryHp(
    String n,
    String left,
    String total,
    String rate,
    String def,
  );

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Refill first'**
  String get neRefillFirst;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate to refill, about {wait}'**
  String neMeditateLabel(String wait);

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train to refill, about {wait}'**
  String neTrainLabel(String wait);

  /// F04 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate to refill'**
  String get neMeditateRefill;

  /// F04 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train to refill'**
  String get neTrainRefill;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use a Qi Recovery Pill, restores 50% of Max Qi ({gain}), {n} owned'**
  String neQiPillLabel(String gain, String n);

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use a Healing Pill, restores 30% of Max HP ({gain}), {n} owned'**
  String neHealPillLabel(String gain, String n);

  /// F04 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use Qi Recovery Pill'**
  String get neUseQiPill;

  /// F04 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use Healing Pill'**
  String get neUseHealPill;

  /// Chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+{v} Qi'**
  String nePlusQi(String v);

  /// Chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+{v} HP'**
  String nePlusHp(String v);

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Try anyway: the attempt fails and you take a Qi Deviation stack'**
  String get neTryLabelQi;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Try anyway: the attempt fails and you take an Internal Injury stack'**
  String get neTryLabelHp;

  /// F04 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Try anyway'**
  String get neTryAnyway;

  /// F04 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Fails, drains Qi, adds the stack.\nNot recommended.'**
  String get neTryNoteQi;

  /// F04 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Fails, HP drops to 1, adds the stack.\nNot recommended.'**
  String get neTryNoteHp;

  /// F05 eyebrow (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Body stage breakthrough'**
  String get bsTitle;

  /// F05 step (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Step 1 · HP check · cost {cost}'**
  String bsStep1(String cost);

  /// F05 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>HP covers the cost</b> <s>· cost {cost}</s>'**
  String bsHpCovers(String cost);

  /// F05 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>HP is short</b> <s>· cost {cost}</s>'**
  String bsHpShort(String cost);

  /// F05 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'have {v}'**
  String bsHave(String v);

  /// Temper chip reason (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'HP {p}'**
  String bsHpPct(String p);

  /// Temper chip reason (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Blood'**
  String get bsBlood;

  /// Temper chip reason (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Pill'**
  String get bsPill;

  /// F05 step (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Step 2 · Breakthrough materials'**
  String get bsStep2;

  /// F05 step (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Step 3 · What changes'**
  String get bsStep3;

  /// F05 chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'DEF ×{m}'**
  String bsDefMult(String m);

  /// F05 chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get bsMaxHp;

  /// F05 Silver Marrow look (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Silver veins glow while training.'**
  String get bsVisualSilver;

  /// F05 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Whatever HP is left after the cost stays in the pool.'**
  String get bsLeftStays;

  /// F05 rule (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>No roll.</b> With the HP cost covered and the materials it always succeeds. Too little HP: <r>HP drops to 1 and +1 Internal Injury</r> ({rate} Tempering, {def} DEF, {min} min). Materials are kept.'**
  String bsNoRoll(String rate, String def, String min);

  /// F05 plaque (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Temper'**
  String get bsTemper;

  /// Plaque label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Temper: not ready. {reasons}'**
  String bsTemperNotReady(String reasons);

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use a Healing Pill: restores 30% of Max HP, {n} owned'**
  String bsHealLabel(String n);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+{p} Max HP'**
  String bsHealTag(String p);

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train to refill, about {wait}'**
  String bsTrainLabel(String wait);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train {wait}'**
  String bsTrainTag(String wait);

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Go to {map} and defeat {boss}'**
  String bsGoBossLabel(String map, String boss);

  /// F05 footer (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Everything is ready · temper through'**
  String get bsAllReady;

  /// F05 footer (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Fix the red item and the plaque lights up} =2{Fix both red items and the plaque lights up} other{Fix the red items and the plaque lights up}}'**
  String bsFixFooter(int n);

  /// Material source (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Mining {lvl} · {map}'**
  String bsSourceMining(String lvl, String map);

  /// Material source (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{boss}, {map} boss'**
  String bsSourceBoss(String boss, String map);

  /// Material source (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Alchemy {lvl} · the only body pill'**
  String bsSourceMarrow(String lvl);

  /// Material missing (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Need {n} more: {source}'**
  String bsNeedMore(String n, String source);

  /// Go button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Go to {map}'**
  String bsGoLabel(String map);

  /// F06 eyebrow (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Realm reached'**
  String get ruRealmReached;

  /// F06 eyebrow (body) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Body stage reached'**
  String get ruBodyReached;

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} · Tribulation {n} cleared'**
  String ruFromToTrib(String from, String to, String n);

  /// Stat chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi rate'**
  String get ruQiRate;

  /// Stat chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Max Qi'**
  String get ruMaxQi;

  /// Stat chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get ruMaxHp;

  /// Stat chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Tempering'**
  String get ruTempering;

  /// New path (body) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get ruExercise;

  /// New path (body) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Bath'**
  String get ruBath;

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Tribulation rewards:'**
  String get ruTribRewards;

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Thunder Essence ×{n}'**
  String ruEssence(String n);

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Jade ×{n}'**
  String ruJade(String n);

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'New paths open'**
  String get ruNewPaths;

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Memory Fragment {n}'**
  String ruMemory(String n);

  /// F06 label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Memory Fragment {n}, open the Past Life journal'**
  String ruMemoryLabel(String n);

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Consolidating…'**
  String get ruConsolidating;

  /// F06 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'New pool {a} / {b} · Qi refills before it grows again'**
  String ruNewPoolQi(String a, String b);

  /// F06 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'New pool {a} / {b} · HP refills before it grows again'**
  String ruNewPoolHp(String a, String b);

  /// F06 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get ruContinue;

  /// F07 seal (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'走火'**
  String get qdSeal;

  /// F07 seal (Internal Injury) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'内伤'**
  String get iiSeal;

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi Deviation'**
  String get qdTitle;

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Internal Injury'**
  String get iiTitle;

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your Qi ran wild before it could break through.'**
  String get qdSub;

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your body gave way before it could break through.'**
  String get iiSub;

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Had vs needed'**
  String get qdHadVsNeeded;

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'had {v}'**
  String qdHad(String v);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'· now {v}'**
  String qdNow(String v);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'needed {v}'**
  String qdNeeded(String v);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi Deviation · stack {n}'**
  String qdStack(String n);

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Internal Injury · stack {n}'**
  String iiStack(String n);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi rate {r}'**
  String qdRate(String r);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **' · ATK {a}'**
  String qdAtk(String a);

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Tempering {r}'**
  String iiRate(String r);

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **' · DEF {d}'**
  String iiDef(String d);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Heals by itself in {time} · stacks are unlimited'**
  String qdHeals(String time);

  /// Timer label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String qdLeftLabel(String time);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<j>Your level and Max Qi are safe.</j> <m>Only the Qi you had is gone. Max Qi {max} keeps its growth.</m>'**
  String qdSafe(String max);

  /// F07 body (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<j>Your layer and Max HP are safe.</j> <m>Only the HP you had is gone. Max HP {max} keeps its growth.</m>'**
  String iiSafe(String max);

  /// F07 tip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Next time: refill to the <b>{pct} marker</b> before you tap {action}. The warning will tell you.'**
  String qdNextTime(String pct, String action);

  /// F07 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Three ways out'**
  String get qdWaysOut;

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Cure with a Meridian Mending Pill, clears all stacks, {n} owned'**
  String qdCureLabel(String n);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Cure now'**
  String get qdCure;

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate to refill, about {wait} at the reduced rate'**
  String qdMeditateLabel(String wait);

  /// Helper label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train to refill, about {wait} at the reduced rate'**
  String iiTrainLabel(String wait);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate {wait}'**
  String qdMeditateTag(String wait);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train {wait}'**
  String iiTrainTag(String wait);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+{p} Qi'**
  String qdQiPillTag(String p);

  /// F08 seal (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'未成'**
  String get rfSeal;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'The Heavens Refused'**
  String get rfTitle;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Not this time. Your foundation is unharmed.'**
  String get rfSub;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Half the cost is lost'**
  String get rfHalfLost;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'−{v} Qi'**
  String rfLostQi(String v);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi {qi} · cost {cost}'**
  String rfQiCost(String qi, String cost);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'needs {v} to try again'**
  String rfNeeds(String v);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+1 Insight → ×{n}'**
  String rfInsight(String n);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'<b>{p}</b> on the next roll · spent on success'**
  String rfInsightNext(String p);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'No injury · {pill} kept'**
  String rfKept(String pill);

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Gate pill kept.'**
  String get rfKeptNote;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Gate pill kept; the chance pill was spent by the roll.'**
  String get rfKeptSpentNote;

  /// F08 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Next roll <j>{a}</j> <m>· {b} with a new chance pill</m>'**
  String rfNextRoll(String a, String b);

  /// F08 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get rfTryAgain;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Try again: not yet, needs {need} Qi'**
  String rfTryLabel(String need);

  /// F08 chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi {qi}'**
  String rfQiChip(String qi);

  /// Helper tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'+{p} Max Qi'**
  String rfQiPillTag(String p);

  /// F21 seal (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'天劫'**
  String get tribSeal;

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Heavenly Tribulation'**
  String get tribTitle;

  /// F21 header line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{num} · {name} · {from} → {into}'**
  String tribSub(String num, String name, String from, String into);

  /// Storm eye label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{n} strikes'**
  String tribStrikesLabel(String n);

  /// Under the count (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'strikes'**
  String get tribStrikes;

  /// Hero label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} waits on the summit'**
  String tribHeroLabel(String name);

  /// F21 chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{realm} · {body}'**
  String tribRealmBody(String realm, String body);

  /// F21 chip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Breakthrough pending'**
  String get tribPending;

  /// Table label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Recommended versus your stats'**
  String get tribAsksLabel;

  /// F21 table (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Heaven asks'**
  String get tribAsks;

  /// F21 table (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get tribNeeded;

  /// F21 table (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get tribYours;

  /// F21 row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get tribMaxHp;

  /// F21 row (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Lightning resist'**
  String get tribResist;

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'est. {dmg} damage in all'**
  String tribDamageOnly(String dmg);

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Resist: {parts} · est. {dmg} damage in all'**
  String tribResistLine(String parts, String dmg);

  /// Panel label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'The fight uses your current pools'**
  String get tribPoolsLabel;

  /// F21 tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'not full'**
  String get tribNotFull;

  /// F21 tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'spent on the gate'**
  String get tribSpentGate;

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Survival from your <r>current</r> HP. Train to full first and it becomes <j>{rating} · {pct}</j>.'**
  String tribSurvival(String rating, String pct);

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Survival from your <j>full</j> HP.'**
  String get tribSurvivalFull;

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get tribReward;

  /// F21 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Essence ×{e} · {j} Jade'**
  String tribRewardLine(String e, String j);

  /// F21 plaque (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Face the Heavens'**
  String get tribFace;

  /// F21 plaque (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'with {hp} HP · {rating}'**
  String tribFaceSub(String hp, String rating);

  /// F21 plaque on cooldown (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Retry in {time} · or watch an ad'**
  String tribRetryIn(String time);

  /// Plaque label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Face the Heavens: start the tribulation now'**
  String get tribFaceLabel;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Postpone and refill: a one-tap Routine, Train to full then Meditate to full'**
  String get tribPostponeLabel;

  /// F21 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Postpone & refill'**
  String get tribPostpone;

  /// F21 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Routine: Train to full → Meditate to full'**
  String get tribPostponeSub;

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use a Healing Pill now, {n} owned'**
  String tribHealLabel(String n);

  /// F21 footer (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Loss: Internal Injury ({min} min) only · realm stays pending · retry in {retry} min / ad'**
  String tribLossRule(String min, String retry);

  /// Hero label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} braces under strike {n}'**
  String f22HeroLabel(String name, String n);

  /// Rail label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Strike {a} of {n}'**
  String f22StrikeOf(String a, String n);

  /// F22 title (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Strike'**
  String get f22Strike;

  /// F22 title (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String f22Of(String n);

  /// HUD label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name}, HP {hp} of {max}, Qi {qi}'**
  String f22HudLabel(String name, String hp, String max, String qi);

  /// HUD (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi {p}'**
  String f22Qi(String p);

  /// HUD (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Healing Pill auto at {p}'**
  String f22HealAuto(String p);

  /// F22 result (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'The Heavens yield · {realm} opens'**
  String f22Won(String realm);

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Survival'**
  String get f22Survival;

  /// F22 tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'At risk'**
  String get f22AtRisk;

  /// F22 tag (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get f22OnTrack;

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'strikes {range} est. <v>{dmg}</v>{last}'**
  String f22Rest(String range, String dmg, String last);

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **' (last {m})'**
  String f22LastX(String m);

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'HP falls to 0 · heal now'**
  String get f22Falls;

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Ends at ~{hp} HP'**
  String f22Ends(String hp);

  /// F22 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'below {p} a Healing Pill fires (+{v})'**
  String f22HealFires(String p, String v);

  /// Button label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use a Healing Pill now, {n} owned, auto at {p} HP'**
  String f22HealLabel(String n, String p);

  /// F22 footer (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Survive the {ord} and {realm} opens · heaven judges you alone, pets wait below'**
  String f22Footer(String ord, String realm);

  /// F22 result (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Struck down'**
  String get f22Lost;

  /// F22 result (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Internal Injury · the realm stays pending · retry in {time}'**
  String f22LostSub(String time);

  /// Card label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} unlocked'**
  String unDialogLabel(String name);

  /// F69 seal (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'解锁'**
  String get unSeal;

  /// F69 ribbon (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'New: {name}'**
  String unNew(String name);

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'UNLOCKED AT {realm} {level}'**
  String unAt(String realm, String level);

  /// F69 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Go there'**
  String get unGoThere;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Also unlocked at {at}'**
  String unAlso(String at);

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Chain Battle, Train and Meditate into a loop that keeps running while you\'re away.'**
  String get unDescRoutines;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Fight monsters on the map for Spirit Stones, gear and materials. Twenty wins clear a zone.'**
  String get unDescCombat;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'A sword shop whose stock changes every 6 hours. Spend Spirit Stones on swords and manuals.'**
  String get unDescPavilion;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train your body: HP grows while you train, and every stage hardens your DEF.'**
  String get unDescBody;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Brew pills from herbs: healing, Qi recovery and the pills that help you break through.'**
  String get unDescAlchemy;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Enhance, craft and salvage gear at the forge.'**
  String get unDescForging;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Clear the waves and the boss of Spirit Vein Cave for ore, crystals and gear.'**
  String get unDescDungeon;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Not yet. Rebirth when progress slows: start again with Karma for permanent perks.'**
  String get unDescRebirth;

  /// F69 line (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'From Golden Core on, the Heavens test each breakthrough with lightning. HP, DEF and resist decide it.'**
  String get unDescTribulations;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the ⟳ tile beside Battle · Cultivate · Train.'**
  String get unFindRoutines;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Battle tile and the Map.'**
  String get unFindCombat;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later in the Shop.'**
  String get unFindShop;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Train tile beside Cultivate.'**
  String get unFindBody;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Alchemy icon on the left.'**
  String get unFindAlchemy;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Gear screen.'**
  String get unFindForge;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Map.'**
  String get unFindMap;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Find it later on the Rebirth icon on the right.'**
  String get unFindRebirth;

  /// F69 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'It comes after a successful roll at a realm gate.'**
  String get unFindTribulations;

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Preset · Grind & Grow'**
  String get unPreset;

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'until HP < {p}'**
  String unUntilHp(String p);

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'until HP full'**
  String get unUntilFull;

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'for 1 h'**
  String get unFor1h;

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get unMeditate;

  /// F69 preset (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Repeats · never breaks through or starts a tribulation'**
  String get unRepeats;

  /// F70 toast (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Ground unlocked'**
  String get grToast;

  /// F70 toast (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} · {verb} {mult}'**
  String grToastSub(String name, String verb, String mult);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get grMeditate;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get grTrain;

  /// Card label (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{name} unlocked'**
  String grDialogLabel(String name);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Meditation Site'**
  String get grMeditationSite;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Training Ground'**
  String get grTrainingGround;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{kind} · {el}'**
  String grKindElement(String kind, String el);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{kind} · {ex}'**
  String grKindFocus(String kind, String ex);

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Min realm'**
  String get grMinRealm;

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Upkeep'**
  String get grUpkeep;

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get grFree;

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{v}/h'**
  String grPerHour(String v);

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Affinity'**
  String get grAffinity;

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{el} {p}'**
  String grAffinityValue(String el, String p);

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get grFocus;

  /// F70 fact (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{p} XP'**
  String grFocusValue(String p);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Compared with your site'**
  String get grCompared;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'{v}/s'**
  String grRate(String v);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Qi while meditating · {a} → {b}'**
  String grQiWhile(String a, String b);

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Tempering while training · {a} → {b}'**
  String grHpWhile(String a, String b);

  /// F70 hint (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your method, <b>{method}</b>, has no element. Learn a {el} method for {p} more here.'**
  String grHintNone(String method, String el, String p);

  /// F70 hint (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your method, <b>{method}</b>, matches this site: {p} included.'**
  String grHintMatch(String method, String p);

  /// F70 hint (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your method, <b>{method}</b> ({mel}), does not match. A {el} method adds {p} here.'**
  String grHintOther(String method, String mel, String el, String p);

  /// F70 hint (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Train <b>{ex}</b> here for {p} mastery XP.'**
  String grHintFocus(String ex, String p);

  /// F70 button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use now'**
  String get grUseNow;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use now opens the map with the Meditate filter on.'**
  String get grUseNowNote;

  /// F70 (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Use now opens the map with the Train filter on.'**
  String get grUseNowNoteTrain;

  /// Level-up banner (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Breakthrough · ATK {m}'**
  String toastBtDetail(String m);

  /// Level-up banner (body) (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Temper Through · DEF {m}'**
  String toastTemperDetail(String m);

  /// Level-up banner (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get toastAuto;

  /// Tip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'A better Meditation Site is unlocked. Switch?'**
  String get tipBetterSite;

  /// Tip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'A better Training Ground is unlocked. Switch?'**
  String get tipBetterGround;

  /// Tip button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get tipSwitch;

  /// Tip (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Your body is behind your realm, train before your tribulation.'**
  String get tipBodyWeak;

  /// Toast (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Quest complete'**
  String get toastQuestDone;

  /// Toast button (modals F03-F71)
  ///
  /// In en, this message translates to:
  /// **'Claim ›'**
  String get toastClaim;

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

  /// Header back button (Character and Pavilion screens)
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get chBack;

  /// Round close button
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get chClose;

  /// Character sub-nav (F30-F34)
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get chNavOverview;

  /// Character sub-nav
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get chNavEquipment;

  /// Character sub-nav
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get chNavTechniques;

  /// Character sub-nav
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get chNavBag;

  /// Character sub-nav
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get chNavPets;

  /// Character sub-nav
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get chNavCosmetics;

  /// Toast for screens not in this build
  ///
  /// In en, this message translates to:
  /// **'{system} opens in a later update'**
  String chComingLater(String system);

  /// F30 title
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get chEquipmentTitle;

  /// F31 title
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get chCharacterTitle;

  /// F33 title
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get chTechniquesTitle;

  /// F34 title
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get chBagTitle;

  /// F53 title
  ///
  /// In en, this message translates to:
  /// **'Sword Pavilion'**
  String get chPavilionTitle;

  /// F30 header pill after the number ("38,420 power")
  ///
  /// In en, this message translates to:
  /// **'power'**
  String get chPowerWord;

  /// Accessibility label of the power pill / box
  ///
  /// In en, this message translates to:
  /// **'Combat power {power}'**
  String chPowerLabel(String power);

  /// Loadout tab (F30)
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get chLoadoutMeditate;

  /// Loadout tab (F30)
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get chLoadoutBattle;

  /// Loadout tab (F30)
  ///
  /// In en, this message translates to:
  /// **'Tribulation'**
  String get chLoadoutTribulation;

  /// Loadout accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name} loadout, active'**
  String chLoadoutActive(String name);

  /// Locked loadout accessibility label (Loadouts are M2)
  ///
  /// In en, this message translates to:
  /// **'{name} loadout, locked: Loadouts arrive in a later update'**
  String chLoadoutLocked(String name);

  /// Toast when tapping a locked loadout
  ///
  /// In en, this message translates to:
  /// **'Loadouts arrive in a later update'**
  String get chLoadoutsLater;

  /// Label under the sword multiplier (F30)
  ///
  /// In en, this message translates to:
  /// **'DAMAGE'**
  String get chDamageCaps;

  /// Empty gear / art slot
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get chSlotEmpty;

  /// Empty slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'{slot}: empty'**
  String chSlotEmptyLabel(String slot);

  /// Sword slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'Sword: {name}, {rarity} rarity {enh}, Damage {mult}'**
  String chSwordSlotLabel(String name, String rarity, String enh, String mult);

  /// Armour slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'{slot}: {name} {enh}, {stats}'**
  String chArmorSlotLabel(String slot, String name, String enh, String stats);

  /// Robe stats under its slot
  ///
  /// In en, this message translates to:
  /// **'+{hp} HP · +{def} DEF'**
  String chArmorRobeLine(String hp, String def);

  /// Bracers stats under its slot
  ///
  /// In en, this message translates to:
  /// **'+{atk} ATK · +{crit} Crit'**
  String chArmorBracersLine(String atk, String crit);

  /// Boots stats under its slot
  ///
  /// In en, this message translates to:
  /// **'+{spd} SPD · +{dodge} Dodge'**
  String chArmorBootsLine(String spd, String dodge);

  /// Accessibility label of the accessory cards
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get chAccessories;

  /// Accessory card accessibility label
  ///
  /// In en, this message translates to:
  /// **'{slot}: {meta}, {stats}'**
  String chAccessoryLabel(String slot, String meta, String stats);

  /// Empty accessory card
  ///
  /// In en, this message translates to:
  /// **'Empty · accessories drop in battle'**
  String get chAccessoryEmpty;

  /// Locked Pendant card
  ///
  /// In en, this message translates to:
  /// **'The Pendant slot opens at {realm} 1'**
  String chPendantSlotOpens(String realm);

  /// Accessory stat count (F30)
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} stats'**
  String chStatsOf(String n, String max);

  /// Tier chip
  ///
  /// In en, this message translates to:
  /// **'T{tier}'**
  String chTierShort(String tier);

  /// Item level chip
  ///
  /// In en, this message translates to:
  /// **'Lv {level}'**
  String chItemLevel(String level);

  /// Accessory stat count chip (F32)
  ///
  /// In en, this message translates to:
  /// **'{n} stats'**
  String chStatsCount(String n);

  /// Auto-equip priority label (F30, shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Prioritise'**
  String get chPrioritise;

  /// Priority chip
  ///
  /// In en, this message translates to:
  /// **'Qi'**
  String get chPrioQi;

  /// Priority chip
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get chPrioBody;

  /// Priority chip
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get chPrioDamage;

  /// Priority chip
  ///
  /// In en, this message translates to:
  /// **'Stones'**
  String get chPrioStones;

  /// Priority chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Prioritise {name} when auto-equipping'**
  String chPrioritiseLabel(String name);

  /// F30 gold button
  ///
  /// In en, this message translates to:
  /// **'Auto-equip best'**
  String get chAutoEquipBest;

  /// Auto-equip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Auto-equip the best gear for {name}'**
  String chAutoEquipLabel(String name);

  /// F32 dialog accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}: item card and comparison'**
  String chCompareLabel(String name);

  /// NEW flag on items
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get chNewTag;

  /// F32: where a new item dropped
  ///
  /// In en, this message translates to:
  /// **'{src} · just now'**
  String chDroppedJustNow(String src);

  /// F32 realm requirement met
  ///
  /// In en, this message translates to:
  /// **'Requires {realm} · you can wear it'**
  String chReqOk(String realm);

  /// F32 realm requirement not met
  ///
  /// In en, this message translates to:
  /// **'Requires {realm} · not yet'**
  String chReqBlocked(String realm);

  /// F32 section label (shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Rolled stats · where each landed in the {rarity} range'**
  String chRolledStats(String rarity);

  /// F32 when an item has no rolled stats
  ///
  /// In en, this message translates to:
  /// **'Fixed stats only'**
  String get chNoRolledStats;

  /// F32 section label (shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Compared with equipped'**
  String get chComparedWithEquipped;

  /// F32 when the item is the equipped one
  ///
  /// In en, this message translates to:
  /// **'This piece is equipped'**
  String get chThisIsEquipped;

  /// F32 when the slot is empty
  ///
  /// In en, this message translates to:
  /// **'Nothing equipped'**
  String get chNothingEquipped;

  /// F32 stat gained
  ///
  /// In en, this message translates to:
  /// **'{v} new'**
  String chDeltaNew(String v);

  /// F32 stat lost
  ///
  /// In en, this message translates to:
  /// **'{v} lost'**
  String chDeltaLost(String v);

  /// F32 verdict start ("Body loadout:")
  ///
  /// In en, this message translates to:
  /// **'{group} loadout:'**
  String chVerdictLoadout(String group);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'{hp} Max HP'**
  String chVerdictHp(String hp);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'faster Qi by {pct}'**
  String chVerdictQiUp(String pct);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'slower Qi by {pct}'**
  String chVerdictQiDown(String pct);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'faster Tempering by {pct}'**
  String chVerdictTemperUp(String pct);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'slower Tempering by {pct}'**
  String chVerdictTemperDown(String pct);

  /// F32 verdict part
  ///
  /// In en, this message translates to:
  /// **'{power} combat power'**
  String chVerdictPower(String power);

  /// F32 verdict when nothing changes
  ///
  /// In en, this message translates to:
  /// **'no change'**
  String get chVerdictSame;

  /// F32 verdict end
  ///
  /// In en, this message translates to:
  /// **'Better for {acts}.'**
  String chVerdictBetterFor(String acts);

  /// F32 verdict end
  ///
  /// In en, this message translates to:
  /// **'Worse for {acts}.'**
  String chVerdictWorseFor(String acts);

  /// F32 verdict end
  ///
  /// In en, this message translates to:
  /// **'Better for {better}, not for {worse}.'**
  String chVerdictMixed(String better, String worse);

  /// Activity name in verdicts
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get chActBattle;

  /// Activity name in verdicts
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get chActTrain;

  /// Activity name in verdicts
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get chActMeditate;

  /// List joiner
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get chListAnd;

  /// List joiner
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get chListOr;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get chEquip;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get chUnequip;

  /// F32 gold button
  ///
  /// In en, this message translates to:
  /// **'Enhance +1'**
  String get chEnhanceOne;

  /// Enhance accessibility label
  ///
  /// In en, this message translates to:
  /// **'Enhance +1 for {stones} Spirit Stones'**
  String chEnhanceLabel(String stones);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Enhanced to +{level}'**
  String chEnhanceSuccess(String level);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'The strike failed · +{level} kept'**
  String chEnhanceFail(String level);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Not enough Spirit Stones or Refining Stones'**
  String get chEnhanceShort;

  /// Button
  ///
  /// In en, this message translates to:
  /// **'Salvage'**
  String get chSalvage;

  /// Salvage accessibility label
  ///
  /// In en, this message translates to:
  /// **'Salvage for {stones} Spirit Stones'**
  String chSalvageLabel(String stones);

  /// Refining Stones returned by salvage
  ///
  /// In en, this message translates to:
  /// **'· {n} Refining'**
  String chSalvageRefining(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Unequip it first to salvage it'**
  String get chSalvageEquipped;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Locked items are never salvaged'**
  String get chSalvageLocked;

  /// Lock button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Lock this item (locked items are never salvaged)'**
  String get chLockItemLabel;

  /// Reforge button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Reforge one stat (Reforge I)'**
  String get chReforgeLabel;

  /// Toast until the Forge screen exists
  ///
  /// In en, this message translates to:
  /// **'Reforge at the Forge (opens at Foundation Establishment 1)'**
  String get chReforgeAtForge;

  /// F31 box label (shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Combat Power'**
  String get chCombatPower;

  /// F31 title row label (shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get chTitleCaps;

  /// F31 title row without a title
  ///
  /// In en, this message translates to:
  /// **'No title yet'**
  String get chNoTitle;

  /// F31 title row accessibility label
  ///
  /// In en, this message translates to:
  /// **'Title: {title}. Change title'**
  String chTitleRowLabel(String title);

  /// Toast on the title row
  ///
  /// In en, this message translates to:
  /// **'Titles are earned from tribulations and achievements'**
  String get chTitlesLater;

  /// F31 banner
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get chStatsTitle;

  /// F31 banner
  ///
  /// In en, this message translates to:
  /// **'Multipliers'**
  String get chMultipliersTitle;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get chStatHp;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'Qi'**
  String get chStatQi;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'ATK'**
  String get chStatAtk;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'DEF'**
  String get chStatDef;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'SPD'**
  String get chStatSpd;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'Crit'**
  String get chStatCrit;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'Dodge'**
  String get chStatDodge;

  /// Stat
  ///
  /// In en, this message translates to:
  /// **'Crit Dmg'**
  String get chStatCritDmg;

  /// F31 element line
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get chElementWord;

  /// F31 element chip
  ///
  /// In en, this message translates to:
  /// **'Beats {element}'**
  String chBeatsElement(String element);

  /// F31 multiplier row
  ///
  /// In en, this message translates to:
  /// **'Qi rate'**
  String get chMultQi;

  /// F31 multiplier row
  ///
  /// In en, this message translates to:
  /// **'Tempering'**
  String get chMultTemper;

  /// F31 multiplier row
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get chMultDamage;

  /// F31 multiplier row
  ///
  /// In en, this message translates to:
  /// **'Spirit Stones'**
  String get chMultStones;

  /// F31 multiplier row
  ///
  /// In en, this message translates to:
  /// **'Life skills'**
  String get chMultLife;

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'Method +{pct}'**
  String chSrcMethod(String pct);

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'School +{pct}'**
  String chSrcSchool(String pct);

  /// F31 source chip when the school is incomplete
  ///
  /// In en, this message translates to:
  /// **'School: {n} of {of} {element}'**
  String chSrcSchoolPartial(String n, String of, String element);

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'Title +{pct}'**
  String chSrcTitle(String pct);

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'Injuries {mult}'**
  String chSrcInjury(String mult);

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'Rebirth {mult}'**
  String chSrcRebirth(String mult);

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'No bonus'**
  String get chSrcNone;

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'No Pendant Spirit Stones stat'**
  String get chSrcNoPendantStones;

  /// F31 source chip
  ///
  /// In en, this message translates to:
  /// **'No Pendant life-skill stat'**
  String get chSrcNoPendantLife;

  /// F31 injury line
  ///
  /// In en, this message translates to:
  /// **'No injuries · all multipliers at full strength'**
  String get chNoInjuries;

  /// F31 injury line with stacks
  ///
  /// In en, this message translates to:
  /// **'Injuries ×{n} · the weakened rows show it in red'**
  String chInjuriesLine(String n);

  /// F33 header chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Comprehension {n}'**
  String chComprehensionLabel(String n);

  /// F33 header chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Manual Fragments {n} of {per}: {per} make a manual'**
  String chFragmentsLabel(String n, String per);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{per} Manual Fragments make a manual'**
  String chFragmentsNeed(String per);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'New manual: {name}'**
  String chManualCombined(String name);

  /// F33 card label (shown uppercase)
  ///
  /// In en, this message translates to:
  /// **'Cultivation method'**
  String get chMethodCaps;

  /// F33 method card accessibility label
  ///
  /// In en, this message translates to:
  /// **'Cultivation method: {name}, {element}, tier {tier}, Comprehension level {level}. Change method'**
  String chMethodCardLabel(
    String name,
    String element,
    String tier,
    String level,
  );

  /// Method Qi bonus chip
  ///
  /// In en, this message translates to:
  /// **'+{pct} Qi'**
  String chQiBonusChip(String pct);

  /// Level chip
  ///
  /// In en, this message translates to:
  /// **'Lv {level}'**
  String chLevelShort(String level);

  /// F33 method Comprehension progress
  ///
  /// In en, this message translates to:
  /// **'{have}/{need} to Lv {next}'**
  String chToNextLevel(String have, String need, String next);

  /// Technique at level 10
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get chMaxLevel;

  /// F33 locked second method slot
  ///
  /// In en, this message translates to:
  /// **'Slot 2 · {at}'**
  String chMethodSlot2(String at);

  /// F33 accessibility label
  ///
  /// In en, this message translates to:
  /// **'Combat art slots, cast in this order'**
  String get chArtSlotsLabel;

  /// F33 slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'Slot {n}: {name}, {element}, level {level}, {cost} Qi, {cd} second cooldown. Long-press to change its mode'**
  String chArtSlotLabel(
    String n,
    String name,
    String element,
    String level,
    String cost,
    String cd,
  );

  /// F33 empty slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'Slot {n}: empty. Select an art, then tap here'**
  String chArtSlotEmpty(String n);

  /// F33 locked slot accessibility label
  ///
  /// In en, this message translates to:
  /// **'Slot {n}: locked, unlocks at {at}'**
  String chArtSlotLocked(String n, String at);

  /// F33 locked slot name
  ///
  /// In en, this message translates to:
  /// **'Slot {n}'**
  String chSlotN(String n);

  /// F33 empty slot chip
  ///
  /// In en, this message translates to:
  /// **'Tap to fill'**
  String get chSlotEmptyHint;

  /// F33 locked slot chip
  ///
  /// In en, this message translates to:
  /// **'Reach {at}'**
  String chReachAt(String at);

  /// Cooldown chip
  ///
  /// In en, this message translates to:
  /// **'{s} s'**
  String chSecondsShort(String s);

  /// Art slot mode
  ///
  /// In en, this message translates to:
  /// **'Hold for Boss'**
  String get chModeBoss;

  /// Art slot mode
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chModeOff;

  /// F33 school line start
  ///
  /// In en, this message translates to:
  /// **'{element} school'**
  String chSchoolOf(String element);

  /// Count
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String chNOfM(String n, String m);

  /// F33 school line middle
  ///
  /// In en, this message translates to:
  /// **': equip only {element} arts for '**
  String chSchoolEquipOnly(String element);

  /// F33 school bonus
  ///
  /// In en, this message translates to:
  /// **'+{pct} damage and Qi'**
  String chSchoolBonusText(String pct);

  /// F33 school line with Basic Breathing
  ///
  /// In en, this message translates to:
  /// **'Equip an elemental method to start a school'**
  String get chSchoolNone;

  /// F33 filter chip
  ///
  /// In en, this message translates to:
  /// **'Show {element}'**
  String chShowElement(String element);

  /// F33 filter chip when filtered
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get chShowAll;

  /// F33 tab
  ///
  /// In en, this message translates to:
  /// **'Arts'**
  String get chTabArts;

  /// F33 tab
  ///
  /// In en, this message translates to:
  /// **'Methods'**
  String get chTabMethods;

  /// F33 count pill
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} learned'**
  String chLearnedOf(String n, String total);

  /// F33 accessibility label
  ///
  /// In en, this message translates to:
  /// **'Manual library'**
  String get chLibraryLabel;

  /// Equipped tag on tiles
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get chEquippedShort;

  /// Library tile accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, Lv {level}'**
  String chTileLabel(String name, String level);

  /// Locked library tile accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}, locked: {source}'**
  String chTileLocked(String name, String source);

  /// Selected card accessibility label
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}'**
  String chSelectedLabel(String name);

  /// F33 level chip at level 5+
  ///
  /// In en, this message translates to:
  /// **'Lv {level} · −{pct} CD'**
  String chLevelCd(String level, String pct);

  /// F33 Qi cost chip
  ///
  /// In en, this message translates to:
  /// **'{pct} · {qi} Qi'**
  String chQiCostChip(String pct, String qi);

  /// F33 cooldown chip
  ///
  /// In en, this message translates to:
  /// **'CD {s} s'**
  String chCooldownChip(String s);

  /// F33 level-up button
  ///
  /// In en, this message translates to:
  /// **'Lv {level} · {comp}'**
  String chLevelCost(String level, String comp);

  /// F33 level-up accessibility label
  ///
  /// In en, this message translates to:
  /// **'Level up to {level} for {comp} Comprehension and {stones} Spirit Stones'**
  String chLevelUpLabel(String level, String comp, String stones);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{n} more Comprehension needed'**
  String chNeedComprehension(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{n} more Spirit Stones needed'**
  String chNeedStones(String n);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{n} more Jade needed'**
  String chNeedJade(String n);

  /// F33 method card
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get chMethodEquipped;

  /// F33 method card button
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get chEquipMethod;

  /// F34 header accessibility label
  ///
  /// In en, this message translates to:
  /// **'Bag {used} of {cap} slots. Tap to buy more slots'**
  String chBagSlotsLabel(String used, String cap);

  /// F34 header ("62 / 90 slots")
  ///
  /// In en, this message translates to:
  /// **'{cap} slots'**
  String chSlotsOf(String cap);

  /// F34 sort button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Sort: {by}'**
  String chSortLabel(String by);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Sorted by {by}'**
  String chSortedBy(String by);

  /// Sort order
  ///
  /// In en, this message translates to:
  /// **'newest'**
  String get chSortNewest;

  /// Sort order
  ///
  /// In en, this message translates to:
  /// **'rarity'**
  String get chSortRarity;

  /// Sort order
  ///
  /// In en, this message translates to:
  /// **'slot'**
  String get chSortSlot;

  /// F34 tab
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get chTabGear;

  /// F34 tab
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get chTabMaterials;

  /// F34 tab
  ///
  /// In en, this message translates to:
  /// **'Pills'**
  String get chTabPills;

  /// F34 tab
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get chTabEggs;

  /// F34 grid accessibility label
  ///
  /// In en, this message translates to:
  /// **'{n} items'**
  String chGridLabel(String n);

  /// F34 Eggs tab
  ///
  /// In en, this message translates to:
  /// **'No eggs yet. Spirit-beast eggs hatch with Pets from {at}.'**
  String chEggsEmpty(String at);

  /// F34 empty grid
  ///
  /// In en, this message translates to:
  /// **'Empty. Gear and materials drop in Battle.'**
  String get chBagEmpty;

  /// F34 empty cell
  ///
  /// In en, this message translates to:
  /// **'Empty slot'**
  String get chEmptySlot;

  /// F34 cell accessibility label
  ///
  /// In en, this message translates to:
  /// **'{name}{enh}{equipped}{locked}'**
  String chCellLabel(String name, String enh, String equipped, String locked);

  /// Accessibility suffix
  ///
  /// In en, this message translates to:
  /// **', equipped'**
  String get chEquippedWord;

  /// Locked tag / accessibility word
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get chLockedWord;

  /// F34 strip
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage'**
  String get chAutoSalvage;

  /// F34 strip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Auto-salvage rules, {state}. Tap to switch'**
  String chAutoSalvageLabel(String state);

  /// F34 strip rule
  ///
  /// In en, this message translates to:
  /// **'{rarity} and below · {tiers} · keeps set pieces and locked items'**
  String chAutoSalvageRule(String rarity, String tiers);

  /// F34 strip before Hoarder's Regret
  ///
  /// In en, this message translates to:
  /// **'Salvage {left} more by hand to unlock ({done}/{need})'**
  String chAutoSalvageLockedLine(String left, String done, String need);

  /// Auto-salvage tiers
  ///
  /// In en, this message translates to:
  /// **'all tiers'**
  String get chTiersAll;

  /// Auto-salvage tiers at T1
  ///
  /// In en, this message translates to:
  /// **'below your tier'**
  String get chTiersNone;

  /// Toggle state
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get chOn;

  /// Toggle state
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chOff;

  /// F34 card note
  ///
  /// In en, this message translates to:
  /// **'vs equipped'**
  String get chVsEquipped;

  /// F34 card note when the item is worn
  ///
  /// In en, this message translates to:
  /// **'equipped'**
  String get chEquippedNote;

  /// F34 button
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get chDetails;

  /// F34 material card
  ///
  /// In en, this message translates to:
  /// **'Used in crafting, enhancement and breakthroughs.'**
  String get chMaterialHint;

  /// F34 pill button
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get chUseItem;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore right now'**
  String get chCannotUseNow;

  /// F34 slot purchase card
  ///
  /// In en, this message translates to:
  /// **'Expand the bag'**
  String get chBagExpandTitle;

  /// F34 slot purchase card
  ///
  /// In en, this message translates to:
  /// **'+{n} gear slots ({cap} in all).'**
  String chBagExpandBody(String n, String cap);

  /// F34 slot purchase card
  ///
  /// In en, this message translates to:
  /// **'Your bag is fully expanded. It grows by 10 with each major realm.'**
  String get chBagFullyExpanded;

  /// F34 purchase button
  ///
  /// In en, this message translates to:
  /// **'+{n} slots'**
  String chBagExpandAction(String n);

  /// F34 purchase accessibility label
  ///
  /// In en, this message translates to:
  /// **'Buy 10 bag slots for {price} Jade'**
  String chBagExpandBuy(String price);

  /// F53 before MO 5
  ///
  /// In en, this message translates to:
  /// **'The Sword Pavilion opens at {at}.'**
  String chPavilionLocked(String at);

  /// F53 info line
  ///
  /// In en, this message translates to:
  /// **'Twin Swords, Flying Swords and legendary blades can\'t be bought: defeat bosses and clear dungeons to find them. Stock turns every 6 h.'**
  String get chPavilionInfo;

  /// F53 baseline
  ///
  /// In en, this message translates to:
  /// **'No sword equipped'**
  String get chNoSwordEquipped;

  /// F53 baseline without a sword
  ///
  /// In en, this message translates to:
  /// **'Deltas compare to an empty hand'**
  String get chPricesOnly;

  /// F53 baseline
  ///
  /// In en, this message translates to:
  /// **'Equipped · {name}'**
  String chEquippedSword(String name);

  /// F53 baseline
  ///
  /// In en, this message translates to:
  /// **'{rarity} · {mult} Damage · deltas below compare to it'**
  String chBaselineLine(String rarity, String mult);

  /// F53 banner
  ///
  /// In en, this message translates to:
  /// **'Always in stock'**
  String get chAlwaysInStock;

  /// F53 banner
  ///
  /// In en, this message translates to:
  /// **'Rotating stock'**
  String get chRotatingStock;

  /// F53 before QS 1
  ///
  /// In en, this message translates to:
  /// **'Rotating stock opens at {at}.'**
  String chRotatingLocked(String at);

  /// F53 timer
  ///
  /// In en, this message translates to:
  /// **'New stock in'**
  String get chNewStockIn;

  /// Duration
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String chHoursMinutes(String h, String m);

  /// F53 refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh · {jade}'**
  String chRefreshPrice(String jade);

  /// F53 refreshes left today
  ///
  /// In en, this message translates to:
  /// **'{left}/{per} today'**
  String chRefreshesLeft(String left, String per);

  /// F53 refresh accessibility label
  ///
  /// In en, this message translates to:
  /// **'Refresh now for {jade} Jade, {left} of {per} left today'**
  String chRefreshLabel(String jade, String left, String per);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'No refreshes left today'**
  String get chRefreshNoneLeft;

  /// Sword damage
  ///
  /// In en, this message translates to:
  /// **'{mult} Damage'**
  String chDamageMult(String mult);

  /// F53 sword trait
  ///
  /// In en, this message translates to:
  /// **'{type}: {trait}'**
  String chTraitLine(String type, String trait);

  /// F53 unaffordable card
  ///
  /// In en, this message translates to:
  /// **'{short} short · {where} ›'**
  String chShortLine(String short, String where);

  /// F53 short line accessibility label
  ///
  /// In en, this message translates to:
  /// **'Farm at {where}'**
  String chFarmAt(String where);

  /// Zone label
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get chBossWord;

  /// F53 button
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get chCompare;

  /// F53 compare accessibility label
  ///
  /// In en, this message translates to:
  /// **'Compare {name} with your sword'**
  String chCompareWith(String name);

  /// F53 sold offer
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get chSoldOut;

  /// F53 price button accessibility label
  ///
  /// In en, this message translates to:
  /// **'Buy for {price} Spirit Stones'**
  String chBuyFor(String price);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'{short} Spirit Stones short'**
  String chStonesShort(String short);

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Your bag is full'**
  String get chBagFullBuy;

  /// Toast
  ///
  /// In en, this message translates to:
  /// **'Bought {name}'**
  String chBoughtItem(String name);

  /// F53 type chip accessibility label
  ///
  /// In en, this message translates to:
  /// **'Switch sword type'**
  String get chSwitchSwordType;

  /// Short stat names on the F34 delta chips
  ///
  /// In en, this message translates to:
  /// **'{key, select, hp{HP} hpPct{HP} temperMult{Temp} temperPct{Temp} qiMult{Qi} maxQiPct{Max Qi} def{DEF} defPct{DEF} atk{ATK} atkPct{ATK} spd{SPD} crit{Crit} critPct{Crit} critDmg{Crit Dmg} critDmgPct{Crit Dmg} dodge{Dodge} dodgePct{Dodge} dmg{Dmg} dmgMult{Dmg} stonesMult{Stones} healPct{Heal} btChance{BT} lifeMult{Life} dropRarity{Drops} artCostPct{Art Qi} injuryPct{Injury} piercePct{Pierce} elemPct{Element} other{Stat}}'**
  String chStatShort(String key);

  /// Accessibility suffix
  ///
  /// In en, this message translates to:
  /// **', locked'**
  String get chLockedSuffix;

  /// F10 loot feed title
  ///
  /// In en, this message translates to:
  /// **'Loot'**
  String get bvLoot;

  /// F10 loot feed: kills this session in this zone
  ///
  /// In en, this message translates to:
  /// **'{n} kills · Zone {zone}'**
  String bvKills(String n, String zone);

  /// F10 loot feed during a dungeon run
  ///
  /// In en, this message translates to:
  /// **'{n} kills'**
  String bvKillsDungeon(String n);

  /// Readout unit (kills per minute)
  ///
  /// In en, this message translates to:
  /// **'/min'**
  String get bvPerMin;

  /// Readout unit (per hour)
  ///
  /// In en, this message translates to:
  /// **'/h'**
  String get bvPerHour;

  /// Readout: time until the retreat point
  ///
  /// In en, this message translates to:
  /// **'Retreat'**
  String get bvRetreat;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{v} kills per minute in this zone'**
  String bvKpmLabel(String v);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{v} Spirit Stones per hour'**
  String bvSphLabel(String v);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{v} drops per hour'**
  String bvDphLabel(String v);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Retreat in {eta}: estimated time until your retreat point'**
  String bvRetreatLabel(String eta);

  /// Accessibility (dungeon timer)
  ///
  /// In en, this message translates to:
  /// **'{t} left in this run'**
  String bvTimeLeftLabel(String t);

  /// Settings button accessibility
  ///
  /// In en, this message translates to:
  /// **'Combat settings: retreat point, resume point, Qi floor'**
  String get bvSettingsLabel;

  /// Map pill accessibility
  ///
  /// In en, this message translates to:
  /// **'{map}: open the stage map'**
  String bvMapPillLabel(String map);

  /// Rail accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} {name}, {wins} of {max} wins'**
  String bvRailZone(String zone, String name, String wins, String max);

  /// Rail accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {list} cleared'**
  String bvRailCleared(String list);

  /// Rail accessibility
  ///
  /// In en, this message translates to:
  /// **'boss locked'**
  String get bvBossLocked;

  /// Rail accessibility
  ///
  /// In en, this message translates to:
  /// **'boss open'**
  String get bvBossOpen;

  /// Rail accessibility
  ///
  /// In en, this message translates to:
  /// **'boss defeated'**
  String get bvBossBeaten;

  /// Rail plaque when all three zones are cleared
  ///
  /// In en, this message translates to:
  /// **'Boss awaits'**
  String get bvBossAwaits;

  /// Rail plaque once the boss has fallen
  ///
  /// In en, this message translates to:
  /// **'{map} cleared'**
  String bvMapCleared(String map);

  /// Rail plaque in a dungeon run
  ///
  /// In en, this message translates to:
  /// **'Wave {wave}/{max}'**
  String bvWaveOf(String wave, String max);

  /// Rail plaque at the dungeon boss
  ///
  /// In en, this message translates to:
  /// **'Boss wave'**
  String get bvWaveBoss;

  /// Tag over the boss bar / lair
  ///
  /// In en, this message translates to:
  /// **'BOSS'**
  String get bvBossTag;

  /// Boss button tag when the boss can be fought
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get bvChallenge;

  /// Boss button tag during the boss fight
  ///
  /// In en, this message translates to:
  /// **'Fighting'**
  String get bvFighting;

  /// Boss button accessibility
  ///
  /// In en, this message translates to:
  /// **'{boss}: clear Zone 3 first'**
  String bvBossBtnLocked(String boss);

  /// Boss button accessibility
  ///
  /// In en, this message translates to:
  /// **'Challenge the {boss}'**
  String bvBossBtnReady(String boss);

  /// Boss button accessibility
  ///
  /// In en, this message translates to:
  /// **'Fighting the {boss}'**
  String bvBossBtnFighting(String boss);

  /// Boss button accessibility
  ///
  /// In en, this message translates to:
  /// **'{boss} returns in {time}'**
  String bvBossBtnCooling(String boss, String time);

  /// Combat-art medallion accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, ready, costs {cost} Max Qi'**
  String bvArtReady(String name, String cost);

  /// Combat-art medallion accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, cooling down, {secs} s, costs {cost} Max Qi'**
  String bvArtCooling(String name, String secs, String cost);

  /// Combat-art medallion accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, not enough Qi, costs {cost} Max Qi'**
  String bvArtNoQi(String name, String cost);

  /// Locked art slot accessibility
  ///
  /// In en, this message translates to:
  /// **'Combat art slot {slot}, unlocks at {realm}'**
  String bvArtSlotLocked(String slot, String realm);

  /// Label of an open art slot with no art equipped
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get bvArtEmpty;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Combat art slot {slot}, empty'**
  String bvArtEmptyLabel(String slot);

  /// Stage banner when 20 wins clear a zone
  ///
  /// In en, this message translates to:
  /// **'{zone} cleared!'**
  String bvZoneCleared(String zone);

  /// Stage banner when Zone 3 is cleared
  ///
  /// In en, this message translates to:
  /// **'{boss} awakens!'**
  String bvBossAwakens(String boss);

  /// Stage banner when the boss enters
  ///
  /// In en, this message translates to:
  /// **'{boss} rises!'**
  String bvBossRises(String boss);

  /// Stage banner over the hero on a retreat (progress kept)
  ///
  /// In en, this message translates to:
  /// **'Retreat · Train to full'**
  String get bvRetreatBanner;

  /// Retreat banner before Body Cultivation opens (QC 1): the hero meditates to recover
  ///
  /// In en, this message translates to:
  /// **'Retreat · Rest to full'**
  String get bvRetreatRestBanner;

  /// Stage banner after a lost boss fight
  ///
  /// In en, this message translates to:
  /// **'Defeated'**
  String get bvDefeated;

  /// Hit float when the boss is untargetable
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get bvMiss;

  /// Hit float on a dodge
  ///
  /// In en, this message translates to:
  /// **'Dodge'**
  String get bvDodge;

  /// Lake Serpent phase 2 banner (board F10)
  ///
  /// In en, this message translates to:
  /// **'Submerges…'**
  String get bvSubmerges;

  /// Lake Serpent resurfacing banner (board F10)
  ///
  /// In en, this message translates to:
  /// **'Emerges · Freeze!'**
  String get bvEmerges;

  /// Boss phase 2 banner / chip
  ///
  /// In en, this message translates to:
  /// **'Phase 2'**
  String get bvPhase2;

  /// Banner when the boss shield breaks
  ///
  /// In en, this message translates to:
  /// **'Shield broken!'**
  String get bvShieldBroken;

  /// Banner when a Stun interrupts a boss channel
  ///
  /// In en, this message translates to:
  /// **'Interrupted!'**
  String get bvInterrupted;

  /// Banner when a boss enrages
  ///
  /// In en, this message translates to:
  /// **'Enraged!'**
  String get bvEnraged;

  /// Boss skill banner, e.g. Tidal Wave · Slow
  ///
  /// In en, this message translates to:
  /// **'{skill} · {status}'**
  String bvBossSkill(String skill, String status);

  /// Banner when a boss starts channelling
  ///
  /// In en, this message translates to:
  /// **'{skill}…'**
  String bvChannel(String skill);

  /// Frost Qilin channel name (03-Combat-Maps Part B)
  ///
  /// In en, this message translates to:
  /// **'Absolute Zero'**
  String get bvAbsoluteZero;

  /// Channel chip under the boss bar
  ///
  /// In en, this message translates to:
  /// **'{skill} {secs}s'**
  String bvChannelLeft(String skill, String secs);

  /// Chip under the boss bar while adds or summons stand
  ///
  /// In en, this message translates to:
  /// **'Adds'**
  String get bvAdds;

  /// Float over a defeated monster
  ///
  /// In en, this message translates to:
  /// **'+{stones} stones'**
  String bvStonesFloat(String stones);

  /// Dungeon wave banner
  ///
  /// In en, this message translates to:
  /// **'Wave {wave}'**
  String bvWave(String wave);

  /// Dungeon elite banner
  ///
  /// In en, this message translates to:
  /// **'Elite!'**
  String get bvElite;

  /// Dungeon mini-boss banner
  ///
  /// In en, this message translates to:
  /// **'Mini-boss!'**
  String get bvMiniBoss;

  /// Dungeon boss banner
  ///
  /// In en, this message translates to:
  /// **'Boss!'**
  String get bvDungeonBoss;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get bvStSlow;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Stun'**
  String get bvStStun;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Freeze'**
  String get bvStFreeze;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Armor Break'**
  String get bvStArmorBreak;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Poison'**
  String get bvStPoison;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Burn'**
  String get bvStBurn;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Bleed'**
  String get bvStBleed;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get bvStShield;

  /// Status (DEF buff)
  ///
  /// In en, this message translates to:
  /// **'Guard'**
  String get bvStGuard;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get bvStRoot;

  /// Status
  ///
  /// In en, this message translates to:
  /// **'Enrage'**
  String get bvStEnrage;

  /// Hit float when Root lands
  ///
  /// In en, this message translates to:
  /// **'Rooted'**
  String get bvStRooted;

  /// Hit float when Freeze lands
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get bvStFrozen;

  /// Hit float when Stun lands
  ///
  /// In en, this message translates to:
  /// **'Stunned'**
  String get bvStStunned;

  /// F11 title
  ///
  /// In en, this message translates to:
  /// **'Combat settings'**
  String get bvSettingsTitle;

  /// F11 subtitle
  ///
  /// In en, this message translates to:
  /// **'{map} · applies to every map'**
  String bvSettingsSub(String map);

  /// Close button accessibility
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bvClose;

  /// F11 slider
  ///
  /// In en, this message translates to:
  /// **'Retreat point'**
  String get bvRetreatPoint;

  /// F11 hint
  ///
  /// In en, this message translates to:
  /// **'Retreat point: the HP % where your cultivator stops fighting to avoid dying.'**
  String get bvRetreatHint;

  /// F11 slider
  ///
  /// In en, this message translates to:
  /// **'Resume point'**
  String get bvResumePoint;

  /// F11 hint
  ///
  /// In en, this message translates to:
  /// **'Resume point: with a Routine, your cultivator Trains back up to this HP before fighting again.'**
  String get bvResumeHint;

  /// F11 slider
  ///
  /// In en, this message translates to:
  /// **'Qi floor'**
  String get bvQiFloor;

  /// F11 hint
  ///
  /// In en, this message translates to:
  /// **'Combat arts stop below this Qi. Set to 100% to never spend Qi in battle.'**
  String get bvQiFloorHint;

  /// F11 slider
  ///
  /// In en, this message translates to:
  /// **'Healing Pill auto-use'**
  String get bvHealPill;

  /// F11 pill hint
  ///
  /// In en, this message translates to:
  /// **'Restores {pct}% Max HP.'**
  String bvHealPillRestores(String pct);

  /// F11 pill hint (bold)
  ///
  /// In en, this message translates to:
  /// **'{n} in your pouch'**
  String bvInPouch(String n);

  /// F11 pill hint
  ///
  /// In en, this message translates to:
  /// **'refill at the Alchemy furnace.'**
  String get bvRefillAlchemy;

  /// F11 value
  ///
  /// In en, this message translates to:
  /// **'{pct} HP'**
  String bvPctHp(String pct);

  /// F11 value
  ///
  /// In en, this message translates to:
  /// **'{pct} Qi'**
  String bvPctQi(String pct);

  /// F11 value
  ///
  /// In en, this message translates to:
  /// **'below {pct} HP'**
  String bvBelowHp(String pct);

  /// F11 healer line
  ///
  /// In en, this message translates to:
  /// **'Healer pet: none yet'**
  String get bvHealerNone;

  /// F11 healer line
  ///
  /// In en, this message translates to:
  /// **'Pets unlock at Nascent Soul 1. A healer pet shows \"Pet heals ~X HP/min\" here and pushes your retreat back.'**
  String get bvHealerHint;

  /// F11 footer
  ///
  /// In en, this message translates to:
  /// **'Retreat in {eta} · {kpm} kills/min at these settings'**
  String bvSettingsEstimate(String eta, String kpm);

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mpBack;

  /// Plane tabs accessibility
  ///
  /// In en, this message translates to:
  /// **'Plane'**
  String get mpPlane;

  /// Plane tab
  ///
  /// In en, this message translates to:
  /// **'Mortal Plane'**
  String get mpMortalPlane;

  /// Plane tab (locked)
  ///
  /// In en, this message translates to:
  /// **'Immortal'**
  String get mpImmortal;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Immortal Plane, locked'**
  String get mpImmortalLocked;

  /// F12 chip
  ///
  /// In en, this message translates to:
  /// **'{n} more regions beyond the clouds'**
  String mpMoreRegions(String n);

  /// F12 chip under your region
  ///
  /// In en, this message translates to:
  /// **'{band} · you are here'**
  String mpYouAreHere(String band);

  /// Lock condition of a region
  ///
  /// In en, this message translates to:
  /// **'Reach {realm}'**
  String mpReach(String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}, you are here'**
  String mpRegionHere(String name, String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}, cleared'**
  String mpRegionCleared(String name, String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}'**
  String mpRegionOpen(String name, String realm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}, locked: {reach}'**
  String mpRegionLocked(String name, String realm, String reach);

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back to the Mortal Plane'**
  String get mpBackToPlane;

  /// Info button
  ///
  /// In en, this message translates to:
  /// **'About this region'**
  String get mpAbout;

  /// Filter group accessibility
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get mpShow;

  /// Filter chip
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mpFilterAll;

  /// Filter chip
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get mpFilterBattle;

  /// Filter chip
  ///
  /// In en, this message translates to:
  /// **'Meditate'**
  String get mpFilterMeditate;

  /// Filter chip
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get mpFilterTrain;

  /// Region subtitle part
  ///
  /// In en, this message translates to:
  /// **'{n} maps'**
  String mpMapsCount(String n);

  /// Region subtitle part (D1)
  ///
  /// In en, this message translates to:
  /// **'Cave'**
  String get mpCave;

  /// Region subtitle part (D2)
  ///
  /// In en, this message translates to:
  /// **'Tomb'**
  String get mpTomb;

  /// Region subtitle part
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get mpTower;

  /// F14 subtitle
  ///
  /// In en, this message translates to:
  /// **'Meditation sites · {n} here'**
  String mpSitesHere(String n);

  /// F14 subtitle (Train filter)
  ///
  /// In en, this message translates to:
  /// **'Training grounds · {n} here'**
  String mpGroundsHere(String n);

  /// F14 best chip
  ///
  /// In en, this message translates to:
  /// **'Your best: {name} {mult} · {region}'**
  String mpBest(String name, String mult, String region);

  /// F14 best chip (a starting ground)
  ///
  /// In en, this message translates to:
  /// **'Your best: {name} {mult}'**
  String mpBestNoRegion(String name, String mult);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Your best Meditation Site: {name}, {mult}, in {region}'**
  String mpBestSiteLabel(String name, String mult, String region);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Your best Training Ground: {name}, {mult}, in {region}'**
  String mpBestGroundLabel(String name, String mult, String region);

  /// Island chip
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} · {wins}/{max}'**
  String mpZoneProgress(String zone, String wins, String max);

  /// Island chip once the boss has fallen
  ///
  /// In en, this message translates to:
  /// **'Boss defeated'**
  String get mpBossDefeated;

  /// Dungeon island chip
  ///
  /// In en, this message translates to:
  /// **'Dungeon · {n}/{max} entries'**
  String mpDungeonEntries(String n, String max);

  /// Trial Tower chip
  ///
  /// In en, this message translates to:
  /// **'Floor {n}'**
  String mpTowerFloor(String n);

  /// Chip of a place that opens in a later update
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get mpComingSoon;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, coming soon'**
  String mpComingSoonLabel(String name);

  /// Island accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {elem}, {range}, zone {zone}'**
  String mpIsland(String name, String elem, String range, String zone);

  /// Island accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {elem}, {range}, locked: {lock}'**
  String mpIslandLocked(String name, String elem, String range, String lock);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, dungeon, {n} of {max} entries today'**
  String mpDungeonLabel(String name, String n, String max);

  /// Ground kind
  ///
  /// In en, this message translates to:
  /// **'Meditation Site'**
  String get mpSite;

  /// Ground kind
  ///
  /// In en, this message translates to:
  /// **'Training Ground'**
  String get mpGround;

  /// F14 sheet label
  ///
  /// In en, this message translates to:
  /// **'Meditation Site · {elem}'**
  String mpSiteKind(String elem);

  /// Ground pin accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {kind} {mult}'**
  String mpGroundPin(String name, String kind, String mult);

  /// Ground pin accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {kind} {mult}, sealed: {lock}'**
  String mpGroundPinSealed(String name, String kind, String mult, String lock);

  /// Ground condition
  ///
  /// In en, this message translates to:
  /// **'Requires {realm}'**
  String mpRequires(String realm);

  /// Island preview line
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} · {name} · {wins}/{max} wins'**
  String mpZoneLine(String zone, String name, String wins, String max);

  /// Island preview
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get mpBoss;

  /// Island preview
  ///
  /// In en, this message translates to:
  /// **'Defeat unlocks'**
  String get mpDefeatUnlocks;

  /// Island preview
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get mpAnd;

  /// Island preview once the boss has fallen
  ///
  /// In en, this message translates to:
  /// **'Next land and ground unlocked'**
  String get mpUnlocked;

  /// Island preview button
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get mpEnter;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Enter {map}'**
  String mpEnterLabel(String map);

  /// Island preview
  ///
  /// In en, this message translates to:
  /// **'~{kpm} kills/min'**
  String mpKpm(String kpm);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{map} preview'**
  String mpPreviewLabel(String map);

  /// F14 sheet
  ///
  /// In en, this message translates to:
  /// **'Sealed · defeat {boss} in {map}'**
  String mpSealedDefeat(String boss, String map);

  /// F14 fact
  ///
  /// In en, this message translates to:
  /// **'Unlocked by'**
  String get mpUnlockedBy;

  /// F14 fact
  ///
  /// In en, this message translates to:
  /// **'Min realm'**
  String get mpMinRealm;

  /// F14 fact
  ///
  /// In en, this message translates to:
  /// **'Upkeep'**
  String get mpUpkeep;

  /// F14 fact
  ///
  /// In en, this message translates to:
  /// **'· you {realm}'**
  String mpYou(String realm);

  /// F14 upkeep
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get mpFree;

  /// F14 upkeep
  ///
  /// In en, this message translates to:
  /// **'{stones} stones/h'**
  String mpUpkeepPerHour(String stones);

  /// F14 rate box
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get mpBase;

  /// F14 rate box
  ///
  /// In en, this message translates to:
  /// **'{elem} match'**
  String mpElemMatch(String elem);

  /// F14 rate box (Training Grounds: +50% mastery XP on this exercise)
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get mpFocus;

  /// F14 rate box
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get mpEffective;

  /// F14 comparison
  ///
  /// In en, this message translates to:
  /// **'over your best, {name} ({mult})'**
  String mpOverBest(String name, String mult);

  /// F14 comparison
  ///
  /// In en, this message translates to:
  /// **'under your best, {name} ({mult})'**
  String mpUnderBest(String name, String mult);

  /// F14 comparison
  ///
  /// In en, this message translates to:
  /// **'Your best Meditation Site'**
  String get mpYourBestSite;

  /// F14 comparison
  ///
  /// In en, this message translates to:
  /// **'Your best Training Ground'**
  String get mpYourBestGround;

  /// F14 action
  ///
  /// In en, this message translates to:
  /// **'Meditate here'**
  String get mpMeditateHere;

  /// F14 action
  ///
  /// In en, this message translates to:
  /// **'Train here'**
  String get mpTrainHere;

  /// F14 action (current)
  ///
  /// In en, this message translates to:
  /// **'Meditating here'**
  String get mpMeditatingHere;

  /// F14 action (current)
  ///
  /// In en, this message translates to:
  /// **'Training here'**
  String get mpTrainingHere;

  /// F14 action
  ///
  /// In en, this message translates to:
  /// **'Go to {map}'**
  String mpGoTo(String map);

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back to {region}'**
  String mpBackTo(String region);

  /// F15 teaser chip
  ///
  /// In en, this message translates to:
  /// **'{map} lies beyond'**
  String mpLiesBeyond(String map);

  /// F15 chip
  ///
  /// In en, this message translates to:
  /// **'cleared'**
  String get mpCleared;

  /// F15 chip
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get mpLocked;

  /// F15 ground chip
  ///
  /// In en, this message translates to:
  /// **'sealed'**
  String get mpSealed;

  /// F15 lair
  ///
  /// In en, this message translates to:
  /// **'Clear Zone 3 to challenge'**
  String get mpClearZone3;

  /// F15 lair
  ///
  /// In en, this message translates to:
  /// **'Ready to challenge'**
  String get mpChallenge;

  /// F15 lair after the respawn
  ///
  /// In en, this message translates to:
  /// **'Boss ready'**
  String get mpBossReady;

  /// F15 lair
  ///
  /// In en, this message translates to:
  /// **'Respawns in {time}'**
  String mpRespawnsIn(String time);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Boss lair: {boss}, locked, clear Zone 3 to challenge'**
  String mpLairLocked(String boss);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Boss lair: {boss}, {state}'**
  String mpLairOpen(String boss, String state);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'sealed until {boss} falls'**
  String mpSealedUntil(String boss);

  /// F15 locked zone
  ///
  /// In en, this message translates to:
  /// **'{n} more wins to open'**
  String mpMoreWins(String n);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}, {name}, you are here, {wins} of {max} wins'**
  String mpZoneHere(String zone, String name, String wins, String max);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}, {name}, cleared'**
  String mpZoneCleared(String zone, String name);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {zone}, {name}, opens after {n} more wins in Zone {prev}'**
  String mpZoneLocked(String zone, String name, String n, String prev);

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} · {name}'**
  String mpZoneTitle(String zone, String name);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Zone {zone} {name}'**
  String mpZoneCardLabel(String zone, String name);

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'{wins}/{max} wins'**
  String mpWins(String wins, String max);

  /// F15 drop accessibility
  ///
  /// In en, this message translates to:
  /// **'Gear T{tier}'**
  String mpGearTier(String tier);

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'kills/min'**
  String get mpKillsPerMin;

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'stones/h'**
  String get mpStonesPerHour;

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'drops/h'**
  String get mpDropsPerHour;

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'Battle here'**
  String get mpBattleHere;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Battle here, Zone {zone}'**
  String mpBattleHereLabel(String zone);

  /// F15 zone card
  ///
  /// In en, this message translates to:
  /// **'+ Routine'**
  String get mpAddRoutine;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Add Zone {zone} to a Routine'**
  String mpAddRoutineLabel(String zone);

  /// F16 banner
  ///
  /// In en, this message translates to:
  /// **'{boss} defeated'**
  String mpBossDefeatedName(String boss);

  /// F16 plaque / scroll row
  ///
  /// In en, this message translates to:
  /// **'Ground unlocked'**
  String get mpGroundUnlocked;

  /// F16 progress chip
  ///
  /// In en, this message translates to:
  /// **'{map} complete'**
  String mpMapComplete(String map);

  /// F16 island chip
  ///
  /// In en, this message translates to:
  /// **'Unlocked!'**
  String get mpUnlockedBang;

  /// F16 scroll label
  ///
  /// In en, this message translates to:
  /// **'New land revealed'**
  String get mpNewLand;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'New land revealed: {name}'**
  String mpNewLandLabel(String name);

  /// F16 scroll line
  ///
  /// In en, this message translates to:
  /// **'{range} · {elem} · Boss: {boss}'**
  String mpNewLandLine(String range, String elem, String boss);

  /// F16 scroll row
  ///
  /// In en, this message translates to:
  /// **'First-clear reward'**
  String get mpFirstClearReward;

  /// F16 scroll row
  ///
  /// In en, this message translates to:
  /// **'Signature drop · {pct}%'**
  String mpSignatureDrop(String pct);

  /// F16 action
  ///
  /// In en, this message translates to:
  /// **'Travel there'**
  String get mpTravelThere;

  /// F16 action
  ///
  /// In en, this message translates to:
  /// **'Keep farming'**
  String get mpKeepFarming;

  /// F17 title
  ///
  /// In en, this message translates to:
  /// **'Dungeons'**
  String get dnTitle;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get dnBack;

  /// F17 subtitle
  ///
  /// In en, this message translates to:
  /// **'{region} · Region {n}'**
  String dnRegionLine(String region, String n);

  /// F17 modifier
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get dnThisWeek;

  /// F17 modifier
  ///
  /// In en, this message translates to:
  /// **'{elem} monsters'**
  String dnSurgeMonsters(String elem);

  /// F17 modifier
  ///
  /// In en, this message translates to:
  /// **'+{pct}% ATK'**
  String dnPlusAtk(String pct);

  /// F17 modifier
  ///
  /// In en, this message translates to:
  /// **'(sweeps too)'**
  String get dnSweepsToo;

  /// F17 ad entries today
  ///
  /// In en, this message translates to:
  /// **'ads {n}/{max}'**
  String dnAds(String n, String max);

  /// F17 Jade entries today
  ///
  /// In en, this message translates to:
  /// **'+1 entry {jade} · {n}/{max}'**
  String dnJadeEntry(String jade, String n, String max);

  /// F17 card
  ///
  /// In en, this message translates to:
  /// **'Boss · {name}'**
  String dnBoss(String name);

  /// F17 card (Spirit Vein Cave)
  ///
  /// In en, this message translates to:
  /// **'{waves} waves + boss · {mins} min · elite at wave {elite}'**
  String dnD1Desc(String waves, String mins, String elite);

  /// F17 card (Tomb, board text)
  ///
  /// In en, this message translates to:
  /// **'Sword intent lingers · copies your best art once'**
  String get dnD2Desc;

  /// F17 locked card (Beast Valley)
  ///
  /// In en, this message translates to:
  /// **'Spirit Beast Eggs · Beast Cores'**
  String get dnD3Loot;

  /// F17 card chip
  ///
  /// In en, this message translates to:
  /// **'Surge +{pct}% ATK'**
  String dnSurgeChip(String pct);

  /// F17 card of an M2 dungeon
  ///
  /// In en, this message translates to:
  /// **'Opens in a coming update'**
  String get dnComingSoon;

  /// F17 Beast Valley condition
  ///
  /// In en, this message translates to:
  /// **'Tomb Tier II cleared'**
  String get dnCondTomb;

  /// F17 condition
  ///
  /// In en, this message translates to:
  /// **'Reach {realm}'**
  String dnCondReach(String realm);

  /// F17 Beast Valley loot
  ///
  /// In en, this message translates to:
  /// **'egg {pct}%'**
  String dnEggChance(String pct);

  /// F17 / F18
  ///
  /// In en, this message translates to:
  /// **'Loot'**
  String get dnLoot;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Loot at Tier {tier}'**
  String dnLootAt(String tier);

  /// F17 selected tier
  ///
  /// In en, this message translates to:
  /// **'×{mult} loot'**
  String dnLootMult(String mult);

  /// F17 first-clear chip
  ///
  /// In en, this message translates to:
  /// **'first clear'**
  String get dnFirstClear;

  /// F17 first-clear chip
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} first'**
  String dnTierFirst(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Difficulty tier'**
  String get dnTierGroup;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}, cleared, {stars} stars'**
  String dnTierDone(String tier, String stars);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}, selected, cleared with {stars} stars'**
  String dnTierSelectedDone(String tier, String stars);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}, selected, not yet cleared, {mult}'**
  String dnTierSelected(String tier, String mult);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}'**
  String dnTierOpen(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}, unlocks at {req}'**
  String dnTierLocked(String tier, String req);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} entries left'**
  String dnEntriesLeft(String n, String max);

  /// F17 ad button
  ///
  /// In en, this message translates to:
  /// **'Watch an ad for +1 entry'**
  String get dnAdEntry;

  /// F17 / F18 button
  ///
  /// In en, this message translates to:
  /// **'Sweep'**
  String get dnSweep;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Sweep Tier {tier} once, instant full rewards'**
  String dnSweepOnce(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Sweep Tier {tier}, your highest cleared tier'**
  String dnSweepHighest(String tier);

  /// F17 button
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get dnEnter;

  /// F17 / F18
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}'**
  String dnTier(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Enter Tier {tier}'**
  String dnEnterTier(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, {realm}, {n} of {max} entries'**
  String dnCardLabel(String name, String realm, String n, String max);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{name}, locked, {conditions}'**
  String dnLockedLabel(String name, String conditions);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Runs use your current pools'**
  String get dnPoolsLabel;

  /// Pool label
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get dnHp;

  /// Pool label
  ///
  /// In en, this message translates to:
  /// **'Qi'**
  String get dnQi;

  /// F17 pool warning below 70%
  ///
  /// In en, this message translates to:
  /// **'Train first'**
  String get dnTrainFirst;

  /// F17 pool warning below 70%
  ///
  /// In en, this message translates to:
  /// **'Meditate first'**
  String get dnMeditateFirst;

  /// F17 footer
  ///
  /// In en, this message translates to:
  /// **'Entries reset {time} · Secret Realm Weekend Sat–Sun: +1 free entry each'**
  String dnResetLine(String time);

  /// F18 title
  ///
  /// In en, this message translates to:
  /// **'Dungeon Cleared'**
  String get dnCleared;

  /// F18 title after a lost or abandoned run
  ///
  /// In en, this message translates to:
  /// **'Run Ended'**
  String get dnRunEnded;

  /// F18 button
  ///
  /// In en, this message translates to:
  /// **'Back to Dungeons'**
  String get dnBackToDungeons;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Run time {time}'**
  String dnRunTimeLabel(String time);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'{n} stars'**
  String dnStarsLabel(String n);

  /// F18 stat
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get dnWaves;

  /// F18 stat
  ///
  /// In en, this message translates to:
  /// **'Under 90 s'**
  String get dnUnder90;

  /// F18 stat
  ///
  /// In en, this message translates to:
  /// **'Over 50% left'**
  String get dnOverHalf;

  /// F18 stat
  ///
  /// In en, this message translates to:
  /// **'{n} + boss'**
  String dnWavesBoss(String n);

  /// F18 stat
  ///
  /// In en, this message translates to:
  /// **'{n}/{max}'**
  String dnWavesOf(String n, String max);

  /// F18 loot window
  ///
  /// In en, this message translates to:
  /// **'{bonus} applied'**
  String dnApplied(String bonus);

  /// F18 loot
  ///
  /// In en, this message translates to:
  /// **'Spirit Stones'**
  String get dnSpiritStones;

  /// F18 loot
  ///
  /// In en, this message translates to:
  /// **'Jade · first clear'**
  String get dnJadeFirstClear;

  /// F18 card
  ///
  /// In en, this message translates to:
  /// **'First clear · Tier {tier}'**
  String dnFirstClearTier(String tier);

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'First clear bonus for Tier {tier}'**
  String dnFirstClearLabel(String tier);

  /// F18 card
  ///
  /// In en, this message translates to:
  /// **'Guaranteed rare from the exclusive table:'**
  String get dnGuaranteedRare;

  /// F18 pools
  ///
  /// In en, this message translates to:
  /// **'After the run'**
  String get dnAfterRun;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Your pools after the run'**
  String get dnPoolsAfter;

  /// F18 entries
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String dnLeft(String n);

  /// F18 note
  ///
  /// In en, this message translates to:
  /// **'Sweep = full rewards, no bonus'**
  String get dnSweepNote;

  /// F18 button
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get dnAgain;

  /// Accessibility
  ///
  /// In en, this message translates to:
  /// **'Run again, 1 entry'**
  String get dnAgainLabel;

  /// F18 button
  ///
  /// In en, this message translates to:
  /// **'1 entry'**
  String get dnOneEntry;

  /// Injury stacks dialog title (Hub injury chip)
  ///
  /// In en, this message translates to:
  /// **'Injuries'**
  String get injuriesTitle;

  /// Injury dialog row
  ///
  /// In en, this message translates to:
  /// **'Qi Deviation ×{n}'**
  String injQiDeviation(String n);

  /// Injury dialog effect
  ///
  /// In en, this message translates to:
  /// **'Qi rate ×0.8^{n} · ATK −{pct}%'**
  String injQiDeviationEffect(String n, String pct);

  /// Injury dialog row
  ///
  /// In en, this message translates to:
  /// **'Internal Injury ×{n}'**
  String injInternal(String n);

  /// Injury dialog effect
  ///
  /// In en, this message translates to:
  /// **'Tempering ×0.8^{n} · DEF −{pct}%'**
  String injInternalEffect(String n, String pct);

  /// Injury dialog button
  ///
  /// In en, this message translates to:
  /// **'Use Meridian Mending Pill ({n})'**
  String injUseMending(String n);

  /// Next Goal at Meridian Opening 1 (F64 board)
  ///
  /// In en, this message translates to:
  /// **'Open your\nmeridians'**
  String get goalOpenMeridians;

  /// Next Goal: the next unlock
  ///
  /// In en, this message translates to:
  /// **'Reach {at}\nto unlock {name}'**
  String goalUnlockAt(String at, String name);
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
