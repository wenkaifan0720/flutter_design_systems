import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Sends the text of the field in [child] when the user presses Enter on a
/// keyboard; Shift+Enter starts a new line.
///
/// The on-screen keyboard of a phone always starts a new line. With
/// [sendOnEnter] false, only Ctrl+Enter or Cmd+Enter sends.
///
/// ```dart
/// RawEnterToSend(
///   controller: draft,
///   onSend: send,
///   child: RawTextField(controller: draft, maxLines: null),
/// )
/// ```
class RawEnterToSend extends StatelessWidget {
  /// Calls [onSend] when Enter is pressed in [child].
  const RawEnterToSend({
    super.key,
    required this.controller,
    required this.onSend,
    this.sendOnEnter = true,
    required this.child,
  });

  /// The controller of the text field.
  final TextEditingController controller;

  /// Called to send the text, also when it is empty.
  final VoidCallback onSend;

  /// Whether Enter sends. When false it starts a new line.
  final bool sendOnEnter;

  /// The text field.
  final Widget child;

  KeyEventResult _onKeyEvent(BuildContext context, KeyEvent event) {
    if (event is KeyUpEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    final composing = controller.value.composing;
    final keys = HardwareKeyboard.instance;
    if ((composing.isValid && !composing.isCollapsed) ||
        keys.isShiftPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final asked = keys.isControlPressed || keys.isMetaPressed;
    if (!asked && !(sendOnEnter && _hasKeys(context))) {
      return KeyEventResult.ignored;
    }
    // Held down it sends once.
    if (event is KeyDownEvent) onSend();
    return KeyEventResult.handled;
  }

  // Whether the key was pressed on a real keyboard. An iPhone's own keyboard
  // sends no keys to an app; an Android phone's may, while it is up. In a
  // phone's browser the two can't be told apart.
  static bool _hasKeys(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => !kIsWeb,
    TargetPlatform.android =>
      !kIsWeb && View.of(context).viewInsets.bottom == 0,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.fuchsia => true,
  };

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: (_, event) => _onKeyEvent(context, event),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onSend', onSend))
      ..add(
        FlagProperty(
          'sendOnEnter',
          value: sendOnEnter,
          ifFalse: 'sendOnEnter: false',
        ),
      );
  }
}
