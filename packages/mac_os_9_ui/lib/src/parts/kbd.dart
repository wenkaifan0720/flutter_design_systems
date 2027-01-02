import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A key of the keyboard in a text: `MacOs9Kbd('⌘ K')`.
///
/// {@category Text}
class MacOs9Kbd extends StatelessWidget {
  /// Shows the key [label].
  const MacOs9Kbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What stands on the key, or a few keys together.
  final String label;

  /// What screen readers say instead of [label].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.kbdStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.kbdStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final high = macOs9LineOf(context, words) + 5;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: MacOs9Paint(
        minSize: look.pixelMinimumSize(grid) ?? (high, high),
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          canvas
            ..rect(1, 0, w - 2, h, macOs9BoxLine(c))
            ..rect(0, 1, w, h - 2, macOs9BoxLine(c))
            ..rect(1, 1, w - 2, h - 2, s[9])
            ..rect(1, 1, w - 2, h - 4, look.backgroundColor ?? s[14])
            ..rect(1, 1, w - 2, 1, s[15])
            ..rect(1, 1, 1, h - 4, s[15]);
        },
        child: MacOs9Align(
          child: macOs9Padding(
            context,
            macOs9Label(
              // Keys are read from left to right in every language.
              Text(label, textDirection: TextDirection.ltr),
              style: words,
              color: look.foregroundColor ?? c.text,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
            ),
            start: 5,
            top: 1,
            end: 5,
            bottom: 3,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', label));
  }
}
