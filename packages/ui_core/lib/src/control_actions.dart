import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'internal/row_actions.dart';

/// Gives a control something more that a screen reader can do with it, such as
/// a row that also has a menu when it is held.
///
/// The control in [child] keeps its one node, with its name and its tap, and
/// has [onLongPress] and [actions] there too. The control is the `RawButton`
/// that fills more than half of [child], or all that a screen reader finds
/// there; a small button beside it stays a control of its own. Without such a
/// control all of [child] is one node with its text, and has them.
///
/// It only adds to what a screen reader can do. The gesture itself is yours.
///
/// ```dart
/// RawControlActions(
///   onLongPress: () => debugPrint('the menu opens'),
///   onLongPressHint: 'Show menu',
///   actions: {
///     const CustomSemanticsAction(label: 'Copy'): () => debugPrint('copied'),
///   },
///   child: RawButton(
///     onPressed: () => debugPrint('opened'),
///     builder: (context, states, child) => child!,
///     child: const Text('Canal path'),
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawControlActions extends StatelessWidget {
  /// Adds [onLongPress] and [actions] to the control in [child].
  const RawControlActions({
    super.key,
    this.onLongPress,
    this.onLongPressHint,
    this.actions = const {},
    required this.child,
  });

  /// What a long press by a screen reader does. A control that has a long press
  /// of its own keeps that. VoiceOver on iOS has none, so what a menu offers
  /// belongs in [actions] too.
  final VoidCallback? onLongPress;

  /// What a screen reader says that the long press does, such as "Show menu".
  /// Android says it.
  final String? onLongPressHint;

  /// What else can be done, by name. [CustomSemanticsAction] is in
  /// `package:flutter/semantics.dart`.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// What the control is in. With another [RawControlActions] in it the control
  /// has what both do.
  final Widget child;

  @override
  Widget build(BuildContext context) => RowActions(
    onLongPress: onLongPress,
    onLongPressHint: onLongPressHint,
    actions: actions,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(
        StringProperty('onLongPressHint', onLongPressHint, defaultValue: null),
      )
      ..add(
        IterableProperty<String>('actions', [
          for (final a in actions.keys) a.label ?? '',
        ], ifEmpty: null),
      );
  }
}
