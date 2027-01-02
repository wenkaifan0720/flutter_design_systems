import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'looks.dart';

/// Shows with a row of green blocks how far some work is.
///
/// Without a [value] three blocks run along it. It is as wide as the space it
/// gets.
///
/// ```dart
/// WinXpProgressBar(value: done / files.length, semanticLabel: 'Copying')
/// ```
///
/// {@category Status}
class WinXpProgressBar extends StatefulWidget {
  /// A bar at [value], from 0 to 1.
  const WinXpProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || value >= 0 && value <= 1);

  /// How far the work is, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader, such as "Copying".
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the blocks, and the
  /// height of `minimumSize`.
  final WinXpStyle? style;

  @override
  State<WinXpProgressBar> createState() => _WinXpProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

// How many blocks run when it isn't known how far the work is.
const int _running = 3;

class _WinXpProgressBarState extends State<WinXpProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moves = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..addListener(_tell);
  // How many blocks fit, and the first one that shows while they run.
  int _room = 0;
  final ValueNotifier<int> _first = ValueNotifier(0);

  void _tell() =>
      _first.value = (_moves.value * (_room + _running)).floor() - _running + 1;

  void _move() {
    final moves =
        widget.value == null && !RawMotionPolicy.of(context).reduceMotion;
    if (moves == _moves.isAnimating) return;
    if (moves) {
      _moves.repeat();
    } else {
      _moves.stop();
      _first.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _move();
  }

  @override
  void didUpdateWidget(WinXpProgressBar old) {
    super.didUpdateWidget(old);
    _move();
  }

  @override
  void dispose() {
    _moves.dispose();
    _first.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([widget.style, theme.progressStyle], const {});
    final touched = WinXpTheme.isTouched(context);
    final height =
        look.pixelMinimumSize(WinXpGrid.of(context))?.$2 ?? (touched ? 18 : 14);
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.semanticLabel,
      builder: (context, details) => WinXpPaint(
        minSize: (0, height),
        repaint: _first,
        painter: (canvas) {
          _room =
              (canvas.width - 6 + winXpBlockStep - winXpBlockWidth) ~/
              winXpBlockStep;
          final fraction = details.fraction;
          canvas.surface(
            winXpProgressLook(
              c,
              blocks: fraction == null
                  ? _running
                  : fraction >= 1
                  ? _room + 1
                  : (_room * fraction).round(),
              first: fraction == null ? _first.value : 0,
              surface: look.backgroundColor,
              ink: look.foregroundColor,
            ),
          );
        },
        child: const SizedBox(width: double.infinity),
      ),
    );
  }
}
