// A focused part that cannot lift off its row pops inside it.
import 'package:flutter/widgets.dart';

import '../ink.dart' show ComicFocusForm;
import '../theme.dart' show ComicTheme;

/// Marks [child] as a row standing edge to edge with its neighbours (a tree's row, a swipe row's plate): a focus pop
/// there cannot lift over them, so the part's print shows inside its outline instead.
class ComicPopInside extends InheritedWidget {
  /// Creates a [ComicPopInside].
  const ComicPopInside({super.key, required super.child});

  /// Whether [context] stands inside a [ComicPopInside].
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicPopInside>() != null;

  @override
  bool updateShouldNotify(ComicPopInside oldWidget) => false;
}

/// How far a part lifts up and to the start under the keyboard's focus, off its print, in logical pixels, at a theme's
/// depth of 1.
const double comicFocusLift = 2;

/// Wraps the list a person types for in a focused field (a combobox's, a multi-select's): the field's surface stands
/// [comicFocusLift] toward the start while it has the focus, and the list starts on the part as drawn, its words on
/// the field's. It keeps its height: the part's print stands under the part.
Widget comicListOnLiftedField(BuildContext field, Widget list) {
  if (ComicPopInside.of(field)) return list;
  final t = ComicTheme.of(field);
  if (t.focusForm == ComicFocusForm.ring) return list;
  final direction = Directionality.maybeOf(field) ?? TextDirection.ltr;
  return Transform.translate(
    offset: Offset(-t.print.step(comicFocusLift * t.depth, direction).dx, 0),
    child: list,
  );
}
