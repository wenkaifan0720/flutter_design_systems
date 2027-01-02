import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Work that goes on, as a small wheel: with a [value] it fills like a clock,
/// without one its quarters turn.
///
/// ```dart
/// const Win95CircularProgressIndicator(semanticLabel: 'Loading')
/// ```
///
/// {@category Status}
class Win95CircularProgressIndicator extends StatelessWidget {
  /// Creates a wheel.
  const Win95CircularProgressIndicator({
    super.key,
    this.value,
    this.size = 16,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || value >= 0 && value <= 1),
       assert(size >= 8);

  /// How much is done, from 0 to 1, or null if nobody knows.
  final double? value;

  /// Its width and height.
  final int size;

  /// What a screen reader calls the work.
  final String? semanticLabel;

  /// How it differs from the theme's [Win95ThemeData.progressStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.progressStyle], const {});
    final whole = size * win95TimesOf(context, theme.textTheme.body);
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) => RawLoopBuilder(
        time: const Duration(milliseconds: 800),
        steps: 8,
        running: details.indeterminate,
        builder: (context, turn, _) => Win95Paint(
          size: (whole, whole),
          painter: (canvas) =>
              _paint(canvas, c, look, details.fraction, (turn * 8).floor() % 8),
        ),
      ),
    );
  }

  static void _paint(
    Win95Canvas canvas,
    Win95Colors c,
    Win95StyleOf look,
    double? done,
    int step,
  ) {
    final size = canvas.width, inner = size - 2;
    final ink = look.foregroundColor ?? c.progress;
    final ground = look.backgroundColor ?? c.field;
    win95Disc(canvas, 1, 1, inner, ground);
    win95Ring(canvas, 0, 0, size, c.shadow, c.light);
    for (var y = 0; y < inner; y++) {
      final wide = win95DiscWidth(inner, y);
      final from = (inner - wide) ~/ 2;
      int? start;
      for (var x = from; x <= from + wide; x++) {
        // The angle from the top, as a clock goes, from 0 to 1.
        final dx = x + .5 - inner / 2, dy = y + .5 - inner / 2;
        final at = (math.atan2(dx, -dy) / (2 * math.pi)) % 1;
        final filled =
            x < from + wide &&
            (done == null ? ((at * 8 - step) % 4) < 2 : at < done);
        if (filled) {
          start ??= x;
        } else if (start != null) {
          canvas.rect(1 + start, 1 + y, x - start, 1, ink);
          start = null;
        }
      }
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value, ifNull: 'goes on'))
      ..add(IntProperty('size', size, defaultValue: 16))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
