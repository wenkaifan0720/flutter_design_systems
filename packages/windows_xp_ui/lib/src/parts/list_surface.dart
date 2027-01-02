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

/// The surface of a list that opens from a field: white in a black line.
class WinXpListSurface extends StatelessWidget {
  /// A frame round [child].
  const WinXpListSurface({super.key, required this.child, this.style});

  /// The list.
  final Widget child;

  /// Its style, over [WinXpThemeData.listStyle].
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final look = WinXpStyleOf([style, theme.listStyle], const {});
    return WinXpPaint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.field,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.text),
      child: Padding(
        padding: EdgeInsets.all(WinXpGrid.of(context).unit),
        child: Builder(
          builder: (context) => WinXpDotOrigin(control: context, child: child),
        ),
      ),
    );
  }
}

/// A row of a [WinXpListSurface]: one line of text, as high as that; with a finger
/// high enough to press.
class WinXpListRow extends StatelessWidget {
  /// A row with [label].
  const WinXpListRow({
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.style,
  });

  /// The text.
  final String label;

  /// A picture before it.
  final Widget? icon;

  /// The states it shows. Under the pointer or the keys it is highlighted.
  final Set<WidgetState> states;

  /// Its style, over [WinXpThemeData.listStyle].
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.listStyle], states);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final touched = WinXpTheme.isTouched(context);
    final words = look.text(theme.textTheme.body);
    final text = winXpLabel(
      context,
      Text(label),
      style: words,
      color: disabled
          ? c.disabledText
          : look.foregroundColor ?? (lit ? c.onSelection : c.fieldText),
    );
    final picture = icon;
    return WinXpPaint(
      painter: (canvas) {
        if (!lit || disabled) return;
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, look.backgroundColor ?? c.selection);
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(
            grid.size(picture == null ? 13 : 17),
            RawTapTargets.of(context).sizeOn().height,
          ),
        ),
        child: winXpPadding(
          context,
          picture == null
              ? text
              : WinXpAlign(
                  alignment: AlignmentDirectional.centerStart,
                  child: winXpBeside(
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
