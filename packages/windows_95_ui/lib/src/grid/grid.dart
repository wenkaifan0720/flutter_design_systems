import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The grid that everything is drawn on. One square of it is a pixel of the old screens:
/// 1 logical pixel wide by default, rounded to whole device pixels.
///
/// So a line is a line on every screen: one device pixel wide at a device pixel
/// ratio of 1 or 1.25, two at 1.5 and 2, three at 3.
///
/// ```dart
/// final grid = Win95Grid.of(context);
/// SizedBox(width: grid.size(75), height: grid.size(23))
/// ```
///
/// {@category Grid}
@immutable
class Win95Grid with Diagnosticable {
  /// A grid whose pixels are [pixelSize] logical pixels wide.
  const Win95Grid({this.pixelSize = 1, required this.devicePixelRatio})
    : _scale = 1;

  // The grid inside a [Win95DeviceBox], whose layout units are device pixels.
  const Win95Grid._scaled(this.pixelSize, this.devicePixelRatio, this._scale);

  /// The size of a pixel in logical pixels, before it is rounded to whole
  /// device pixels.
  final double pixelSize;

  /// The device pixels in a logical pixel.
  final double devicePixelRatio;

  // Layout units per logical pixel: 1, or the device pixel ratio inside a
  // device box.
  final double _scale;

  /// The device pixels in a pixel of the grid.
  int get devicePixels => math.max(1, (pixelSize * devicePixelRatio).round());

  /// The size of a pixel in logical pixels, or in device pixels inside a
  /// [Win95DeviceBox].
  double get unit => devicePixels / devicePixelRatio * _scale;

  /// The size of [n] pixels.
  double size(num n) => n * unit;

  /// [extent] in pixels, rounded to the nearest.
  int round(double extent) => (extent / unit).round();

  /// How many pixels it takes to cover [extent].
  int ceil(double extent) => (extent / unit - 1e-6).ceil();

  /// [extent] rounded up to whole pixels.
  double ceilExtent(double extent) =>
      extent.isFinite ? ceil(extent) * unit : extent;

  /// The grid for content that is laid out in device pixels, as in a
  /// [Win95DeviceBox].
  Win95Grid get inDevicePixels =>
      Win95Grid._scaled(pixelSize, devicePixelRatio, devicePixelRatio);

  /// The grid with pixels [times] as large, for a mark beside larger text.
  Win95Grid enlarged(int times) => Win95Grid._scaled(
    times * devicePixels / devicePixelRatio,
    devicePixelRatio,
    _scale,
  );

  /// How far to move a box at [global], its position in the window, to place it
  /// on whole device pixels.
  Offset snap(Offset global) {
    final x = global.dx * devicePixelRatio, y = global.dy * devicePixelRatio;
    return Offset(x.roundToDouble() - x, y.roundToDouble() - y) *
        (_scale / devicePixelRatio);
  }

  /// The grid for [context]: that of the nearest [Win95GridScope], or one whose
  /// pixels are 1 logical pixel wide.
  static Win95Grid of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95GridScope>()?.grid ??
      Win95Grid(devicePixelRatio: MediaQuery.devicePixelRatioOf(context));

  @override
  bool operator ==(Object other) =>
      other is Win95Grid &&
      other.pixelSize == pixelSize &&
      other.devicePixelRatio == devicePixelRatio &&
      other._scale == _scale;

  @override
  int get hashCode => Object.hash(pixelSize, devicePixelRatio, _scale);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('pixelSize', pixelSize))
      ..add(DoubleProperty('devicePixelRatio', devicePixelRatio))
      ..add(IntProperty('devicePixels', devicePixels));
  }
}

/// Gives the widgets below it a [Win95Grid]. The theme has one for the whole
/// app.
///
/// {@category Grid}
class Win95GridScope extends InheritedWidget {
  /// Gives [child] the [grid].
  const Win95GridScope({super.key, required this.grid, required super.child});

  /// The grid.
  final Win95Grid grid;

  @override
  bool updateShouldNotify(Win95GridScope oldWidget) => oldWidget.grid != grid;
}
