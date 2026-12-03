// F33 Techniques: a 1:1 port of design/screens/F33_Techniques.dc.html (390 x 844). Header chips
// (Comprehension, Manual Fragments "7 / 10": tap to combine at 10), the cultivation-method card
// (tap: Methods tab; slot 2 locked "VB 1"), the combat-art slots in cast order with level, cooldown
// and Qi cost (slot 3 locked "Reach SF 1"; long-press a slot to cycle Auto / Hold for Boss / Off),
// the element-school line with Show <element>, Arts / Methods tabs with "7 of 26 learned", the manual
// grid (E = equipped, level, locked manuals name the boss that drops them), and the selected card
// with its level-up cost. Tap a slot to put the selected art there.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import '../modals/f32_item_compare.dart';
import '../vm/gear_vm.dart';
import 'character_common.dart';

/// A small clock (the cooldown chip).
final _clock = GlyphDef(strokes: [circlePath(12, 12, 9), 'M12 7v5l3.5 2']);

class F33Techniques extends StatefulWidget {
  final GameController g;
  const F33Techniques(this.g, {super.key});
  @override
  State<F33Techniques> createState() => _F33TechniquesState();
}

/// Element faces of the art medallions (`.skw .face`): Metal silver, Earth ochre, and the same
/// recipe for the other elements.
const _faces = <Elem, List<Color>>{
  Elem.metal: [Color(0xFFE9EEF5), Color(0xFF8C96AC), Color(0xFF3A4256)],
  Elem.earth: [Color(0xFFE8C890), Color(0xFFA8742E), Color(0xFF4A2A10)],
  Elem.wood: [Color(0xFFD2F5B4), Color(0xFF5EA63E), Color(0xFF1E4A16)],
  Elem.water: [Color(0xFFC8E8FF), Color(0xFF3F8AD0), Color(0xFF163A6A)],
  Elem.fire: [Color(0xFFFFD0A8), Color(0xFFD0582A), Color(0xFF5A1A0A)],
};
const _elemBorder = <Elem, Color>{
  Elem.earth: Color(0xFFD6A443), Elem.wood: K.jade2, Elem.water: Color(0xFF5FA8E0), Elem.fire: Color(0xFFE0533D),
};

