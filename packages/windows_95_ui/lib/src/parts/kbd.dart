import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A key of the keyboard in a text, such as `Win95Kbd('Ctrl+S')`.
///
/// {@category Text}
class Win95Kbd extends StatelessWidget {
  /// The key [label].
  const Win95Kbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is on the key, or a few keys together.
  final String label;

  /// What a screen reader says instead of [label].
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.kbdStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize` and
  /// `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.kbdStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final high = win95LineOf(context, words) + 5;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Win95Paint(
        minSize: look.pixelMinimumSize(Win95Grid.of(context)) ?? (high, high),
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.face,
          )
          ..edge(Win95Edge.button, c),
        child: Win95Align(
          child: win95Padding(
            context,
            win95Label(
              context,
              // Keys are read from left to right in every language.
              Text(label, textDirection: TextDirection.ltr),
              style: words,
              color: look.foregroundColor ?? c.text,
              textAlign: TextAlign.center,
              alignment: Alignment.center,
            ),
            start: 5,
            top: 2,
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
    properties
      ..add(StringProperty('label', label))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
