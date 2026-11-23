// F67 Settings: a port of design/screens/F67_Settings.dc.html with the M1 rows (M1-PLAN §8 S4): Sound
// (music, effects, ambience), Notifications (offline cap, Routine stopped, dungeon entries, quiet hours;
// read by services/notifications.dart), Cultivation (the Auto-Breakthrough toggle once owned; a link to the Jade
// Shop before), Display & comfort (Language picker, Reduce motion, Hold to auto-tap · 5/s) and Account (cloud
// save: guest / Link to Google / Linked · synced, Delete account (services/account.dart), Export save code = base64(gzip(save json)), Restore purchases, the legal
// links and the version). The board's other display rows (number format, text size, colour-blind aid,
// low-power, dim while idle, damage numbers) wait for their systems. Not on the board: deletion is
// immediate (the board's "30-day grace" needs a server job), and a linked account shows "Linked", not
// Unlink (a Google-linked player has no other way back in).

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../core/state/save_codec.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/account.dart';
import '../../services/ads.dart';
import '../../services/notifications.dart';
import '../../services/prefs.dart';
import '../../services/save_code.dart';
import '../info_sheets.dart';
import '../kit/kit.dart';
import '../../version.g.dart';
import '../modals/modal_queue.dart';
import '../vm/shop_vm.dart';
import 'play_common.dart';

class F67Settings extends StatefulWidget {
  final GameController g;
  const F67Settings(this.g, {super.key});
  @override
  State<F67Settings> createState() => _F67SettingsState();
}

class _F67SettingsState extends State<F67Settings> {
  String? exportCode;
  CloudSave? found; // a Google sign-in found an existing save: load it?
  bool confirmDelete = false, busy = false, privacySheet = false;
  GameController get g => widget.g;
  Account get acc => Account.i;

  static const _site = 'https://aimstair.app/idlecultivation';

  Future<void> _open(String path) async {
    g.audio.sfx('ui_tap');
    final ok = await launchUrl(Uri.parse('$_site/$path'), mode: LaunchMode.externalApplication);
    if (!ok && mounted) _note(L10n.of(context).seOpenFailed);
  }

  /// Privacy: straight to the policy, or a choice with Ad privacy choices where Google requires it (GDPR).
  Future<void> _privacy() async {
    if (await Ads.current.privacyOptionsRequired()) {
      if (mounted) setState(() => privacySheet = true);
    } else {
      await _open('privacy');
    }
  }

  void _note(String text) => g.modals.addRow(LaneRow('notice', text, icon: 'gift'));

  Future<void> _linkGoogle(L10n t) async {
    if (busy || !acc.enabled) return;
    setState(() => busy = true);
    g.audio.sfx('ui_tap');
    final r = await acc.linkGoogle();
    if (!mounted) return;
    setState(() => busy = false);
    switch (r) {
      case LinkResult.linked:
        _note(t.seLinkDone);
        await g.save();
        await acc.flush();
      case LinkResult.existingSave:
        setState(() => found = acc.existing);
      case LinkResult.failed:
        _note(t.seLinkFailed);
      case LinkResult.cancelled:
        break;
    }
  }

  Future<void> _keepDevice() async {
    setState(() => found = null);
    await g.save();
    await acc.flush(); // this device's progress becomes the cloud save
  }

  Future<void> _loadCloud(CloudSave c) async {
    setState(() => found = null);
    await g.loadCloudSave(c);
  }

