// F67 Settings: a port of design/screens/F67_Settings.dc.html with the M1 rows (M1-PLAN §8 S4): Sound
// (music, effects, ambience), Notifications (offline cap, Routine stopped, quiet hours; stored for the
// local-notification service), Cultivation (the Auto-Breakthrough toggle once owned; a link to the Jade
// Shop before), Display & comfort (Language, Reduce motion, Hold to auto-tap · 5/s) and Account (cloud
// save placeholder until S5, Export save code = base64(gzip(save json)), Restore purchases, the legal
// links and the version). The board's other display rows (number format, text size, colour-blind aid,
// low-power, dim while idle, damage numbers) and Delete account wait for their systems.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../../../core/data.dart';
import '../../../core/sim.dart';
import '../../../core/state/save_codec.dart';
import '../../../l10n/app_localizations.dart';
import '../../controller.dart';
import '../../services/prefs.dart';
import '../../services/save_code.dart';
import '../kit/kit.dart';
import '../modals/f66_menu.dart' show appVersion, appBuild;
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
  GameController get g => widget.g;
  AppPrefs get p => AppPrefs.i;

  void _set(void Function(AppPrefs p) f) {
    g.audio.sfx('ui_toggle');
    _vol(f);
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
      listenable: Listenable.merge([g, p]),
      builder: (context, _) {
        final s = g.state;
        final capH = (g.sim.offlineCapNow / 3600).round();
        final cards = <(double, List<Widget>, String, String?)>[
          (116, [
            _row(Glyph(_music, size: 15, color: K.goldEdge), t.seMusic, _Slider(p.music, _Fill.gold, t.seMusic, (v) => _vol((p) => p.music = v)), h: 24),
            _row(Glyph(_effects, size: 15, color: K.goldEdge), t.seEffects, _Slider(p.effects, _Fill.qi, t.seEffects, (v) => _vol((p) => p.effects = v)), h: 24),
            _row(Glyph(_ambience, size: 15, color: K.goldEdge), t.seAmbience, _Slider(p.ambience, _Fill.jade, t.seAmbience, (v) => _vol((p) => p.ambience = v)), h: 24),
          ], t.seSound, null),
          (116, [
            _row(Glyph(_bell, size: 14, color: K.goldEdge), t.seNotifyCap(capH), _toggle(p.notifyOfflineCap, t.seNotifyCapLabel, () => _set((p) => p.notifyOfflineCap = !p.notifyOfflineCap)), h: 24),
            _row(Glyph(_bell, size: 14, color: K.goldEdge), t.seNotifyRoutine, _toggle(p.notifyRoutine, t.seNotifyRoutine, () => _set((p) => p.notifyRoutine = !p.notifyRoutine)), h: 24),
            _row(Glyph(_moon, size: 14, color: K.goldEdge), t.seQuiet, _value(p.quietFrom == p.quietTo ? t.seOff : '${_hh(p.quietFrom)} – ${_hh(p.quietTo)}', () => _set(_cycleQuiet)), h: 24),
          ], t.seNotifications, t.seMax2),
          (90, [
            _row(Glyph(_up, size: 15, color: K.goldEdge), t.seAutoBt, s.autoBtOwned
                ? _toggle(s.autoBtOn, t.seAutoBt, () => g.act((sm) => sm.setAutoBreakthrough(!s.autoBtOn), sfx: 'ui_toggle'))
                : _value(t.seAutoBtGet(autoBreakthroughJade), () => g.router?.push('/shop/jadeshop')),
                chip: s.autoBtOwned ? t.seOwned : null, h: 24),
            Padding(padding: const EdgeInsets.only(top: 0), child: Text(t.shAutoBtDesc2, style: nunito(10.5, color: K.tanDim2, height: 1.2))),
          ], t.seCultivation, t.shTabJadeShop),
          (122, [
            _row(null, t.seLanguage, _value(t.seEnglish, () => soon(context, g, t.seLanguage))),
            _row(null, t.seReduceMotion, _toggle(p.reduceMotion, t.seReduceMotion, () => _set((p) => p.reduceMotion = !p.reduceMotion))),
            _row(null, t.seHoldTap, _toggle(p.holdAutoTap, t.seHoldTap, () => _set((p) => p.holdAutoTap = !p.holdAutoTap))),
          ], t.seDisplay, null),
          (148, [
            _row(const Glyph(_cloud, size: 15, color: K.dim), t.seCloud, BtnBox(tone: BtnTone.off, width: 64, height: 26, side: 12,
                child: St.thin(t.seLink, size: 10.5, color: K.muted)), sub: t.seCloudSoon),
            _row(null, t.seExport, _value(s.playerId, () => setState(() {
                  exportCode = exportSaveCode(SaveCodec.encode(s, savedAt: DateTime.now().millisecondsSinceEpoch));
                  g.audio.sfx('ui_tap');
                }))),
            _row(null, t.seRestore, _value(t.seCheck, () => ShopActions.restore(g, t))),
            SizedBox(height: 26, child: Row(children: [
              _link(t.sePrivacy, () => soon(context, g, t.sePrivacy)),
              Text('  ·  ', style: nunito(11.5, color: K.dim)),
              _link(t.seTerms, () => soon(context, g, t.seTerms)),
              Text('  ·  ', style: nunito(11.5, color: K.dim)),
              _link(t.seCredits, () => soon(context, g, t.seCredits)),
              const Spacer(),
              Text(t.muVersion(appVersion, '$appBuild'), style: nunito(10.5, color: K.dim, weight: FontWeight.w800)),
            ])),
          ], t.seAccount, null),
        ];
        var top = 66.0;
        final positioned = <Widget>[];
        for (final c in cards) {
          positioned.add(Positioned(left: 12, top: top, child: FrameBox(Frame.card, width: 366, height: c.$1, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Transform.translate(offset: const Offset(0, -2), child: _head(c.$3, c.$4)),
              const SizedBox(height: 4),
              ...c.$2,
            ],
          ))));
          top += c.$1 + 7;
        }
        return SizedBox(width: 390, height: 844, child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: KitImage(Art.bg('grounds/ground12_cloud_sea_peak'), fit: BoxFit.cover, alignment: Alignment.topCenter)),
          const Positioned.fill(child: ColoredBox(color: Color(0xA31E1016))),
          // a faint drift of motes behind the content (kit/ambient.dart)
          const Positioned.fill(child: AmbientMotes()),
          const Positioned(left: 0, top: 0, width: 390, height: 120, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE6100608), Color(0x80100608), Color(0x00100608)], stops: [0, .6, 1])))),
          const Positioned(left: 0, right: 0, bottom: 0, height: 90, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001A0804), Color(0xCC1A0804)])))),
          Positioned(left: 10, top: 12, child: RoundButton(RoundKind.back, onTap: () => g.openOverlay(null), semantics: t.mBack)),
          const Positioned(left: 60, top: 11, child: Seal('设置', size: 42, fontSize: 16.5)),
          Positioned(left: 112, top: 22, child: St(t.seTitle, size: 21)),
          ...positioned,
          if (exportCode != null) Positioned.fill(child: _ExportSheet(code: exportCode!, t: t, onClose: () => setState(() => exportCode = null), onCopy: () {
                Clipboard.setData(ClipboardData(text: exportCode!));
                g.modals.addRow(LaneRow('notice', t.seCopied, icon: 'gift'));
                g.act((_) {}, sfx: 'ui_claim');
              })),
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

  Widget _row(Widget? icon, String label, Widget trailing, {String? chip, String? sub, double h = 26}) => SizedBox(height: h, child: Row(children: [
        if (icon != null) ...[icon, const SizedBox(width: 7)],
        Text(label, maxLines: 1, style: nunito(12, color: K.cream, weight: FontWeight.w800, height: 1)),
        if (chip != null) ...[
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 1, 6, 0),
            decoration: BoxDecoration(gradient: KGrad.roseV, borderRadius: BorderRadius.circular(8), border: Border.all(color: K.jade2, width: 1.5),
                boxShadow: const [BoxShadow(color: K.rose, spreadRadius: 1)]),
            child: St(chip, size: 9.5, color: K.jade1),
          ),
        ],
        if (sub != null) ...[const SizedBox(width: 7), Flexible(child: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: nunito(10.5, color: K.dim, weight: FontWeight.w800, height: 1)))],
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
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: GestureDetector(onTap: onClose, child: const ColoredBox(color: K.modalDim))),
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
const _cloud = GlyphDef(strokes: ['M7 18a4 4 0 0 1-.6-8A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9z'], width: 2.6);
const _chevron = GlyphDef(strokes: ['M9 5l7 7-7 7'], width: 3.2);
