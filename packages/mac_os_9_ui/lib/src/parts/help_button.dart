import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// A small button with a question mark, which opens the help for a dialog. It
/// stands in the lower corner at the start, among the
/// [MacOs9Dialog.leadingActions].
///
/// ```dart
/// MacOs9HelpButton(onPressed: openHelp)
/// ```
///
/// {@category Buttons}
class MacOs9HelpButton extends StatelessWidget {
  /// A button that calls [onPressed].
  const MacOs9HelpButton({
    super.key,
    required this.onPressed,
    this.semanticLabel = 'Help',
    this.focusNode,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  static final MacOs9Picture _rest = MacOs9Picture(const [
    '666666666666666666665',
    '6cccccccccccccccccca3',
    '6cffffffffffffffffc73',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cfccccccccccccccc973',
    '6cc999999999999999973',
    '6a7777777777777777773',
    '533333333333333333333',
  ]);

  static final MacOs9Picture _pressed = MacOs9Picture(const [
    '111111111111111111112',
    '144444444444444444474',
    '1466666666666666668b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1468888888888888889b4',
    '1489999999999999999b4',
    '17bbbbbbbbbbbbbbbbbb4',
    '244444444444444444444',
  ]);

  static final MacOs9Picture _off = MacOs9Picture(const [
    'aaaaaaaaaaaaaaaaaaaaa',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'addddddddddddddddddd9',
    'a99999999999999999999',
  ]);

  // A question mark in a ring.
  static final MacOs9Picture _sign = MacOs9Picture(const [
    '.....IIIII.....',
    '...III...III...',
    '..I.........I..',
    '.II..IIIII..II.',
    '.I..III.III..I.',
    'I.......III...I',
    'I......III....I',
    'I.....III.....I',
    'I.....II......I',
    'I.............I',
    '.I....III....I.',
    '.II...III...II.',
    '..III.....III..',
    '....IIIIIII....',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final times = macOs9TimesOf(context, theme.textTheme.body);
    return RawTapTargetPadding(
      // In line with what is above it in a dialog.
      alignment: AlignmentDirectional.centerStart,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        focusNode: focusNode,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, own, _) {
          final states = macOs9Shown(context, own);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          return MacOs9Paint(
            size: (21 * times, 20 * times),
            painter: (canvas) {
              if (states.contains(WidgetState.focused)) {
                macOs9FocusLines(
                  canvas,
                  0,
                  0,
                  canvas.width,
                  canvas.height,
                  c.focus,
                );
              }
              canvas.picture(
                disabled
                    ? _off
                    : pressed
                    ? _pressed
                    : _rest,
                0,
                0,
                c,
                times: times,
                directional: true,
              );
              canvas.picture(
                _sign,
                3 * times,
                3 * times,
                c,
                times: times,
                directional: true,
                color: disabled ? c.disabledText : c.text,
              );
            },
          );
        },
      ),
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
