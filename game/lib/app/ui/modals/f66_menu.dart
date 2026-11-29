// F66 Menu: a 1:1 port of the panel of design/screens/F66_Menu.dc.html over the dimmed screen, with the
// fan that opened it lit above the dim. Profile strip (where the save lives: this device, or the linked
// Google account with its last upload, services/account.dart), the 3 × 3 illustrated entries, the player
// id with copy, the version (pubspec, version.g.dart) and the legal line. Dev builds add a Debug chip
// that opens the old debug sheet. The board's "Codes · Redeem a gift code" tile is left out (no
// gift-code spec or backend in v1.0), so the last row holds two tiles, centred; the M3 Sect is drawn
// locked.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/model.dart' show Activity;
import '../../../core/sim.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../env.dart';
import '../info_sheets.dart';
import '../sheets.dart';
import '../kit/kit.dart';
import '../kit/svg_art.dart';
import '../vm/play_vm.dart';
import 'modal_common.dart';
import 'modal_queue.dart';
import '../../version.g.dart';
import '../../services/account.dart';
import '../screens/f67_settings.dart' show cloudSaveLine;

/// The app version (Menu, Settings, Support, Credits, F00): pubspec's `version:` line (tool/gen_version.py).
export '../../version.g.dart' show appVersion, appBuild;

class F66Menu extends StatelessWidget {
  final GameController g;
  final ModalEntry e;
  const F66Menu(this.g, this.e, {super.key});

  void _close() => closeModal(g, e);

