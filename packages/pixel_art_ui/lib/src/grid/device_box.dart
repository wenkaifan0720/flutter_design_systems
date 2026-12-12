import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/fonts.dart';
import 'grid.dart';

/// Lays its [child] out and paints it in device pixels, from an origin on the
/// art grid, so text inside (a `Text`, a `RichText`, an `EditableText`)
/// is set and drawn without a fraction left for the rasterizer to round.
///
/// Inside, layout units are device pixels: the box gives its child its
/// constraints times the device pixel ratio, scales the text by the ratio
/// (the text styles stay in logical pixels), and shows the child at its size
/// over the ratio, made up to whole art pixels. A pixel face at a size where
/// one font pixel is a whole number of art pixels then puts every glyph,
/// caret, selection box and underline on the device grid.
///
/// A pixel face set so large that a renderer would draw its glyphs as
/// shapes (anti-aliased at their edges) is set at a whole fraction of its
/// size and shown that many times larger, each pixel copied (no smoothing):
/// the same glyphs, still on the grid.
///
/// It holds text, not layout: a padding or a box inside would be measured in
/// device pixels. Every Pixel part sets its words in one; [PixelText] is a
/// `Text` in one.
///
/// ```dart
/// PixelDeviceBox(child: Text('Saved', style: PixelTheme.of(context).textTheme.body))
/// ```
///
/// {@category Grid}
class PixelDeviceBox extends StatelessWidget {
  /// Sets [child] in device pixels.
  const PixelDeviceBox({
    super.key,
    this.alignment = AlignmentDirectional.topStart,
    this.style,
    required this.child,
  });

  /// Where the child sits when the box is given more room than it takes
  /// (moved by whole art pixels).
  final AlignmentGeometry alignment;

  /// The largest style the text is set in, when it is not the ambient
  /// `DefaultTextStyle`: it decides whether glyphs are set smaller and shown
  /// larger.
  final TextStyle? style;

  /// The text.
  final Widget child;

  /// Glyphs of a pixel face are set from the glyph atlas up to this many
  /// device pixels an em; past it, smaller and shown larger.
  static const int largestGlyph = 128;

  /// How many times larger than set the glyphs of [style] are shown at
  /// [devicePixelRatio]: 1, or a whole divisor of a font pixel's device
  /// pixels that keeps the set size at most [largestGlyph].
  static int blockScale(TextStyle? style, double devicePixelRatio) {
    final size = style?.fontSize;
    final face = PixelFace.ofFamily(style?.fontFamily);
    if (size == null || face == null) return 1;
    final fontPixel = (size * devicePixelRatio / face.em).round();
    if (fontPixel * face.em <= largestGlyph) return 1;
    for (var set = fontPixel; set >= 1; set--) {
      if (fontPixel % set == 0 && set * face.em <= largestGlyph) {
        return fontPixel ~/ set;
      }
    }
    return fontPixel;
  }

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final dpr = grid.devicePixelRatio;
    final media = MediaQuery.of(context);
    final block = blockScale(
      DefaultTextStyle.of(context).style.merge(style),
      dpr,
    );
    return _DeviceBox(
      grid: grid,
      block: block,
      alignment: alignment.resolve(Directionality.maybeOf(context)),
      child: PixelGridScope(
        grid: block == 1
            ? grid.inDevicePixels
            : PixelGrid(
                artPixel: grid.devicePixels / block,
                devicePixelRatio: 1,
              ),
        child: MediaQuery(
          data: media.copyWith(
            textScaler: _WholeScaler(dpr / block),
            devicePixelRatio: dpr,
          ),
          child: child,
        ),
      ),
    );
  }
}

// Scales a logical size to device pixels, landing on the whole number it is
// meant to be (a pixel face's sizes are whole font pixels) instead of a hair
// under it, which would move a strike or an underline by a device pixel.
class _WholeScaler extends TextScaler {
  const _WholeScaler(this.factor);

  final double factor;

  @override
  double scale(double fontSize) {
    final scaled = fontSize * factor;
    final whole = scaled.roundToDouble();
    return (scaled - whole).abs() < 1e-3 ? whole : scaled;
  }

  @override
  double get textScaleFactor => factor;

  @override
  bool operator ==(Object other) =>
      other is _WholeScaler && other.factor == factor;

  @override
  int get hashCode => factor.hashCode;
}

class _DeviceBox extends SingleChildRenderObjectWidget {
  const _DeviceBox({
    required this.grid,
    required this.block,
    required this.alignment,
    required super.child,
  });

  final PixelGrid grid;
  final int block;
  final Alignment alignment;

  @override
  _RenderDeviceBox createRenderObject(BuildContext context) =>
      _RenderDeviceBox(grid, alignment, block);

  @override
  void updateRenderObject(BuildContext context, _RenderDeviceBox renderObject) {
    renderObject
      ..grid = grid
      ..alignment = alignment
      ..block = block;
  }
}

class _RenderDeviceBox extends RenderProxyBox {
  _RenderDeviceBox(this._grid, this._alignment, this._block);

