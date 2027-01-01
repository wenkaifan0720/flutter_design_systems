// A focused part that cannot lift off its row pops inside it.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../ink.dart' show ComicFocusForm;
import '../theme.dart' show ComicTheme;

/// Tells [child] that it touches its neighbours, as the rows of a tree do. Its
/// focus then shows inside its outline.
class ComicPopInside extends InheritedWidget {
  /// Creates a [ComicPopInside].
  const ComicPopInside({super.key, required super.child});

  /// Whether [context] is inside a [ComicPopInside].
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ComicPopInside>() != null;

  @override
  bool updateShouldNotify(ComicPopInside oldWidget) => false;
}

/// How far a component moves up when it has the keyboard focus, in a theme with
/// the depth 1.
const double comicFocusLift = 2;

/// How far a component with a solid shadow, such as a button, moves up when it
/// has the keyboard focus, in a theme with the depth 1.
const double comicPrintedFocusLift = 4;

/// [list], moved as far as the focused [field], so that both stay aligned.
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

/// How the list of a field with suggestions opens and closes, as a popover.
const RawMotion comicListMotion = RawMotion.spring(
  dampingRatio: 1,
  stiffness: 1400,
);

/// [list], the list of a field with suggestions, as far as it is open: a short pop from the field, opaque from the first
/// frame.
class ComicListPop extends StatelessWidget {
  /// Creates a [ComicListPop].
  const ComicListPop({super.key, required this.child});

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Of a list of mentions, else of a combobox or a tag input.
    final place = RawMentions.placeOf(context);
    final side = place?.side ?? RawCombobox.sideOf(context);
    return ScaleTransition(
      scale: Tween<double>(
        begin: .92,
        end: 1,
      ).animate(place?.animation ?? RawCombobox.animationOf(context)),
      alignment: side == RawPopoverSide.above
          ? Alignment.bottomCenter
          : Alignment.topCenter,
      child: child,
    );
  }
}
