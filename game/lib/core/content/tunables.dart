// Remote-tunable numbers (M1-PLAN §6): Firebase Remote Config overrides these keys, and only these.
// The core stays pure Dart: the app fetches on launch and activates the values on the NEXT launch
// (services/telemetry.dart -> Tunables.apply), so numbers never change mid-session. Every key has a
// local default here, which is what plays when Remote Config is unreachable, on web and in tests.
// The console template is game/tool/remote_config_template.json (keep both in sync; a test checks it).

part of '../data.dart';

abstract final class Tunables {
  static const defaults = <String, num>{
    // rewarded ad daily caps (05-Monetization table); bt_bonus is "1 per attempt" and has no cap
    'ad_cap_offline_x2': 3,
    'ad_cap_dungeon_entry': 2,
    'ad_cap_qi_surge': 3,
    'ad_cap_speedup': 5,
    'ad_cap_daily_chest': 1,
    // guardrails: no ads or offers in the first N seconds of play; no offer pop-up in the first N days
    'ads_min_play_s': 600,
    'offer_quiet_days': 3,
    // breakthrough run length multiplier (content/bt_run.dart): 1 = about 3 s at MO 1 up to ~3 min at the GC gate
    'bt_time_mult': 1,
    // life skills (content/08-Life-Skills): XP per action of every life skill, the Cooking burn chance,
    // meal durations (1 = the doc's numbers)
    'life_xp_mult': 1,
    'cook_burn_mult': 1,
    'meal_duration_mult': 1,
    // the running event (content/cosmetics.dart): its first day as a date number (20270115 = 15 Jan 2027,
    // from the daily reset), 0 = each player's install day; and its length in days (Opening of the
    // Mountain Gate: 2 weeks from launch day, 13-Sect-Events §2)
    'event_start_yyyymmdd': 0,
    'event_days': 14,
    // Tribulation IV (content/tribulations.dart heartDemonFuryStep): the Heart Demon's extra damage per HP bar it
    // has lost (balance pass 2026-11-23); the F21 estimate follows it
    'heart_demon_fury': 1.0,
  };

  static final Map<String, num> _over = {};

  /// Remote values for known keys; unknown keys and non-numbers are ignored.
  static void apply(Map<String, Object?> remote) {
    _over.clear();
    remote.forEach((k, v) {
      if (!defaults.containsKey(k)) return;
      final n = v is num ? v : num.tryParse('$v');
      if (n != null && n >= 0) _over[k] = n;
    });
  }

  static void reset() => _over.clear();

  static num get(String key) => _over[key] ?? defaults[key]!;
}
