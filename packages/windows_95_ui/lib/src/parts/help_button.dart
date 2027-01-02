import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import 'common.dart';
import 'icon_button.dart';

/// A small button with a question mark, which opens the help for what is beside
/// it. For a whole dialog there is [Win95Dialog.onHelp].
///
/// ```dart
/// Win95HelpButton(onPressed: openHelp)
/// ```
///
/// {@category Buttons}
class Win95HelpButton extends StatelessWidget {
  /// A button that calls [onPressed].
  const Win95HelpButton({
    super.key,
    required this.onPressed,
    this.semanticLabel = 'Help',
    this.focusNode,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader, in the language of the app.
  final String semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  // The question mark at the end of a title bar, at the size of an icon.
  static final Win95Bitmap _sign = Win95Bitmap(const [
    '.#####.',
    '##...##',
    '##...##',
    '....##.',
    '...##..',
    '...##..',
    '.......',
    '...##..',
    '...##..',
  ]);

  @override
  Widget build(BuildContext context) => Win95IconButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    focusNode: focusNode,
    icon: Builder(
      builder: (context) {
        final color = Win95IconColor.of(context);
        return Win95Paint(
          size: (16, 16),
          painter: (canvas) => canvas.bitmap(_sign, 4, 3, color),
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel));
  }
}
