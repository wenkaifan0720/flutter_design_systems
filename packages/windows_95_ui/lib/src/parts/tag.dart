import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';

/// A word about something, such as the state of a file. Its [tone] is the colour
/// of a small square before the word.
///
/// ```dart
/// const Win95Tag(tone: Win95Tone.positive, child: Text('Paid'))
/// ```
///
/// {@category Status}
class Win95Tag extends StatelessWidget {
  /// A tag that says [child].
  const Win95Tag({
    super.key,
    this.tone = Win95Tone.neutral,
    this.icon,
    this.style,
    required this.child,
  });

  /// What it is about; a neutral one has no square.
  final Win95Tone tone;

  /// An icon instead of the square, 16 pixels wide and high.
  final Widget? icon;

  /// Its style, over [Win95ThemeData.tagStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  /// The word, usually a [Text].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.tagStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final times = win95TimesOf(context, words);
    final square = icon == null && tone != Win95Tone.neutral;
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.face,
        )
        ..edge(Win95Edge.status, c),
      child: win95Padding(
        context,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?)
              win95Padding(
                context,
                win95Icon(context, icon, times: times),
                end: 3 * times,
              )
            else if (square)
              win95Padding(
                context,
                Win95Paint(
                  size: (8 * times, 8 * times),
                  painter: (canvas) => canvas
                    ..rect(0, 0, canvas.width, canvas.height, c.frame)
                    ..rect(
                      1,
                      1,
                      canvas.width - 2,
                      canvas.height - 2,
                      win95ToneColor(c, tone),
                    ),
                ),
                end: 4 * times,
              ),
            Flexible(
              child: win95Label(
                context,
                child,
                style: words,
                color: look.foregroundColor ?? c.text,
              ),
            ),
          ],
        ),
        start: 4 * times,
        top: 2,
        end: 5 * times,
        bottom: 2,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Win95Tone>('tone', tone))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
