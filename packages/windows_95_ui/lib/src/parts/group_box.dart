import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A line round controls that belong together, with a [label] in it.
///
/// ```dart
/// Win95GroupBox(
///   label: const Text('Appearance'),
///   child: Column(children: choices),
/// )
/// ```
///
/// {@category Containers}
class Win95GroupBox extends StatelessWidget {
  /// A line round [child].
  const Win95GroupBox({
    super.key,
    this.label,
    this.padding,
    this.style,
    required this.child,
  });

  /// What the controls are for, such as a [Text].
  final Widget? label;

  /// The space round [child]; null leaves 12 pixels at the sides and below, and
  /// 5 below the label.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [Win95ThemeData.groupBoxStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  /// The controls.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.groupBoxStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final label = this.label;
    final face = look.backgroundColor ?? c.face;
    // The line is in the middle of the first line of text.
    final top = label == null ? 0 : (win95LineOf(context, words) - 1) ~/ 2;
    final inside = padding;
    final touched = Win95Theme.isTouched(context);
    final side = touched ? 10 : 12;
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (look.backgroundColor case final color?) {
          canvas.rect(0, top, w, h - top, color);
        }
        canvas
          ..outline(1, top + 1, w - 2, h - top - 2, c.light)
          ..rect(0, h - 1, w, 1, c.light)
          ..rect(w - 1, top, 1, h - top, c.light)
          ..outline(0, top, w - 1, h - top - 1, c.shadow);
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          inside == null
              ? win95Padding(
                  context,
                  child,
                  start: side,
                  top: label == null
                      ? side
                      : win95LineOf(context, words) + (touched ? 2 : 5),
                  end: side,
                  bottom: side,
                )
              : Padding(padding: inside, child: child),
          if (label != null)
            PositionedDirectional(
              start: grid.size(7),
              child: ColoredBox(
                color: face,
                child: win95Padding(
                  context,
                  win95Label(
                    context,
                    label,
                    style: words,
                    color: look.foregroundColor ?? c.text,
                  ),
                  start: 2,
                  end: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
