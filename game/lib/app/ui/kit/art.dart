// Image helper and 9-slice frames.
//
// Paths: every image comes from the M1 WebP set made by `py tool/build_assets.py` (list in
// tool/assets_m1.txt, pubspec entries from tool/pubspec_m1.yaml):
//   Art.ui('hub/menu')                   -> assets/m1/ui/hub/menu.webp     (2.0x/3.0x variants only;
//                                           Flutter picks the variant for the device pixel ratio)
//   Art.bg('grounds/ground04_...')       -> assets/m1/bg/grounds/....webp  (one 2x file, BoxFit.cover)
//   Art.char('hero_m_meditate')          -> assets/m1/chars/hero_m_meditate.webp (trimmed to alpha)
//   Art.vfx('arts/vfx_vine_bind_ground') -> assets/m1/vfx/arts/....webp
// A missing file draws an empty box of the same size (run `py tool/build_assets.py` after art changes).

import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'hero_image.dart';
import 'text.dart' show St;
import 'tokens.dart';

abstract final class Art {
  static const root = 'assets/m1';
  static String ui(String p) => '$root/ui/$p.webp';
  static String bg(String p) => '$root/bg/$p.webp';
  static String char(String id) => '$root/chars/$id.webp';
  static String vfx(String p) => '$root/vfx/$p.webp';
}

/// `<img>` of the boards: an M1 asset at a fixed box, with an optional CSS-like drop shadow
/// (`filter: drop-shadow(0 2px 0 rgba(20,8,4,.4))`) and colour filter.
class KitImage extends StatelessWidget {
  final String path;
  final double? width, height;
  final BoxFit fit;
  final double opacity;
  final Offset? dropShadow;
  final Color dropColor;
  final ColorFilter? filter;
  final Alignment alignment;
  final String? semanticLabel;
  const KitImage(this.path, {super.key, this.width, this.height, this.fit = BoxFit.fill, this.opacity = 1,
      this.dropShadow, this.dropColor = K.shadow40, this.filter, this.alignment = Alignment.center, this.semanticLabel});

  // a dyed hero sprite (`...webp#dye=vermilion`, hero_image.dart) is recoloured in code; its shadow and
  // tint only need the plain shape
  Widget _img(BuildContext context, {Color? tint}) => Image(
        image: tint == null ? kitProvider(path) : AssetImage(plainPath(path)),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.medium,
        color: tint,
        colorBlendMode: tint == null ? null : BlendMode.srcIn,
        gaplessPlayback: true,
        excludeFromSemantics: semanticLabel == null,
        semanticLabel: semanticLabel,
        errorBuilder: (c, e, s) => SizedBox(width: width, height: height),
      );

  @override
  Widget build(BuildContext context) {
    Widget w = _img(context);
    if (filter != null) w = ColorFiltered(colorFilter: filter!, child: w);
    if (dropShadow != null) {
      w = Stack(clipBehavior: Clip.none, children: [
        Transform.translate(offset: dropShadow!, child: _img(context, tint: dropColor)),
        w,
      ]);
    }
    if (opacity < 1) w = Opacity(opacity: opacity, child: w);
    return w;
  }
}

/// CSS `filter: grayscale(g) brightness(b)` (the locked rail icon: grayscale(.85) brightness(.75)).
ColorFilter grayBright(double g, double b) {
  final s = 1 - g;
  // grayscale matrix (CSS filter spec) then brightness
  final m = <double>[
    (.2126 + .7874 * s), (.7152 - .7152 * s), (.0722 - .0722 * s), 0, 0,
    (.2126 - .2126 * s), (.7152 + .2848 * s), (.0722 - .0722 * s), 0, 0,
    (.2126 - .2126 * s), (.7152 - .7152 * s), (.0722 + .9278 * s), 0, 0,
    0, 0, 0, 1, 0,
  ];
  for (var r = 0; r < 3; r++) {
    for (var c = 0; c < 3; c++) {
      m[r * 5 + c] *= b;
    }
  }
  return ColorFilter.matrix(m);
}

