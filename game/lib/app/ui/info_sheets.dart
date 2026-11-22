// Small kit sheets with no board of their own (the panel of sheets.dart: rosewood, gold rim, title, ×):
//  - About this region (F13's info button): the region's maps, bosses, the grounds they unlock, its dungeon.
//  - Help (Menu): a short FAQ in the game's words (14-UI-Tutorial §1.4 "FAQ · guides").
//  - Support (Menu, "Write to the Elders"): the player id and an email to the studio.
//  - Privacy · Terms · Credits (the Menu's footer).
//  - Credits (Settings › Account) with the licences page (Flutter's showLicensePage; fonts in licenses.dart).
//  - Language (Settings › Display): data-driven from L10n.supportedLocales (services/locale.dart).
//  - Salvage filters (F47 Filters): which rarities Select all picks.

import 'package:flutter/material.dart' show showLicensePage;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data.dart';
import '../../core/sim.dart';
import '../../l10n/app_localizations.dart';
import '../controller.dart';
import '../services/locale.dart';
import '../services/prefs.dart';
import 'kit/kit.dart';
import 'modals/f66_menu.dart' show appVersion, appBuild;
import 'modals/modal_queue.dart' show LaneRow;
import 'sheets.dart';
import 'vm/map_vm.dart' show MapVm;

/// The studio's contact (store/site: privacy and terms pages).
const supportEmail = 'aimteralabs@gmail.com';
/// The game's pages (store/site/README.md; F67 opens the same).
const siteUrl = 'https://aimstair.app/idlecultivation';

Widget _h(String text) => Padding(padding: const EdgeInsets.only(top: 8, bottom: 2), child: St(text, size: 13.5, color: K.goldEdge));
Widget _p(String text, {Color color = K.muted, double size = 12}) => Text(text, style: nunito(size, color: color, height: 1.35));
Widget _rule() => Container(height: 1.5, margin: const EdgeInsets.symmetric(vertical: 6),
    decoration: const BoxDecoration(gradient: LinearGradient(colors: [K.goldRim, Color(0x00E8B657)])));

// ------------------------------------------------------------------ About this region (F13)

Future<void> showRegionInfo(BuildContext context, GameController g, int region) {
  final r = regions[region];
  return showKitPanel(context, g, r.name, (c) {
    final t = L10n.of(c);
    final sim = g.sim;
    final vm = MapVm(g);
    final band = r.bandEn.split('–').map((id) => realms.firstWhere((x) => x.id == id, orElse: () => realms.first).name).join(' – ');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Seal(r.seal, size: 34, fontSize: 13),
        const SizedBox(width: 10),
        Expanded(child: _p(t.mpAboutLine(band, '${r.mapIdx.length}'), color: K.tanDim2)),
      ]),
      _rule(),
      for (final i in r.mapIdx) ...[
        Builder(builder: (_) {
          final m = maps[i];
          final open = sim.mapUnlocked(i);
          final beaten = sim.bossClearedOn(i);
          final gr = vm.groundOf(i);
          final lock = open ? null : vm.lockReason(i);
          return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: Opacity(opacity: open ? 1 : .55,
                child: KitImage(vm.elemIcon(m.element), width: 22, height: 22))),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: St(m.name, size: 13.5, color: open ? K.cream : K.dim)),
                const SizedBox(width: 6),
                St.thin(vm.rangeChip(m), size: 10.5, color: K.goldEdge),
              ]),
              const SizedBox(height: 2),
              _p(t.mpAboutBoss(monsters[m.boss]?.name ?? m.boss, beaten ? t.mpBossDefeated : lock ?? t.mpZoneProgress('${vm.hereZone(i) + 1}',
                  '${sim.winsOn(i)[vm.hereZone(i)]}', '$winsToClear')), size: 11),
              if (gr != null)
                _p(t.mpAboutGround(gr.meditate ? t.mpSite : t.mpGround, gr.name, fmtMult(sim.groundEffMult(gr)),
                    sim.groundUnlocked(gr.id) ? '' : ' · ${t.mpSealed}'), size: 11, color: gr.meditate ? K.jade1 : K.vioText),
            ])),
          ]));
        }),
      ],
      if (r.dungeon != null && dungeons.any((d) => d.id == r.dungeon)) ...[
        _rule(),
        Builder(builder: (_) {
          final d = dungeons.firstWhere((d) => d.id == r.dungeon);
          return Row(children: [
            KitImage(Art.ui('kit/map/node_dungeon'), width: 24, height: 24),
            const SizedBox(width: 8),
            Expanded(child: St(d.name, size: 13)),
            St.thin(sim.dungeonUnlocked(d.id) ? t.mpDungeonEntries('${sim.dungeonEntriesLeft(d.id)}', '$dungeonFreeEntries')
                : '${realmAbbr(d.unlockRealm)} 1', size: 10.5, color: K.goldEdge),
          ]);
        }),
      ],
      _rule(),
      _p(t.mpAboutRule, size: 11, color: K.tanDim2),
    ]);
  });
}

