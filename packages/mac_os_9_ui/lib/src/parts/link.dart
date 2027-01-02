import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// Underlined words that lead to another page.
///
/// It stands on its own, or in a sentence:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     text: 'Read the ',
///     children: [
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: MacOs9Link(onPressed: open, child: const Text('guide')),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Buttons}
class MacOs9Link extends StatelessWidget {
  /// Leads somewhere with a press on [child].
  const MacOs9Link({
    super.key,
    required this.onPressed,
    required this.child,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Called with a press. Null switches the link off.
  final VoidCallback? onPressed;

  /// The text, usually a [Text].
  final Widget child;

  /// What screen readers say instead of the text.
  final String? semanticLabel;

  /// The focus of the link.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it appears.
  final bool autofocus;

  /// Tells an app the states of the link.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.linkStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle];
    // In a sentence the sentence scales it, and it is no higher than the line.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) =>
            MacOs9StyleOf(layers, states).mouseCursor ??
            (states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click),
      ),
      builder: (context, own, _) {
        final states = macOs9Shown(context, own);
        final look = MacOs9StyleOf(layers, states);
        final ink = states.contains(WidgetState.disabled)
            ? c.disabledText
            : look.foregroundColor ??
                  (states.contains(WidgetState.pressed)
                      ? c.error
                      : c.isDark
                      ? c.accent.light
                      : c.accent.deep);
        final line = TextStyle(
          decoration: TextDecoration.underline,
          decorationColor: ink,
        );
        return MacOs9Paint(
          painter: (canvas) {
            if (look.backgroundColor case final color?) {
              canvas.rect(0, 0, canvas.width, canvas.height, color);
            }
            if (states.contains(WidgetState.focused)) {
              macOs9FocusLines(
                canvas,
                0,
                1,
                canvas.width,
                canvas.height - 2,
                c.focus,
              );
            }
          },
          child: inSentence
              ? DefaultTextStyle.merge(
                  style: look.text(line).copyWith(color: ink),
                  child: child,
                )
              : macOs9Label(
                  child,
                  style: look.text(theme.textTheme.body).merge(line),
                  color: ink,
                  maxLines: null,
                ),
        );
      },
    );
    return inSentence
        ? MediaQuery.withNoTextScaling(child: link)
        : RawTapTargetPadding(
            alignment: AlignmentDirectional.centerStart,
            child: link,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
    );
  }
}