/// CSS `filter: saturate(s)`.
ColorFilter saturate(double s) => ColorFilter.matrix(<double>[
      .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
      .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
      0, 0, 0, 1, 0,
    ]);

/// A CSS `border-image` 9-slice frame: [slice] is in the SVG's viewBox units (the `<!-- 9slice -->`
/// comment), [border] is the on-screen corner size (the CSS `border-width`). Corners keep their
/// look, edges and the centre stretch (`fill stretch`). The child sits inside the border.
class NineSlice extends StatefulWidget {
  final String asset;
  final EdgeInsets slice, border;
  final Widget? child;
  final EdgeInsets padding;
  final double? width, height;
  const NineSlice({super.key, required this.asset, required this.slice, required this.border, this.child,
      this.padding = EdgeInsets.zero, this.width, this.height});

  @override
  State<NineSlice> createState() => _NineSliceState();
}

class _NineSliceState extends State<NineSlice> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final _listener = ImageStreamListener((info, _) => setState(() => _info = info), onError: (e, s) {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(NineSlice old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _resolve();
  }

  void _resolve() {
    final s = AssetImage(widget.asset).resolve(createLocalImageConfiguration(context));
    if (s.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = s..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _NinePainter(_info?.image, _info?.scale ?? 1, widget.slice, widget.border),
        child: SizedBox(width: widget.width, height: widget.height,
            child: Padding(padding: widget.border + widget.padding, child: widget.child)),
      );
}

class _NinePainter extends CustomPainter {
  final ui.Image? img;
  final double scale;
  final EdgeInsets slice, border;
  _NinePainter(this.img, this.scale, this.slice, this.border);

  @override
  void paint(Canvas canvas, Size size) {
    final im = img;
    if (im == null) return;
    final w = im.width.toDouble(), h = im.height.toDouble();
    // source cuts in image pixels (viewBox units x variant scale)
    final sx = [0.0, slice.left * scale, w - slice.right * scale, w];
    final sy = [0.0, slice.top * scale, h - slice.bottom * scale, h];
    final dx = [0.0, border.left, size.width - border.right, size.width];
    final dy = [0.0, border.top, size.height - border.bottom, size.height];
    final p = Paint()..filterQuality = FilterQuality.medium..isAntiAlias = true;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final src = Rect.fromLTRB(sx[c], sy[r], sx[c + 1], sy[r + 1]);
        final dst = Rect.fromLTRB(dx[c], dy[r], dx[c + 1], dy[r + 1]);
        if (src.width <= 0 || src.height <= 0 || dst.width <= 0 || dst.height <= 0) continue;
        canvas.drawImageRect(im, src, dst, p);
      }
    }
  }

  @override
  bool shouldRepaint(_NinePainter o) => o.img != img || o.scale != scale || o.slice != slice || o.border != border;
}

