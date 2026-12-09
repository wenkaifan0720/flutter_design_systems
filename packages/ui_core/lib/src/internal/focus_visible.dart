/// Whether a part with the focus paints it, as a browser's `:focus-visible`
/// decides: shown after a key, hidden after a press of a pointer (a mouse, a
/// finger, a pen) or a tap or a focus that reaches the app as a semantics
/// action with no key held (a click on the web with semantics on, which
/// focuses the pressed control's node before the press reaches the app; a
/// screen reader's), until the next key. Focus that ui_core or the app moves
/// (a dialog's safe action, a popover's first control, a closed surface
/// giving it back) shows as the last input decides, so a surface a pointer
/// opened shows no focus until a key is pressed, and one the keyboard opened
/// shows it at once. An app that sets
/// [FocusHighlightStrategy.alwaysTraditional] shows focus whatever the
/// input, as Flutter's own widgets do.
///
/// And how the focus arrived ([RawFocusArrival]): from the keyboard, from a
/// pointer, or given back as what held it closed or went (a dialog's route,
/// Flutter's or ui_core's, a popover, a removed control). A tip shows for
/// the keyboard's arrival alone, and a field's list opens for no focus
/// given back. Inside ui_core; a design system's own pressable takes
/// `RawFocusShown` (focus_shown.dart), which reads it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'quiet_focus.dart';
import 'range_cursor.dart';

/// How the primary focus arrived.
enum RawFocusArrival {
  /// The keyboard moved it, or moved last: a Tab, an arrow, a key that
  /// opened a surface that took it.
  keyboard,

  /// A pointer moved it, or moved last: a press, a tap, a click on the web
  /// (its semantics focus).
  pointer,

  /// It was given back: what held it closed or went (a route popped, a
  /// popover closed, the control was removed), whatever moved last.
  restore,
}

/// The last input's word on whether focus is shown.
abstract final class RawFocusVisible {
  // What hears the input now: started by the first part to hold it, gone
  // with the last to let go.
  static RawFocusHearing? _hearing;
  static final ObserverList<VoidCallback> _listeners =
      ObserverList<VoidCallback>();

  // What the input said, kept for each focus manager (each test has its
  // own): a manager met for the first time starts with focus shown, from
  // the keys, as Flutter's highlight mode starts.
  static final Expando<_FocusInput> _inputs = Expando<_FocusInput>(
    'RawFocusVisible',
  );

  static _FocusInput _input(FocusManager manager) =>
      _inputs[manager] ??= _FocusInput(manager.primaryFocus);

  /// Whether focus is shown now: in Flutter's traditional highlight mode
  /// (no touch since the last key), and no pointer pressed since the last
  /// key. Before any input it is shown, as Flutter's highlight mode is.
  /// Always, when the app keeps the traditional mode for good
  /// ([FocusHighlightStrategy.alwaysTraditional]).
  ///
  /// A screen reader's action is no pointer press: a tap it sends (the
  /// web's semantics turn a click on a control into one) leaves focus shown
  /// where it lands, as Material's highlight mode leaves it, so the reader
  /// following focus sees it. A pointer's own press hides it.
  static bool get shown {
    final manager = FocusManager.instance;
    if (manager.highlightStrategy == FocusHighlightStrategy.alwaysTraditional) {
      return true;
    }
    return _input(manager).shown &&
        manager.highlightMode == FocusHighlightMode.traditional;
  }

  /// How the primary focus arrived. Read as soon as a focus change is told
  /// (a node's `onFocusChange`), it is already the new focus's.
  static RawFocusArrival get arrival {
    _classify();
    return _input(FocusManager.instance).arrival;
  }

  /// Whether the primary focus came from the keyboard, as a tip or a hover
  /// card shows for focus: shown now, and not given back. An app that keeps the
  /// traditional highlight mode for good shows it for a pointer's too.
  static bool get keyboardArrival {
    if (!shown) return false;
    final arrival = RawFocusVisible.arrival;
    if (arrival == RawFocusArrival.restore) return false;
    return arrival == RawFocusArrival.keyboard ||
        FocusManager.instance.highlightStrategy ==
            FocusHighlightStrategy.alwaysTraditional;
  }

  static void _classify() {
    final manager = FocusManager.instance;
    final input = _input(manager);
    final now = manager.primaryFocus;
    if (identical(now, input.primary)) return;
    final old = input.primary;
    input.primary = now;
    if (now == null) return;
    // Given back: what held it closed or went. Focus that rests on a scope
    // (no control) and then moves on was moved by the input, as any other.
    if (RawQuietFocus.isRestoring ||
        (old != null && old is! FocusScopeNode && _lost(old))) {
      input.arrival = RawFocusArrival.restore;
    } else {
      input.arrival =
          input.shown && manager.highlightMode == FocusHighlightMode.traditional
          ? RawFocusArrival.keyboard
          : RawFocusArrival.pointer;
    }
  }

  // Whether [node] can no longer hold the focus: removed, in a scope that
  // turned it away, or in a route on its way out (popped, or removed).
  static bool _lost(FocusNode node) {
    if (identical(node, FocusManager.instance.rootScope)) return false;
    final context = node.context;
    if (context == null ||
        !context.mounted ||
        node.parent == null ||
        !node.canRequestFocus) {
      return true;
    }
    final route = ModalRoute.of(context);
    return route != null && !route.isActive;
  }

