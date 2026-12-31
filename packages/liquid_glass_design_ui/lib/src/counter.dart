import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'faint.dart';
import 'soft.dart';

/// A number that rolls to its new value, as SwiftUI's numeric text does: a timer, a balance, the things in a basket.
///
/// ```dart
/// GlassCounter(value: steps, style: const TextStyle(fontSize: 34))
/// ```
///
/// Only the digits that change move, the first of them first and each of the others a moment later ([stagger]): up when the number grows, the new
/// digit coming from below, and down when it falls, small and blurred on the way. A place that comes or goes opens or closes its width, and a word,
/// such as a unit, changes as a whole. A number with a [format] stands as a sentence of the reader's direction puts
/// it, one without from left to right; one that is wider than its place is drawn smaller. With Reduce Motion the new number fades in where it stands. A screen reader hears the value once, as [format] writes it.
class GlassCounter extends StatelessWidget {
  /// Shows [value].
  const GlassCounter({
    super.key,
    required this.value,
    this.format,
    this.style,
    this.stagger = const Duration(milliseconds: 85),
  });

  /// The number.
  final num value;

  /// Writes the number: with a unit, or without marks where it is no count, as a year or a code. Null: in the reader's digits, a count of
  /// thousands with the reader's marks (1,284).
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle]. With [FontFeature.tabularFigures] a timer keeps its width as it runs.
  final TextStyle? style;

  /// How much later than the one before it each digit that changes sets out; with [Duration.zero] all go together.
  final Duration stagger;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(ObjectFlagProperty.has('format', format))
      ..add(DiagnosticsProperty('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'stagger',
          stagger,
          defaultValue: const Duration(milliseconds: 85),
        ),
      );
  }

  // How long a digit takes until it is at rest.
  static const _each = Duration(milliseconds: 600);

  // How a place opens and closes its width.
  static const _width = RawMotion.spring(dampingRatio: 1, stiffness: 170);

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: RawCounter(
      value: value,
      format: format,
      style: style,
      stagger: stagger,
      motion: const RawMotion.timed(duration: _each, curve: Curves.linear),
      widthMotion: _width,
      transitionBuilder: (context, details, isUp, child) => _Rolled(
        presence: details.presence,
        isLeaving: details.isLeaving,
        towards: isUp == details.isLeaving ? -1 : 1,
        child: child,
      ),
    ),
  );
}

// A digit on its way, as SwiftUI's numeric text draws it on iOS: it fades, shrinks and blurs on one spring and goes towards the foot (1) or
// the top (-1) of its line on another, a little past its place and back.
class _Rolled extends StatelessWidget {
  const _Rolled({
    required this.presence,
    required this.isLeaving,
    required this.towards,
    required this.child,
  });

  final Animation<double> presence;
  final bool isLeaving;
  final int towards;
  final Widget child;

  static SpringSimulation _spring(double stiffness, double ratio) =>
      SpringSimulation(
        SpringDescription.withDampingRatio(
          mass: 1,
          stiffness: stiffness,
          ratio: ratio,
        ),
        0,
        1,
        0,
      );
  static final _fade = _spring(348, 1), _slide = _spring(235, .53);

  // How far it goes and how blurred it gets, in parts of the digits' size, and how small.
  static const _travel = .43, _blur = .185, _least = .4;

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: presence, builder: _at, child: child);

  Widget _at(BuildContext context, Widget? child) {
    final here = presence.value.clamp(0.0, 1.0),
        since =
            (isLeaving ? 1 - here : here) *
            GlassCounter._each.inMilliseconds /
            1000,
        faded = _fade.x(since),
        slid = _slide.x(since),
        there = isLeaving ? 1 - faded : faded,
        size = MediaQuery.textScalerOf(context)
            .scale(DefaultTextStyle.of(context).style.fontSize ?? 14),
        scale = _least + (1 - _least) * there,
        blur = Soft.points(_blur * size * (1 - there), scale);
    return Strength(
      strength: there.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(
          0,
          towards * _travel * size * (isLeaving ? slid : 1 - slid),
        ),
        child: Transform.scale(
          scale: scale,
          child: ImageFiltered(
            enabled: blur > .1,
            imageFilter: Soft.filter(blur, scale),
            child: child,
          ),
        ),
      ),
    );
  }
}