  void _go(String route) {
    g.modals.close(e);
    g.act((_) {}, sfx: 'ui_tap');
    g.router?.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final vm = PlayVm(g, t);
    final s = g.state;
    final fromRail = s.activity != Activity.train; // opened from the Hub's rail, not Train's top bar
    final pavOpen = g.sim.isUnlocked('sword_pavilion');
    final pavLeft = Duration(milliseconds: g.sim.pavilionNextRefreshMs - g.sim.clock());
    /// A sheet over the Hub (info_sheets.dart), the menu closing under it.
    void sheet(Future<void> Function(BuildContext, GameController) open) {
      g.modals.close(e);
      g.act((_) {});
      open(context, g);
    }

    final entries = <_Entry>[
      _Entry(t.muSettings, t.muSettingsSub, const [Color(0xFF6E86B8), Color(0xFF2E3E6A)], art: _cogArt, onTap: () => _go('/settings')),
      _Entry(t.muHelp, t.muHelpSub, const [Color(0xFFD8B88A), Color(0xFF6A4A26)], art: _helpArt, onTap: () => sheet(showHelp)),
      _Entry(t.muSupport, t.muSupportSub, const [K.jade2, Color(0xFF0E4A3A)], art: _supportArt, onTap: () => sheet(showSupport)),
      _Entry(t.muJournal, t.muJournalSub, const [Color(0xFFC9A96A), Color(0xFF5A3A1E)], art: _journalArt,
          badge: g.sim.memoriesNew > 0 ? '${g.sim.memoriesNew}' : null, onTap: () => _go('/memory')), // F65, badge = new fragments
      _Entry(t.muCosmetics, t.muCosmeticsSub, const [Color(0xFF9A88E0), Color(0xFF3A2A7A)], art: _robeArt, onTap: () => _go('/cosmetics')),
      _Entry(t.muPavilion, pavOpen ? t.muPavilionSub(_hm(t, pavLeft)) : t.muOpensAt(unlockById('sword_pavilion').at),
          const [Color(0xFF8A4A26), K.rose2], image: 'items/swords/jian_t1_iron', onTap: pavOpen ? () => _go('/pavilion') : () => g.audio.sfx('ui_error')),
      _Entry(t.muSect, t.muSectSub, const [Color(0xFFC8503A), Color(0xFF5A1A10)], art: _sectArt, locked: true, onTap: () => g.audio.sfx('ui_error')),
      // the running event's countdown ("Ends 3d 4h"); between events, the next one is on its way
      _Entry(t.muEvents, vm.eventChip != null ? t.evEnds(vm.eventChip!) : t.muEventsSub, const [Color(0xFFF07A4A), Color(0xFF7A1E0E)], art: _lanternArt, onTap: () => _go('/event')),
    ];

    return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _close, child: const Bleed(child: ColoredBox(color: Color(0xB3100608))))), // the whole phone (kit/bleed.dart)
      // the fan that opened this, lit above the dim
      // on the Hub the fan is the right rail's first icon (x 314, y 90); on Train it is still in the top bar
      if (fromRail) ...[
        Positioned(left: 311, top: 87, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 70, height: 70, colors: [Color(0xE6FFE08A), Color(0x00FFE08A)]))))),
        Positioned(left: 314, top: 90, child: RailIcon(icon: Art.ui('hub/menu'), label: t.menu, onTap: _close)),
      ] else ...[
        Positioned(left: 316, top: 3, child: IgnorePointer(child: Looping(builder: (c, tm) => Opacity(opacity: Kf.pulse(tm),
            child: const RadialGlow(width: 70, height: 70, colors: [Color(0xE6FFE08A), Color(0x00FFE08A)]))))),
        Positioned(left: 322, top: 9, child: MenuButton(label: t.menu, onTap: _close)),
      ],

      Positioned(left: 14, top: fromRail ? 180 : 85, width: 362, height: 556, child: Semantics(label: t.menu, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(right: 18, top: -14, child: CustomPaint(size: const Size(24, 14), painter: _Pointer())),
        Positioned.fill(child: KitWindow(width: 362, height: 556, child: const SizedBox())),
        // the close and the seal stay 12 px inside the screen (rounded display corners)
        Positioned(right: -2, top: -10, child: RoundButton(RoundKind.close, onTap: _close, semantics: t.mClose)),
        const Positioned(left: -2, top: -8, child: Seal('目录', size: 44, fontSize: 17)),
        Positioned(left: 46, top: 14, child: St(t.menu, size: 21)),
        Positioned(left: 46, top: 40, child: Text(t.muSub, style: nunito(11, color: K.tanDim2, weight: FontWeight.w800, height: 1))),

        // account strip
        Positioned(left: 24, top: 63, width: 314, height: 56, child: Container(
          padding: const EdgeInsets.fromLTRB(7, 0, 10, 0),
          decoration: BoxDecoration(color: const Color(0x8C1A0804), borderRadius: BorderRadius.circular(12), border: Border.all(color: K.roseRim, width: 1.5)),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: K.goldRim, width: 2),
                  boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1.5)]),
              child: ClipOval(child: DecoratedBox(
                decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: .9, colors: [Color(0xFF4E6AC0), Color(0xFF1A2450)])),
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  Positioned(left: -31, top: -8, width: 100, height: 150, child: KitImage(vm.portrait, width: 100, height: 150)),
                ]),
              )),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                if (vm.nameHanzi.isNotEmpty) ...[Text(vm.nameHanzi, style: brush(15)), const SizedBox(width: 6)],
                // a 16-letter name shrinks instead of running under the realm ("Kim Đan 4" in Vietnamese)
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: St(s.name, size: 12.5))),
                const SizedBox(width: 6),
                St.thin('${realmAbbr(s.realm)} ${s.level}', size: 11, color: K.goldEdge),
              ]),
              const SizedBox(height: 3),
              Text(Account.i.enabled && Account.i.googleLinked ? cloudSaveLine(t) : t.muLocalSave, maxLines: 1, style: nunito(10.5, color: K.tanDim2, weight: FontWeight.w800, height: 1.1)),
            ])),
            const SizedBox(width: 10),
            BtnBox(tone: BtnTone.dark, width: 70, height: 32, side: 12, onTap: () => _go('/settings'), semantics: t.muAccount,
                child: St.thin(t.muAccount, size: 11)),
          ]),
        )),

        // 3 × 3 entries (a short last row is centred)
        for (final (i, en) in entries.indexed)
          Positioned(left: 30 + (i % 3) * 102.0 + (i ~/ 3 == (entries.length - 1) ~/ 3 ? (3 - (entries.length - i ~/ 3 * 3)) * 51.0 : 0),
              top: 128 + (i ~/ 3) * 106.0, child: _EntryTile(en)),

        // id / version
        Positioned(left: 30, right: 30, top: 454, height: 2, child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            colors: [Color(0x00E8B657), K.goldRim, K.goldRim, Color(0x00E8B657)], stops: [0, .2, .8, 1])))),
        Positioned(left: 24, top: 470, width: 314, child: Row(children: [
          Expanded(child: Pressable(
            onTap: () {
              Clipboard.setData(ClipboardData(text: g.state.playerId));
              g.modals.addRow(LaneRow('notice', t.muIdCopied, icon: 'gift'));
              g.act((_) {}, sfx: 'ui_tap');
            },
            semantics: t.muIdLabel(g.state.playerId),
            child: _IdRow(spread: true, children: [
              Text(t.muId, style: _idStyle),
              Text(g.state.playerId, style: _idStyle.copyWith(color: K.goldEdge, letterSpacing: .5)),
              const Glyph(_copyGlyph, size: 13, color: K.muted),
            ]),
          )),
          const SizedBox(width: 8),
          _IdRow(children: [Text(t.muVersion(appVersion, '$appBuild'), style: _idStyle)]),
          if (Env.current.debugTools) ...[
            const SizedBox(width: 8),
            Pressable(
              onTap: () {
                g.modals.close(e);
                g.act((_) {}, sfx: 'ui_tap');
                showDebug(context, g);
              },
              semantics: t.muDebug,
              child: TabletBox(tone: ShapeTone.rose, height: 30, depth: 2, padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: Text(t.muDebug, style: _idStyle.copyWith(color: K.jade1))),
            ),
          ],
        ])),
        Positioned(left: 24, right: 24, top: 512, child: Pressable(
          onTap: () => sheet(showLegal),
          semantics: t.muLegal,
          child: Text(t.muFooter, textAlign: TextAlign.center, style: nunito(10.5, color: K.dim, weight: FontWeight.w800, height: 1.2)),
        )),
      ]))),
    ]));
  }

  static String _hm(L10n t, Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    return h > 0 ? t.tuHM('$h', '$m') : t.tuM('$m');
  }
}

