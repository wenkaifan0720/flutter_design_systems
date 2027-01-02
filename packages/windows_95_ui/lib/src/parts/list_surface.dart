import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/dot_origin.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The surface of a list that opens from a field: white in a black frame.
class Win95ListSurface extends StatelessWidget {
  /// A frame round [child].
  const Win95ListSurface({super.key, required this.child, this.style});

  /// The list.
  final Widget child;

  /// Its style, over [Win95ThemeData.listStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final look = Win95StyleOf([style, theme.listStyle], const {});
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.field,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.listFrame),
      child: Padding(
        padding: EdgeInsets.all(Win95Grid.of(context).unit),
        child: Builder(
          builder: (context) => Win95DotOrigin(control: context, child: child),
        ),
      ),
    );
  }
}

/// A row of a [Win95ListSurface]: one line of text, as high as that; with a finger
/// high enough to press.
class Win95ListRow extends StatelessWidget {
  /// A row with [label].
  const Win95ListRow({
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.style,
    this.dotted = false,
  });

  /// The text.
  final String label;

  /// A picture before it.
  final Widget? icon;

  /// The states it shows. Under the pointer or the keys it is highlighted.
  final Set<WidgetState> states;

  /// Its style, over [Win95ThemeData.listStyle].
  final Win95Style? style;

  /// Whether the highlighted row has the dotted line of the focus, as in a list
  /// without a field to type in.
  final bool dotted;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.listStyle], states);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final touched = Win95Theme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final text = win95Label(
      context,
      Text(label),
      style: words,
      color: disabled
          ? c.disabledText
          : look.foregroundColor ?? (lit ? c.onSelection : c.fieldText),
    );
    final picture = icon;
    return Win95Paint(
      painter: (canvas) {
        if (!lit || disabled) return;
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.selection);
        if (dotted) canvas.dots(0, 0, w, h, c.focusOnSelection);
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            grid.size(picture == null ? 13 : 17),
            RawTapTargets.of(context).sizeOn().height,
          ),
        ),
        child: win95Padding(
          context,
          picture == null
              ? text
              : Win95Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: win95Beside(
                    context,
                    ExcludeSemantics(child: picture),
                    text,
                    words,
                    gap: touched ? 8 : 4,
                  ),
                ),
          // Under the text of the field.
          start: !touched
              ? 2
              : picture == null
              ? 11
              : 5,
          end: 2,
        ),
      ),
    );
  }
}
