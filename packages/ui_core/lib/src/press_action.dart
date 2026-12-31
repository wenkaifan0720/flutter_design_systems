import 'package:flutter/widgets.dart';

import 'internal/held_key.dart';

/// The action of a control that Enter or Space presses: it presses once, however
/// long the key is held.
///
/// Take it for a control that you build with a [FocusableActionDetector] of your
/// own rather than with `RawButton`, which does the same. Flutter's own actions
/// run again with each repeat of a held key, so that a form is sent ten times.
///
/// ```dart
/// FocusableActionDetector(
///   actions: {
///     ActivateIntent: RawPressAction<ActivateIntent>(send),
///     // Enter in a browser.
///     ButtonActivateIntent: RawPressAction<ButtonActivateIntent>(send),
///   },
///   child: face,
/// );
/// ```
///
/// The repeats are the control's too: they press or scroll nothing round it. In
/// [RawStepButtons] they press again.
///
/// {@category Accessibility}
class RawPressAction<T extends Intent> extends ContextAction<T> {
  /// Creates the action, which calls [onPressed].
  RawPressAction(this.onPressed) {
    RawHeldKey.listen();
  }

  /// What a press does.
  final VoidCallback onPressed;

  @override
  Object? invoke(T intent, [BuildContext? context]) {
    if (!RawHeldKey.repeats ||
        context != null && RawStepButtons._isIn(context)) {
      onPressed();
    }
    return null;
  }
}

/// Round the plus and the minus of a stepper, or other buttons that go one step
/// further with each press: Space or Enter held down presses them again and
/// again, with each repeat of the key. Any other button acts once.
///
/// It is for buttons that can have the focus. A `RawNumberField` has the arrow
/// keys and needs none.
///
/// ```dart
/// RawStepButtons(
///   child: Row(children: [minus, Text('$guests'), plus]),
/// );
/// ```
///
/// {@category Forms & fields}
class RawStepButtons extends InheritedWidget {
  /// Creates it round the buttons in [child].
  const RawStepButtons({super.key, required super.child});

  static bool _isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RawStepButtons>() != null;

  @override
  bool updateShouldNotify(RawStepButtons oldWidget) => false;
}
