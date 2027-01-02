import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Underlined words that open something, such as a page.
///
/// ```dart
/// MacOsXLink(onPressed: openGuide, child: const Text('Read the guide'))
/// ```
///
/// {@category Buttons}
class MacOsXLink extends StatelessWidget {
  /// A link with the text [child].
  const MacOsXLink({
    super.key,
    required this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.linkStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final MacOsXStyle? style;

  /// The text, in one line.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle];
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.link,
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        excludeSemantics: semanticLabel != null,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (states) =>
              RawStyleOf(layers, states).mouseCursor ??
              (states.contains(WidgetState.disabled)
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click),
        ),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          final color = macOsXInk(
            look.foregroundColor ??
                (states.contains(WidgetState.pressed) ? c.error : c.link),
            disabled: states.contains(WidgetState.disabled),
          );
          return MacOsXPaint(
            painter: (canvas) {
              if (!states.contains(WidgetState.focused)) return;
              final Size(:width, :height) = canvas.size;
              canvas.ring(
                -2,
                0,
                width + 4,
                height,
                MacOsXRing(c.focus, radius: 3),
              );
            },
            child: macOsXLabel(
              child,
              style: theme.textTheme.body
                  .merge(look.textStyle)
                  .copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: color,
                  ),
              color: color,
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
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
