import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The state of some work, shown by a [Win95WorkMark].
///
/// {@category Status}
typedef Win95WorkState = RawWorkState;

/// A small sign for the state of some work, such as a step of a plan: an
/// hourglass while it runs, a tick when it is done.
///
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const Win95WorkMark(state: Win95WorkState.working)
/// ```
///
/// {@category Status}
class Win95WorkMark extends StatelessWidget {
  /// The sign for [state].
  const Win95WorkMark({
    super.key,
    required this.state,
    this.semanticLabel,
    this.color,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final Win95WorkState state;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  /// The colour; null is green for done, red for failed and so on.
  final Color? color;

  static final Map<String, Win95Bitmap> _hourglass = Win95Bitmap.layers(const [
    'kkkkkkkkkkk',
    '.kwwwwwwwk.',
    '.kwwwwwwwk.',
    '.kwssssswk.',
    '..kwssswk..',
    '...kwswk...',
    '....ksk....',
    '...kwswk...',
    '..kwwswwk..',
    '.kwwwswwwk.',
    '.kwwssswwk.',
    '.kwssssswk.',
    'kkkkkkkkkkk',
  ]);
  static final Win95Bitmap _tick = Win95Bitmap(const [
    '.........#',
    '........##',
    '##.....##.',
    '###...##..',
    '.###.##...',
    '..####....',
    '...##.....',
  ]);
  static final Win95Bitmap _cross = Win95Bitmap(const [
    '##.....##',
    '###...###',
    '.###.###.',
    '..#####..',
    '...###...',
    '..#####..',
    '.###.###.',
    '###...###',
    '##.....##',
  ]);
  static final Win95Bitmap _question = Win95Bitmap(const [
    '.#####.',
    '##...##',
    '##...##',
    '....##.',
    '...##..',
    '...##..',
    '.......',
    '...##..',
    '...##..',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final own = color;
    final l = RawWidgetsLocalizations.of(context);
    final label = semanticLabel ?? l.workStateLabel(state);
    return Semantics(
      label: label.isEmpty ? null : label,
      child: Win95Paint(
        size: const (16, 16),
        painter: (canvas) {
          switch (state) {
            case RawWorkState.waiting:
              for (final x in const [3, 7, 11]) {
                canvas.rect(x, 7, 2, 2, own ?? c.secondaryText);
              }
            case RawWorkState.working:
              for (final (letter, color) in [
                ('w', c.field),
                ('s', c.shadow),
                ('k', own ?? c.text),
              ]) {
                canvas.bitmap(_hourglass[letter]!, 2, 1, color);
              }
            case RawWorkState.needsYou:
              canvas.bitmap(_question, 4, 3, own ?? c.link);
            case RawWorkState.paused:
              for (final x in const [4, 9]) {
                canvas.rect(x, 3, 3, 10, own ?? c.text);
              }
            case RawWorkState.done:
              canvas.bitmap(_tick, 3, 4, own ?? c.done);
            case RawWorkState.failed:
              canvas.bitmap(_cross, 3, 3, own ?? c.error);
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Win95WorkState>('state', state))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
