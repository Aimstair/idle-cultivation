// F56 Ranks: a port of design/screens/F56_Leaderboards.dc.html (390 x 844). The Starlight Observatory
// dimmed with twinkling stars; the 天榜 header with the scope chip; tabs Realm · Power · Trial Tower;
// the season strip with its rewards; the top-3 podium (portraits in silver / gold / bronze rings, the
// crown); rows #4 onward (rank, portrait, name, title, realm chip, score; the rest of the top 50 scrolls
// under #4-8); your row pinned at the bottom with today's change; the footer note.
// The boards come from the server (services/leaderboard.dart; 13-Sect-Events §3): Realm all-time, Power
// by 6-week season, Trial Tower by week. Asked for when the screen opens (after sending the pending cloud
// save) and at most every 5 min per board while it stays open; the last answers show when offline. Without
// a server (web, builds without env keys) only your own score shows. Tapping your row opens the name
// sheet: the name the boards show is the hero's name, checked against the server's word list.

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart' show InputBorder, InputDecoration, Material, MaterialType, TextCapitalization, TextField;
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/rules/leaderboard_rules.dart' show lbNameMax;
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/account.dart';
import '../../services/leaderboard.dart';
import '../kit/kit.dart';
import '../kit/modal_parts.dart' show RichLine;
import '../vm/cosmetics_vm.dart' show fmtLeft;
import '../vm/modal_vm.dart' show fmtInt, realmAt;
import 'f54_quests.dart';
import 'f63_create.dart' show brushOf;
import 'play_common.dart';

/// ▲ (the fonts have no glyph for it).
const _gUp = GlyphDef(fills: ['M12 4l9 16H3z'], width: 0);
const _gGlobe = GlyphDef(strokes: ['M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18z', 'M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18'], width: 2.4);

/// Alpha boxes of the hero masters (the M1 sprites are trimmed to alpha; the board crops the untrimmed cutout).
const _trim = <String, Rect>{
  'hero_m_battle': Rect.fromLTRB(0, .0241, 1, .9896),
  'hero_f_golden_core': Rect.fromLTRB(0, .0072, .9961, .9948),
  'hero_f_stand': Rect.fromLTRB(.0068, .0124, .9473, .9935),
  'hero_m_golden_core': Rect.fromLTRB(.0244, .002, .9795, .9967),
  'hero_f_battle': Rect.fromLTRB(.0068, .0365, 1, .9993),
  'hero_m_stand': Rect.fromLTRB(.1152, .0085, .8252, .9961),
};

/// `.pf` round portrait: the hero art cropped to the face (board crops, scaled to [size]).
Widget rankPortrait(String sprite, double size, {Color border = K.goldRim, double borderW = 0}) {
  final big = size >= 50;
  final w = size * (big ? 2.6 : 2.75), h = w * 1.5;
  final l = size * (big ? -.79 : -.87), tp = size * (big ? -.225 : -.27);
  final f = _trim[sprite] ?? const Rect.fromLTRB(0, 0, 1, 1);
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(center: Alignment(0, -.4), radius: .8, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)]),
      border: borderW > 0 ? Border.all(color: border, width: borderW) : null,
      boxShadow: borderW > 0 ? const [BoxShadow(color: K.rose, spreadRadius: 1.5)] : null,
    ),
    child: ClipOval(child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: l + f.left * w - borderW, top: tp + f.top * h - borderW, width: (f.right - f.left) * w, height: (f.bottom - f.top) * h,
          child: KitImage(Art.char(sprite), fit: BoxFit.fill)),
    ])),
  );
}

class F56Leaderboards extends StatefulWidget {
  final GameController g;
  /// The tab to open on: 'realm', 'power' (default) or 'tower' (the Trial Tower's leaderboard card).
  final String? tab;
  /// Open with the name sheet up (board fixture F56N).
  final bool naming;
  const F56Leaderboards(this.g, {super.key, this.tab, this.naming = false});
  @override
  State<F56Leaderboards> createState() => _F56State();
}