final _idStyle = nunito(11, color: K.tanDim2, weight: FontWeight.w800, height: 1);
const _copyGlyph = GlyphDef(strokes: ['M10 8h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2z', 'M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3']);

class _IdRow extends StatelessWidget {
  final List<Widget> children;
  final bool spread;
  const _IdRow({required this.children, this.spread = false});
  @override
  // a B · hanging plaque (dark well): the id and version are info, not buttons
  Widget build(BuildContext context) => PlaqueBox(
        tone: ShapeTone.well,
        height: 30,
        width: spread ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Row(mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: spread ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center, children: children),
      );
}

class _Pointer extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(0, s.height)
      ..lineTo(s.width / 2, 0)
      ..lineTo(s.width, s.height)
      ..close();
    c.drawPath(p.shift(const Offset(0, -2)), Paint()..color = K.rose);
    c.drawPath(p, Paint()..color = K.rose2);
  }

  @override
  bool shouldRepaint(_Pointer o) => false;
}

class _Entry {
  final String label, sub;
  final List<Color> disc;
  final SvgArt? art;
  final String? image;
  final bool locked;
  final String? badge; // `.mbdg` (right 12, top 0)
  final VoidCallback onTap;
  const _Entry(this.label, this.sub, this.disc, {this.art, this.image, this.locked = false, this.badge, required this.onTap});
}

/// `.mi`: 98 x 96, the disc (56 px at 21, 6), the illustration (64 px at 17, 0), label and sub line.
class _EntryTile extends StatelessWidget {
  final _Entry e;
  const _EntryTile(this.e);
  @override
  Widget build(BuildContext context) {
    Widget disc = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(center: const Alignment(0, -.2), radius: .9, colors: e.disc),
        border: Border.all(color: K.rose, width: 2.5),
        boxShadow: const [BoxShadow(color: K.shadow, offset: Offset(0, 3))],
      ),
      child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: KGrad.hilite()))),
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xCCFFE7A0), width: 2)))),
      ]),
    );
    Widget art = e.image != null
        ? KitImage(Art.ui(e.image!), width: 60, height: 60, dropShadow: const Offset(0, 2))
        : Stack(clipBehavior: Clip.none, children: [
            Transform.translate(offset: const Offset(0, 2), child: ColorFiltered(colorFilter: const ColorFilter.mode(K.shadow40, BlendMode.srcIn),
                child: SvgArtIcon(e.art!))),
            SvgArtIcon(e.art!),
          ]);
    if (e.locked) {
      disc = ColorFiltered(colorFilter: grayBright(.85, .7), child: disc);
      art = ColorFiltered(colorFilter: grayBright(.85, .7), child: art);
    }
    return Pressable(
      onTap: e.onTap,
      semantics: '${e.label}, ${e.sub}',
      child: SizedBox(width: 98, height: 96, child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 21, top: 6, child: disc),
        Positioned(left: e.image != null ? 19 : 17, top: e.image != null ? 2 : 0, child: art),
        if (e.locked) Positioned(left: 58, top: 36, child: KitImage(Art.ui('kit/map/lock_badge'), width: 26, height: 26, dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
        if (e.badge != null) Positioned(right: 12, top: 0, child: KitBadge(e.badge!)),
        Positioned(left: -4, right: -4, top: 66, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: St(e.label, size: 12.5, align: TextAlign.center)))),
        // 102 px (the cell and 2 px of each gap), wrapping to a second line rather than running
        // into its neighbour ("Âm thanh · thông báo · tài khoản"); the next row starts 24 px lower
        Positioned(left: -2, right: -2, top: 82, child: Text(e.sub, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
            style: nunito(9.5, color: K.tanDim2, weight: FontWeight.w800, height: 1.1))),
      ])),
    );
  }
}

