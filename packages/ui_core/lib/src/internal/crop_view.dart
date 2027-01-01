/// Where an image and the frame over it are, and which parts of a turned image a
/// frame can hold. Inside ui_core; not exported.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// An image under a frame.
@immutable
class CropView {
  /// The image with the point [center] of it in the middle of [frame].
  const CropView({
    required this.frame,
    required this.center,
    required this.unit,
    required this.turn,
    required this.flip,
  });

  /// The frame, in the space of the widget.
  final Rect frame;

  /// The point of the image in the middle of the frame, in its pixels.
  final Offset center;

  /// How many pixels of the image are in a logical pixel.
  final double unit;

  /// How far the image is turned clockwise, in radians, before it is mirrored.
  final double turn;

  /// 1, or -1 for a mirrored image.
  final double flip;

  /// How far a move by [distance] in the widget goes in the image.
  Offset across(Offset distance) {
    final x = distance.dx * (flip < 0 ? -1 : 1) * unit, y = distance.dy * unit;
    final c = math.cos(turn), s = math.sin(turn);
    return Offset(x * c + y * s, y * c - x * s);
  }

  /// The point of the image under the point [at] of the widget.
  Offset imageAt(Offset at) => center + across(at - frame.center);

  /// Turns [canvas] so that the image can be painted in its own pixels.
  void applyTo(Canvas canvas) => canvas
    ..translate(frame.center.dx, frame.center.dy)
    ..scale(flip / unit, 1 / unit)
    ..rotate(turn)
    ..translate(-center.dx, -center.dy);

  /// A copy with some values changed.
  CropView copyWith({
    Rect? frame,
    Offset? center,
    double? unit,
    double? turn,
  }) => CropView(
    frame: frame ?? this.frame,
    center: center ?? this.center,
    unit: unit ?? this.unit,
    turn: turn ?? this.turn,
    flip: flip,
  );

  /// The view between [a] and [b]. A point that is at the same place in both
  /// stays there, as the unit and the middle change in step.
  static CropView lerp(CropView a, CropView b, double t) => CropView(
    frame: Rect.lerp(a.frame, b.frame, t)!,
    center: Offset.lerp(a.center, b.center, t)!,
    unit: math.max(1e-6, lerpDouble(a.unit, b.unit, t)!),
    turn: lerpDouble(a.turn, b.turn, t)!,
    flip: lerpDouble(a.flip, b.flip, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is CropView &&
      other.frame == frame &&
      other.center == center &&
      other.unit == unit &&
      other.turn == turn &&
      other.flip == flip;

  @override
  int get hashCode => Object.hash(frame, center, unit, turn, flip);
}

/// The parts of a turned image that a frame can hold without an empty corner.
@immutable
class CropRoom {
  /// The parts of an image of [size] that is turned by `degrees`.
  CropRoom(this.size, double degrees)
    : _c = math.cos(degrees * math.pi / 180).abs(),
      _s = math.sin(degrees * math.pi / 180).abs();

  /// The size of the image in pixels.
  final Size size;

  final double _c, _s;

  // Half of how far a part reaches across the image and down it.
  Offset _reach(Size part) => Offset(
    (part.width * _c + part.height * _s) / 2,
    (part.width * _s + part.height * _c) / 2,
  );

  /// How many times larger [part] can be anywhere in the image.
  double growth(Size part) => growthAt(part, size.center(Offset.zero));

  /// How many times larger [part] can be around [center].
  double growthAt(Size part, Offset center) {
    final reach = _reach(part);
    return math.max(
      0,
      math.min(
        math.min(center.dx, size.width - center.dx) / reach.dx,
        math.min(center.dy, size.height - center.dy) / reach.dy,
      ),
    );
  }

  /// The nearest point to [center] around which [part] is in the image.
  Offset hold(Offset center, Size part) {
    final reach = _reach(part);
    double along(double at, double reach, double length) =>
        reach * 2 >= length ? length / 2 : at.clamp(reach, length - reach);
    return Offset(
      along(center.dx, reach.dx, size.width),
      along(center.dy, reach.dy, size.height),
    );
  }

  /// Whether [part] around [center] is in the image.
  bool has(Offset center, Size part) => growthAt(part, center) >= 1 - 1e-9;

  /// [part] around [center] in whole pixels, as large as there are.
  Rect whole(Offset center, Size part) {
    final ratio = part.aspectRatio;
    // The longer side first: the other then is off by less.
    final isWide = ratio >= 1;
    var long = part.longestSide.roundToDouble();
    while (true) {
      final short = math.max(
        1.0,
        (isWide ? long / ratio : long * ratio).roundToDouble(),
      );
      final size = isWide ? Size(long, short) : Size(short, long);
      final held = hold(center, size);
      final rect =
          Offset(
            (held.dx - size.width / 2).roundToDouble(),
            (held.dy - size.height / 2).roundToDouble(),
          ) &
          size;
      if (long <= 1 || growthAt(size, rect.center) >= 1 - 1e-6) return rect;
      long--;
    }
  }
}

/// [size] as large as it fits in [room], in the middle of it.
Rect fitInside(Size size, Rect room) => Alignment.center.inscribe(
  applyBoxFit(BoxFit.contain, size, room.size).destination,
  room,
);