  Future<void> _delete(L10n t) async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await acc.deleteAccount();
    if (!mounted) return;
    setState(() {
      busy = false;
      confirmDelete = false;
    });
    if (!ok) {
      _note(t.seDeleteFailed);
      return;
    }
    await g.resetSave(newPlayer: true);
  }

  String _cloudSub(L10n t) => cloudSaveLine(t);
  AppPrefs get p => AppPrefs.i;

  void _set(void Function(AppPrefs p) f) {
    g.audio.sfx('ui_toggle');
    _vol(f);
  }

  /// A notification toggle (14-UI-Tutorial §7); switching one on asks for the Android 13+ permission
  /// if it was not granted yet (never asked at launch; services/notifications.dart).
  void _notify(bool on, void Function(AppPrefs p, bool on) f) {
    _set((p) => f(p, on));
    if (on) Notifications.i.requestPermission('settings');
  }

  /// Sliders: no click on every step of a drag (the slider ticks softly every 5% instead).
  void _vol(void Function(AppPrefs p) f) {
    p.update(f);
    applyAudioPrefs(g);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([g, p, Account.i]),
      builder: (context, _) {
        final s = g.state;
        final capH = (g.sim.offlineCapNow / 3600).round();
        final cards = <(double, List<Widget>, String, String?)>[
          (116, [
            _row(Glyph(_music, size: 15, color: K.goldEdge), t.seMusic, _Slider(p.music, _Fill.gold, t.seMusic, (v) => _vol((p) => p.music = v)), h: 24),
            _row(Glyph(_effects, size: 15, color: K.goldEdge), t.seEffects, _Slider(p.effects, _Fill.qi, t.seEffects, (v) => _vol((p) => p.effects = v)), h: 24),
            _row(Glyph(_ambience, size: 15, color: K.goldEdge), t.seAmbience, _Slider(p.ambience, _Fill.jade, t.seAmbience, (v) => _vol((p) => p.ambience = v)), h: 24),
          ], t.seSound, null),
          (140, [
            _row(Glyph(_bell, size: 14, color: K.goldEdge), t.seNotifyCap(capH), _toggle(p.notifyOfflineCap, t.seNotifyCapLabel,
                () => _notify(!p.notifyOfflineCap, (p, on) => p.notifyOfflineCap = on)), h: 24),
            _row(Glyph(_bell, size: 14, color: K.goldEdge), t.seNotifyRoutine, _toggle(p.notifyRoutine, t.seNotifyRoutine,
                () => _notify(!p.notifyRoutine, (p, on) => p.notifyRoutine = on)), h: 24),
            _row(Glyph(_bell, size: 14, color: K.goldEdge), t.seNotifyDungeon, _toggle(p.notifyDungeon, t.seNotifyDungeon,
                () => _notify(!p.notifyDungeon, (p, on) => p.notifyDungeon = on)), h: 24),
            _row(Glyph(_moon, size: 14, color: K.goldEdge), t.seQuiet, _value(p.quietFrom == p.quietTo ? t.seOff : '${_hh(p.quietFrom)} – ${_hh(p.quietTo)}', () => _set(_cycleQuiet)), h: 24),
          ], t.seNotifications, t.seMax2),
          // the two-line description needs 98 (90 ran it onto the rim); the screen has room below the last card
          (98, [
            _row(Glyph(_up, size: 15, color: K.goldEdge), t.seAutoBt, s.autoBtOwned
                ? _toggle(s.autoBtOn, t.seAutoBt, () => g.act((sm) => sm.setAutoBreakthrough(!s.autoBtOn), sfx: 'ui_toggle'))
                : _value(t.seAutoBtGet(autoBreakthroughJade), () => g.router?.push('/shop/jadeshop')),
                chip: s.autoBtOwned ? t.seOwned : null, h: 24),
            Padding(padding: const EdgeInsets.only(top: 0), child: Text(t.shAutoBtDesc2, style: nunito(10.5, color: K.tanDim2, height: 1.2))),
          ], t.seCultivation, t.shTabJadeShop),
          (122, [
            _row(null, t.seLanguage, _value(currentLanguageName(), () => showLanguagePicker(context, g))),
            _row(null, t.seReduceMotion, _toggle(p.reduceMotion, t.seReduceMotion, () => _set((p) => p.reduceMotion = !p.reduceMotion))),
            _row(null, t.seHoldTap, _toggle(p.holdAutoTap, t.seHoldTap, () => _set((p) => p.holdAutoTap = !p.holdAutoTap))),
          ], t.seDisplay, null),
          (174, [
            _row(Glyph(acc.googleLinked ? _cloudOk : _cloud, size: 15, color: acc.googleLinked ? K.jade1 : K.dim), t.seCloud,
                acc.googleLinked
                    ? BtnBox(tone: BtnTone.off, width: 64, height: 26, side: 12, child: St.thin(t.seLinked, size: 10.5, color: K.muted))
                    : BtnBox(tone: acc.enabled && !busy ? BtnTone.primary : BtnTone.off, width: 64, height: 26, side: 12,
                        onTap: acc.enabled && !busy ? () => _linkGoogle(t) : null, semantics: t.seLink,
                        child: St.thin(t.seLink, size: 10.5, color: acc.enabled ? K.cream : K.muted)),
                sub: _cloudSub(t), subColor: acc.googleLinked ? K.jade1 : null),
            _row(null, t.seExport, _value(s.playerId, () => setState(() {
                  exportCode = exportSaveCode(SaveCodec.encode(s, savedAt: DateTime.now().millisecondsSinceEpoch));
                  g.audio.sfx('ui_tap');
                }))),
            _row(null, t.seRestore, _value(t.seCheck, () => ShopActions.restore(g, t))),
            SizedBox(height: 26, child: Row(children: [
              _link(t.sePrivacy, _privacy),
              Text('  ·  ', style: nunito(11.5, color: K.dim)),
              _link(t.seTerms, () => _open('terms')),
              Text('  ·  ', style: nunito(11.5, color: K.dim)),
              _link(t.seCredits, () => showCredits(context, g)),
              const Spacer(),
              Text(t.muVersion(appVersion, '$appBuild'), style: nunito(10.5, color: K.dim, weight: FontWeight.w800)),
            ])),
            SizedBox(height: 22, child: Row(children: [
              Pressable(onTap: () => setState(() => confirmDelete = true), semantics: t.seDelete, child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Glyph(_bin, size: 14, color: _red),
                const SizedBox(width: 7),
                Text(t.seDelete, style: nunito(12, color: _red, weight: FontWeight.w800, height: 1)),
              ])),
              const Spacer(),
              Text(t.seDeleteSub, style: nunito(10.5, color: K.dim, weight: FontWeight.w800)),
            ])),
          ], t.seAccount, null),
        ];
        var top = 66.0;
        final positioned = <Widget>[];
        for (final c in cards) {
          positioned.add(Positioned(left: 12, top: top, child: FrameBox(Frame.card, width: 366, height: c.$1, child: ShrinkBox(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Transform.translate(offset: const Offset(0, -2), child: _head(c.$3, c.$4)),
              const SizedBox(height: 4),
              ...c.$2,
            ],
          )))));
          top += c.$1 + 7;
        }
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          // full bleed (kit/bleed.dart)
          const Positioned.fill(child: Bleed(child: ColoredBox(color: K.page))),
          Positioned.fill(child: Bleed(child: KitImage(Art.bg('grounds/ground12_cloud_sea_peak'), fit: BoxFit.cover, alignment: Alignment.topCenter))),
          const Positioned.fill(child: Bleed(child: ColoredBox(color: Color(0xA31E1016)))),
          // a faint drift of motes behind the content (kit/ambient.dart)
          const Positioned.fill(child: Bleed(child: AmbientMotes())),
          const Positioned(left: 0, top: 0, width: 390, height: 120, child: EdgeBand.top(outer: Color(0xE6100608), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x80100608), Color(0x00100608)], stops: [0, .6, 1]))))),
          const Positioned(left: 0, right: 0, bottom: 0, height: 90, child: EdgeBand.bottom(outer: Color(0xCC1A0804), child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xCC1A0804)]))))),
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => g.openOverlay(null), semantics: t.mBack)),
          const Positioned(left: 60, top: 11, child: Seal('设置', size: 42, fontSize: 16.5)),
          Positioned(left: 112, top: 22, child: St(t.seTitle, size: 21)),
          ...positioned,
          if (exportCode != null) Positioned.fill(child: _ExportSheet(code: exportCode!, t: t, onClose: () => setState(() => exportCode = null), onCopy: () {
                Clipboard.setData(ClipboardData(text: exportCode!));
                g.modals.addRow(LaneRow('notice', t.seCopied, icon: 'gift'));
                g.act((_) {}, sfx: 'ui_claim');
              })),
          if (found != null) Positioned.fill(child: _Sheet(seal: '云', title: t.seCloudFoundTitle,
              body: t.seCloudFoundBody('${realms[found!.realm.clamp(0, realms.length - 1)].name} ${found!.level}',
                  (found!.playSeconds / 3600).toStringAsFixed(1)),
              note: t.seKeepDeviceNote, t: t, onClose: _keepDevice, actions: [
                BtnBox(tone: BtnTone.dark, width: 150, height: 44, onTap: _keepDevice, semantics: t.seKeepDevice, child: St(t.seKeepDevice, size: 13.5)),
                BtnBox(tone: BtnTone.primary, width: 150, height: 44, onTap: () => _loadCloud(found!), semantics: t.seLoadCloud,
                    child: St(t.seLoadCloud, size: 13.5)),
              ])),
          if (confirmDelete) Positioned.fill(child: _Sheet(seal: '删', title: t.seDeleteTitle, body: t.seDeleteBody, t: t,
              onClose: () => setState(() => confirmDelete = false), actions: [
                BtnBox(tone: BtnTone.dark, width: 140, height: 44, onTap: () => setState(() => confirmDelete = false), semantics: t.seCancel,
                    child: St(t.seCancel, size: 14)),
                BtnBox(tone: busy ? BtnTone.off : BtnTone.red, width: 150, height: 44, onTap: busy ? null : () => _delete(t),
                    semantics: t.seDeleteConfirm, child: St(t.seDeleteConfirm, size: 14)),
              ])),
          if (privacySheet) Positioned.fill(child: _Sheet(seal: '私', title: t.sePrivacy, body: t.sePrivacyBody, t: t,
              onClose: () => setState(() => privacySheet = false), actions: [
                BtnBox(tone: BtnTone.dark, width: 150, height: 44, semantics: t.seAdChoices, onTap: () {
                  setState(() => privacySheet = false);
                  Ads.current.showPrivacyOptions();
                }, child: St(t.seAdChoices, size: 13.5)),
                BtnBox(tone: BtnTone.primary, width: 150, height: 44, semantics: t.seReadPolicy, onTap: () {
                  setState(() => privacySheet = false);
                  _open('privacy');
                }, child: St(t.seReadPolicy, size: 13.5)),
              ])),
          toastLane(g, top: 120),
        ]));
      },
    );
  }

  static String _hh(int h) => '${h.toString().padLeft(2, '0')}:00';

  static void _cycleQuiet(AppPrefs p) {
    const presets = [(22, 8), (23, 7), (21, 9), (0, 0)];
    final i = presets.indexWhere((x) => x.$1 == p.quietFrom && x.$2 == p.quietTo);
    final n = presets[(i + 1) % presets.length];
    p.quietFrom = n.$1;
    p.quietTo = n.$2;
  }

  Widget _head(String label, String? hint) => SizedBox(height: 16, child: Row(children: [
        Text(label.toUpperCase(), style: lbl()),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1.5, decoration: const BoxDecoration(gradient: LinearGradient(colors: [K.goldRim, Color(0x00E8B657)])))),
        if (hint != null) ...[const SizedBox(width: 8), Text(hint, style: nunito(10, color: K.dim, weight: FontWeight.w800, height: 1))],
      ]));

  Widget _row(Widget? icon, String label, Widget trailing, {String? chip, String? sub, Color? subColor, double h = 26}) => SizedBox(height: h, child: Row(children: [
        if (icon != null) ...[icon, const SizedBox(width: 7)],
        Text(label, maxLines: 1, style: nunito(12, color: K.cream, weight: FontWeight.w800, height: 1)),
        if (chip != null) ...[
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 0.5, 6, 0.5),
            decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.jade2, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
            child: St(chip, size: 9.5, color: K.jade1),
          ),
        ],
        if (sub != null) ...[const SizedBox(width: 7), Flexible(child: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: nunito(10.5, color: subColor ?? K.dim, weight: FontWeight.w800, height: 1)))],
        const Spacer(),
        trailing,
      ]));

  Widget _toggle(bool on, String label, VoidCallback onTap) => Semantics(
        toggled: on,
        label: label,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap,
            child: KitImage(Art.ui(on ? 'kit/controls/toggle_on' : 'kit/controls/toggle_off'), width: 40, height: 20)),
      );

  Widget _value(String text, VoidCallback onTap) => Pressable(
        onTap: onTap,
        semantics: text,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(text, style: nunito(11.5, color: K.goldEdge, weight: FontWeight.w800, height: 1)),
          const SizedBox(width: 5),
          const Glyph(_chevron, size: 12, color: K.goldEdge),
        ]),
      );

  Widget _link(String text, VoidCallback onTap) => GestureDetector(
        onTap: () => KitSound.tap(onTap, 'ui_tap'),
        child: Text(text, style: nunito(11.5, color: K.tanDim2, weight: FontWeight.w800).copyWith(
            decoration: TextDecoration.underline, decorationColor: const Color(0x80C9B49A))),
      );
}

