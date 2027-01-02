import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small push button with an icon and no text.
///
/// Give it a [semanticLabel], and a [Win95Tooltip] where a mouse is used.
///
/// ```dart
/// Win95IconButton(
///   icon: const Win95Icon(Win95Icons.add),
///   semanticLabel: 'New task',
///   onPressed: add,
/// )
/// ```
///
/// {@category Buttons}
class Win95IconButton extends StatelessWidget {
  /// A button with [icon].
  const Win95IconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon, 16 pixels wide and high. It grows with the text.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `minimumSize` and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final layers = [style, theme.buttonStyle];
    final open = Win95Opened.of(context);
    final times = win95TimesOf(context, theme.textTheme.body);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) {
          final look = Win95StyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = open || states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final picture = Win95Align(
            child: win95Icon(context, icon, times: times, disabled: disabled),
          );
          final own = Win95StyleOf([style], states).pixelMinimumSize(grid);
          return Win95Paint(
            // Seven or eight pixels round the icon with a finger, three with a
            // mouse.
            minSize:
                own ??
                (touched
                    ? (16 + 16 * times, 14 + 16 * times)
                    : (7 + 16 * times, 6 + 16 * times)),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas
                ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
                ..edge(pressed ? Win95Edge.pressed : Win95Edge.button, c);
              if (focused) canvas.dots(3, 3, w - 6, h - 6, c.text);
            },
            child: pressed ? win95Shift(context, 1, 1, picture) : picture,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