  // Device pixels a child unit takes: 1, or the block scale of large type.
  int _block;
  set block(int value) {
    if (value == _block) return;
    _block = value;
    markNeedsLayout();
    markNeedsCompositingBitsUpdate();
  }

  final LayerHandle<OffsetLayer> _shiftLayer = LayerHandle<OffsetLayer>();
  final LayerHandle<ImageFilterLayer> _blockLayer =
      LayerHandle<ImageFilterLayer>();

  @override
  bool get alwaysNeedsCompositing => _block > 1;

  @override
  void dispose() {
    _shiftLayer.layer = null;
    _blockLayer.layer = null;
    super.dispose();
  }

  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  double get _dpr => _grid.devicePixelRatio;
  int get _ap => _grid.devicePixels;

  // The child's place in the box, in device pixels: whole art pixels.
  Offset _place = Offset.zero;

  // The last snap, in logical pixels, for hit tests and transforms.
  Offset _snap = Offset.zero;

  double _down(double logical) {
    if (!logical.isFinite) return logical;
    return (logical * _dpr / _ap + 1e-6).floor() * _ap.toDouble();
  }

  // The child's constraints, in its units (device pixels over the block).
  BoxConstraints _deviceConstraints(BoxConstraints c) => BoxConstraints(
    maxWidth: _down(c.maxWidth) / _block,
    maxHeight: _down(c.maxHeight) / _block,
  );

  // A child size in device pixels.
  Size _device(Size child) => child * _block.toDouble();

  Size _logical(Size device) => Size(
    (device.width / _ap - 1e-6).ceil() * _grid.unit,
    (device.height / _ap - 1e-6).ceil() * _grid.unit,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return constraints.constrain(
      _logical(_device(c.getDryLayout(_deviceConstraints(constraints)))),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_deviceConstraints(constraints), parentUsesSize: true);
    final device = _device(c.size);
    size = constraints.constrain(_logical(device));
    final roomX = size.width * _dpr - device.width;
    final roomY = size.height * _dpr - device.height;
    double place(double room, double t) =>
        room <= 0 ? 0 : ((room * (t + 1) / 2) / _ap).floor() * _ap.toDouble();
    _place = Offset(place(roomX, _alignment.x), place(roomY, _alignment.y));
  }

  // A child extent (in its units) in logical pixels, whole art pixels.
  double _intrinsic(double childExtent) => childExtent.isFinite
      ? (childExtent * _block / _ap - 1e-6).ceil() * _grid.unit
      : childExtent;

  double _deviceExtent(double logical) =>
      logical.isFinite ? logical * _dpr / _block : logical;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsic(child?.getMinIntrinsicWidth(_deviceExtent(height)) ?? 0);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsic(child?.getMaxIntrinsicWidth(_deviceExtent(height)) ?? 0);

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsic(
    child?.getMinIntrinsicHeight(
          width.isFinite ? _down(width) / _block : width,
        ) ??
        0,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsic(
    child?.getMaxIntrinsicHeight(
          width.isFinite ? _down(width) / _block : width,
        ) ??
        0,
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final c = child;
    if (c == null) return null;
    final b = c.getDistanceToActualBaseline(baseline);
    return b == null ? null : (b * _block + _place.dy) / _dpr;
  }

  Matrix4 get _childTransform => Matrix4.identity()
    ..translateByDouble(_snap.dx, _snap.dy, 0, 1)
    ..scaleByDouble(1 / _dpr, 1 / _dpr, 1, 1)
    ..translateByDouble(_place.dx, _place.dy, 0, 1)
    ..scaleByDouble(_block.toDouble(), _block.toDouble(), 1, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_childTransform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintTransform(
      transform: _childTransform,
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    _snap = _grid.snap(global);
    final transform = Matrix4.identity()
      ..scaleByDouble(1 / _dpr, 1 / _dpr, 1, 1);
    layer = context.pushTransform(needsCompositing, offset + _snap, transform, (
      context,
      offset,
    ) {
      if (_block == 1) {
        _shiftLayer.layer = null;
        _blockLayer.layer = null;
        context.paintChild(c, offset + _place);
        return;
      }
      // Set small, shown larger: every pixel copied, none smoothed. The
      // filter scales about its own origin, so the text is moved there by an
      // offset layer first; a filter layer's own offset would have the web
      // renderer bound the result about the wrong origin and cut its start.
      final k = _block.toDouble();
      final shift = (_shiftLayer.layer ??= OffsetLayer())
        ..offset = offset + _place;
      final filter = (_blockLayer.layer ??= ImageFilterLayer())
        ..imageFilter = ui.ImageFilter.matrix(
          Matrix4.diagonal3Values(k, k, 1).storage,
          filterQuality: ui.FilterQuality.none,
        );
      context.pushLayer(
        shift,
        (context, offset) => context.pushLayer(
          filter,
          (context, offset) => context.paintChild(c, offset),
          offset,
        ),
        Offset.zero,
      );
    }, oldLayer: layer as TransformLayer?);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelGrid>('grid', _grid));
  }
}

/// A run of text set in device pixels: a [Text] in a [PixelDeviceBox].
///
/// Use it wherever a `Text` stands in a Pixel screen: with a Pixel text
/// style each glyph's pixels are whole art pixels at any density.
///
/// ```dart
/// PixelText('3 books left', style: PixelTheme.of(context).textTheme.label)
/// ```
///
/// {@category Text}
class PixelText extends StatelessWidget {
  /// Sets [data].
  const PixelText(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.fit = false,
  }) : textSpan = null;