// ------------------------------------------------------------------ Help (Menu)

Future<void> showHelp(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).muHelp, (c) {
      final t = L10n.of(c);
      final capH = (g.sim.offlineCapNow / 3600).round();
      final qa = [
        (t.hpGrowQ, t.hpGrowA),
        (t.hpTapQ, t.hpTapA),
        (t.hpBreakQ, t.hpBreakA),
        (t.hpBattleQ, t.hpBattleA),
        (t.hpAwayQ, t.hpAwayA('$capH')),
        (t.hpInjuryQ, t.hpInjuryA),
        (t.hpRebirthQ, t.hpRebirthA),
        (t.hpSaveQ, t.hpSaveA),
      ];
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (q, a) in qa) ...[_h(q), _p(a)],
        const SizedBox(height: 12),
        kitPanelButton(t.muSupport, () {
          Navigator.of(c).pop();
          showSupport(context, g);
        }, color: K.rose1),
      ]);
    });

// ------------------------------------------------------------------ Support (Menu)

Future<void> showSupport(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).muSupportSub, (c) {
      final t = L10n.of(c);
      final id = g.state.playerId;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Text('书信', style: brush(36))),
        const SizedBox(height: 6),
        _p(t.spBody, color: K.muted),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: const Color(0x8C1A0804), borderRadius: BorderRadius.circular(10), border: Border.all(color: K.roseRim, width: 1.5)),
          child: Row(children: [
            Expanded(child: Text(t.spPlayerId(id), style: baloo(13, color: K.cream))),
            Text(t.muVersion(appVersion, '$appBuild'), style: nunito(10.5, color: K.dim, weight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(height: 12),
        kitPanelButton(t.spEmail, () async {
          final subject = Uri.encodeComponent('Idle Cultivation · $id');
          final body = Uri.encodeComponent('\n\n—\n${t.spPlayerId(id)}\n${t.muVersion(appVersion, '$appBuild')}\n');
          final ok = await launchUrl(Uri.parse('mailto:$supportEmail?subject=$subject&body=$body')).catchError((_) => false);
          if (!ok) g.modals.addRow(LaneRow('notice', t.spNoMail(supportEmail), icon: 'gift'));
        }),
        const SizedBox(height: 8),
        kitPanelButton(t.spCopyId, () {
          Clipboard.setData(ClipboardData(text: id));
          g.modals.addRow(LaneRow('notice', t.seCopied, icon: 'gift'));
          g.audio.sfx('ui_claim');
        }, color: K.rose1),
      ]);
    }, width: 320);

// ------------------------------------------------------------------ Credits (Settings)

Future<void> showCredits(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).seCredits, (c) {
      final t = L10n.of(c);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(child: Seal('修仙', size: 56, fontSize: 20)),
        const SizedBox(height: 8),
        Center(child: St(t.crGame, size: 18)),
        const SizedBox(height: 2),
        Center(child: Text(t.crBy, style: nunito(12.5, color: K.goldEdge, weight: FontWeight.w800))),
        _rule(),
        _p(t.crEngine),
        const SizedBox(height: 4),
        _p(t.crAudio),
        const SizedBox(height: 4),
        _p(t.crFonts),
        const SizedBox(height: 4),
        _p(t.muVersion(appVersion, '$appBuild'), color: K.dim, size: 11),
        const SizedBox(height: 12),
        kitPanelButton(t.crLicences, () => showLicensePage(context: c, applicationName: t.crGame, applicationVersion: '$appVersion ($appBuild)')),
      ]);
    }, width: 320);

// ------------------------------------------------------------------ Privacy · Terms · Credits (Menu footer)

