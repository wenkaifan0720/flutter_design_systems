import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';

/// A field with a value that can't be typed, and the button that opens its list.
class Win95SelectFace extends StatelessWidget {
  /// A field with [label].
  const Win95SelectFace({
    super.key,
    required this.label,
    required this.isOpen,
    required this.states,
    required this.layers,
    this.icon,
  });

  /// The value as text; null for none.
  final String? label;

  /// A picture before it.
  final Widget? icon;

  /// Whether its list is open.
  final bool isOpen;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Its styles, the first one over the others.
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final icon = this.icon;
    final look = Win95StyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused) && !isOpen;
    final words = look.text(theme.textTheme.body);
    final touched = Win95Theme.isTouched(context);
    final (above, below) = win95RoomAbout(
      context,
      win95LineOf(context, words),
      4,
      4,
    );
    final times = win95TimesOf(context, words);
    final button = win95ArrowWidth(context, words);
    final text = win95Label(
      context,
      Text(label ?? ''),
      style: words,
      color: disabled
          ? c.disabledText
          : focused
          ? c.onSelection
          : look.foregroundColor ?? c.fieldText,
    );
    return Win95Paint(
      minSize: look.pixelMinimumSize(grid) ?? (button + 22, 21),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(
            0,
            0,
            w,
            h,
            look.backgroundColor ?? (disabled ? c.face : c.field),
          )
          ..edge(Win95Edge.field, c);
        if (focused) {
          canvas
            ..rect(3, 3, w - button - 6, h - 6, c.selection)
            ..dots(
              3,
              3,
              w - button - 6,
              h - 6,
              c.darkShadow,
              c.focusOnSelection,
            );
        }
      },
      child: Stack(
        children: [
          // All the room there is; as wide as its words where that has no end, as
          // in a row.
          Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: win95Padding(
              context,
              icon == null
                  ? text
                  : win95Beside(
                      context,
                      ExcludeSemantics(child: icon),
                      text,
                      words,
                      gap: touched ? 8 : 4,
                    ),
              start: !touched
                  ? 4
                  : icon == null
                  ? 12
                  : 6,
              top: above,
              end: button + (touched ? 10 : 4),
              bottom: below,
            ),
          ),
          PositionedDirectional(
            top: grid.size(2),
            bottom: grid.size(2),
            end: grid.size(2),
            width: grid.size(button),
            child: Win95ArrowFace(
              arrow: win95ArrowFor(context),
              times: times,
              states: states.difference({if (!isOpen) WidgetState.hovered}),
            ),
          ),
        ],
      ),
    );
  }
}
