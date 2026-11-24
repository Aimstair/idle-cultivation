// Guards against English leaking into the other languages through code-built text: time units,
// unlock chips, reward and gain lines, injury effects and the numbers moved into ARB placeholders.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_cultivation/core/data.dart';
import 'package:idle_cultivation/core/model.dart' show InjuryType;
import 'package:idle_cultivation/l10n/app_localizations.dart';
import 'package:idle_cultivation/app/ui/modals/toast_center.dart' show gainLabel, gainsOf;
import 'package:idle_cultivation/app/ui/screens/f41_mining.dart' as mining show fmtSecs;
import 'package:idle_cultivation/app/ui/screens/f44_fields.dart' as fields show plotTime;
import 'package:idle_cultivation/app/ui/screens/life_common.dart' as life show fmtClock;
import 'package:idle_cultivation/app/ui/vm/battle_vm.dart' show BattleVm;
import 'package:idle_cultivation/app/ui/vm/cosmetics_vm.dart' as cosm show fmtLeft;
import 'package:idle_cultivation/app/ui/vm/modal_vm.dart' as modal show fmtSecondsApprox, injuryEffectLine, unlockChip;
import 'package:idle_cultivation/app/ui/vm/quests_vm.dart' as quests show fmtQuestLeft;

/// Every time read-out the app builds in code, over a spread of durations.
List<String> times(L10n t) => [
      for (final s in [5.0, 42.0, 75.0, 600.0, 3600.0, 3725.0, 5400.0, 7380.0, 90000.0, 200000.0]) ...[
        cosm.fmtLeft(t, (s * 1000).round()),
        cosm.fmtLeft(t, (s * 1000).round(), pad: true),
        quests.fmtQuestLeft(t, s),
        BattleVm.etaText(t, s),
        modal.fmtSecondsApprox(t, s)!,
        fields.plotTime(t, s),
        mining.fmtSecs(t, s / 100),
        life.fmtClock(t, s / 100),
      ],
    ];

void main() {
  late L10n en, zh;
  final others = <String, L10n>{};
  setUpAll(() async {
    en = await L10n.delegate.load(const Locale('en'));
    zh = await L10n.delegate.load(const Locale('zh'));
    for (final l in ['zh', 'vi', 'id', 'es']) {
      others[l] = await L10n.delegate.load(Locale(l));
    }
  });

  test('English time read-outs keep the boards\' compact form', () {
    expect(cosm.fmtLeft(en, 37 * 3600 * 1000), '1d 13h');
    expect(cosm.fmtLeft(en, (5 * 60 + 12) * 60 * 1000), '5h 12m');
    expect(cosm.fmtLeft(en, 45 * 60 * 1000), '45m');
    expect(quests.fmtQuestLeft(en, 6 * 86400 + 11 * 3600), '6d 11h');
    expect(BattleVm.etaText(en, 14 * 60), '~14m');
    expect(modal.fmtSecondsApprox(en, 200), '~3m 20s');
    expect(fields.plotTime(en, 40), '40s');
    expect(mining.fmtSecs(en, 27.6), '27.6 s');
  });

  test('Chinese time read-outs have no Latin unit letters', () {
    for (final s in times(zh)) {
      expect(RegExp('[A-Za-z]').hasMatch(s), isFalse, reason: 'zh time "$s"');
    }
    expect(cosm.fmtLeft(zh, 37 * 3600 * 1000), '1天13时');
    expect(quests.fmtQuestLeft(zh, 5 * 3600 + 12 * 60), '5时12分');
  });

  test('vi, id and es time read-outs use their own units', () {
    expect(quests.fmtQuestLeft(others['vi']!, 5 * 3600 + 12 * 60), '5g 12p');
    expect(quests.fmtQuestLeft(others['id']!, 5 * 3600 + 12 * 60), '5j 12m');
    expect(quests.fmtQuestLeft(others['id']!, 2 * 86400), '2h');
  });

  test('unlock chips, gains and injury lines are translated', () {
    // the chips built in code (the rest show the content name, translated through content_<lang>.json)
    const coded = {'loadouts', 'art_slot_2', 'art_slot_3', 'worker_slot_2', 'worker_slot_3', 'pavilion_rotating', 'pet_slot_2',
      'pet_slot_3', 'method_slot_2', 'reforge_2'};
    for (final u in unlocks.where((u) => coded.contains(u.id) || u.id.startsWith('dungeon_'))) {
      final chip = modal.unlockChip(zh, u);
      expect(RegExp('[A-Za-z]{2,}').hasMatch(chip.replaceAll('II', '')), isFalse, reason: 'zh unlock chip of ${u.id}: "$chip"');
    }
    final m = {'stones': 1200, 'jade': 5, 'qi': 96, 'insight': 1, 'karma': 2}; // item names come from content_<lang>.json (not loaded here)
    for (final g in gainsOf(m)) {
      final line = gainLabel(zh, g.amount, g.label);
      expect(RegExp('[A-Za-z]{2,}').hasMatch(line), isFalse, reason: 'zh gain "$line"');
      expect(line.startsWith('@'), isFalse);
    }
    expect(modal.injuryEffectLine(en, InjuryType.qiDeviation, 2), 'Qi rate ×0.64 · ATK −10%');
    expect(modal.injuryEffectLine(en, InjuryType.internalInjury, 1), 'Tempering ×0.8 · DEF −5%');
    for (final t in others.values) {
      expect(modal.injuryEffectLine(t, InjuryType.qiDeviation, 2), allOf(contains('0.64'), isNot(contains('^'))));
    }
  });

  test('numbers in ARB lines come from the content constants', () {
    final h = '${(offlineCapSeconds / 3600).round()}', cave = '${(caveOfflineCapSeconds / 3600).round()}';
    for (final t in [en, ...others.values]) {
      final tip = t.lcTip4(h, cave);
      expect(tip, allOf(contains(h), contains(cave)));
      expect(t.btFailChip('X', '1', '${(injuryStackSeconds / 60).round()}'), contains('${(injuryStackSeconds / 60).round()}'));
    }
  });
}