/// Applies the Sound sliders (Music, Effects, Ambience) to the audio mixer.
void applyAudioPrefs(GameController g) {
  final p = AppPrefs.i;
  g.audio.setVolumes(music: p.music, sfx: p.effects, ambience: p.ambience);
}

enum _Fill { gold, qi, jade }

/// `.strack`: the 150 px kit track with a coloured fill and the 24 px gold knob.
class _Slider extends StatelessWidget {
  final double value;
  final _Fill fill;
  final String label;
  final ValueChanged<double> onChanged;
  const _Slider(this.value, this.fill, this.label, this.onChanged);
  static const _w = 150.0, _cw = 134.0;
  void _set(double dx) {
    final v = ((dx - 8) / _cw).clamp(0.0, 1.0);
    if ((v * 20).round() != (value * 20).round()) KitSound.play?.call('ui_tick'); // a soft tick every 5%
    onChanged(v);
  }
  @override
  Widget build(BuildContext context) {
    final (grad, glow) = switch (fill) {
      _Fill.gold => (KGrad.goldFill, const Color(0xB3E8A030)),
      _Fill.qi => (KGrad.qiBar, const Color(0xB35FD3E0)),
      _Fill.jade => (KGrad.jadeBar, const Color(0xB33FC79A)),
    };
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: label,
      value: '${(v * 100).round()}%',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _set(d.localPosition.dx),
        onHorizontalDragUpdate: (d) => _set(d.localPosition.dx),
        child: SizedBox(width: _w, height: 24, child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 4, height: 16, child: FrameBox(Frame.sliderTrack)),
          Positioned(left: 4, top: 9, width: v * _cw + 4, height: 6, child: DecoratedBox(decoration: BoxDecoration(
              gradient: grad, borderRadius: BorderRadius.circular(3), boxShadow: [BoxShadow(color: glow, blurRadius: 6)]))),
          Positioned(left: 8 + v * _cw - 12, top: 0, child: KitImage(Art.ui('kit/controls/slider_knob'), width: 24, height: 24,
              dropShadow: const Offset(0, 2), dropColor: K.shadow50)),
        ])),
      ),
    );
  }
}

