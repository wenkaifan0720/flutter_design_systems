// How Fluent 2's parts keep a state's signal under an app's style.
import 'package:flutter/widgets.dart';

import '../component_themes.dart' show Fluent2Style;
import '../styled.dart';

/// Whether a part in [states] keeps its own state colour (an error's, a
/// disabled part's) under [layers]: true when [states] holds an error or a
/// disabled state and [slot] reads the same without it. Such a plain value
/// (a `side` given for every state) sets the width and the shape the state
/// draws, as Material's InputDecorator draws its error colour on an app's
/// plain border; a value the app gives that state alone (a
/// WidgetStateProperty) replaces the colour.
bool fluent2KeepsSignal(
  List<Fluent2Style?> layers,
  Set<WidgetState> states,
  Object? Function(Fluent2StyleOf look) slot,
) {
  if (!states.contains(WidgetState.error) &&
      !states.contains(WidgetState.disabled)) {
    return false;
  }
  final calm = {...states}
    ..remove(WidgetState.error)
    ..remove(WidgetState.disabled);
  return slot(Fluent2StyleOf(layers, states)) ==
      slot(Fluent2StyleOf(layers, calm));
}

/// Whether [look] keeps its state's own border colour ([fluent2KeepsSignal]
/// over the style's side and edge colour).
bool fluent2KeepsBorder(Fluent2StyleOf look) => fluent2KeepsSignal(
  look.layers,
  look.states,
  (s) => (s.side?.color, s.sideColor),
);

/// The border a part draws under [look]: the style's `side`, else its `edge`
/// colour, else [own], at [width]. In an error or a disabled state [own]'s
/// colour stays on an app's plain side, at that side's width
/// ([fluent2KeepsBorder]).
BorderSide fluent2StateBorder(Fluent2StyleOf look, Color own, double width) {
  final side = look.side;
  if (fluent2KeepsBorder(look)) {
    return side == null
        ? BorderSide(color: own, width: width)
        : side.copyWith(color: own);
  }
  return side ?? BorderSide(color: look.sideColor ?? own, width: width);
}
