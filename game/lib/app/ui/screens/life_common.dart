// Shared frame of the life-skill screens (F40 Workers, F41 Mining, F42 Alchemy, F43-F47 Forge;
// "E · Pets & life skills" shared rules): the painted place (`.bg`) under its dim layer, the header
// band (`.hband`, 130 px) and bottom band (`.bband`), the header (back 44 px at 8,10 · seal 44 px at
// 60,11 · title 21 px at 112,22), and the time / name helpers these screens share.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';

/// The life-skill routes (M1-PLAN §2.7).
abstract final class LifeRoutes {
  static const workers = '/life/workers', mining = '/life/mining', alchemy = '/life/alchemy', forge = '/life/forge';
  static const fields = '/life/fields', pets = '/pets';
  // v1.0 Woodcutting, Fishing (screens/skill_gather.dart) and Cooking (screens/skill_cooking.dart)
  static const woodcutting = '/life/woodcutting', fishing = '/life/fishing', cooking = '/life/cooking';
  /// The screen of a life skill.
  static String? of(String skill) => const {
        'mining': mining, 'alchemy': alchemy, 'forging': forge, 'farming': fields, 'woodcutting': woodcutting, 'fishing': fishing,
        'cooking': cooking,
      }[skill];
  static String pet(String id) => '/pets/$id';
  static const rebirth = '/rebirth', routine = '/routine';
  static String forgeTab(String tab) => '$forge?tab=$tab';
}

/// `.bg` + `.dim` + `.hband` + `.bband`.
List<Widget> lifeBackdrop(String bg, {Color dim = const Color(0x9E1E1016), double hband = 130, double bband = 170,
        Alignment align = Alignment.topCenter}) =>
    [
      // full bleed past the stage on taller / wider phones (kit/bleed.dart)
      const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
      Positioned.fill(child: Bleed(child: KitImage(Art.bg(bg), fit: BoxFit.cover, alignment: align))),
      Positioned.fill(child: IgnorePointer(child: Bleed(child: ColoredBox(color: dim)))),
      Positioned(left: 0, right: 0, top: 0, height: hband, child: const IgnorePointer(child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xE6100608), Color(0x80100608), Color(0x00100608)], stops: [0, .55, 1])))))),
      Positioned(left: 0, right: 0, bottom: 0, height: bband, child: const IgnorePointer(child: EdgeBand.bottom(outer: Color(0xE01A0804), child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xE01A0804)])))))),
      // a faint drift of motes behind the content (kit/ambient.dart)
      const Positioned.fill(child: Bleed(child: AmbientMotes())),
    ];

/// Back button, seal and title at the boards' header positions.
List<Widget> lifeHeader(BuildContext context, GameController g, {required String seal, required String title, required String backLabel,
        bool toWorkers = false, double sealSize = 44, double sealFont = 17, double titleSize = 21}) =>
    [
      Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => lifeBack(context, g, toWorkers: toWorkers), semantics: backLabel)),
      Positioned(left: 60, top: 11, child: Seal(seal, size: sealSize, fontSize: sealFont)),
      Positioned(left: 112, top: 22, child: St(title, size: titleSize)),
    ];

/// Back: pop when pushed, else the Workers screen (skill screens) or the activity screen.
void lifeBack(BuildContext context, GameController g, {bool toWorkers = false}) {
  g.audio.sfx('ui_tap');
  final r = GoRouter.of(context);
  if (r.canPop()) {
    r.pop();
  } else {
    r.go(toWorkers ? LifeRoutes.workers : '/');
  }
}

/// Opens a life route (push, so Back returns here).
void lifeOpen(BuildContext context, GameController g, String path) {
  g.audio.sfx('ui_tap');
  GoRouter.of(context).push(path);
}

/// A short toast through the sim's notice lane (F71A strip): with the error sound it takes the muted seal,
/// [tone] 'progress' the vermilion one; [gains] fly to their counters.
void lifeToast(GameController g, String text, {String sfx = 'ui_error', String? tone, Map<String, num>? gains}) =>
    g.act((sm) => sm.notice('info', text, {'tone': tone ?? (sfx == 'ui_error' ? 'error' : null), 'gains': ?gains}), sfx: sfx);

/// "17 s" under a minute, else "5:12" (the action rings).
String fmtClock(L10n t, double s) {
  final v = s.isFinite ? s.ceil().clamp(0, 359999) : 0;
  if (v < 60) return t.tuSec('$v');
  if (v < 3600) return '${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}';
  return '${v ~/ 3600}:${((v % 3600) ~/ 60).toString().padLeft(2, '0')}:${(v % 60).toString().padLeft(2, '0')}';
}

/// Readouts per hour as the boards write them: "9.8K" from 1,000, "143" below.
String fmtK(double v) => v.abs() >= 1000 && v.abs() < 1e4 ? '${(v / 1000).toStringAsFixed(1)}K' : fmtNum(v.abs() < 100 ? v.roundToDouble() : v);

/// "20%" (a whole percent).
String fmtPctWhole(double f) => '${(f * 100).round()}%';

/// "×0.9" (a multiplier without the trailing zero).
String fmtMultShort(double m) => '×${m.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '')}';

/// "0:19" (the craft queue chip: always m:ss).
String fmtMinSec(double s) {
  final v = s.isFinite ? s.ceil().clamp(0, 359999) : 0;
  return '${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}';
}

/// "36 min", "1 min", "2h 05m", "6h 12m" (durations in copy).
String fmtSpan(L10n t, double s) {
  if (!s.isFinite) return '—';
  final m = (s / 60).round();
  if (m < 60) return t.lfMinutes('${m < 1 ? 1 : m}');
  return t.lfHoursMinutes('${m ~/ 60}', (m % 60).toString().padLeft(2, '0'));
}

/// "6 h", "2h 40m" (whole hours drop the minutes).
String fmtHoursShort(L10n t, double s) {
  final m = (s / 60).round();
  if (m >= 60 && m % 60 == 0) return t.lfHours('${m ~/ 60}');
  return fmtSpan(t, s);
}

/// The icon of a life skill's row (F40): the current pickaxe / axe / rod / furnace, the skill art otherwise.
String skillIcon(Sim sim, String skill) => switch (skill) {
      'mining' || 'woodcutting' || 'fishing' => toolIconOf(skill, sim.toolTier(skill)),
      'alchemy' => 'items/drops/furnace_${sim.furnaceDef.id}',
      'forging' => 'screens/skill_forging',
      'cooking' => 'screens/skill_cooking',
      _ => 'items/materials/seed_pouch',
    };

String pickaxeIcon(int tier) => toolIconOf('mining', tier);

/// Item display helpers (ids from content/items.dart; the v1.0 ores have only a display name; tools by name).
String itemName(String id) => items[id]?.name ?? toolById(id)?.name ?? id;
String? itemIcon(String id) => items[id]?.icon;

/// The rarity frame of a stackable (ores and pills by tier / kind, as the boards draw them).
SlotRarity materialFrame(String id) {
  if (const {'thunder_crystal', 'spirit_crystal', 'qi_recovery_pill', 'marrow_pill', 'heart_calming_pill', 'purple_cloud_bath',
    }.contains(id)) {
    return SlotRarity.spirit;
  }
  if (id == 'golden_core_pill' || id == 'thunder_essence') return SlotRarity.earth;
  if (id == 'nascent_pill') return SlotRarity.heaven;
  return SlotRarity.mortal;
}