class _ExportSheet extends StatelessWidget {
  final String code;
  final L10n t;
  final VoidCallback onClose, onCopy;
  const _ExportSheet({required this.code, required this.t, required this.onClose, required this.onCopy});
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: GestureDetector(onTap: onClose, child: const Bleed(child: ColoredBox(color: K.modalDim)))),
        Positioned(left: 20, top: 250, width: 350, child: Stack(clipBehavior: Clip.none, children: [
          KitWindow(width: 350, padding: const EdgeInsets.fromLTRB(6, 8, 6, 6), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.only(left: 36), child: St(t.seExport, size: 19)),
            const SizedBox(height: 10),
            Text(t.seExportBody, style: nunito(11.5, color: K.muted, height: 1.3)),
            const SizedBox(height: 10),
            FrameBox(Frame.field, height: 86, child: Text(code, maxLines: 4, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 10.5, color: K.ink, height: 1.3))),
            const SizedBox(height: 6),
            Text(t.seExportSize('${(code.length / 1024).toStringAsFixed(1)} KB'), style: nunito(10, color: K.dim, height: 1.2)),
            const SizedBox(height: 10),
            Center(child: BtnBox(tone: BtnTone.primary, width: 160, height: 44, onTap: onCopy, semantics: t.seCopy, child: St(t.seCopy, size: 15))),
          ])),
          Positioned(left: -8, top: -8, child: Seal('存档', size: 40, fontSize: 15.5)),
          Positioned(right: -10, top: -10, child: RoundButton(RoundKind.close, onTap: onClose, semantics: t.mClose)),
        ])),
      ]);
}

