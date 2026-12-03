import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart' show Fluent2FocusRing;

/// A labelled choice's face (a check box's, a radio's or a switch's
/// indicator with its words) at its own width at the start of its row, the
/// keyboard's focus ring round the whole of it while [focused], as Fluent
/// React's focus outline wraps the control's root.
class Fluent2ChoiceFace extends StatelessWidget {
  /// [child] ringed while [focused].
  const Fluent2ChoiceFace({
    required this.child,
    required this.focused,
    super.key,
  });

  /// The face: the indicator in its room and the words.
  final Widget child;

  /// Whether the keyboard's focus is on the control.
  final bool focused;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        if (focused)
          const Positioned.fill(
            child: IgnorePointer(child: Fluent2FocusRing()),
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('focused', value: focused, ifTrue: 'focused'));
  }
}
