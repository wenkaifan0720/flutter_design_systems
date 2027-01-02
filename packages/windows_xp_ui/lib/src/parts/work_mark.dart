import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'looks.dart';
import 'panel_looks.dart';

/// The state of some work, shown by a [WinXpWorkMark].
///
/// {@category Status}
typedef WinXpWorkState = RawWorkState;

/// A small sign for the state of some work, such as a step of a plan: a wheel
/// that turns while it runs, a green tick when it is done.
///
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const WinXpWorkMark(state: WinXpWorkState.working)
/// ```
///
/// {@category Status}
class WinXpWorkMark extends StatelessWidget {
  /// The sign for [state].
  const WinXpWorkMark({
    super.key,
    required this.state,
    this.semanticLabel,
    this.color,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final WinXpWorkState state;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  /// The colour; null is green for done, red for failed and so on.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = WinXpTheme.of(context).colors;
    final own = color;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: RawMotion.none,
      turnTime: const Duration(milliseconds: 1200),
      builder: (context, mark) => WinXpPaint(
        size: const (16, 16),
        repaint: mark.repaint,
        painter: (canvas) {
          switch (state) {
            case RawWorkState.waiting:
              for (final x in const [3, 7, 11]) {
                canvas.rect(x, 7, 2, 2, own ?? c.secondaryText);
              }
            case RawWorkState.working:
              canvas.surface(
                winXpWheelSign(
                  own ?? c.text,
                  (mark.turn * winXpSpokes).floor() % winXpSpokes,
                ),
                directional: false,
              );
            case RawWorkState.needsYou:
              canvas.surface(
                winXpQuestionSign(own ?? c.heading),
                directional: false,
              );
            case RawWorkState.paused:
              for (final x in const [4, 9]) {
                canvas.rect(x, 3, 3, 10, own ?? c.secondaryText);
              }
            case RawWorkState.done:
              canvas.surface(
                winXpDoneSign(own ?? winXpTickOnFace(c)),
                directional: false,
              );
            case RawWorkState.failed:
              canvas.surface(
                winXpFailedSign(own ?? c.error),
                directional: false,
              );
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<WinXpWorkState>('state', state))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
