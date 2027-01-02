import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'looks.dart';

/// A field with a value that can't be typed, and the button that opens its list.
class WinXpSelectFace extends StatelessWidget {
  /// A field with [label].
  const WinXpSelectFace({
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
  final List<WinXpStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final icon = this.icon;
    final look = WinXpStyleOf(layers, states);
    final disabled = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused) && !isOpen;
    final words = look.text(theme.textTheme.body);
    final touched = WinXpTheme.isTouched(context);
    final (above, below) = winXpRoomAbout(
      context,
      winXpLineOf(context, words),
      4,
      4,
    );
    final times = winXpTimesOf(context, words);
    final button = winXpArrowWidth(context, words);
    final text = winXpLabel(
      context,
      Text(label ?? ''),
      style: words,
      color: disabled
          ? c.disabledText
          : focused
          ? c.onSelection
          : look.foregroundColor ?? c.fieldText,
    );
    return WinXpPaint(
      minSize: look.pixelMinimumSize(grid) ?? (button + 22, 21),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        winXpFieldBox(
          canvas,
          c,
          button: button + 2,
          disabled: disabled,
          surface: look.backgroundColor,
        );
        if (focused) canvas.rect(3, 3, w - button - 8, h - 6, c.selection);
      },
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child: winXpPadding(
              context,
              icon == null
                  ? text
                  : winXpBeside(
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
              end: button + 4,
              bottom: below,
            ),
          ),
          PositionedDirectional(
            top: grid.size(2),
            bottom: grid.size(2),
            end: grid.size(2),
            width: grid.size(button),
            child: WinXpArrowFace(
              arrow: WinXpArrow.open,
              times: times,
              states: states,
            ),
          ),
        ],
      ),
    );
  }
}
