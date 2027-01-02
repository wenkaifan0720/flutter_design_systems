import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';

/// A small push button with an icon and no text.
///
/// Give it a [semanticLabel], and a [WinXpTooltip] where a mouse is used.
///
/// ```dart
/// WinXpIconButton(
///   icon: const WinXpIcon(WinXpIcons.add),
///   semanticLabel: 'New task',
///   onPressed: add,
/// )
/// ```
///
/// {@category Buttons}
class WinXpIconButton extends StatelessWidget {
  /// A button with [icon].
  const WinXpIconButton({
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

  /// Its style, over [WinXpThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `minimumSize` and `mouseCursor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final layers = [style, theme.buttonStyle];
    final open = WinXpOpened.of(context);
    final times = winXpTimesOf(context, theme.textTheme.body);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) {
          final look = WinXpStyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = open || states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final picture = WinXpAlign(
            child: winXpIcon(context, icon, times: times, disabled: disabled),
          );
          final own = WinXpStyleOf([style], states).pixelMinimumSize(grid);
          return WinXpFocusDots(
            focused: focused,
            builder: (context, dots) => WinXpPaint(
              // Twelve pixels round the icon with a finger, four with a mouse.
              minSize:
                  own ??
                  (touched
                      ? (24 + 16 * times, 24 + 16 * times)
                      : (8 + 16 * times, 7 + 16 * times)),
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                final face = winXpButtonLook(
                  c,
                  disabled: disabled,
                  pressed: pressed,
                  ring: disabled
                      ? WinXpRing.none
                      : states.contains(WidgetState.hovered)
                      ? WinXpRing.hover
                      : focused
                      ? WinXpRing.accent
                      : WinXpRing.none,
                  surface: look.backgroundColor,
                );
                canvas.surface(face);
                if (!dots) return;
                canvas.dots(
                  3,
                  3,
                  w - 6,
                  h - 6,
                  (x, y) => winXpDotOn(face.colorAt(x, y, w, h, c.face)),
                );
              },
              child: picture,
            ),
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