  /// Sets [textSpan].
  const PixelText.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.fit = false,
  }) : data = null;

  /// The words; null for [PixelText.rich].
  final String? data;

  /// The spans; null for [PixelText].
  final InlineSpan? textSpan;

  /// Its style, over the ambient `DefaultTextStyle`.
  final TextStyle? style;

  /// How lines align. Center and end also place the text in a wider box.
  final TextAlign? textAlign;

  /// Its direction; the ambient one when null.
  final TextDirection? textDirection;

  /// Whether lines wrap.
  final bool? softWrap;

  /// What an overflow shows.
  final TextOverflow? overflow;

  /// The most lines it takes.
  final int? maxLines;

  /// What a screen reader says in its place.
  final String? semanticsLabel;

  /// Whether the text keeps to one line by stepping down, a whole art pixel
  /// a font pixel at a time, until it fits the width it is given: a figure
  /// such as a timer at large text sizes. Pixel type is never scaled by a
  /// fraction. Text still too wide at its smallest step wraps onto the lines it
  /// needs, so a figure is never cut to a wrong one.
  final bool fit;

  @override
  Widget build(BuildContext context) {
    if (!fit) return _text(context, style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final base = DefaultTextStyle.of(context).style.merge(style);
        final face = PixelFace.ofFamily(base.fontFamily);
        final size = base.fontSize;
        if (size == null || !constraints.hasBoundedWidth) {
          return _text(context, style);
        }
        final painter = TextPainter(
          text: data != null
              ? TextSpan(text: data, style: base)
              : TextSpan(style: base, children: [textSpan!]),
          textDirection: textDirection ?? Directionality.of(context),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        if (face == null) {
          return _text(
            context,
            style,
            wrap: width > constraints.maxWidth + 1e-6,
          );
        }
        final step = face.em * PixelGrid.of(context).unit;
        final whole = (size / step).round();
        final k = _fitSteps(width, whole, constraints.maxWidth);
        return _text(
          context,
          (style ?? const TextStyle()).copyWith(fontSize: step * k),
          wrap: width * k / whole > constraints.maxWidth + 1e-6,
        );
      },
    );
  }

  Widget _text(BuildContext context, TextStyle? style, {bool wrap = false}) {
    final maxLines = this.maxLines ?? (fit && !wrap ? 1 : null);
    final align = textAlign ?? DefaultTextStyle.of(context).textAlign;
    final alignment = switch (align) {
      TextAlign.center => AlignmentDirectional.topCenter,
      TextAlign.end => AlignmentDirectional.topEnd,
      TextAlign.right => Alignment.topRight,
      TextAlign.left => Alignment.topLeft,
      _ => AlignmentDirectional.topStart,
    };
    final text = data != null
        ? Text(
            data!,
            style: style,
            textAlign: textAlign,
            textDirection: textDirection,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          )
        : Text.rich(
            textSpan!,
            style: style,
            textAlign: textAlign,
            textDirection: textDirection,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          );
    return PixelDeviceBox(alignment: alignment, style: style, child: text);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('data', data, showName: false))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// How many of its [whole] font-pixel steps a text [width] wide keeps to
/// fit [maxWidth], at least one.
int _fitSteps(double width, int whole, double maxWidth) {
  var k = whole;
  while (k > 1 && width * k / whole > maxWidth + 1e-6) {
    k--;
  }
  return k;
}

/// The one size at which each of [texts] keeps to a line [maxWidth] wide:
/// [style]'s own, stepped down a font pixel at a time as [PixelText.fit]
/// steps, until the longest fits. Names that stand side by side, as a
/// navigation bar's do, take it and step down together. Null when [style]
/// is in no Pixel face.
double? pixelFitSize(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style,
  double maxWidth,
) {
  final base = DefaultTextStyle.of(context).style.merge(style);
  final face = PixelFace.ofFamily(base.fontFamily);
  final size = base.fontSize;
  if (face == null || size == null) return null;
  final step = face.em * PixelGrid.of(context).unit;
  final whole = (size / step).round();
  var widest = 0.0;
  for (final text in texts) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: base),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return step * _fitSteps(widest, whole, maxWidth);
}

/// The whole of [value] in art pixels of [grid], at least [least].
double pixelAtLeast(PixelGrid grid, double value, int least) =>
    math.max(grid.ceilExtent(value), grid.art(least));
