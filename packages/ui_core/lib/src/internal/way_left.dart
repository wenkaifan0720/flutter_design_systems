/// Tells when nothing more can be seen of something that closes. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// The end of a closing: a spring runs on for a while after the last movement
/// that can be seen, and what closes would stand still for that time.
class RawWayLeft {
  /// The end of a closing on [simulation], which runs to 0. What closes is
  /// drawn at [presence] now.
  RawWayLeft(this.simulation, {required double presence}) : _drawn = presence;

  /// The way back to 0.
  final Simulation simulation;

  /// The share of the way that can't be seen in a fade.
  static const double share = 0.02;

  /// The distance that can't be seen in a movement.
  static const double pixels = 0.5;

  // The seconds after which it stays within [share] of its end: a spring may
  // swing back past it.
  late final double _calmAt = () {
    const step = 0.004;
    var last = 0.0;
    for (var t = 0.0; t < 5 && !simulation.isDone(t); t += step) {
      if (simulation.x(t).abs() > share) last = t + step;
    }
    return last;
  }();

  // What was drawn in the last frame, and the places in the one before it.
  double _drawn, _placedAt = 0, _seconds = 0;
  List<double>? _places;

  /// Whether nothing more can be seen of [surface] going, which a frame is about
  /// to draw at [presence], [elapsed] after it began to close: at most [share] of
  /// its way is left, and no more than [pixels] of movement.
  bool isOver(
    RenderObject? surface, {
    required double presence,
    required Duration elapsed,
  }) {
    final drawn = _drawn, seconds = _seconds;
    _drawn = presence;
    _seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    // Only the last part is measured.
    if (surface == null || drawn.abs() > 5 * share) return false;
    final places = _placesIn(surface), before = _places;
    final step = (_placedAt - drawn).abs();
    _places = places;
    _placedAt = drawn;
    if (before == null ||
        before.length != places.length ||
        step == 0 ||
        seconds < _calmAt ||
        drawn.abs() > share) {
      return false;
    }
    var moved = 0.0;
    for (var i = 0; i < places.length; i++) {
      moved = math.max(moved, (places[i] - before[i]).abs());
    }
    return moved / step * drawn.abs() <= pixels;
  }

  // The edges of [surface] and of what is in it, down to where it has more than
  // one part, with their clips and how opaque they are.
  static List<double> _placesIn(RenderObject surface) {
    final places = <double>[];
    final transform = Matrix4.identity();
    void add(Rect rect) {
      final at = MatrixUtils.transformRect(transform, rect);
      places.addAll([at.left, at.top, at.right, at.bottom]);
    }

    RenderObject? node = surface;
    while (node is RenderBox && node.hasSize) {
      add(Offset.zero & node.size);
      final opacity = switch (node) {
        RenderOpacity(:final opacity) => opacity,
        RenderAnimatedOpacity(:final opacity) => opacity.value,
        _ => null,
      };
      if (opacity != null) places.add(opacity * pixels / share);
      RenderObject? only;
      var children = 0;
      node.visitChildren((child) {
        only = child;
        children++;
      });
      final child = only;
      if (children != 1 || child == null) break;
      if (node.describeApproximatePaintClip(child) case final clip?) add(clip);
      node.applyPaintTransform(child, transform);
      node = child;
    }
    return places;
  }
}