const _music = GlyphDef(strokes: ['M9 18V6l10-2v12', 'M4 18a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0z', 'M14 16a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0z'], width: 2.6);
const _effects = GlyphDef(strokes: ['M4 9v6h4l5 4V5L8 9z', 'M16 9a4 4 0 0 1 0 6M18.5 6.5a8 8 0 0 1 0 11'], width: 2.6);
const _ambience = GlyphDef(strokes: ['M3 8h10a3 3 0 1 0-3-3M3 13h14a3 3 0 1 1-3 3M3 18h6'], width: 2.6);
const _bell = GlyphDef(strokes: ['M6 16V11a6 6 0 0 1 12 0v5l2 2H4z', 'M10 21h4'], width: 2.6);
const _moon = GlyphDef(strokes: ['M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z'], width: 2.6);
const _up = GlyphDef(strokes: ['M12 20V6', 'M6 12l6-6 6 6', 'M5 20h14'], width: 2.6);
const _cloudOk = GlyphDef(strokes: ['M7 18a4 4 0 0 1-.6-8A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9z', 'M9 14l2 2 4-4'], width: 2.6);
const _bin = GlyphDef(strokes: ['M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13'], width: 2.6);
const _red = Color(0xFFFF9A86);
const _cloud = GlyphDef(strokes: ['M7 18a4 4 0 0 1-.6-8A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9z'], width: 2.6);
const _chevron = GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.2);