// ------------------------------------------------------------------ the board's illustrations (64 viewBox)

const _ink = K.rose;

const _cogArt = SvgArt([
  SvgEl('M0-19 L4-17 L9-20 L12-14 L18-13 L17-6 L22-2 L18 3 L19 10 L13 12 L10 18 L4 16 L0 20 L-4 16 L-10 18 L-13 12 L-19 10 L-18 3 L-22-2 L-17-6 L-18-13 L-12-14 L-9-20 L-4-17Z',
      grad: [K.gold1, K.gold2, K.gold3], stops: [0, .5, 1], stroke: _ink, tx: 32, ty: 30),
  SvgEl('M-8 0a8 8 0 1 0 16 0a8 8 0 1 0-16 0z', fill: K.rose1, stroke: _ink, sw: 2.2, tx: 32, ty: 30),
  SvgEl('M-3.5 0a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0z', fill: K.goldEdge, tx: 32, ty: 30),
  SvgEl('M-9-11 Q-4-15 1-14', stroke: K.white, sw: 2.2, opacity: .8, tx: 32, ty: 30),
]);

const _helpArt = SvgArt([
  SvgEl('M-20-12 Q-10-16 0-10 Q10-16 20-12 V12 Q10 6 0 12 Q-10 6 -20 12Z', fill: K.parch1, stroke: _ink, tx: 32, ty: 32),
  SvgEl('M0-10 V12', stroke: Color(0xFFC9A96A), sw: 2, tx: 32, ty: 32),
  SvgEl('M-15-6 Q-9-9 -4-6 M-15 0 Q-9-3 -4 0 M-15 6 Q-9 3 -4 6', stroke: Color(0xFFC9A96A), sw: 1.8, tx: 32, ty: 32),
  SvgEl('M6-4 Q8-9 13-8 Q18-7 17-2 Q16 1 12 2 V5', stroke: K.sealPaper, sw: 3, tx: 32, ty: 32),
  SvgEl('M10.1 9.5a1.9 1.9 0 1 0 3.8 0a1.9 1.9 0 1 0-3.8 0z', fill: K.sealPaper, tx: 32, ty: 32),
  SvgEl('M-20 12 Q-10 6 0 12 Q10 6 20 12 V17 Q10 11 0 17 Q-10 11 -20 17Z', fill: K.parch2, stroke: _ink, sw: 2.2, tx: 32, ty: 32),
]);

const _supportArt = SvgArt([
  SvgEl('M-19-14 H19 Q22-14 22-11 V7 Q22 10 19 10 H-2 L-12 18 L-10 10 H-19 Q-22 10 -22 7 V-11 Q-22-14 -19-14Z', fill: K.jade1, stroke: _ink, tx: 32, ty: 31),
  SvgEl('M0 5 C-8-1 -11-7 -6-10 C-3-12 0-9 0-7 C0-9 3-12 6-10 C11-7 8-1 0 5Z', fill: K.hp2, stroke: _ink, sw: 2, tx: 32, ty: 31),
  SvgEl('M-17-10 Q-8-13 2-12', stroke: K.white, sw: 2, opacity: .8, tx: 32, ty: 31),
]);