/// The `_base.css` frame classes as presets: `.win`, `.card`, `.card.sel`, `.parch`, `.btn*`, `.tab`,
/// `.tab.on`, `.field`, `.toast`, `.banner`, `.ribbon`, the slider track.
enum Frame {
  win('kit/controls/panel_window', EdgeInsets.all(36), EdgeInsets.all(22)),
  card('kit/controls/panel_card', EdgeInsets.all(16), EdgeInsets.all(12)),
  cardSel('kit/controls/panel_card_selected', EdgeInsets.all(16), EdgeInsets.all(12)),
  parch('kit/controls/panel_parchment', EdgeInsets.all(28), EdgeInsets.all(18)),
  btn('kit/controls/btn_primary', EdgeInsets.all(18), EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
  btnRed('kit/controls/btn_danger', EdgeInsets.all(18), EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
  btnGold('kit/controls/btn_gold', EdgeInsets.all(18), EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
  btnDark('kit/controls/btn_secondary', EdgeInsets.all(18), EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
  btnOff('kit/controls/btn_disabled', EdgeInsets.all(18), EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
  tab('kit/controls/tab_inactive', EdgeInsets.fromLTRB(14, 14, 14, 0), EdgeInsets.fromLTRB(12, 11, 12, 0)),
  tabOn('kit/controls/tab_active', EdgeInsets.fromLTRB(14, 14, 14, 0), EdgeInsets.fromLTRB(12, 11, 12, 0)),
  field('kit/controls/field_input', EdgeInsets.all(12), EdgeInsets.all(10)),
  toast('kit/rewards/toast_frame', EdgeInsets.all(24), EdgeInsets.all(18)),
  // the lacquer bands sit above their cast shadow / folded tails: band 5-37 of 44, 7-41 of 50
  banner('kit/controls/header_banner', EdgeInsets.symmetric(horizontal: 40), EdgeInsets.symmetric(horizontal: 30), 21 / 44),
  ribbon('kit/rewards/ribbon_reward', EdgeInsets.symmetric(horizontal: 50), EdgeInsets.symmetric(horizontal: 38), 24 / 50),
  sliderTrack('kit/controls/slider_track', EdgeInsets.all(8), EdgeInsets.all(8));

  final String asset;
  final EdgeInsets slice, border;
  /// Frames stretched whole vertically whose visible face is not centred in the art: where the face's
  /// centre is, as a fraction of the height (null = centred).
  final double? faceCy;
  const Frame(this.asset, this.slice, this.border, [this.faceCy]);
  String get path => Art.ui(asset);
  bool get isBtn => asset.startsWith('kit/controls/btn_');
}

/// [child] moved onto the visible face of a frame whose face centre sits at [faceCy] of the height,
/// less .5 for the `.st` drop (paint only).
Widget onFrameFace(Widget child, double faceCy) => LayoutBuilder(builder: (c, box) => !box.maxHeight.isFinite ? child
    : Transform.translate(offset: Offset(0, (faceCy - .5) * box.maxHeight - .5), child: child));

/// The `.btn` plaques' lacquer face is not centred on the plate: it spans 3-39 of the 48 units with the
/// plinth below it (9-slice 18), so content centred on the box sits [v]/6 low on the face ([v] = the
/// on-screen vertical border); the `.st` 3 px drop adds another .75 optically.
double btnFaceLift(double v) => v / 6 + .75;

/// [child] moved up onto the button face (paint only; the layout stays as the boards place it). A
/// `.st.thin` label (1 px outline, 2 px drop) sits 1 px lower than the `.st` one the lift was set for,
/// or it reads high on the face (Settings' Link, the small 26 px buttons).
Widget onBtnFace(Widget child, double v) =>
    Transform.translate(offset: Offset(0, -(btnFaceLift(v) - (thinLabel(child) ? 1 : 0))), child: child);

/// Whether [w] is, or wraps, only `.st.thin` text (a thin St, or a row whose St labels are all thin).
bool thinLabel(Widget w) => switch (w) {
      St(:final thin) => thin,
      Align(:final child?) || Padding(:final child?) || FittedBox(:final child?) || SizedBox(:final child?) => thinLabel(child),
      Flex(:final children) => children.any((c) => c is St) && children.whereType<St>().every((c) => c.thin),
      _ => false,
    };

/// A kit frame around [child]: `FrameBox(Frame.card, child: ...)` is a `<div class="card">`.
class FrameBox extends StatelessWidget {
  final Frame frame;
  final Widget? child;
  final EdgeInsets padding;
  final double? width, height;
  const FrameBox(this.frame, {super.key, this.child, this.padding = EdgeInsets.zero, this.width, this.height});
  @override
  Widget build(BuildContext context) => NineSlice(asset: frame.path, slice: frame.slice, border: frame.border,
      padding: padding, width: width, height: height,
      child: child == null ? null
          : frame.isBtn ? onBtnFace(child!, frame.border.top)
          : frame.faceCy != null ? onFrameFace(child!, frame.faceCy!)
          : child);
}
