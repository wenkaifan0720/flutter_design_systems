import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

/// Gives the keyboard's focus to what opens now, at [inside], once it is there and [may] still have it: to a field in it that asks for it
/// (EditableText.autofocus); else to its first stop where a key opened it ([keyed]), or the first that isn't in a [NeverFirst]; else to all of it,
/// so that no ring shows for a finger or before anything was pressed.
///
/// A field that comes first in it isn't given it unasked on a phone or an iPad, where that would bring the on-screen keyboard up; on a Mac
/// ([desk]) it is, as in AppKit. Told before ui_core's popover opens, which gives it to the first stop when nothing inside has it by then.
void enter(
  FocusNode inside, {
  required bool Function() may,
  required bool keyed,
  required bool desk,
  int tries = 3,
}) => SchedulerBinding.instance
  ..addPostFrameCallback((_) {
    if (!may()) return;
    final context = inside.context;
    if (context == null) {
      if (tries > 0) {
        enter(inside, may: may, keyed: keyed, desk: desk, tries: tries - 1);
      }
      return;
    }
    FocusManager.instance.applyFocusChangesIfNeeded();
    final now = FocusManager.instance.primaryFocus;
    if (now != inside && inside.hasFocus && isField(now)) return;
    for (final node in inside.traversalDescendants) {
      if (_field(node)?.widget.autofocus ?? false) return node.requestFocus();
    }
    // As Tab would find it, in reading order.
    var first =
        (FocusTraversalGroup.maybeOf(context) ?? ReadingOrderTraversalPolicy())
            .findFirstFocus(inside, ignoreCurrentFocus: true);
    if (NeverFirst._has(first)) {
      first = inside.traversalDescendants
          .where((node) => !NeverFirst._has(node))
          .firstOrNull;
    }
    (first != null &&
                first.ancestors.contains(inside) &&
                (keyed || desk && isField(first))
            ? first
            : inside)
        .requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  })
  ..ensureVisualUpdate();

/// Round a stop that the keyboard never starts on ([enter]), as a red answer: a key that opens what it lies in and is pressed once more would
/// do it. Tab and the arrows reach it.
class NeverFirst extends InheritedWidget {
  /// Round [child].
  const NeverFirst({super.key, required super.child});

  static bool _has(FocusNode? node) =>
      node?.context?.getInheritedWidgetOfExactType<NeverFirst>() != null;

  @override
  bool updateShouldNotify(NeverFirst old) => false;
}

/// Hears whether what was pressed last was a key: `value` says. A press gives the focus to a button too, so that what has it doesn't tell.
RawFocusShown hearKeys() => RawFocusShown((_) {})..onFocusChange(true);

/// What has the keyboard on the page, for a Mac's menu that opens now, which gives it back by [giveBack] as it closes: a Mac's menu never takes
/// it from there. Null when nothing has.
FocusNode? keyboardNow() => switch (FocusManager.instance.primaryFocus) {
  FocusScopeNode() || null => null,
  final now => now,
};

/// Gives the keyboard back to [node], if that is still there. Before the menu closes, which else gives it to its button.
void giveBack(FocusNode? node) {
  if (node?.context == null || !node!.canRequestFocus) return;
  node.requestFocus();
  FocusManager.instance.applyFocusChangesIfNeeded();
}

/// The field in [inside] that the keyboard goes to first: one that asks for it (EditableText.autofocus), else the first of them.
FocusNode? firstField(FocusNode inside) {
  final fields = inside.traversalDescendants.where(isField);
  return fields.where((e) => _field(e)!.widget.autofocus).firstOrNull ??
      fields.firstOrNull;
}

/// Whether [node] is a text field's.
bool isField(FocusNode? node) => _field(node) != null;

EditableTextState? _field(FocusNode? node) =>
    node?.context?.findAncestorStateOfType<EditableTextState>();

/// Whether what opens now was pressed while the field at [now] has the on-screen keyboard. A key, or a screen reader, which has to come into
/// what opens, are as without one.
bool typesOnScreen(BuildContext context, FocusNode? now) =>
    View.of(context).viewInsets.bottom > 0 &&
    HardwareKeyboard.instance.logicalKeysPressed.isEmpty &&
    !MediaQuery.accessibleNavigationOf(context) &&
    isField(now);
