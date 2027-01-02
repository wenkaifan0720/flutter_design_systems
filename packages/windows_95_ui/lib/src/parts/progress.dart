import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Shows with a row of blocks how far some work is.
///
/// It is as wide as the space it gets. Without a value a few blocks run along it.
///
/// ```dart
/// Win95ProgressBar(value: done / files.length, semanticLabel: 'Copying')
/// ```
///
/// {@category Status}
class Win95ProgressBar extends StatelessWidget {
  /// A bar at [value], from 0 to 1, or one that runs on when it is null.
  const Win95ProgressBar({
    super.key,
    required double? value,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || value >= 0 && value <= 1),
       _value = value;

  final double? _value;

  /// How far the work is, from 0 to 1. Give null while nobody knows; it is 0 then.
  double get value => _value ?? 0;

  /// The name for a screen reader, such as "Copying".
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the blocks, and the
  /// height of `minimumSize`.
  final Win95Style? style;

  // How many blocks run along it while there is no value.
  static const int _running = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.progressStyle], const {});
    final touched = Win95Theme.isTouched(context);
    final height = look.pixelMinimumSize(Win95Grid.of(context))?.$2 ?? 16;
    // With a [turn] from 0 to 1, when there is no [done].
    Widget bar(double? done, double turn) => Win95Paint(
      minSize: (0, height),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
          ..edge(Win95Edge.status, c);
        // A block is two thirds as wide as it is high, and no wider than usual
        // in the higher bar for a phone.
        final block = math.min(touched ? 8 : h, (h - 4) * 2 ~/ 3);
        if (block <= 0) return;
        final room = w - 4, every = block + 2;
        final first = done != null
            ? 0
            : (turn * (room / every + _running)).floor() - _running;
        final end = done != null
            ? (room * done).round()
            : (first + _running) * every;
        for (var x = first * every; x < end; x += every) {
          if (x < 0) continue;
          canvas.rect(
            2 + x,
            2,
            math.min(block, room - x),
            h - 4,
            look.foregroundColor ?? c.progress,
          );
        }
      },
      child: const SizedBox(width: double.infinity),
    );
    return RawProgress(
      value: _value,
      semanticLabel: semanticLabel,
      builder: (context, details) {
        final fraction = details.fraction;
        if (fraction != null) return bar(fraction, 0);
        return RepaintBoundary(
          child: RawLoopBuilder(
            time: const Duration(milliseconds: 1600),
            steps: 20,
            running: !RawMotionPolicy.of(context).reduceMotion,
            builder: (context, turn, _) => bar(null, turn),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', _value, ifNull: 'goes on'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