class _F33TechniquesState extends State<F33Techniques> {
  int _tab = 0; // 0 Arts, 1 Methods
  String? _sel;
  bool _schoolFilter = false;

  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return CharacterPage(g: g, tab: CharTab.techniques, title: t.chTechniquesTitle, seal: '功法', dim: .66, body: (c, vm) => _body(c, vm, t));
  }

  String? _selected() {
    final s = g.state;
    if (_tab == 0) {
      if (_sel != null && arts.containsKey(_sel)) return _sel;
      return s.artSlots.firstWhere((a) => a != null, orElse: () => s.knownArts.isEmpty ? null : s.knownArts.first);
    }
    if (_sel != null && cultivationMethods.containsKey(_sel)) return _sel;
    return s.equippedMethod;
  }

  List<Widget> _body(BuildContext context, GearVm vm, L10n t) {
    final s = g.state;
    final m = sim.methodDef;
    final comp = s.comprehension.values.fold<int>(0, (a, b) => a + b);
    final sel = _selected();
    final mLv = sim.techLevel(m.id);
    final mCost = sim.levelUpCost(m.id);
    final mHave = s.comprehension[m.id] ?? 0;
    final methodSlot2 = unlockById('method_slot_2');
    return [
      // header chips
      Positioned(right: 14, top: 14, child: Semantics(label: t.chComprehensionLabel('$comp'), child: KitPill(children: [
        KitImage(Art.ui('items/techniques/res_comprehension'), width: 18, height: 18),
        Text('$comp', style: baloo(12, color: K.goldEdge)),
      ]))),
      Positioned(right: 14, top: 40, child: Pressable(
        sink: 0,
        semantics: t.chFragmentsLabel('${sim.fragments}', '$fragmentsPerManual'),
        onTap: () {
          if (sim.fragments < fragmentsPerManual) {
            toast(g, t.chFragmentsNeed('$fragmentsPerManual'));
            return;
          }
          String? got;
          g.act((sm) {
            got = sm.combineFragments();
            if (got != null) sm.notice('loot', t.chManualCombined(techniqueName(got!)));
          }, sfx: 'ui_claim');
          if (got != null) setState(() => _sel = got);
        },
        child: KitPill(children: [
          KitImage(Art.ui('items/materials/manual_fragment'), width: 18, height: 18),
          Text.rich(TextSpan(children: [
            TextSpan(text: '${sim.fragments}', style: baloo(12, color: K.goldEdge)),
            TextSpan(text: '/$fragmentsPerManual'),
          ]), style: baloo(12, color: K.cream)),
        ]),
      )),
      // the cultivation method
      Positioned(left: 10, right: 10, top: _methodTop, height: _methodH, child: Pressable(
        sink: 0,
        semantics: t.chMethodCardLabel(m.name, elemNames[m.element]!, '${m.tier}', mLv.toString()),
        onTap: () {
          g.audio.sfx('ui_tab');
          setState(() {
            _tab = 1;
            _sel = m.id;
          });
        },
        child: KitCard(selected: true, padding: const EdgeInsets.only(left: 2), child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: KitImage(Art.ui('kit/rarity/slot_empty'))),
            Positioned(left: 7, top: 7, width: 46, height: 46, child: KitImage(Art.ui('items/techniques/${m.icon}'))),
            if (m.element != Elem.none) Positioned(right: -6, top: -6, child: KitImage(Art.ui('kit/rarity/el_${m.element.name}'), width: 22, height: 22)),
          ])),
          const SizedBox(width: 8),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            lblSt(m.element == Elem.none ? t.chMethodCaps : '${t.chMethodCaps} · ${elemNames[m.element]}', size: 9.5),
            const SizedBox(height: charLabelGap),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(m.name, size: 14.5)),
            const SizedBox(height: 6),
            gapRow([
              if (m.qiBonus > 0) Tag.jade(t.chQiBonusChip(fmtPct(m.qiBonus))),
              if (m.bias != '—') Tag(text: m.bias),
              Tag(text: t.chTierShort('${m.tier}')),
            ], align: MainAxisAlignment.start),
            const SizedBox(height: 7),
            Row(children: [
              St.thin(t.chLevelShort('$mLv'), size: 10.5, color: K.goldEdge),
              const SizedBox(width: 6),
              Expanded(child: KitBar(mCost == null ? 1 : mHave / mCost.$1, height: 9)),
              const SizedBox(width: 6),
              St.thin(mCost == null ? t.chMaxLevel : t.chToNextLevel('$mHave', '${mCost.$1}', '${mLv + 1}'), size: 10, color: K.muted),
            ]),
          ])),
          const SizedBox(width: 6),
          _method2Slot(t, methodSlot2),
        ])),
      )),
      // combat-art slots
      Positioned(left: 0, right: 0, top: _slotsTop, child: Semantics(label: t.chArtSlotsLabel, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 3; i++) ...[if (i > 0) const SizedBox(width: 30), _slot(i, sel, t)],
      ]))),
      // school line
      Positioned(left: 14, right: 14, top: _schoolTop, child: _school(t)),
      // tabs
      Positioned(left: 14, top: _tabsTop, child: Row(children: [
        TextTabs(width: 118, gap: 4, selected: _tab, tabs: [TextTab(t.chTabArts), TextTab(t.chTabMethods)], onSelect: (i) {
          g.audio.sfx('ui_tab');
          setState(() {
            _tab = i;
            _sel = null;
          });
        }),
        const SizedBox(width: 8),
        KitPill(height: 22, children: [Text(_tab == 0 ? t.chLearnedOf('${s.knownArts.length}', '$artsInGame')
            : t.chLearnedOf('${s.knownMethods.length}', '$methodsInGame'), style: baloo(10.5, color: K.cream))]),
      ])),
      // the manual library (fills down to the frame when no manual is selected, so no empty band is left under it)
      Positioned(left: 10, right: 10, top: _libTop, height: (sel == null ? charFramedBottom : _cardTop - charBoxGap) - _libTop, child: Semantics(label: t.chLibraryLabel, child: KitWindow(
        child: Transform.translate(offset: const Offset(0, -4), child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          clipBehavior: Clip.hardEdge, // the v1.0 library (26 manuals) scrolls: keep its rows and labels inside the window
          padding: const EdgeInsets.fromLTRB(9, 10, 9, 16),
          child: _grid(sel, t),
        )),
      ))),
      // selected card
      if (sel != null) Positioned(left: 10, right: 10, top: _cardTop, height: _cardH, child: _tab == 0 ? _artCard(sel, t) : _methodCard(sel, t)),
    ];
  }

  // ------------------------------------------------------------------ the column, top to bottom
  // (every section charGap from the next; the art slots' level chips stand 8 px above their medallions,
  // the tabs sit 4 px into the library window's frame like folder tabs)
  static const _methodTop = 70.0, _methodH = 108.0;
  static const _slotsTop = _methodTop + _methodH - charFrameFoot + charGap + 8;
  static const _slotsH = 60 + 6 + 15 + charLabelGap + 19.0; // medallion, name, element tag
  static const _schoolTop = _slotsTop + _slotsH + charGap;
  static const _schoolH = 36.0;
  static const _tabsTop = _schoolTop + _schoolH + charGap;
  static const _libTop = _tabsTop + 40 - 4;
  static const _cardH = 126.0;
  static const _labelH = 20.0; // two lines of a locked manual's source
  static const _cardTop = charFramedBottom - _cardH;

  // ------------------------------------------------------------------ method slot 2 (VB 1)
  /// The second cultivation-method slot (06-Techniques: VB 1, the second method at 50% effect, never the
  /// same as the first): locked "Slot 2 · VB 1" until Void Breaking, then its method (or empty). Tap: the
  /// Methods tab with the slot's method selected; its card puts a method in slot 2.
  Widget _method2Slot(L10n t, UnlockDef u) {
    final open = sim.method2Open;
    final m2 = sim.method2Def;
    final share = fmtPct(method2Share).replaceFirst('+', '');
    return Pressable(
      sink: 2,
      semantics: !open ? t.chMethod2Locked(realms[u.realm].name, share) : m2 == null ? t.chMethod2Empty(share) : t.chMethod2Label(m2.name, share),
      onTap: () {
        if (!open) {
          toast(g, t.chMethod2Locked(realms[u.realm].name, share));
          return;
        }
        g.audio.sfx('ui_tab');
        final pick = m2?.id ?? g.state.knownMethods.where((id) => id != g.state.equippedMethod && cultivationMethods.containsKey(id)).firstOrNull;
        setState(() {
          _tab = 1;
          _sel = pick;
        });
        if (pick == null) toast(g, t.chMethod2NoneKnown);
      },
      child: SizedBox(width: 64, height: 62, child: Column(children: [
        SizedBox(width: 40, height: 40, child: Stack(clipBehavior: Clip.none, children: [
          if (!open)
            Medallion(size: 40, locked: true, child: Glyph(Glyphs.lock, size: 18, color: K.tanDim2))
          else
            Medallion(size: 40, tone: m2 == null ? MedTone.dark : MedTone.jade,
                child: m2 == null
                    ? St('+', size: 20, color: K.goldEdge, align: TextAlign.center)
                    : Padding(padding: const EdgeInsets.all(5), child: KitImage(Art.ui('items/techniques/${m2.icon}')))),
          if (open) Positioned(right: -9, top: -7, child: _chip(share, const [Color(0xFF1A8E98), Color(0xFF0E5A62)], K.white, K.rose)),
        ])),
        const SizedBox(height: 2),
        // up to two lines under the medallion ("Slot 2 · Kehampaan 1" drew at 6 px on one)
        SizedBox(width: 64, height: 20, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 64,
            child: Text(open ? t.chMethodSlot2(share) : t.chMethodSlot2(u.at), maxLines: 2, textAlign: TextAlign.center,
                style: baloo(9, color: open ? K.muted : K.dim, height: 1.05).copyWith(shadows: KOutline.thin)))))),
      ])),
    );
  }

  // ------------------------------------------------------------------ slots
  Widget _slot(int i, String? sel, L10n t) {
    final s = g.state;
    final open = i < sim.openArtSlots;
    final id = open ? s.artSlots[i] : null;
    final a = id == null ? null : arts[id];
    final unlock = unlockById(i == 1 ? 'art_slot_2' : 'art_slot_3');
    final mode = s.artModes[i];
    return Pressable(
      sink: 0,
      semantics: !open ? t.chArtSlotLocked('${i + 1}', unlock.at)
          : a == null ? t.chArtSlotEmpty('${i + 1}')
          : t.chArtSlotLabel('${i + 1}', a.name, elemNames[a.element]!, '${sim.techLevel(a.id)}', fmtNum(sim.artCost(a) * g.state.qiMax), sim.artCooldown(a).toStringAsFixed(1)),
      onTap: () {
        if (!open) {
          toast(g, t.chArtSlotLocked('${i + 1}', unlock.at));
          return;
        }
        // tap: put the selected art here, or select this slot's art
        if (_tab == 0 && sel != null && sel != id && s.knownArts.contains(sel)) {
          g.act((sm) => sm.slotArt(i, sel), sfx: 'ui_equip');
        } else if (id != null) {
          g.audio.sfx('ui_tap');
          setState(() {
            _tab = 0;
            _sel = id;
          });
        }
      },
      child: GestureDetector(
        onLongPress: !open || a == null ? null : () => g.act((sm) => sm.setArtMode(i, (mode + 1) % 3), sfx: 'ui_toggle'),
        child: SizedBox(width: 88, child: Column(children: [
          SizedBox(width: 60, height: 60, child: Stack(clipBehavior: Clip.none, children: [
            if (a != null && a.id == sel && _tab == 0)
              Positioned(left: -5, top: -5, right: -5, bottom: -5, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
                  child: const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                    BoxShadow(color: Color(0x99FFE7A0), spreadRadius: 2), BoxShadow(color: Color(0xE6FFD45A), blurRadius: 14)]))))) ),
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(center: const Alignment(-.24, -.4), radius: .95,
                    colors: a == null ? const [Color(0xFF6A5A50), Color(0xFF3A2A20), K.rose3] : _faces[a.element] ?? _faces[Elem.metal]!,
                    stops: a == null ? const [0, .6, 1] : const [0, .55, 1]),
                border: Border.all(color: K.rose, width: 2.5),
                boxShadow: const [BoxShadow(color: Color(0x8C140804), offset: Offset(0, 3))],
              ),
              child: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD6A443), width: 2)),
                alignment: Alignment.center,
                child: a != null
                    ? KitImage(Art.ui(a.icon), width: 44, height: 44)
                    : !open ? Glyph(Glyphs.lock, size: 24, color: K.tanDim2) : const SizedBox(),
              ),
            )),
            if (a != null) ...[
              Positioned(left: 0, right: 0, top: -8, child: Center(child: _chip(t.chLevelShort('${sim.techLevel(a.id)}'),
                  const [K.goldEdge, Color(0xFFD6A443)], K.rose, K.rose))),
              // cooldown and Qi cost side by side, 3 px apart, centred on the 88 px column (a translated "3.4 giây"
              // ran under the Qi chip when each hung off its own side)
              Positioned(left: -14, right: -14, bottom: -2, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                _chip(t.chSecondsShort(_secs(sim.artCooldown(a))), const [K.rose1, K.rose], K.goldEdge, K.goldRim),
                const SizedBox(width: 3),
                _chip(fmtNum(sim.artCost(a) * g.state.qiMax), const [Color(0xFF1A8E98), Color(0xFF0E5A62)], K.white, K.rose),
              ])))),
            ],
          ])),
          const SizedBox(height: 6),
          // shrinks to the 88 px column ("Puño de la Montaña" ran into the next slot's name)
          FittedBox(fit: BoxFit.scaleDown, child: St.thin(a?.name ?? (open ? t.chSlotEmpty : t.chSlotN('${i + 1}')), size: 11,
              color: a == null ? K.dim : K.white)),
          const SizedBox(height: charLabelGap),
          if (a != null)
            Tag(text: mode == artModeAuto ? elemNames[a.element]! : mode == artModeBoss ? t.chModeBoss : t.chModeOff,
                border: mode == artModeOff ? const Color(0xFFE0533D) : _elemBorder[a.element] ?? K.roseRim,
                icon: KitImage(Art.ui('kit/rarity/el_${a.element.name}'), width: 12, height: 12))
          else
            Tag(text: open ? t.chSlotEmptyHint : t.chReachAt(unlock.at), color: K.dim),
        ])),
      ),
    );
  }

  String _secs(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  Widget _chip(String text, List<Color> bg, Color fg, Color border) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bg),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(text, style: baloo(10, color: fg, height: 1.4)),
      );

  Widget _school(L10n t) {
    final e = sim.methodElement;
    final active = sim.schoolActive;
    final vm = GearVm(g, t);
    final name = elemNames[e] ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xB81A0804), borderRadius: BorderRadius.circular(9), border: Border.all(color: K.roseRim, width: 1.5)),
      child: Row(children: [
        if (e != Elem.none) KitImage(Art.ui('kit/rarity/el_${e.name}'), width: 18, height: 18),
        if (e != Elem.none) const SizedBox(width: 6),
        Expanded(child: e == Elem.none
            ? bodyText(t.chSchoolNone, size: 10.5, height: 1.2)
            : Text.rich(TextSpan(children: [
                TextSpan(text: '${t.chSchoolOf(name)} '),
                TextSpan(text: t.chNOfM('${vm.schoolMatches}', '${vm.schoolOf}'), style: const TextStyle(color: K.goldEdge)),
                TextSpan(text: active ? ': ' : t.chSchoolEquipOnly(name)),
                TextSpan(text: t.chSchoolBonusText(fmtPct(schoolBonus)), style: const TextStyle(color: K.jadeBar1)),
              ]), style: nunito(10.5, color: K.muted, height: 1.2))),
        if (e != Elem.none) ...[
          const SizedBox(width: 6),
          Pressable(
            sink: 0,
            semantics: t.chShowElement(name),
            onTap: () {
              g.audio.sfx('ui_toggle');
              setState(() {
                _schoolFilter = !_schoolFilter;
                _tab = 0;
              });
            },
            child: _schoolFilter ? Tag.gold(t.chShowAll, height: 20) : Tag.jade(t.chShowElement(name), height: 20),
          ),
        ],
      ]),
    );
  }

  // ------------------------------------------------------------------ library
  Widget _grid(String? sel, L10n t) {
    final s = g.state;
    final tiles = <Widget>[];
    final locked = <bool>[]; // per tile: a locked manual (its source name hangs under it)
    if (_tab == 0) {
      final e = sim.methodElement;
      bool keep(ArtDef a) => !_schoolFilter || a.element == e;
      for (final id in s.knownArts) {
        final a = arts[id];
        if (a != null && keep(a)) {
          tiles.add(_artTile(a, sel == id, t));
          locked.add(false);
        }
      }
      for (final a in arts.values) {
        if (!s.knownArts.contains(a.id) && keep(a)) {
          tiles.add(_lockedTile(a.icon, a.source, a.name, t));
          locked.add(true);
        }
      }
    } else {
      for (final id in s.knownMethods) {
        final m = cultivationMethods[id];
        if (m != null) {
          tiles.add(_methodTile(m, sel == id, t));
          locked.add(false);
        }
      }
      for (final m in cultivationMethods.values) {
        if (!s.knownMethods.contains(m.id)) {
          tiles.add(_lockedTile('items/techniques/${m.icon}', m.source, m.name, t));
          locked.add(true);
        }
      }
    }
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 4) {
      // charGap between what hangs under a row (the level chips 6 px, a locked manual's source name up to two lines)
      // and what stands over the next (the E tags, 9 px)
      if (i > 0) rows.add(SizedBox(height: (locked.sublist(i - 4, i).contains(true) ? charLabelGap + _labelH : 6) + charGap + 9));
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var j = i; j < i + 4; j++) j < tiles.length ? tiles[j] : const SizedBox(width: 64),
      ]));
    }
    // the last row's hanging labels (source names / level chips) sit outside its 64 px tiles: leave room for them
    // so the scroll end shows them whole instead of cutting them at the window edge
    final lastLocked = tiles.isNotEmpty && locked.sublist(((tiles.length - 1) ~/ 4) * 4).contains(true);
    rows.add(SizedBox(height: lastLocked ? charLabelGap + _labelH : 6));
    return Column(children: rows);
  }

  /// Frame by tier, one step up from level 5 (the −15% cooldown milestone).
  SlotRarity _artFrame(int tier, int level) => SlotRarity.values[(tier - 1 + (level >= 5 ? 1 : 0)).clamp(0, 4)];

  Widget _artTile(ArtDef a, bool selected, L10n t) {
    final lv = sim.techLevel(a.id);
    final eq = g.state.artSlots.take(sim.openArtSlots).contains(a.id);
    return Pressable(
      sink: 0,
      semantics: t.chTileLabel(a.name, '$lv'),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _sel = a.id);
      },
      child: GearSlot(size: 64, rarity: _artFrame(a.tier, lv), icon: a.icon, chip: t.chLevelShort('$lv'), equipped: eq,
          equippedLabel: t.chEquippedShort),
    );
  }

  Widget _methodTile(CultivationMethodDef m, bool selected, L10n t) {
    final lv = sim.techLevel(m.id);
    return Pressable(
      sink: 0,
      semantics: t.chTileLabel(m.name, '$lv'),
      onTap: () {
        g.audio.sfx('ui_tap');
        setState(() => _sel = m.id);
      },
      child: GearSlot(size: 64, rarity: _artFrame(m.tier, lv), icon: 'items/techniques/${m.icon}', chip: t.chLevelShort('$lv'),
          equipped: g.state.equippedMethod == m.id || (sim.method2Def?.id == m.id), equippedLabel: t.chEquippedShort),
    );
  }

  /// The tile caption keeps only the name before the first bracket ("Manual Fragments (Maps 1–3)" → "Manual Fragments",
  /// "Flame Ape (Map 4) / D1" → "Flame Ape"; also full-width brackets) so it stays two readable lines instead of
  /// shrinking or being cut. The full source stays with the screen reader and the card.
  static String _tileSource(String s) {
    final head = s.split(RegExp(r'\s*[（(]')).first.trim();
    return head.isEmpty ? s : head;
  }

  Widget _lockedTile(String icon, String source, String name, L10n t) => Semantics(
        label: t.chTileLocked(name, source),
        child: SizedBox(width: 64, height: 64, child: Stack(clipBehavior: Clip.none, children: [
          GearSlot(size: 64, rarity: SlotRarity.mortal, icon: icon, dimIcon: true, locked: true, lockLeft: 11, lockSize: 22),
          // as wide as a grid column less a 4 px gap: neighbouring boss names ran into each other ("Sword Saints D2Kraken Matriarch");
          // a long name takes a second line (the rows leave room for it); a bracketed tail ("Manual Fragments (Maps 1–3)") is left to the screen reader and the card
          Positioned(left: -7, right: -7, top: 64 + charLabelGap, child: Center(child: SizedBox(width: 78, height: _labelH,
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.topCenter, child: SizedBox(width: 78,
                  child: Text(_tileSource(source), maxLines: 2, textAlign: TextAlign.center,
                      style: baloo(9.5, color: K.muted, height: 1.0).copyWith(shadows: KOutline.thin))))))),
        ])),
      );

  // ------------------------------------------------------------------ selected card
  Widget _cardFrame(Widget icon, Widget head, String desc, List<Widget> right, Widget bottom) => KitCard(
        selected: true,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        // (3 px on top balance the level-up button's drop shadow at the foot: equal padding on screen)
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const SizedBox(height: 3),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            icon,
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              head,
              const SizedBox(height: charLabelGap),
              bodyText(desc, size: 10.5, maxLines: 2),
            ])),
            const SizedBox(width: 6),
            Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < right.length; i++) ...[if (i > 0) const SizedBox(height: charLabelGap), right[i]],
            ]),
          ]),
          const SizedBox(height: 6),
          bottom,
        ]),
      );

  Widget _levelRow(String id, L10n t) {
    final s = g.state;
    final lv = sim.techLevel(id);
    final cost = sim.levelUpCost(id);
    final have = s.comprehension[id] ?? 0;
    return Row(children: [
      Expanded(child: Row(children: [
        KitImage(Art.ui('items/techniques/res_comprehension'), width: 18, height: 18),
        const SizedBox(width: 5),
        Expanded(child: KitBar(cost == null ? 1 : have / cost.$1, height: 10)),
        const SizedBox(width: 5),
        St.thin(cost == null ? '$have' : '$have/${cost.$1}', size: 10.5, color: K.muted),
      ])),
      const SizedBox(width: 8),
      BtnBox(
        tone: cost == null ? BtnTone.off : BtnTone.gold,
        width: 158,
        height: 44,
        semantics: cost == null ? t.chMaxLevel : t.chLevelUpLabel('${lv + 1}', '${cost.$1}', fmtInt(cost.$2)),
        onTap: () {
          if (cost == null) return;
          g.act((sm) {
            if (!sm.levelUpTechnique(id)) {
              sm.notice('error', have < cost.$1 ? t.chNeedComprehension('${cost.$1 - have}') : t.chNeedStones(fmtInt(cost.$2 - s.stones)));
            }
          }, sfx: have >= cost.$1 && s.stones >= cost.$2 ? 'ui_levelup_small' : 'ui_error');
        },
        child: cost == null
            ? St(t.chMaxLevel, size: 12.5, color: K.muted)
            : gapRow([
                StInk(t.chLevelCost('${lv + 1}', '${cost.$1}'), size: 12.5),
                KitImage(Art.ui('items/techniques/res_comprehension'), width: 16, height: 16),
                StInk('+ ${fmtInt(cost.$2)}', size: 12.5),
                KitImage(Art.ui('hub/cur_stone'), width: 18, height: 18),
              ]),
      ),
    ]);
  }

  Widget _artCard(String id, L10n t) {
    final a = arts[id]!;
    final lv = sim.techLevel(id);
    final cost = sim.artCost(a);
    return Semantics(label: t.chSelectedLabel(a.name), child: _cardFrame(
      SizedBox(width: 48, height: 48, child: GearSlot(size: 48, rarity: _artFrame(a.tier, lv), icon: a.icon, iconInset: 8 / 48)),
      Row(children: [
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(a.name, size: 14))),
        const SizedBox(width: 6),
        Tag.gold(lv >= 5 ? t.chLevelCd('$lv', fmtPct(1 - artLv5Cooldown)) : t.chLevelShort('$lv')),
      ]),
      a.desc,
      [
        // icons over words: the Qi drop and a clock say what the numbers are (the name keeps the room)
        Tag(text: '${artPct(cost)} · ${fmtNum(cost * g.state.qiMax)}', border: K.qi2, color: K.qi1,
            icon: KitImage(Art.ui('kit/rarity/stat_qi'), width: 12, height: 12)),
        Tag(text: t.chSecondsShort(_secs(sim.artCooldown(a))), icon: Glyph(_clock, size: 11, color: K.tan)),
      ],
      _levelRow(id, t),
    ));
  }

  Widget _methodCard(String id, L10n t) {
    final m = cultivationMethods[id]!;
    final lv = sim.techLevel(id);
    final on = g.state.equippedMethod == id;
    final in2 = sim.method2Def?.id == id;
    return Semantics(label: t.chSelectedLabel(m.name), child: _cardFrame(
      SizedBox(width: 48, height: 48, child: GearSlot(size: 48, rarity: _artFrame(m.tier, lv), icon: 'items/techniques/${m.icon}', iconInset: 8 / 48)),
      Row(children: [
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(m.name, size: 14))),
        const SizedBox(width: 6),
        Tag.gold(t.chLevelShort('$lv')),
      ]),
      [if (m.qiBonus > 0) t.chQiBonusChip(fmtPct(m.qiBonus)), if (m.biasEn != '—') m.bias, elemNames[m.element]!].join(' · '),
      [
        if (m.element != Elem.none) Tag(text: elemNames[m.element]!, icon: KitImage(Art.ui('kit/rarity/el_${m.element.name}'), width: 12, height: 12)),
        Pressable(
          sink: 2,
          semantics: on ? t.chMethodEquipped : t.chEquipMethod,
          onTap: on ? null : () => g.act((sm) => sm.equipMethod(id), sfx: 'ui_equip'),
          child: on ? Tag.jade(t.chMethodEquipped) : Tag.gold(t.chEquipMethod, height: 22),
        ),
        // the second slot (VB 1): put this method there at 50%, or take it out
        if (sim.method2Open && !on)
          Pressable(
            sink: 2,
            semantics: in2 ? t.chMethod2Remove : t.chMethod2Put(fmtPct(method2Share).replaceFirst('+', '')),
            onTap: () => g.act((sm) => sm.equipMethod2(in2 ? null : id), sfx: 'ui_equip'),
            child: in2 ? Tag.jade(t.chMethod2In) : Tag.gold(t.chMethod2Put(fmtPct(method2Share).replaceFirst('+', '')), height: 22),
          ),
      ],
      _levelRow(id, t),
    ));
  }
}

/// Art costs are shares of Max Qi (2-6% since 2026-10-25; a cost cut can take them below 1%).
String artPct(double f) {
  final p = f * 100;
  final txt = p >= 1 ? p.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '') : p.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
  return '$txt%'; // 2%, 2.25%, 1.9% (a Talisman's cost cut)
}
