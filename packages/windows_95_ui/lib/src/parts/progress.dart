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
/// It is as wide as the space it gets.
///
/// ```dart
/// Win95ProgressBar(value: done / files.length, semanticLabel: 'Copying')
/// ```
///
/// {@category Status}
class Win95ProgressBar extends StatelessWidget {
  /// A bar at [value], from 0 to 1.
  const Win95ProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  }) : assert(value >= 0 && value <= 1);

  /// How far the work is, from 0 to 1.
  final double value;

  /// The name for a screen reader, such as "Copying".
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the blocks, and the
  /// height of `minimumSize`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.progressStyle], const {});
    final touched = Win95Theme.isTouched(context);
    final height = look.pixelMinimumSize(Win95Grid.of(context))?.$2 ?? 16;
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) => Win95Paint(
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
          final room = w - 4, done = (room * details.fraction!).round();
          for (var x = 0; x < done; x += block + 2) {
            final width = x + block > room ? room - x : block;
            canvas.rect(
              2 + x,
              2,
              width,
              h - 4,
              look.foregroundColor ?? c.progress,
            );
          }
        },
        child: const SizedBox(width: double.infinity),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