  /// Hears the input until the returned hearing is released. Every part
  /// that paints its focus, or shows something on it, holds one from its
  /// mounting to its disposal, so the press that opens a surface is heard
  /// before the surface takes the focus.
  ///
  /// What it hears by (a global pointer route, a key handler, a semantics
  /// action listener, a focus manager listener and a highlight mode
  /// listener) is its own each time the first part holds it, and is
  /// taken away when the last lets go: nothing is kept for the life of the
  /// bindings. A page drawn with ui_core instantiated afresh over a binding
  /// that lives on (App Preview's) neither meets the last page's
  /// registration nor leaves its own.
  static RawFocusHearing hold() {
    // Whatever built a part that says increase and decrease, ui_core's own
    // or a design system's slider, on the web it lies under the engine's
    // range input: the page takes the rule that shows the part's cursor
    // there as the first part that shows a focus mounts.
    RawRangeCursor.ensure();
    _input(FocusManager.instance);
    final hearing = _hearing ??= RawFocusHearing._().._start();
    hearing._holds++;
    return hearing;
  }

  /// Forgets what it hears with, as ui_core instantiated afresh over the
  /// same bindings does (App Preview drawing a page), leaving what the
  /// mounted parts hold in place: they let go of it as they go.
  @visibleForTesting
  static void debugForget() {
    _hearing = null;
    _inputs[FocusManager.instance] = null;
  }

  /// Calls [listener] when [shown] may have changed.
  static void addListener(VoidCallback listener) => _listeners.add(listener);

  /// Stops calling [listener].
  static void removeListener(VoidCallback listener) =>
      _listeners.remove(listener);

  // A key shows the focus, but not one pressed with Control, Alt or Meta (a
  // shortcut, or a modifier held for a click), as browsers decide.
  static bool _key(KeyEvent event) {
    if (event is KeyUpEvent) return false;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return false;
    }
    _set(true);
    return false;
  }

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _set(false);
  }

  // A tap or a focus with no key held is a pointer's or a screen reader's:
  // on the web with semantics on, a click focuses the pressed control's node
  // and reaches the app as a tap, before the press (if ever). A Tab that
  // moves the browser's focus holds its key.
  static void _semantics(SemanticsActionEvent event) {
    if (event.type != SemanticsAction.tap &&
        event.type != SemanticsAction.longPress &&
        event.type != SemanticsAction.focus) {
      return;
    }
    if (HardwareKeyboard.instance.logicalKeysPressed.isEmpty) _set(false);
  }

  static void _set(bool shown) {
    final input = _input(FocusManager.instance);
    if (shown == input.shown) return;
    input.shown = shown;
    _notify();
  }

  // Flutter's highlight mode switches after the key handlers have run (a
  // key after a touch): [shown] reads it, so its listeners hear the switch.
  static void _modeSwitched() => _notify();

  static void _notify() {
    for (final listener in List<VoidCallback>.of(_listeners)) {
      if (_listeners.contains(listener)) listener();
    }
  }
}

// What the input said under one focus manager.
final class _FocusInput {
  _FocusInput(this.primary);

  // Whether a key, not a pointer, came last.
  bool shown = true;

  // The primary focus last classified, and how it arrived.
  FocusNode? primary;
  RawFocusArrival arrival = RawFocusArrival.keyboard;
}

/// What [RawFocusVisible] hears the input by while parts hold it: its
/// own pointer route, key handler, semantics action listener, focus manager
/// listener and highlight mode listener (each this object's, so equal to no
/// other's), registered as the first part holds it and removed as the last
/// [release]s it.
final class RawFocusHearing {
  RawFocusHearing._();

  int _holds = 0;
  late final PointerRouter _router;
  late final HardwareKeyboard _keys;
  late final SemanticsBinding _semantics;
  late final FocusManager _focus;

  void _start() {
    _router = GestureBinding.instance.pointerRouter;
    _keys = HardwareKeyboard.instance;
    _semantics = SemanticsBinding.instance;
    _focus = FocusManager.instance;
    _focus.addListener(_focusChanged);
    _focus.addHighlightModeListener(_modeChanged);
    _keys.addHandler(_key);
    _router.addGlobalRoute(_pointer);
    _semantics.addSemanticsActionListener(_action);
  }

  /// Lets go of it: the last part to let go takes its registrations away.
  void release() {
    assert(_holds > 0, 'a hearing released more often than held');
    if (_holds == 0 || --_holds > 0) return;
    _keys.removeHandler(_key);
    _router.removeGlobalRoute(_pointer);
    _semantics.removeSemanticsActionListener(_action);
    _focus.removeListener(_focusChanged);
    _focus.removeHighlightModeListener(_modeChanged);
    if (identical(RawFocusVisible._hearing, this)) {
      RawFocusVisible._hearing = null;
    }
  }

  bool _key(KeyEvent event) => RawFocusVisible._key(event);

  void _pointer(PointerEvent event) => RawFocusVisible._pointer(event);

  void _action(SemanticsActionEvent event) => RawFocusVisible._semantics(event);

  void _modeChanged(FocusHighlightMode mode) {
    if (identical(_focus, FocusManager.instance)) {
      RawFocusVisible._modeSwitched();
    }
  }

  void _focusChanged() {
    // A focus manager that is not the one in use (one a test swapped out)
    // classifies nothing.
    if (identical(_focus, FocusManager.instance)) {
      RawFocusVisible._classify();
    }
  }
}
