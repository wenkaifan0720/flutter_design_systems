import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'window_scope.dart';

/// Shows how far some work is, or with stripes that move that it goes on.
///
/// It is as wide as the space it gets.
///
/// ```dart
/// MacOs9ProgressBar(value: done / files.length, semanticLabel: 'Copying')
/// ```
///
/// {@category Status}
class MacOs9ProgressBar extends StatefulWidget {
  /// A bar at [value], from 0 to 1.
  const MacOs9ProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || value >= 0 && value <= 1);

  /// How far the work is, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader, such as "Copying".
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, for what is still to do.
  final MacOs9Style? style;

  @override
  State<MacOs9ProgressBar> createState() => _MacOs9ProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9ProgressBarState extends State<MacOs9ProgressBar>
    with SingleTickerProviderStateMixin {
  // The stripes move by a quarter of their pattern four times a second.
  late final AnimationController _moves = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..addListener(() => _step.value = (_moves.value * 4).floor() % 4);
  final ValueNotifier<int> _step = ValueNotifier(0);

  void _move() {
    final moves =
        widget.value == null && !RawMotionPolicy.of(context).reduceMotion;
    if (moves == _moves.isAnimating) return;
    moves ? _moves.repeat() : _moves.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _move();
  }

  @override
  void didUpdateWidget(MacOs9ProgressBar old) {
    super.didUpdateWidget(old);
    _move();
  }

  @override
  void dispose() {
    _moves.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([widget.style, theme.progressStyle], const {});
    final isActive = MacOs9WindowScope.isActiveOf(context);
    final touched = MacOs9Theme.isTouched(context);
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.semanticLabel,
      builder: (context, details) => MacOs9Paint(
        minSize: (0, touched ? 17 : 14),
        repaint: _step,
        painter: (canvas) {
          final s = c.shades;
          final w = canvas.width, h = canvas.height;
          if (w < 4) return;
          final ground = look.backgroundColor ?? s[11];
          if (touched && isActive) {
            canvas
              ..rect(1, 1, w - 1, h - 1, s[15])
              ..rect(0, 0, w - 1, h - 1, s[0]);
            _paintLarge(
              canvas,
              c,
              w - 3,
              details.fraction,
              _step.value * 5,
              ground,
            );
            return;
          }
          if (!isActive) {
            canvas
              ..rect(1, 1, w - 2, h - 2, c.face)
              ..outline(1, 1, w - 2, h - 2, s[5]);
            return;
          }
          canvas
            ..rect(1, 1, w - 1, h - 1, s[15])
            ..rect(0, 0, w - 1, h - 1, s[10])
            ..rect(1, 1, w - 2, h - 2, s[0]);
          if (details.fraction case final fraction?) {
            _paintDone(canvas, c, w - 4, fraction, ground);
          } else {
            _paintStripes(canvas, c, w - 4, _step.value * 4);
          }
        },
        child: const SizedBox(width: double.infinity),
      ),
    );
  }
}

// The steps of the accent from the edges to the middle, for the rows of what is
// done.
List<Color> _ramp(MacOs9Colors c) {
  final a = c.accent;
  return [
    a.deep,
    a.dark,
    a.base,
    a.light,
    c.isDark ? a.light : c.shades[14],
    a.light,
    a.base,
    a.dark,
    a.deep,
    a.deepest,
  ];
}

void _paintDone(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int room,
  double fraction,
  Color ground,
) {
  final s = c.shades, a = c.accent;
  final light = c.isDark ? a.light : s[14];
  final done = (room * fraction).round();
  for (final (y, color) in _ramp(c).indexed) {
    canvas.rect(2, 2 + y, done, 1, color);
  }
  if (done > 3) {
    for (final (y, color) in [
      a.dark,
      a.base,
      a.light,
      light,
      light,
      light,
      a.light,
      a.base,
      a.dark,
      a.deep,
    ].indexed) {
      canvas.rect(3, 2 + y, 1, 1, color);
    }
    canvas
      ..rect(2, 2, 1, 10, a.dark)
      ..rect(done, 4, 1, 7, a.deep)
      ..rect(done - 1, 6, 1, 1, a.light)
      ..rect(done + 1, 3, 1, 9, a.deepest);
  }
  // A black line ends what is done.
  final rest = done == 0 ? 2 : done + 3, wide = 2 + room - rest;
  if (wide < 3) return;
  canvas
    ..rect(rest, 2, wide, 10, ground)
    ..rect(rest, 2, wide - 1, 1, s[8])
    ..rect(rest, 2, 1, 10, s[5])
    ..rect(rest + 1, 2, 1, 10, s[8])
    ..rect(rest + 2, 11, wide - 2, 1, s[13])
    ..rect(rest + wide - 1, 3, 1, 9, s[13]);
}

void _paintStripes(MacOs9Canvas canvas, MacOs9Colors c, int room, int by) {
  final s = c.shades, a = c.accent;
  final rows = [
    (a.deeper, s[5]),
    (a.deep, s[7]),
    (a.dark, s[10]),
    (a.base, s[11]),
    (a.light, s[15]),
    (a.base, s[13]),
    (a.dark, s[11]),
    (a.deep, s[9]),
    (a.deeper, s[7]),
    (a.deepest, s[5]),
  ];
  // Each row begins a pixel further on than the one above it.
  for (final (y, (dark, light)) in rows.indexed) {
    for (var x = (y + by) % 16 - 16; x < room; x += 16) {
      void stripe(int from, Color color) {
        final start = from < 0 ? 0 : from;
        final end = from + 8 > room ? room : from + 8;
        canvas.rect(2 + start, 2 + y, end - start, 1, color);
      }

      stripe(x, dark);
      stripe(x + 8, light);
    }
  }
}

// The bar for a finger, 14 rows high in one black line.
void _paintLarge(
  MacOs9Canvas canvas,
  MacOs9Colors c,
  int room,
  double? fraction,
  int by,
  Color ground,
) {
  final s = c.shades, a = c.accent;
  final light = c.isDark ? a.light : s[14];
  final ramp = [
    a.deep, a.deep, a.dark, a.base, a.light, light, light, //
    a.light, a.base, a.base, a.dark, a.dark, a.deep, a.deep,
  ];
  if (fraction != null) {
    final done = (room * fraction).round();
    for (final (y, color) in ramp.indexed) {
      canvas.rect(1, 1 + y, done, 1, color);
    }
    final rest = room - done - 1;
    if (rest < 1) return;
    canvas
      ..rect(1 + done, 1, 1, 14, s[0])
      ..rect(2 + done, 1, rest, 14, ground)
      ..rect(2 + done, 1, rest, 1, s[8])
      ..rect(2 + done, 2, 1, 13, s[8]);
    return;
  }
  const greys = [7, 9, 11, 13, 15, 15, 14, 13, 12, 11, 10, 9, 8, 7];
  for (final (y, dark) in ramp.indexed) {
    // Each row begins a pixel before the one above it.
    for (var x = (by - y) % 20 - 20; x < room; x += 20) {
      void stripe(int from, Color color) {
        final start = math.max(0, from), end = math.min(room, from + 10);
        canvas.rect(1 + start, 1 + y, end - start, 1, color);
      }

      stripe(x, dark);
      stripe(x + 10, s[greys[y]]);
    }
  }
}
