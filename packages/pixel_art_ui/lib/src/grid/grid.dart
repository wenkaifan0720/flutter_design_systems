import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The art grid: the look's pixel (an art pixel) as a whole number of device
/// pixels.
///
/// An art pixel is [artPixel] logical pixels asked for, made a whole number of
/// device pixels at [devicePixelRatio]: [devicePixels] is
/// `max(1, round(artPixel * devicePixelRatio))`. [unit] is that art pixel in
/// the layout's units, so at a device pixel ratio of 2.625 Pixel's 2-pixel art
/// pixel is 5 device pixels, a unit of 1.905 logical pixels. Every Pixel part
/// measures itself in whole units and draws from an origin moved onto the
/// grid, so each art pixel covers the same device pixels at any density.
///
/// ```dart
/// final grid = PixelGrid.of(context);
/// SizedBox(width: grid.art(40), height: grid.art(20))
/// ```
///
/// {@category Grid}
@immutable
class PixelGrid with Diagnosticable {
  /// The grid of [artPixel] logical pixels at [devicePixelRatio].
  const PixelGrid({
    this.artPixel = PixelGrid.defaultArtPixel,
    required this.devicePixelRatio,
  }) : _scale = 1;

  // The grid inside a [PixelDeviceBox], whose layout units are device pixels.
  const PixelGrid._scaled(this.artPixel, this.devicePixelRatio, this._scale);

  /// Pixel's art pixel: 2 logical pixels.
  static const double defaultArtPixel = 2;

  /// The art pixel asked for, in logical pixels.
  final double artPixel;

  /// The view's device pixels per logical pixel.
  final double devicePixelRatio;

  // Layout units per logical pixel: 1, or the device pixel ratio inside a
  // device box.
  final double _scale;

  /// One art pixel in whole device pixels.
  int get devicePixels => math.max(1, (artPixel * devicePixelRatio).round());

  /// One art pixel in layout units (logical pixels, outside a
  /// [PixelDeviceBox]).
  double get unit => devicePixels / devicePixelRatio * _scale;

  /// Layout units per device pixel.
  double get devicePixel => _scale / devicePixelRatio;

  /// [n] art pixels in layout units.
  double art(num n) => n * unit;

  /// The whole art pixels [extent] holds.
  int floor(double extent) => (extent / unit + 1e-6).floor();

  /// [extent] in art pixels, to the nearest.
  int round(double extent) => (extent / unit).round();

  /// The whole art pixels that cover [extent].
  int ceil(double extent) => (extent / unit - 1e-6).ceil();

  /// [extent] cut down to whole art pixels.
  double floorExtent(double extent) =>
      extent.isFinite ? floor(extent) * unit : extent;

  /// [extent] made up to whole art pixels.
  double ceilExtent(double extent) =>
      extent.isFinite ? ceil(extent) * unit : extent;

  /// The grid inside a box laid out in device pixels.
  PixelGrid get inDevicePixels =>
      PixelGrid._scaled(artPixel, devicePixelRatio, devicePixelRatio);

  /// The move, in layout units, that takes a box at [global] (logical, from
  /// the view's top left) onto the art grid.
  Offset snap(Offset global) {
    final x = global.dx * devicePixelRatio, y = global.dy * devicePixelRatio;
    final ap = devicePixels;
    final sx = (x / ap).round() * ap, sy = (y / ap).round() * ap;
    return Offset((sx - x) * devicePixel, (sy - y) * devicePixel);
  }

  /// The art grid in [context]: the nearest [PixelGridScope]'s, else Pixel's
  /// art pixel at the view's device pixel ratio.
  static PixelGrid of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PixelGridScope>()?.grid ??
      PixelGrid(devicePixelRatio: MediaQuery.devicePixelRatioOf(context));

  @override
  bool operator ==(Object other) =>
      other is PixelGrid &&
      other.artPixel == artPixel &&
      other.devicePixelRatio == devicePixelRatio &&
      other._scale == _scale;

  @override
  int get hashCode => Object.hash(artPixel, devicePixelRatio, _scale);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('artPixel', artPixel))
      ..add(DoubleProperty('devicePixelRatio', devicePixelRatio))
      ..add(IntProperty('devicePixels', devicePixels));
  }
}

/// Gives a subtree its [PixelGrid]. `PixelTheme` puts one over the app.
///
/// {@category Grid}
class PixelGridScope extends InheritedWidget {
  /// Gives [child] the [grid].
  const PixelGridScope({super.key, required this.grid, required super.child});

  /// The grid below.
  final PixelGrid grid;

  @override
  bool updateShouldNotify(PixelGridScope oldWidget) => oldWidget.grid != grid;
}
