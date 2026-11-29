// F60 Routine: a 1:1 port of design/screens/F60_Routine.dc.html (390 x 844). Moonlit Lake Pavilion,
// dimmed, with drifting motes; header "Running · loop 3"; the name field, "Steps 3 of 3 unlocked"
// and the preset chips; three step cards (activity disc, location chip with × and ★ for your best,
// until chip: HP below X% = retreat point, HP full = resume point, Qi full, for X min/h; a reorder
// handle) joined by dashed connectors; the sealed step 4 (Karma perk); Repeat from step 1 and the
// upkeep chip; "Reads as" on parchment; the two safety notes; the last loop; Pause · Start Routine.
// No "until affordable" condition (decided 2026-10-21). Every edit is saved at once.
//
// Taps: the disc cycles the activity, a chip cycles its options, the handle moves a step up
// (long-press removes it), an empty third card adds a step.

import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart';
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../kit/kit.dart';
import 'life_common.dart';
import 'play_common.dart';

class F60Routine extends StatefulWidget {
  final GameController g;
  const F60Routine(this.g, {super.key});
  @override
  State<F60Routine> createState() => _F60RoutineState();
}

class _F60RoutineState extends State<F60Routine> {
  bool _naming = false;
  final _name = TextEditingController();
  final _focus = FocusNode();
  GameController get g => widget.g;
  Sim get sim => g.sim;

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  RoutineDef get _def => sim.routineOrPreset.copy();

