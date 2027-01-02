import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Underlined words that open something, such as a page.
///
/// ```dart
/// Win95Link(onPressed: openGuide, child: const Text('Read the guide'))
/// ```
///
/// {@category Buttons}
class Win95Link extends StatelessWidget {
  /// A link with the text [child].
  const Win95Link({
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

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.linkStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The text, in one line.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle];
    return RawTapTargetPadding(
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.link,
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: WidgetStateMouseCursor.resolveWith(
          (states) =>
              Win95StyleOf(layers, states).mouseCursor ??
              (states.contains(WidgetState.disabled)
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click),
        ),
        builder: (context, states, _) {
          final look = Win95StyleOf(layers, states);
          final words = look.text(theme.textTheme.body);
          final color =
              look.foregroundColor ??
              (states.contains(WidgetState.disabled)
                  ? c.disabledText
                  : states.contains(WidgetState.pressed)
                  ? c.error
                  : c.link);
          final height = win95LineOf(context, words);
          final (above, below) = win95RoomAbout(context, height, 0, 0);
          final line = above + win95BaselineOf(context, words) + 1;
          final times = win95TimesOf(context, words);
          return Win95Paint(
            foregroundPainter: (canvas) {
              canvas.rect(1, line, canvas.width - 2, times, color);
              if (states.contains(WidgetState.focused)) {
                canvas.dots(0, above, canvas.width, height, c.text);
              }
            },
            child: win95Padding(
              context,
              win95Label(context, child, style: words, color: color),
              start: 1,
              top: above,
              end: 1,
              bottom: below,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