const _journalArt = SvgArt([
  SvgEl('M-19-14h38a3 3 0 0 1 3 3v22a3 3 0 0 1-3 3h-38a3 3 0 0 1-3-3v-22a3 3 0 0 1 3-3z', fill: Color(0xFFF7E6BE), stroke: _ink, tx: 32, ty: 32),
  SvgEl('M-22-17h1a3 3 0 0 1 3 3v28a3 3 0 0 1-3 3h-1a3 3 0 0 1-3-3v-28a3 3 0 0 1 3-3z', fill: Color(0xFF8A4A26), stroke: _ink, sw: 2, tx: 32, ty: 32),
  SvgEl('M21-17h1a3 3 0 0 1 3 3v28a3 3 0 0 1-3 3h-1a3 3 0 0 1-3-3v-28a3 3 0 0 1 3-3z', fill: Color(0xFF8A4A26), stroke: _ink, sw: 2, tx: 32, ty: 32),
  SvgEl('M-13-7 H6 M-13-1 H10 M-13 5 H2', stroke: K.ink2, sw: 2, tx: 32, ty: 32),
  SvgEl('M2 20 L18-4', stroke: _ink, sw: 6, tx: 32, ty: 32),
  SvgEl('M2 20 L18-4', stroke: K.tanDim2, sw: 3, tx: 32, ty: 32),
  SvgEl('M18-4 L22-10 L24-8Z', fill: _ink, tx: 32, ty: 32),
  SvgEl('M-1.2 20a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0-6.4 0z', fill: K.sealPaper, stroke: _ink, sw: 1.6, tx: 32, ty: 32),
]);

const _robeArt = SvgArt([
  SvgEl('M-8-18 L-18-12 L-24 2 L-16 5 L-15 20 H15 L16 5 L24 2 L18-12 L8-18 Q0-10 -8-18Z', grad: [K.vio1, K.vio2], stroke: _ink, tx: 32, ty: 33),
  SvgEl('M-8-18 Q0-6 8-18', stroke: _ink, sw: 2, tx: 32, ty: 33),
  SvgEl('M0-8 V20', stroke: K.vio3, sw: 2, tx: 32, ty: 33),
  SvgEl('M-15 8 H15', stroke: K.gold2, sw: 3, tx: 32, ty: 33),
  SvgEl('M14-14 C14-14 22-4 22 0 A8 8 0 0 1 6 0 C6-4 14-14 14-14Z', fill: K.hp2, stroke: _ink, sw: 2, tx: 32, ty: 33),
  SvgEl('M9-1a2 2 0 1 0 4 0a2 2 0 1 0-4 0z', fill: K.white, opacity: .8, tx: 32, ty: 33),
]);


const _sectArt = SvgArt([
  SvgEl('M-24-10 Q0-18 24-10 L22-5 H-22Z', fill: K.lac2, stroke: _ink, tx: 32, ty: 33),
  SvgEl('M-16-5h5v26h-5z', fill: Color(0xFF8A4A26), stroke: _ink, sw: 2, tx: 32, ty: 33),
  SvgEl('M11-5h5v26h-5z', fill: Color(0xFF8A4A26), stroke: _ink, sw: 2, tx: 32, ty: 33),
  SvgEl('M-18 2h36v5h-36z', fill: K.lac2, stroke: _ink, sw: 2, tx: 32, ty: 33),
  SvgEl('M-5-2h10a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1h-10a1 1 0 0 1-1-1v-7a1 1 0 0 1 1-1z', fill: K.gold2, stroke: _ink, sw: 1.8, tx: 32, ty: 33),
  SvgEl('M-22-6 Q0-13 22-6', stroke: K.goldEdge, sw: 1.6, opacity: .8, tx: 32, ty: 33),
]);

const _lanternArt = SvgArt([
  SvgEl('M-4-26h8a2 2 0 0 1 2 2v1a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-1a2 2 0 0 1 2-2z', fill: K.gold2, stroke: _ink, sw: 2, tx: 32, ty: 32),
  SvgEl('M-19 0a19 17 0 1 0 38 0a19 17 0 1 0-38 0z', fill: K.hp2, stroke: _ink, tx: 32, ty: 32),
  SvgEl('M-19 0 Q-10-14 0-17 Q10-14 19 0', stroke: _ink, sw: 1.6, opacity: .6, tx: 32, ty: 32),
  SvgEl('M-12 0 Q-6-12 0-16 M12 0 Q6-12 0-16', stroke: Color(0xFFFF9A7A), sw: 2, tx: 32, ty: 32),
  SvgEl('M-4 15h8a2 2 0 0 1 2 2v0a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v0a2 2 0 0 1 2-2z', fill: K.gold2, stroke: _ink, sw: 2, tx: 32, ty: 32),
  SvgEl('M-3 19 V27 M0 19 V28 M3 19 V27', stroke: K.gold2, sw: 2.2, tx: 32, ty: 32),
  SvgEl('M-10-6a3 3 0 1 0 6 0a3 3 0 1 0-6 0z', fill: K.white, opacity: .7, tx: 32, ty: 32),
]);