  void _save(RoutineDef r, {String sfx = 'ui_tap'}) => g.act((sm) => sm.saveRoutine(r), sfx: sfx);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: g,
        builder: (context, _) {
          if (!g.ready) return const ColoredBox(color: K.rose3);
          final t = L10n.of(context);
          final s = g.state;
          final def = _def;
          final running = sim.routineRunning;
          final unlocked = sim.routinesUnlocked;
          return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
            ...lifeBackdrop('grounds/ground03_moonlit_lake_pavilion', dim: const Color(0xA81E1016), hband: 150, bband: 150),
            const MoteLayer([Mote.cyan(340, 300, 0), Mote.cyan(362, 420, 1.6), Mote.cyan(20, 380, 3.1)], period: 5),
            ...lifeHeader(context, g, seal: '功课', title: t.lfRoutineTitle, backLabel: t.lfBack, sealSize: 42, sealFont: 16.5),
            Positioned(right: 14, top: 20, child: _statusChip(t, running)),
            // name + presets
            Positioned(left: 12, top: 68, width: 366, height: 112, child: KitCard(child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 1, child: Text(t.lfRoutineName.toUpperCase(), style: lbl())),
              Positioned(left: 0, top: 10, width: 200, height: 30, child: Pressable(
                sink: 0,
                semantics: t.lfRenameLabel(def.name),
                onTap: () {
                  _name.text = def.name;
                  setState(() => _naming = true);
                  _focus.requestFocus();
                },
                child: FrameBox(Frame.field, padding: const EdgeInsets.symmetric(horizontal: 2), child: Row(children: [
                  Expanded(child: _naming
                      ? EditableText(controller: _name, focusNode: _focus, style: baloo(13.5, color: K.ink), cursorColor: K.ink,
                          backgroundCursorColor: K.ink2, maxLines: 1, onSubmitted: (v) => _rename(def, v), onTapOutside: (_) => _rename(def, _name.text))
                      : Text(def.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: baloo(13.5, color: K.ink, height: 1))),
                  const Glyph(CraftGlyphs.pencil, size: 14, color: K.ink2),
                ])),
              )),
              Positioned(left: 214, top: 1, child: Text(t.lfSteps.toUpperCase(), style: lbl())),
              Positioned(left: 214, top: 16, child: Text.rich(TextSpan(children: [
                TextSpan(text: '${def.steps.length} '),
                TextSpan(text: t.lfOfUnlocked('$routineMaxSteps'), style: const TextStyle(fontSize: 11, color: K.muted)),
              ]), style: baloo(14, color: K.jade1).copyWith(shadows: KOutline.thin))),
              Positioned(left: 0, top: 47, child: Text(t.lfStartFromPreset.toUpperCase(), style: lbl(size: 9.5))),
              Positioned(left: 0, top: 56, width: 342, child: Row(children: [
                for (final (i, id) in routinePresetIds.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(child: _preset(t, id, def)),
                ],
              ])),
            ]))),
            // connectors behind the discs
            for (final (i, top) in const [254.0, 350.0, 446.0].indexed)
                Positioned(left: 36, top: top, height: 46, child: CustomPaint(size: const Size(3, 46),
                    painter: _Dashes(i == 2 ? const Color(0x8C9A8A7A) : const Color(0xE6E8B657)))),
            for (var i = 0; i < routineMaxSteps; i++)
              Positioned(left: 12, top: 184 + 96.0 * i, width: 366, height: 90,
                  child: i < def.steps.length ? _stepCard(t, def, i) : _addStep(t, def)),
            // step 4 · sealed (Karma perk)
            Positioned(left: 12, top: 472, width: 366, height: 56, child: Pressable(
              sink: 0,
              semantics: t.lfStep4Label,
              onTap: () => lifeToast(g, t.lfStep4Toast),
              child: Opacity(opacity: .78, child: KitCard(child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: -1, top: -1, child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 2.5),
                      gradient: const RadialGradient(center: Alignment(-.24, -.44), radius: .95, colors: [Color(0xFF6A5A4A), Color(0xFF2A1A10)], stops: [0, .65])),
                  child: KitImage(Art.ui('kit/map/lock_badge'), width: 20, height: 20),
                )),
                Positioned(left: 42, top: 1, child: St.thin(t.lfStepN('4'), size: 13, color: const Color(0xFFC9B8A4))),
                Positioned(left: 42, top: 16, child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${t.lfKarmaPerk} '),
                  TextSpan(text: t.lfDisciplinedRoutine, style: const TextStyle(color: K.vio1)),
                  TextSpan(text: ' · ${t.lfRebirthTitle}'),
                ]), style: nunito(10.5, color: K.dim, height: 1.2))),
                Positioned(right: -3, top: -1, child: KitImage(Art.ui('hub/rebirth'), width: 34, height: 34, opacity: .9)),
              ]))),
            )),
            // loop
            Positioned(left: 14, top: 538, width: 362, height: 34, child: Row(children: [
              Pressable(
                sink: 0,
                semantics: t.lfLoopLabel(def.loop ? t.lfOn : t.lfOff),
                onTap: () => _save(def..loop = !def.loop, sfx: 'ui_toggle'),
                child: toggleArt(def.loop, width: 58, height: 30),
              ),
              const SizedBox(width: 10),
              Shrink(Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                St.thin(t.lfRepeatFrom1, size: 13),
                const SizedBox(height: 1),
                Text(def.loop ? t.lfLoopOn : t.lfLoopOff, style: nunito(10.5, color: K.dim, height: 1.1)),
              ]), flex: 3),
              const Spacer(),
              _chip(Text.rich(TextSpan(children: [
                TextSpan(text: '${t.lfUpkeepPerLoop} · '),
                TextSpan(text: _upkeep(t, def), style: const TextStyle(color: K.jade1)),
              ]), style: baloo(11, color: K.goldEdge, height: 1.2).copyWith(shadows: KOutline.thin)), padding: const EdgeInsets.fromLTRB(8, 3.5, 8, 3.5)),
            ])),
            // reads as
            Positioned(left: 12, top: 578, width: 366, height: 86, child: KitParchment(child: Stack(clipBehavior: Clip.none, children: [
              const Positioned(right: -6, top: -7, child: PaperSeal('功课', size: 32)),
              Positioned(left: -2, top: -8, child: Text(t.lfReadsAs.toUpperCase(), style: lbl(color: K.ink2, size: 9.5))),
              // a longer translation needs a fourth line: it shrinks to the parchment instead of running past it
              Positioned(left: -2, right: 26, top: 6, bottom: -4, child: ShrinkBox(child: RichLineLite(_reads(t, def), strong: K.ink,
                  style: nunito(11.5, color: K.ink, height: 1.3)))),
            ]))),
            // safety notes
            Positioned(left: 16, top: 672, width: 358, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _note(t.lfSafety1),
              const SizedBox(height: 4),
              _note(t.lfSafety2('${(s.resumePct * 100).round()}')),
            ])),
            // last loop
            Positioned(left: 14, top: 724, width: 362, child: Row(children: [
              Text((s.routineLast.isEmpty ? t.lfNoLoopYet : t.lfLastLoop(fmtSpan(t, s.routineLast['t'] ?? 0))).toUpperCase(), style: lbl(color: K.dim)),
              // the board's 10 px chips; big live numbers shrink the three together to the row's end
              if (s.routineLast.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
                  _chip(St.thin(t.lfMaxQiPlus(fmtNum(s.routineLast['qiMax'] ?? 0)), size: 10, color: K.qiText)),
                  const SizedBox(width: 6),
                  _chip(St.thin(t.lfMaxHpPlus(fmtNum(s.routineLast['hpMax'] ?? 0)), size: 10, color: K.vioText)),
                  const SizedBox(width: 6),
                  _chip(St.thin(t.lfKillsN(fmtNum(s.routineLast['kills'] ?? 0)), size: 10, color: K.hpText)),
                ])))),
              ],
            ])),
            // actions
            Positioned(left: 12, top: 756, child: BtnBox(
              tone: BtnTone.dark,
              width: 124,
              height: 58,
              semantics: t.lfPause,
              onTap: running ? () => g.act((sm) => sm.pauseRoutine(), sfx: 'ui_tap') : null,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                CustomPaint(size: const Size(16, 16), painter: _PausePainter(running ? K.cream : K.muted)),
                const SizedBox(width: 6),
                St(t.lfPause, size: 16, color: running ? K.white : K.muted),
              ]),
            )),
            Positioned(left: 144, top: 756, child: BtnBox(
              tone: BtnTone.gold,
              width: 234,
              height: 58,
              semantics: t.lfStartRoutine,
              onTap: () {
                if (!unlocked) return lifeToast(g, t.lfRoutinesLocked(_feAt()));
                g.act((sm) => sm.startRoutine(), sfx: 'ui_confirm');
                lifeBack(context, g);
              },
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Glyph(GlyphDef(strokes: ['M4 12a8 8 0 0 1 13.7-5.6L20 8M20 3v5h-5M20 12a8 8 0 0 1-13.7 5.6L4 16M4 21v-5h5'], width: 3.2),
                    size: 20, color: K.rose),
                const SizedBox(width: 6),
                St(t.lfStartRoutine, size: 17),
              ]),
            )),
            if (_naming) Positioned.fill(child: GestureDetector(onTap: () => _rename(def, _name.text), behavior: HitTestBehavior.translucent)),
            toastLane(g, top: 120),
          ]));
        },
      );

  String _feAt() {
    final u = unlockById('routines');
    return '${realms[u.realm].name} ${u.level}';
  }

  void _rename(RoutineDef def, String v) {
    final n = v.trim();
    if (n.isNotEmpty && n != def.name) _save(def..name = n.length > 24 ? n.substring(0, 24) : n);
    setState(() => _naming = false);
  }

  Widget _statusChip(L10n t, bool running) => _chip(Row(mainAxisSize: MainAxisSize.min, children: [
        Looping(builder: (c, tm) => Opacity(opacity: running ? Kf.pulse(tm) : 1, child: Container(width: 9, height: 9, decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(center: const Alignment(-.3, -.4), radius: .9, stops: const [0, .6, 1],
                colors: running ? const [K.jade1, K.jadeBar2, K.jade3] : const [K.tanDim2, Color(0xFF8A6A50), Color(0xFF4A2A16)]),
            boxShadow: running ? const [BoxShadow(color: K.jade2, blurRadius: 6)] : null)))),
        const SizedBox(width: 6),
        St.thin(running ? t.lfRunningLoop('${g.state.routineLoops + 1}') : g.state.routine == null ? t.lfNotSaved : t.lfPaused,
            size: 11.5, color: K.goldEdge),
      ]), padding: const EdgeInsets.fromLTRB(9, 6, 9, 1));

  /// `.chip` with custom padding.
  Widget _chip(Widget child, {EdgeInsets padding = const EdgeInsets.fromLTRB(6, 1.5, 6, 1.5)}) => Container(
        padding: padding,
        decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
            boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
        child: child,
      );

  Widget _preset(L10n t, String id, RoutineDef def) {
    final p = routinePreset(id);
    final on = def.name == p.name;
    final name = switch (id) { 'grind' => t.lfPresetGrind, 'body' => t.lfPresetBody, _ => t.lfPresetPure };
    return Pressable(
      sink: 2,
      semantics: t.lfPresetLabel(name),
      onTap: () => g.act((sm) => sm.applyRoutinePreset(id), sfx: 'ui_tap'),
      child: Container(
        height: 34,
        padding: const EdgeInsets.only(top: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: K.rose, width: 2),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: on ? const [K.jadeBar1, K.jadeBar2, K.jade3] : const [K.rose1, K.rose], stops: on ? const [0, .55, 1] : null),
          boxShadow: [const BoxShadow(color: K.shadow50, offset: Offset(0, 2)), if (on) const BoxShadow(color: Color(0xB33FC79A), blurRadius: 10)],
        ),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
            border: Border.all(color: on ? const Color(0xE6FFF6C8) : const Color(0x8CE8B657), width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (on) ...[const Glyph(CraftGlyphs.tick, size: 12, color: K.rose3), const SizedBox(width: 4)],
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(name, size: 11.5, color: on ? K.white : K.muted))),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ steps
  static const _disc = {
    Activity.battle: [Color(0xFF8A3A22), Color(0xFF4A1A0C), K.rose3],
    Activity.train: [K.vio3, Color(0xFF2E2460), K.rose3],
    Activity.meditate: [Color(0xFF2FA07A), K.jade3, K.rose3],
  };

  String _actName(L10n t, Activity a) => switch (a) { Activity.battle => t.lfActBattle, Activity.train => t.lfActTrain, _ => t.lfActMeditate };

  Widget _stepCard(L10n t, RoutineDef def, int i) {
    final st = def.steps[i];
    final act = Activity.values[st.act];
    final art = switch (act) { Activity.battle => 'hub/act_battle', Activity.train => 'hub/act_train', _ => 'hub/act_cultivate' };
    final color = switch (act) { Activity.battle => K.hpText, Activity.train => K.vioText, _ => K.tileCultivate };
    return KitCard(child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: -2, top: 2, child: Pressable(
        sink: 0,
        semantics: t.lfStepActLabel('${i + 1}', _actName(t, act)),
        onTap: () {
          final next = Activity.values[(st.act + 1) % Activity.values.length];
          st.act = next.index;
          st.where = null;
          st.until = next == Activity.battle ? 'hpBelow' : next == Activity.train ? 'hpFull' : 'minutes';
          st.v = next == Activity.battle ? g.state.retreatPct : next == Activity.meditate ? 60 : 0;
          _save(def);
        },
        child: Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: K.rose, width: 2.5),
            gradient: RadialGradient(center: const Alignment(-.24, -.44), radius: .95, colors: _disc[act]!, stops: const [0, .6, 1]),
            boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))],
          ),
          foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xCCFFE7A0), width: 2)),
          child: KitImage(Art.ui(art), width: 50, height: 50, dropShadow: const Offset(0, 2)),
        ),
      )),
      Positioned(left: -14, top: -8, child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.rose, width: 2),
            gradient: const RadialGradient(center: Alignment(-.3, -.44), radius: .9, colors: [K.gold1, K.gold2, K.gold3], stops: [0, .55, 1])),
        child: Text('${i + 1}', style: baloo(13, color: K.rose, height: 1)),
      )),
      Positioned(left: 70, top: -1.7, child: St(_actName(t, act), size: 15, color: color)),
      Positioned(left: 70, top: 17, child: _locationPill(t, def, st, act)),
      // ends 8 px before the card's inner edge; the hint shrinks rather than run off it ("= ngưỡng rút lui")
      Positioned(left: 70, right: 8, top: 43, child: Row(children: [
        Text((st.until == 'minutes' ? t.lfFor : t.lfUntil).toUpperCase(), style: lbl(color: K.dim)),
        const SizedBox(width: 6),
        _untilPill(t, def, st, act),
        const SizedBox(width: 6),
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text(_untilHint(t, st, act), style: nunito(10.5, color: K.dim, height: 1.2)))),
      ])),
      Positioned(right: -1, top: 15, child: Pressable(
        sink: 2,
        semantics: t.lfReorderLabel('${i + 1}'),
        onTap: () {
          if (def.steps.length < 2) return;
          final s0 = def.steps.removeAt(i);
          def.steps.insert(i == 0 ? def.steps.length : i - 1, s0);
          _save(def);
        },
        child: GestureDetector(
          onLongPress: () {
            if (def.steps.length <= 1) return lifeToast(g, t.lfOneStepMin);
            def.steps.removeAt(i);
            _save(def, sfx: 'ui_close');
          },
          child: const Medallion(size: 36, child: Glyph(CraftGlyphs.bars, size: 16)),
        ),
      )),
    ]));
  }

  Widget _addStep(L10n t, RoutineDef def) => Pressable(
        sink: 0,
        semantics: t.lfAddStep,
        onTap: () {
          def.steps.add(RoutineStep(Activity.meditate.index, 'minutes', v: 60));
          _save(def, sfx: 'ui_confirm');
        },
        child: Opacity(opacity: .85, child: KitCard(child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Medallion(size: 36, child: Glyph(CraftGlyphs.plus, size: 16)),
          const SizedBox(width: 10),
          St(t.lfAddStep, size: 14, color: K.goldEdge),
        ])))),
      );

  Widget _pill(List<Widget> children, VoidCallback onTap, String semantics) => Pressable(
        sink: 0,
        semantics: semantics,
        onTap: onTap,
        child: Container(
          height: 24,
          padding: const EdgeInsets.fromLTRB(6, 0, 8, 0),
          decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.goldRim, width: 1.5),
              boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 5), c],
            const SizedBox(width: 2),
            const Glyph(CraftGlyphs.caret, size: 9),
          ]),
        ),
      );

  /// Battle: the open zones of unlocked maps; Meditate / Train: the usable grounds of that kind.
  List<String> _places(Activity act) {
    if (act == Activity.battle) {
      return [
        for (var m = 0; m < maps.length; m++)
          if (sim.mapUnlocked(m)) for (var z = 0; z < 3; z++) if (sim.zoneOpen(m, z)) '$m:$z',
      ];
    }
    final kind = act == Activity.meditate ? 'meditate' : 'train';
    return [for (final gr in grounds) if (gr.kind == kind && sim.groundUsable(gr.id)) gr.id];
  }

  Widget _locationPill(L10n t, RoutineDef def, RoutineStep st, Activity act) {
    final place = sim.routineStepPlace(st);
    void cycle() {
      final opts = _places(act);
      if (opts.isEmpty) return;
      final cur = st.where ?? (act == Activity.battle ? null : sim.bestGround(act == Activity.meditate ? 'meditate' : 'train').id);
      st.where = opts[(opts.indexOf(cur ?? '') + 1) % opts.length];
      _save(def);
    }

    if (act == Activity.battle) {
      final m = st.where == null ? g.state.mapIdx : int.tryParse(st.where!.split(':').first) ?? g.state.mapIdx;
      final el = maps[m.clamp(0, maps.length - 1)].element;
      return _pill([
        KitImage(Art.ui(el == Elem.none ? 'kit/map/node_boss' : 'kit/rarity/el_${el.name}'), width: 14, height: 14),
        Text(place, style: baloo(11.5, color: K.cream, height: 1)),
      ], cycle, t.lfLocationLabel(place));
    }
    final kind = act == Activity.meditate ? 'meditate' : 'train';
    final id = st.where != null && grounds.any((x) => x.id == st.where && x.kind == kind) ? st.where! : sim.bestGround(kind).id;
    final gr = groundById(id);
    final best = sim.bestGround(kind).id == id;
    final icon = act == Activity.train ? 'kit/map/node_ground_train'
        : gr.element == Elem.none ? 'kit/map/node_ground_meditate' : 'kit/rarity/el_${gr.element.name}';
    return _pill([
      KitImage(Art.ui(icon), width: 14, height: 14),
      Text.rich(TextSpan(children: [
        TextSpan(text: '$place '),
        TextSpan(text: fmtMult(sim.groundEffMult(gr)), style: const TextStyle(color: K.goldEdge)),
      ]), style: baloo(11.5, color: K.cream, height: 1)),
      if (best) KitImage(Art.ui('kit/map/star_full'), width: 13, height: 13),
    ], cycle, t.lfLocationLabel(place));
  }

  String _untilText(L10n t, RoutineStep st) => switch (st.until) {
        'hpBelow' => t.lfHpBelow('${(st.v * 100).round()}'),
        'hpFull' => t.lfHpFull,
        'qiFull' => t.lfQiFull,
        _ => st.v >= 60 && st.v % 60 == 0 ? (st.v == 60 ? t.lfOneHour : t.lfHours('${(st.v / 60).round()}')) : t.lfMinutes('${st.v.round()}'),
      };

  String _untilHint(L10n t, RoutineStep st, Activity act) => switch (st.until) {
        'hpBelow' => t.lfRetreatPoint,
        'hpFull' => t.lfResumePoint,
        'minutes' when act == Activity.meditate => t.lfOrQiMax,
        _ => '',
      };

  /// Options per activity (no "until affordable"): Battle HP below the retreat point or for a time;
  /// Train HP full or for a time; Meditate for a time or Qi full.
  List<(String, double)> _untils(Activity act) => switch (act) {
        Activity.battle => [('hpBelow', g.state.retreatPct), ('minutes', 30), ('minutes', 60)],
        Activity.train => [('hpFull', 0), ('minutes', 30), ('minutes', 60), ('minutes', 120)],
        _ => [('minutes', 60), ('minutes', 120), ('minutes', 30), ('qiFull', 0)],
      };

  Widget _untilPill(L10n t, RoutineDef def, RoutineStep st, Activity act) {
    final text = _untilText(t, st);
    final timed = st.until == 'minutes';
    return _pill([
      timed ? Glyph(CraftGlyphs.timer, size: 14, color: K.goldEdge)
          : KitImage(Art.ui(st.until == 'qiFull' ? 'kit/rarity/stat_qi' : 'kit/rarity/stat_hp'), width: 14, height: 14),
      Text(text, style: baloo(11.5, color: K.cream, height: 1)),
    ], () {
      final opts = _untils(act);
      final i = opts.indexWhere((o) => o.$1 == st.until && (o.$1 != 'minutes' || o.$2 == st.v));
      final n = opts[(i + 1) % opts.length];
      st.until = n.$1;
      st.v = n.$2;
      _save(def);
    }, t.lfUntilLabel(text));
  }

  String _upkeep(L10n t, RoutineDef def) {
    var perHour = 0.0;
    for (final st in def.steps) {
      final a = Activity.values[st.act];
      if (a == Activity.battle) continue;
      final kind = a == Activity.meditate ? 'meditate' : 'train';
      final id = st.where != null && grounds.any((x) => x.id == st.where && x.kind == kind) ? st.where! : sim.bestGround(kind).id;
      perHour = perHour > groundById(id).upkeep ? perHour : groundById(id).upkeep;
    }
    return perHour <= 0 ? t.lfFree : t.lfStonesPerHour(fmtNum(perHour));
  }

  /// "Fight in <b>Thunder Peak Z2</b> until HP < 30%, then train at <b>Ember Hot Springs</b> ... <b>Repeat.</b>"
  String _reads(L10n t, RoutineDef def) {
    final parts = <String>[];
    for (final st in def.steps) {
      final act = Activity.values[st.act];
      var place = sim.routineStepPlace(st);
      if (act == Activity.battle) place = place.replaceAllMapped(RegExp(r' · Zone (\d)'), (m) => ' Z${m[1]}');
      final until = switch (st.until) {
        'hpBelow' => t.lfReadsHpBelow('${(st.v * 100).round()}'),
        'hpFull' => t.lfReadsHpFull,
        'qiFull' => t.lfReadsQiFull,
        _ => t.lfReadsFor(st.v >= 60 && st.v % 60 == 0 ? t.lfHours('${(st.v / 60).round()}') : t.lfMinutes('${st.v.round()}')),
      };
      parts.add(switch (act) {
        Activity.battle => t.lfReadsFight(place, until),
        Activity.train => t.lfReadsTrain(place, until),
        _ => t.lfReadsMeditate(place, until),
      });
    }
    final s = parts.join(t.lfReadsThen);
    final cap = s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
    return '$cap.${def.loop ? ' <b>${t.lfReadsRepeat}</b>' : ''}';
  }

  Widget _note(String text) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 1), child: Glyph(CraftGlyphs.shield, size: 14, color: K.jade2)),
        const SizedBox(width: 7),
        Expanded(child: Text(text, style: nunito(11, color: K.muted, height: 1.25))),
      ]);
}

class _Dashes extends CustomPainter {
  final Color color;
  _Dashes(this.color);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = color..strokeWidth = 3;
    for (var y = 0.0; y < s.height; y += 18) {
      c.drawLine(Offset(1.5, y), Offset(1.5, (y + 9).clamp(0, s.height)), p);
    }
  }

  @override
  bool shouldRepaint(_Dashes o) => o.color != color;
}

class _PausePainter extends CustomPainter {
  final Color color;
  _PausePainter(this.color);
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 24);
    for (final x in [5.0, 14.0]) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, 4, 5, 16), const Radius.circular(1.5));
      c.drawRRect(r, Paint()..color = color);
      c.drawRRect(r, Paint()..color = K.rose..style = PaintingStyle.stroke..strokeWidth = 1.5);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_PausePainter o) => o.color != color;
}
