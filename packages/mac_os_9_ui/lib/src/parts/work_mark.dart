import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The state of some work, shown by a [MacOs9WorkMark].
///
/// {@category Status}
typedef MacOs9WorkState = RawWorkState;

/// A small sign for the state of some work, such as a step of a plan: a
/// watch while it runs, a tick when it is done.
///
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const MacOs9WorkMark(state: MacOs9WorkState.working)
/// ```
///
/// {@category Status}
class MacOs9WorkMark extends StatelessWidget {
  /// The sign for [state].
  const MacOs9WorkMark({
    super.key,
    required this.state,
    this.semanticLabel,
    this.color,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final MacOs9WorkState state;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  /// The colour; null is the accent for done, red for failed and so on.
  final Color? color;

  static final MacOs9Picture _watch = MacOs9Picture(const [
    '.000000.',
    '.0ffff0.',
    '.000000.',
    '00ffff00',
    '0fff0ff0',
    '0fff0ff0',
    '0fff00f0',
    '0ffffff0',
    '0ffffff0',
    '00ffff00',
    '.000000.',
    '.0ffff0.',
    '.000000.',
  ]);
  static final MacOs9Picture _tick = MacOs9Picture(const [
    '.........I',
    '........II',
    '.......II.',
    'I.....II..',
    'II...II...',
    '.II.II....',
    '..III.....',
    '...I......',
  ]);
  static final MacOs9Picture _cross = MacOs9Picture(const [
    'II.....II',
    'III...III',
    '.III.III.',
    '..IIIII..',
    '...III...',
    '..IIIII..',
    '.III.III.',
    'III...III',
    'II.....II',
  ]);
  static final MacOs9Picture _question = MacOs9Picture(const [
    '.IIIII.',
    'II...II',
    'II...II',
    '....II.',
    '...II..',
    '...II..',
    '.......',
    '...II..',
    '...II..',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final own = color;
    final accent = own ?? (c.isDark ? c.accent.light : c.accent.deep);
    final l = RawWidgetsLocalizations.of(context);
    final label = semanticLabel ?? l.workStateLabel(state);
    final mark = Semantics(
      label: label.isEmpty ? null : label,
      child: MacOs9Paint(
        size: const (16, 16),
        painter: (canvas) {
          switch (state) {
            case RawWorkState.waiting:
              for (final x in const [3, 7, 11]) {
                canvas.rect(x, 7, 2, 2, own ?? c.secondaryText);
              }
            case RawWorkState.working:
              // A watch is black and white in dark mode, too.
              canvas.picture(_watch, 4, 1, const MacOs9Colors.light());
            case RawWorkState.needsYou:
              canvas.picture(_question, 4, 3, c, color: accent);
            case RawWorkState.paused:
              for (final x in const [4, 9]) {
                canvas.rect(x, 3, 3, 10, own ?? c.text);
              }
            case RawWorkState.done:
              canvas.picture(_tick, 3, 4, c, color: accent);
            case RawWorkState.failed:
              canvas.picture(_cross, 3, 3, c, color: own ?? c.error);
          }
        },
      ),
    );
    final grid = MacOs9Grid.of(context);
    final times = macOs9TimesOf(context, theme.textTheme.body);
    // Beside large letters it is larger, unless it is in something that is.
    return times == 1 || grid.pixelSize > theme.pixelSize * 1.2
        ? mark
        : MacOs9GridScope(grid: grid.enlarged(times), child: mark);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MacOs9WorkState>('state', state))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
