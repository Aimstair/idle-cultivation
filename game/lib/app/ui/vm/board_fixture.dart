// Board fixtures (dev only): the F01 / F02 values of the sample save (SCREENS-BRIEF §2) that the
// current core state cannot produce yet. `GameController._demo` sets the real state as close to
// the boards as the fields allow (GC 4, Iron Bone 6, Moonlit Lake Pavilion with the Azure Cloud
// Sutra, Ember Hot Springs, mastery, a running Medicinal Bath, 2 Thunder Hawk Blood); `PlayVm`
// then overrides only what is listed here. Never used outside `?board=F01|F02` in dev builds.

import '../../../core/data.dart' show Balance;
import '../../controller.dart';

class BoardFixture {
  /// Hub location ribbon: "+9.6K Qi/s" (the sim gives ~5.3K/s at GC 4 with today's balance; game units, x Balance.unit).
  final double? qiRate;
  /// Train rate chip: "+970/s" (the multiplier ×3.75 is real: ground ×1.25 × bath ×3).
  final double? temperRate;
  /// Battle tile chip "Peak Z2" (Thunder Peak, map 6, is not in the core yet).
  final String? battleChip;
  /// Next Goal: "Defeat the Bamboo Viper King", 2/3, ×25 Jade (no main-quest chain in the core yet).
  final String? goalBoss;
  final int? goalDone, goalOf, goalReward;
  /// Rail statuses with no system behind them yet.
  final String? alchemyBadge, mailBadge, questsBadge, eventChip;
  final bool? shopFree;
  const BoardFixture({this.qiRate, this.temperRate, this.battleChip, this.goalBoss, this.goalDone, this.goalOf, this.goalReward,
      this.alchemyBadge, this.mailBadge, this.questsBadge, this.eventChip, this.shopFree});

  static const _hubTrain = BoardFixture(
    qiRate: 96 * Balance.unit,
    temperRate: 9.7 * Balance.unit,
    battleChip: 'Peak Z2',
    goalBoss: 'viper_king', // monster id (the name shows in the player's language)
    goalDone: 2,
    goalOf: 3,
    goalReward: 25,
    alchemyBadge: '2',
    mailBadge: '3',
    questsBadge: '2',
    eventChip: '1d 13h',
    shopFree: true,
  );

  /// F01B: the Hub opens its Active buffs sheet once (screens/hub_status.dart).
  static bool openBuffs = false;

  /// The fixture for the board the dev build was opened with (`?board=F01`), if any.
  static BoardFixture? of(GameController g) {
    if (!g.demoMode) return null;
    final b = Uri.base.queryParameters['board']?.toUpperCase();
    return b == 'F01' || b == 'F02' ? _hubTrain : null;
  }
}