class _F56State extends State<F56Leaderboards> {
  late String board = const ['realm', 'power', 'tower'].contains(widget.tab) ? widget.tab! : 'power';
  GameController get g => widget.g;
  Sim get sim => g.sim;
  Leaderboards get lb => Leaderboards.i;
  Timer? _poll;
  late bool _naming = widget.naming;
  late final _name = TextEditingController(text: widget.g.state.name);
  String? _nameErr;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _open();
    // refresh() only fetches when due (5 min per board): this keeps an open screen fresh
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => lb.refresh(board));
  }

  Future<void> _open() async {
    await lb.load();
    if (!g.demoMode) await Account.i.flush(); // your newest score first
    if (mounted) unawaited(lb.refresh(board));
  }

  @override
  void dispose() {
    _poll?.cancel();
    _name.dispose();
    super.dispose();
  }

  String _score(L10n t, String b, double score) => switch (b) {
        'realm' => '${realmAt(score.round() ~/ 9).id} ${score.round() % 9 + 1}',
        'power' => fmtNum(score),
        _ => t.rkFloor('${score.round()}'),
      };

  String _realmChip(int realm, int level) => '${realmAt(realm).id} $level';

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(listenable: Listenable.merge([g, lb]), builder: (context, _) {
      final v = lb.view(board);
      final data = v.data;
      final rows = data?.rows ?? const <LbRow>[];
      final me = data?.me;
      final gain = lb.gainToday(board);
      final top3 = rows.take(3).toList();
      final rest = rows.skip(3).toList();
      final now = lb.clock();
      final (localPeriod, localEnds) = lbPeriodAt(board, now);
      final period = data?.period ?? localPeriod;
      final ends = data?.endsMs ?? localEnds;
      final left = ends == null ? '' : fmtLeft(t, math.max(0, ends - now));
      final (line1, line2) = switch (board) {
        'power' => (t.rkSeason('${math.max(1, period + 1)}'), t.rkEndsIn(left)),
        'tower' => (t.rkThisWeek, t.rkResetsIn(left)),
        _ => (t.rkAllTime, t.rkAllTimeSub),
      };
      // the power board's Jade rewards show the Jade icon + ×N, not the word (user rule 2026-11-29)
      final rewards = switch (board) {
        'power' => t.rkRewards('', ''),
        'tower' => t.rkRewardsTower,
        _ => t.rkRewardsRealm,
      };
      // your row: the server's rank and score, else your own score (offline, not on the board yet)
      final myScore = me?.score ?? sim.rankScore(board);
      final myRank = me?.rank;
      final pending = me?.pending ?? lb.status == 'pending';
      final nameOk = me?.nameOk ?? lb.nameOk;
      final String? note = rows.isNotEmpty
          ? null
          : data != null
              ? (board == 'tower' ? 'emptyTower' : 'empty')
              : v.loading || (!v.off && !v.failed)
                  ? 'loading'
                  : 'offline';
      return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
        ...questBackdrop(bg: 'grounds/ground16_starlight_observatory', dim: .55, bottom: 140, bottomAlpha: .88, petals: false),
        Positioned.fill(child: IgnorePointer(child: Looping(builder: (c, tm) => Stack(children: [
              for (final (x, y, d) in const [(40.0, 150.0, 0.0), (120.0, 135.0, .6), (300.0, 150.0, 1.1), (350.0, 170.0, .3), (200.0, 142.0, 1.5)])
                Builder(builder: (_) {
                  final k = Kf.twinkle(tm, 1.9, d);
                  return Positioned(left: x, top: y, child: Opacity(opacity: k.opacity, child: Transform.scale(scale: k.scale,
                      child: Container(width: 3, height: 3, decoration: const BoxDecoration(shape: BoxShape.circle, color: K.white,
                          boxShadow: [BoxShadow(color: Color(0xCCFFFFFF), blurRadius: 4, spreadRadius: 1)])))));
                }),
            ])))),
        // header
        Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => questBack(context, g), semantics: t.lfBack)),
        const Positioned(left: 60, top: 11, child: Seal('天榜', size: 42, fontSize: 16.5)),
        Positioned(left: 112, top: 22, child: St(t.rkTitle, size: 21)),
        Positioned(right: 12, top: 20, child: headerChip(const Glyph(_gGlobe, size: 13, color: K.goldEdge), t.rkGlobal)),
        // tabs
        Positioned(left: 8, top: 78, width: 374, child: Row(children: [
          for (final (i, (k, label)) in [('realm', t.rkTabRealm), ('power', t.rkTabPower), ('tower', t.rkTabTower)].indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: Pressable(sink: 0, semantics: label, onTap: () {
              g.audio.sfx('ui_tap');
              setState(() => board = k);
              lb.refresh(k);
            }, child: Opacity(opacity: k == board ? 1 : .8, child: FrameBox(k == board ? Frame.tabOn : Frame.tab, height: 40,
                padding: const EdgeInsets.only(bottom: 9), child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(label, size: 13))))))),
          ],
        ])),
        // season strip: the period, when it ends, its rewards
        Positioned(left: 12, top: 126, width: 366, height: 54, child: FrameBox(Frame.card, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, width: 300, child: Row(children: [
            St(line1, size: 13),
            const SizedBox(width: 4),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: St(v.failed && data != null ? '$line2 ${t.rkOfflineTag}' : line2, size: 13, color: K.goldEdge))),
          ])),
          Positioned(left: 0, top: 19, width: 300, child: board == 'power'
              ? _jadeRewards(rewards)
              : RichLine(rewards, maxLines: 1, colors: const {'j': K.jade1}, style: nunito(10.5, color: K.muted, height: 1.2))),
          Positioned(right: -4, top: -9, child: KitImage(Art.ui('kit/rewards/chest_gold'), width: 44, height: 44, dropShadow: const Offset(0, 2),
              dropColor: K.shadow50)),
        ]))),
        if (note != null)
          Positioned(left: 12, top: 196, width: 366, child: switch (note) {
            'loading' => _note(t.rkLoading, t.rkLoadingSub),
            'empty' => _note(t.rkEmpty, t.rkEmptySub),
            'emptyTower' => _note(t.rkEmpty, t.rkEmptyTowerSub),
            _ => lockedCard(t.rkOffline, t.rkOfflineSub),
          })
        else ...[
          // podium
          Positioned(left: 0, top: 188, width: 390, height: 232, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 125, top: -10, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm, 3),
                child: const RadialGlow(width: 140, height: 140, colors: [Color(0xB3FFE08A), Color(0x00FFE08A)]))))),
            _block(58, 190, 40, 's', '2'), // 4 px lower than the board: the names above keep clear of the steps
            _block(147, 176, 54, 'g', '1'),
            _block(236, 202, 28, 'b', '3'),
            if (top3.length > 1) _pod(t, top3[1], 60, 50, 92, 58, 'ach_silver', 96, -2, -19),
            if (top3.isNotEmpty) _pod(t, top3[0], 147, 18, 96, 70, 'ach_gold', 116, -10, -23, first: true),
            if (top3.length > 2) _pod(t, top3[2], 238, 62, 92, 58, 'ach_bronze', 96, -2, -19),
          ])),
          // ranks 4-8; the rest of the top 50 scrolls under them
          Positioned(left: 12, top: 428, width: 366, height: 296, child: ClipRect(child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: rest.length,
            itemExtent: 60,
            itemBuilder: (c, i) => Padding(padding: const EdgeInsets.only(bottom: 4), child: _row(t, rest[i])),
          ))),
        ],
        // you, pinned (tap: the name the boards show)
        Positioned(left: 12, top: 730, width: 366, height: 62, child: Pressable(
          sink: 2,
          semantics: t.rkYouLabel(myRank == null ? '—' : '#$myRank', _score(t, board, myScore)),
          onTap: _openName,
          child: FrameBox(Frame.cardSel, child: Row(children: [
            SizedBox(width: 48, child: FittedBox(fit: BoxFit.scaleDown, child: St(myRank == null ? '—' : '#${fmtInt(myRank.toDouble())}',
                size: 13, color: K.jade1, align: TextAlign.center))),
            const SizedBox(width: 6),
            rankPortrait(g.state.female ? 'hero_f_stand' : 'hero_m_stand', 38, border: K.jadeBar1, borderW: 2),
            const SizedBox(width: 8),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (_hanzi.isNotEmpty) ...[BrushText(_hanzi, size: 14, shadows: const [Shadow(offset: Offset(0, 2), color: K.rose)]), const SizedBox(width: 5)],
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(g.state.name, size: 12.5))),
                const SizedBox(width: 5),
                St.thin(t.rkYou, size: 10, color: K.jade1),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                if (!nameOk || pending)
                  Flexible(child: Text(!nameOk ? t.rkNameHidden : t.rkPending, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: nunito(10, color: K.goldEdge, height: 1.2)))
                else ...[
                  Flexible(child: Text(_title.isEmpty ? t.rkNoTitle : _title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: nunito(10, color: K.muted, height: 1.2))),
                  if (gain > 0) ...[
                    Text(' · ', style: nunito(10, color: K.muted, height: 1.2)),
                    const Glyph(_gUp, size: 8, color: K.muted),
                    Text(t.rkToday('$gain').replaceFirst('▲', ''), style: nunito(10, color: K.muted, height: 1.2)),
                  ],
                ],
              ]),
            ])),
            KitChip(_realmChip(g.state.realm, g.state.level), size: 10.5, color: K.hpText, thin: true),
            const SizedBox(width: 8),
            SizedBox(width: 60, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
                child: St(_score(t, board, myScore), size: 14, color: K.jade1, align: TextAlign.right))),
          ])),
        )),
        // footer
        Positioned(left: 18, top: 802, width: 354, child: Row(children: [
          KitImage(Art.ui('kit/controls/btn_info'), width: 24, height: 24),
          const SizedBox(width: 8),
          Expanded(child: Text(t.rkFooter, style: nunito(10.5, color: K.muted, height: 1.25))),
        ])),
        toastLane(g, top: 150),
        if (_naming) ..._nameSheet(t),
      ]));
    });
  }

  String get _hanzi => g.state.nameHanzi.isNotEmpty ? g.state.nameHanzi : (brushOf(g.state.name)?.$1 ?? '');
  String get _title => sim.equippedTitleLabel ?? '';

  /// A note in place of the podium (the first load, an empty board).
  Widget _note(String title, String sub) => FrameBox(Frame.card, height: 80, child: Row(children: [
        KitImage(Art.ui('kit/rewards/chest_gold'), width: 34, height: 34),
        const SizedBox(width: 10),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          St(title, size: 14),
          const SizedBox(height: 4),
          Text(sub, style: nunito(10.5, color: K.muted, height: 1.2)),
        ])),
      ]));

  // ---------------------------------------------------------------- the name sheet
  void _openName() {
    g.audio.sfx('ui_tap');
    setState(() {
      _name.text = g.state.name;
      _nameErr = null;
      _naming = true;
    });
  }

  List<Widget> _nameSheet(L10n t) => [
        Positioned.fill(child: GestureDetector(onTap: _closeName, behavior: HitTestBehavior.opaque,
            child: const ColoredBox(color: Color(0xB3100A12)))),
        Positioned(left: 20, top: 214, width: 350, child: FrameBox(Frame.win, child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Seal('名', size: 34, fontSize: 15),
            const SizedBox(width: 10),
            Expanded(child: St(t.rkNameTitle, size: 18)),
          ]),
          const SizedBox(height: 8),
          Text(t.rkNameSub, style: nunito(11, color: K.muted, height: 1.25)),
          const SizedBox(height: 8),
          _renameCost(t),
          const SizedBox(height: 10),
          FrameBox(Frame.field, height: 46, padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Material(type: MaterialType.transparency, child: Semantics(label: t.rkNameField, child: TextField(
                controller: _name,
                maxLength: lbNameMax,
                maxLines: 1,
                autofocus: !g.demoMode,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z' \-]"))],
                onSubmitted: (_) => _saveName(),
                cursorColor: K.ink,
                cursorWidth: 2,
                style: baloo(16, color: K.ink, height: 1.2),
                decoration: const InputDecoration(isDense: true, counterText: '', border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 7, bottom: 3)),
              )))),
          SizedBox(height: 24, child: Align(alignment: Alignment.centerLeft, child: _nameErr == null ? null
              : Text(_nameErr!, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(11, color: K.hpText, height: 1.2)))),
          Row(children: [
            Expanded(child: BtnBox(tone: BtnTone.dark, height: 50, onTap: _busy ? null : _closeName, semantics: t.rkNameCancel,
                child: St(t.rkNameCancel, size: 16))),
            const SizedBox(width: 10),
            Expanded(child: sim.canRename
                ? BtnBox(tone: BtnTone.primary, height: 50, onTap: _busy ? null : _saveName, semantics: t.rkNameSave,
                    child: St(t.rkNameSave, size: 16))
                // no free rename and no Name Talisman: buy one here (Jade shop price), then Save
                : BtnBox(tone: BtnTone.gold, height: 50, onTap: _busy ? null : _buyTalisman, semantics: t.rnBuyLabel('$nameTalismanJade'),
                    child: FitRow(children: [
                      St(t.rnBuy, size: 15),
                      const SizedBox(width: 6),
                      KitImage(Art.ui('hub/cur_jade'), width: 20, height: 20, dropShadow: const Offset(0, 2), dropColor: K.shadow50),
                      const SizedBox(width: 3),
                      St('$nameTalismanJade', size: 15),
                    ]))),
          ]),
        ]))),
      ];

  /// The rename rule, as one line (05-Monetization "Name Talisman"): the first rename after creation is free,
  /// each later one uses a Name Talisman.
  Widget _renameCost(L10n t) {
    final cost = sim.renameCost;
    final text = switch (cost) {
      RenameCost.free => t.rnFree,
      RenameCost.talisman => t.rnUses('${g.state.nameTalismans}'),
      RenameCost.buy => t.rnNeed,
    };
    final color = cost == RenameCost.buy ? K.hpText : K.jade1;
    return Container(
      height: 30,
      padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
      decoration: BoxDecoration(color: const Color(0x661A0804), borderRadius: BorderRadius.circular(9),
          border: Border.all(color: cost == RenameCost.buy ? K.hp3 : const Color(0xFF8A5A1E), width: 1.5)),
      child: Row(children: [
        KitImage(Art.ui('screens/name_talisman'), width: 26, height: 26),
        const SizedBox(width: 6),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: nunito(11.5, color: color, weight: FontWeight.w800, height: 1.2))),
      ]),
    );
  }

  Future<void> _buyTalisman() async {
    if (_busy) return;
    final t = L10n.of(context);
    if (g.state.jade < nameTalismanJade) {
      g.audio.sfx('ui_error');
      setState(() => _nameErr = t.shShortJade);
      return;
    }
    var ok = false;
    g.act((s) => ok = s.jadeShopBuy('name_talisman'), sfx: 'ui_claim');
    g.saveSoon();
    setState(() => _nameErr = ok ? null : t.shCantBuy);
  }

  void _closeName() {
    if (_busy) return;
    g.audio.sfx('ui_tap');
    setState(() => _naming = false);
  }

  Future<void> _saveName() async {
    if (_busy) return;
    final t = L10n.of(context);
    final n = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final same = n == g.state.name;
    // a new name needs the free rename or a Name Talisman (sim/naming.dart); sending the same name again is free
    if (!same && !sim.canRename) {
      g.audio.sfx('ui_error');
      setState(() => _nameErr = t.rnNeed);
      return;
    }
    setState(() => _busy = true);
    final why = same && lb.nameOk ? null : await lb.setName(n);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _nameErr = switch (why) {
        null => null,
        'empty' || 'length' => t.rkNameErrLength,
        'chars' => t.rkNameErrChars,
        'offline' => t.rkNameErrOffline,
        _ => t.rkNameErrBlocked,
      };
      if (why == null) _naming = false;
    });
    if (why != null || same) return;
    // the server took the name: only now is the free rename or a Name Talisman used
    final brush = brushOf(n);
    g.act((s) => s.applyRename(n, hanzi: brush?.$1 ?? ''), sfx: 'ui_claim');
    g.saveSoon();
  }

  Widget _block(double left, double top, double h, String kind, String n) {
    final colors = switch (kind) {
      'g' => const [K.gold2, Color(0xFFB8812A), K.rose1],
      's' => const [Color(0xFFE4DEEC), Color(0xFF8E8AA6), K.rose2],
      _ => const [Color(0xFFE8A060), Color(0xFFA0582A), K.rose2],
    };
    return Positioned(left: left, top: top, width: 96, height: h, child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: const [0, .4, 1]),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
        border: Border.all(color: K.rose, width: 2.5),
        boxShadow: const [BoxShadow(color: K.shadow50, offset: Offset(0, 4))],
      ),
      child: Stack(children: [
        Positioned.fill(child: Container(decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(1)),
            border: Border.all(color: const Color(0x8CFFE7A0), width: 2)))),
        Positioned(left: 0, right: 0, top: 6, child: St(n, size: 21, align: TextAlign.center)),
      ]),
    ));
  }

  Widget _pod(L10n t, LbRow r, double left, double top, double w, double pf, String ring, double ringSize, double rl, double rt,
      {bool first = false}) {
    final chip = _realmChip(r.realm, r.level);
    final sub = r.title.isEmpty ? chip : '${titleText(r.title).toUpperCase()} · $chip';
    return Positioned(left: left, top: top, width: w, child: Semantics(
      label: t.rkRowLabel('${r.rank}', r.name, _score(t, board, r.score)),
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        Column(mainAxisSize: MainAxisSize.min, children: [
          rankPortrait(r.sprite, pf),
          SizedBox(height: first ? 26 : 22),
          SizedBox(width: w + 20, child: FittedBox(fit: BoxFit.scaleDown, child: St(r.name, size: first ? 14 : 12.5,
              color: r.you ? K.jade1 : K.white))),
          const SizedBox(height: 2),
          SizedBox(width: w + 10, child: FittedBox(fit: BoxFit.scaleDown, child: St.thin(sub, size: 9.5, color: K.muted, spacing: .6))),
          const SizedBox(height: 2),
          St(_score(t, board, r.score), size: first ? 16 : 14, color: K.goldEdge),
        ]),
        Positioned(left: rl, top: rt, child: IgnorePointer(child: KitImage(Art.ui('kit/rewards/$ring'),
            width: ringSize, height: ringSize))),
        if (first)
          Positioned(top: -34, child: CustomPaint(size: const Size(34, 26), painter: _Crown())),
      ]),
    ));
  }

  Widget _row(L10n t, LbRow r) => Semantics(
        label: t.rkRowLabel('${r.rank}', r.name, _score(t, board, r.score)),
        child: FrameBox(r.you ? Frame.cardSel : Frame.card, child: Row(children: [
          SizedBox(width: 32, child: FittedBox(fit: BoxFit.scaleDown,
              child: St('${r.rank}', size: 15, color: K.goldEdge, align: TextAlign.center))),
          const SizedBox(width: 8),
          rankPortrait(r.sprite, 32, borderW: 2),
          const SizedBox(width: 8),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                child: St(r.name, size: 12.5, color: r.you ? K.jade1 : K.white)),
            const SizedBox(height: 1),
            Text(r.title.isEmpty ? t.rkNoTitle : r.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: nunito(10, color: K.dim, height: 1.2)),
          ])),
          KitChip(_realmChip(r.realm, r.level), size: 10.5, color: K.hpText, thin: true),
          const SizedBox(width: 8),
          SizedBox(width: 60, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
              child: St(_score(t, board, r.score), size: 14, align: TextAlign.right))),
        ])),
      );
}