/// A confirm sheet in the export sheet's style: dim, kit window, seal, title, body, a row of buttons.
class _Sheet extends StatelessWidget {
  final String seal, title, body;
  final String? note;
  final L10n t;
  final VoidCallback onClose;
  final List<Widget> actions;
  const _Sheet({required this.seal, required this.title, required this.body, this.note, required this.t, required this.onClose,
      required this.actions});
  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: GestureDetector(onTap: onClose, child: const Bleed(child: ColoredBox(color: K.modalDim)))),
        Positioned(left: 20, top: 260, width: 350, child: Stack(clipBehavior: Clip.none, children: [
          KitWindow(width: 350, padding: const EdgeInsets.fromLTRB(6, 8, 6, 6), child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.only(left: 36), child: St(title, size: 19)),
            const SizedBox(height: 10),
            Text(body, style: nunito(12, color: K.muted, height: 1.35)),
            if (note != null) ...[const SizedBox(height: 8), Text(note!, style: nunito(10.5, color: K.dim, height: 1.3))],
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: actions),
          ])),
          Positioned(left: -8, top: -8, child: Seal(seal, size: 40, fontSize: 15.5)),
          Positioned(right: -10, top: -10, child: RoundButton(RoundKind.close, onTap: onClose, semantics: t.mClose)),
        ])),
      ]);
}

/// The cloud-save line of F67's Account row and the Menu's profile strip (F66): offline, guest, or linked
/// with the time of the last upload (services/account.dart).
String cloudSaveLine(L10n t) {
  final acc = Account.i;
  if (!acc.enabled || !acc.signedIn) return t.seCloudOffline;
  if (!acc.googleLinked) return t.seCloudGuest;
  final ms = acc.lastSyncMs;
  if (ms == 0) return t.seCloudLinked(t.seCloudWaiting);
  final min = (DateTime.now().millisecondsSinceEpoch - ms) ~/ 60000;
  return t.seCloudLinked(min < 1 ? t.seCloudNow : t.seCloudMin(min));
}
