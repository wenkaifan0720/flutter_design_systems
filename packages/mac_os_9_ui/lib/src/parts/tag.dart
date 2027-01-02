import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';

/// A word that says what something is, such as "Draft" or "Paid".
///
/// Nobody presses it. A [MacOs9Chip] is for something that is chosen, a
/// [MacOs9Badge] for a number.
///
/// ```dart
/// MacOs9Tag(tone: MacOs9Tone.positive, child: const Text('Paid'))
/// ```
///
/// {@category Status}
class MacOs9Tag extends StatelessWidget {
  /// Draws a tag.
  const MacOs9Tag({
    super.key,
    this.tone = MacOs9Tone.neutral,
    this.icon,
    this.style,
    required this.child,
  });

  /// What its colour says.
  final MacOs9Tone tone;

  /// A picture before the label, 16 pixels wide and high.
  final Widget? icon;

  /// How it looks where it differs from [MacOs9ThemeData.tagStyle].
  final MacOs9Style? style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.tagStyle], const {});
    final (ground, strong) = macOs9ToneColors(c, tone);
    final text = look.text(theme.textTheme.caption);
    final times = macOs9TimesOf(context, text);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(1, 0, w - 2, h, strong)
          ..rect(0, 1, w, h - 2, strong)
          ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? ground);
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?)
              macOs9Padding(
                context,
                macOs9Icon(context, icon, times: times),
                end: 3,
              ),
            Flexible(
              child: macOs9Label(
                child,
                style: text,
                color:
                    look.foregroundColor ??
                    (tone == MacOs9Tone.neutral ? c.text : strong),
              ),
            ),
          ],
        ),
        start: 5 * times,
        top: 1,
        end: 5 * times,
        bottom: 1,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MacOs9Tone>('tone', tone))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