/// The winner's crown (board SVG 34 x 26).
class _Crown extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final body = Path()
      ..moveTo(3, 22)
      ..lineTo(1, 6)
      ..lineTo(10, 13)
      ..lineTo(17, 2)
      ..lineTo(24, 13)
      ..lineTo(33, 6)
      ..lineTo(31, 22)
      ..close();
    c.drawPath(body.shift(const Offset(0, 2)), Paint()..color = K.shadow50);
    c.drawPath(body, Paint()..color = K.gold2);
    c.drawPath(body, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round);
    c.drawLine(const Offset(3, 22), const Offset(31, 22), Paint()
      ..color = const Color(0xFF9A5E14)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round);
    c.drawCircle(const Offset(17, 15), 2.6, Paint()..color = const Color(0xFFE0533D));
    c.drawCircle(const Offset(17, 15), 2.6, Paint()
      ..color = K.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_Crown o) => false;
}

/// The season reward line with each Jade amount as the Jade icon + ×N (placeholders  / ).
Widget _jadeRewards(String line) {
  final style = nunito(10.5, color: K.muted, height: 1.2);
  final spans = <InlineSpan>[];
  final buf = StringBuffer();
  void flush() {
    if (buf.isNotEmpty) spans.add(TextSpan(text: buf.toString()));
    buf.clear();
  }
  for (final ch in line.runes) {
    if (ch == 1 || ch == 2) {
      flush();
      spans
        ..add(WidgetSpan(alignment: PlaceholderAlignment.middle,
            child: Padding(padding: const EdgeInsets.only(right: 2), child: KitImage(Art.ui('hub/cur_jade'), width: 13, height: 13))))
        ..add(TextSpan(text: '×${ch == 1 ? rankTop100Jade : rankTop1000Jade}', style: nunito(10.5, color: K.jade1, weight: FontWeight.w800, height: 1.2)));
    } else {
      buf.writeCharCode(ch);
    }
  }
  flush();
  return Text.rich(TextSpan(style: style, children: spans), maxLines: 1, overflow: TextOverflow.ellipsis);
}
