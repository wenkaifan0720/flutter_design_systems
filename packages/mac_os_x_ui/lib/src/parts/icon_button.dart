import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A round button with a sign, such as the way back in a tool bar.
///
/// ```dart
/// MacOsXIconButton(
///   semanticLabel: 'Back',
///   onPressed: goBack,
///   child: const MacOsXIcon(MacOsXIcons.back),
/// )
/// ```
///
/// {@category Controls}
class MacOsXIconButton extends StatelessWidget {
  /// A button that shows [child].
  const MacOsXIconButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    required this.child,
  });

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOsXThemeData.iconButtonStyle].
  ///
  /// Uses only `foregroundColor` and `mouseCursor`.
  final MacOsXStyle? style;

  /// The sign, usually a [MacOsXIcon].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.iconButtonStyle];
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          return MacOsXPaint(
            minSize: Size(
              math.max(22 * scale, MacOsXTheme.isTouched(context) ? 40 : 0),
              21 * scale,
            ),
            painter: (canvas) {
              final width = canvas.size.width, height = canvas.size.height;
              canvas.gel(
                0,
                0,
                width,
                height,
                MacOsXGelLook(
                  pressed ? MacOsXGels.round.held : MacOsXGels.round,
                  scale: scale,
                  opacity: disabled ? .5 : 1,
                ),
              );
              if (states.contains(WidgetState.focused)) {
                canvas.ring(
                  0,
                  0,
                  width,
                  height,
                  MacOsXRing(
                    theme.colors.focus,
                    radius: height / 2,
                    scale: scale,
                  ),
                );
              }
            },
            child: MacOsXMiddle(
              child: SizedBox.square(
                dimension: (MacOsXTheme.isTouched(context) ? 13.4 : 16) * scale,
                child: FittedBox(
                  child: macOsXLabel(
                    child,
                    style: theme.textTheme.body,
                    color: macOsXInk(
                      look.foregroundColor ?? theme.colors.text,
                      disabled: disabled,
                    ),
                  ),
                ),
              ),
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
