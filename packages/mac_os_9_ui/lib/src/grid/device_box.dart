import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/fonts.dart';
import 'grid.dart';
import 'sharp_text.dart';

/// A box that lays out its [child] in device pixels, so that a text in it is
/// sharp on this package's grid.
///
/// [MacOs9Text] is a [Text] in such a box, and enough for most texts. Use this
/// one for another widget with text, such as a [RichText].
///
/// Put only text in it: a padding or a size inside would be in device pixels.
///
/// ```dart
/// MacOs9DeviceBox(child: Text('Saved', style: MacOs9Theme.of(context).textTheme.body))
/// ```
///
/// {@category Grid}
class MacOs9DeviceBox extends StatelessWidget {
  /// A box for the text [child].
  const MacOs9DeviceBox({
    super.key,
    this.alignment = AlignmentDirectional.topStart,
    this.style,
    required this.child,
  });

  /// Where the text is when the box is larger.
  final AlignmentGeometry alignment;

  /// The style of the text, or the largest one of several, over the
  /// [DefaultTextStyle].
  final TextStyle? style;

  /// The text.
  final Widget child;

  /// The largest font size, in device pixels, at which letters are drawn
  /// directly. Larger ones are drawn small and then enlarged, so that their
  /// edges stay sharp.
  static const int largestGlyph = 128;

  /// How many times letters in [style] are enlarged at [devicePixelRatio]; 1
  /// when they aren't.
  static int blockScale(TextStyle? style, double devicePixelRatio) {
    final size = style?.fontSize;
    final drawn = macOs9LetterSizeOf(style?.fontFamily);
    if (size == null || drawn == null) return 1;
    final fontPixel = (size * devicePixelRatio / drawn).round();
    if (fontPixel * drawn <= largestGlyph) return 1;
    for (var set = fontPixel; set >= 1; set--) {
      if (fontPixel % set == 0 && set * drawn <= largestGlyph) {
        return fontPixel ~/ set;
      }
    }
    return fontPixel;
  }

  @override
  Widget build(BuildContext context) {
    final look = DefaultTextStyle.of(context).style.merge(style);
    final sharp = isMacOs9Font(look.fontFamily) && (look.color?.a ?? 1) == 1;
    return MacOs9DeviceUnits(
      alignment: alignment,
      style: style,
      child: sharp ? MacOs9SharpText(child: child) : child,
    );
  }
}

/// The layout of a [MacOs9DeviceBox], which leaves the letters as the platform
/// draws them.
class MacOs9DeviceUnits extends StatelessWidget {
  /// Lays out [child] in device pixels.
  const MacOs9DeviceUnits({
    super.key,
    this.alignment = AlignmentDirectional.topStart,
    this.style,
    required this.child,
  });

  /// As [MacOs9DeviceBox.alignment].
  final AlignmentGeometry alignment;

  /// As [MacOs9DeviceBox.style].
  final TextStyle? style;

  /// What is laid out.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final dpr = grid.devicePixelRatio;
    final media = MediaQuery.of(context);
    final block = MacOs9DeviceBox.blockScale(
      DefaultTextStyle.of(context).style.merge(style),
      dpr,
    );
    return _DeviceBox(
      grid: grid,
      block: block,
      alignment: alignment.resolve(Directionality.maybeOf(context)),
      child: MacOs9GridScope(
        grid: block == 1
            ? grid.inDevicePixels
            : MacOs9Grid(
                pixelSize: grid.devicePixels / block,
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

  final MacOs9Grid grid;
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

  MacOs9Grid _grid;
  set grid(MacOs9Grid value) {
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

  // The child's place in the box, in device pixels: whole pixels.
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
    double place(double room, double t) => room <= 0
        ? 0
        : (room * (t + 1) / 2 / _ap + 1e-6).floor() * _ap.toDouble();
    _place = Offset(place(roomX, _alignment.x), place(roomY, _alignment.y));
  }

  // A child extent (in its units) in logical pixels, whole pixels.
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
    properties.add(DiagnosticsProperty<MacOs9Grid>('grid', _grid));
  }
}

/// A [Text] whose letters are sharp on this package's grid. Use it in place of a [Text]
/// everywhere in an app with this theme.
///
/// ```dart
/// MacOs9Text('3 items selected')
/// ```
///
/// {@category Text}
class MacOs9Text extends StatelessWidget {
  /// The text [data].
  const MacOs9Text(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
  }) : textSpan = null;

  /// A text in several styles, as [Text.rich] is.
  const MacOs9Text.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
  }) : data = null;

  /// The text; null with [MacOs9Text.rich].
  final String? data;

  /// The spans; null with [MacOs9Text.new].
  final InlineSpan? textSpan;

  /// The style, over the [DefaultTextStyle].
  final TextStyle? style;

  /// How the lines are aligned. In a wider box, the text is also placed there.
  final TextAlign? textAlign;

  /// As [Text.softWrap].
  final bool? softWrap;

  /// As [Text.overflow].
  final TextOverflow? overflow;

  /// As [Text.maxLines].
  final int? maxLines;

  /// As [Text.semanticsLabel].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final align = textAlign ?? DefaultTextStyle.of(context).textAlign;
    return MacOs9DeviceBox(
      alignment: switch (align) {
        TextAlign.center => AlignmentDirectional.topCenter,
        TextAlign.end => AlignmentDirectional.topEnd,
        TextAlign.right => Alignment.topRight,
        TextAlign.left => Alignment.topLeft,
        _ => AlignmentDirectional.topStart,
      },
      style: style,
      child: Text.rich(
        textSpan ?? TextSpan(text: data),
        style: style,
        textAlign: textAlign,
        softWrap: softWrap,
        overflow: overflow,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('data', data, showName: false))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}