Future<void> showLegal(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).muLegal, (c) {
      final t = L10n.of(c);
      Future<void> open(String path) async {
        final ok = await launchUrl(Uri.parse('$siteUrl/$path'), mode: LaunchMode.externalApplication).catchError((_) => false);
        if (!ok) g.modals.addRow(LaneRow('notice', t.seOpenFailed, icon: 'gift'));
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        kitPanelButton(t.sePrivacy, () => open('privacy')),
        const SizedBox(height: 8),
        kitPanelButton(t.seTerms, () => open('terms')),
        const SizedBox(height: 8),
        kitPanelButton(t.seCredits, () {
          Navigator.of(c).pop();
          showCredits(context, g);
        }, color: K.rose1),
      ]);
    }, width: 300);

// ------------------------------------------------------------------ Language (Settings)

/// The Language row's value: the picked language, or the device's (shown the same way).
String currentLanguageName() => languageName(currentLocale());

Future<void> showLanguagePicker(BuildContext context, GameController g) => showKitPanel(context, g, L10n.of(context).seLanguage, (c) {
      final t = L10n.of(c);
      final p = AppPrefs.i;
      void pick(String tag) {
        g.audio.sfx('ui_toggle');
        p.update((p) => p.locale = tag);
        Navigator.of(c).pop();
      }

      Widget row(String label, String? sub, bool on, VoidCallback onTap) => Pressable(
            onTap: onTap,
            sink: 0,
            semantics: label,
            child: Container(
              height: 44,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: on ? const Color(0x4D3FC79A) : const Color(0x8C1A0804),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: on ? K.jade2 : K.roseRim, width: 1.5),
              ),
              child: Row(children: [
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: baloo(14, color: K.cream)),
                  if (sub != null) Text(sub, maxLines: 1, style: nunito(10.5, color: K.dim, weight: FontWeight.w800, height: 1.1)),
                ])),
                if (on) const Glyph(_check, size: 16, color: K.jade1),
              ]),
            ),
          );

      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        row(t.seLanguageDevice, languageName(deviceLocale()), p.locale.isEmpty, () => pick('')),
        for (final l in L10n.supportedLocales) row(languageName(l), null, p.locale == l.toLanguageTag(), () => pick(l.toLanguageTag())),
        const SizedBox(height: 4),
        _p(t.seLanguageNote, size: 11, color: K.dim),
      ]);
    }, width: 320);

const _check = GlyphDef(strokes: ['M5 12l5 5 9-10'], width: 3.2);

// ------------------------------------------------------------------ Salvage filters (F47)

/// Which rarities Select all picks; [counts] = unlocked, unequipped pieces of each rarity in the bag.
Future<void> showSalvageFilters(BuildContext context, GameController g, Set<Rarity> picked, Map<Rarity, int> counts,
    ValueChanged<Set<Rarity>> onChanged) {
  final sel = {...picked};
  return showKitPanel(context, g, L10n.of(context).lfFilters, (c) {
    final t = L10n.of(c);
    return StatefulBuilder(builder: (c, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _p(t.lfFiltersBody, size: 11.5),
          const SizedBox(height: 8),
          for (final r in Rarity.values)
            Pressable(
              sink: 0,
              sound: 'ui_toggle',
              semantics: t.lfFilterRarityLabel(rarityNames[r.index], '${counts[r] ?? 0}', sel.contains(r) ? t.lfOn : t.lfOff),
              onTap: () => set(() {
                sel.contains(r) ? sel.remove(r) : sel.add(r);
                onChanged({...sel});
              }),
              child: SizedBox(height: 40, child: Row(children: [
                KitImage(Art.ui('kit/rarity/rarity_${r.name}'), width: 30, height: 30),
                const SizedBox(width: 10),
                Expanded(child: St(rarityNames[r.index], size: 13.5)),
                Text('${counts[r] ?? 0}', style: baloo(12, color: K.tanDim2)),
                const SizedBox(width: 10),
                KitImage(Art.ui(sel.contains(r) ? 'kit/controls/toggle_on' : 'kit/controls/toggle_off'), width: 40, height: 20),
              ])),
            ),
          const SizedBox(height: 8),
          kitPanelButton(t.tuOk, () => Navigator.of(c).pop(), color: K.rose1),
        ]));
  }, width: 320);
}
