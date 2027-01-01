/// Decides when a focus ring shows: after a key, but not after a click or a
/// tap, like `:focus-visible` in a browser. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'desktop_semantics.dart';
import 'opener_focus.dart';
import 'quiet_focus.dart';
import 'web_semantics.dart';
import 'tab_way_out.dart';

/// How a widget got the focus.
enum RawFocusArrival {
  /// With the keyboard, or after a key was pressed last.
  keyboard,

  /// With a pointer, or after a press.
  pointer,

  /// It was given back, such as after a dialog closed.
  restore,

  /// A popover or a sheet opened and put it on its first control.
  opened,
}

/// Whether the focus should be visible, and how it got where it is.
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

  /// Whether the focus should be visible now: true after a key and at the
  /// start, false after a press. Always true with
  /// [FocusHighlightStrategy.alwaysTraditional].
  static bool get shown {
    final manager = FocusManager.instance;
    if (manager.highlightStrategy == FocusHighlightStrategy.alwaysTraditional) {
      return true;
    }
    return _input(manager).shown &&
        manager.highlightMode == FocusHighlightMode.traditional;
  }

  /// Whether a pointer's press came last, and neither a key nor an action of a
  /// screen reader since. Known while something holds [hold].
  static bool get pressedLast => _input(FocusManager.instance).pressed;

  /// How the focused widget got the focus.
  static RawFocusArrival get arrival {
    _classify();
    return _input(FocusManager.instance).arrival;
  }

  /// Whether the focus came from the keyboard, so that a tooltip shows. False
  /// if the focus was given back, or put there by what opened.
  static bool get keyboardArrival {
    if (!shown) return false;
    final arrival = RawFocusVisible.arrival;
    if (arrival == RawFocusArrival.restore ||
        arrival == RawFocusArrival.opened) {
      return false;
    }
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
    } else if (RawQuietFocus.isOpening) {
      input.arrival = RawFocusArrival.opened;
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

  /// Starts to listen to keys and pointers. Call it when a widget that shows
  /// its focus is created, and release the result when it is disposed.
  static RawFocusHearing hold() {
    // Whatever built a part that says increase and decrease, ui_core's own
    // or a design system's slider, on the web it lies under the engine's
    // range input: the page takes the rule that shows the part's cursor
    // there as the first part that shows a focus mounts.
    RawWebSemantics.ensure();
    RawDesktopSemantics.ensure();
    // And Tab finds the way out of the app there from its last stop.
    RawTabWayOut.ensure();
    _input(FocusManager.instance);
    final hearing = _hearing ??= RawFocusHearing._().._start();
    hearing._holds++;
    return hearing;
  }

  /// Forgets the listeners, for tests.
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
  // shortcut, or a modifier held for a click), as browsers decide. Escape
  // leaves it as it is: whoever closes with it what a press opened isn't
  // going on with the keyboard yet.
  static bool _key(KeyEvent event) {
    if (event is! KeyUpEvent) _input(FocusManager.instance).pressed = false;
    if (event is KeyUpEvent || event.logicalKey == LogicalKeyboardKey.escape) {
      return false;
    }
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return false;
    }
    _set(true);
    return false;
  }

  static void _pointer(PointerEvent event) {
    if (event is! PointerDownEvent) return;
    _input(FocusManager.instance).pressed = true;
    _set(false);
  }

  // A tap or a focus with no key held is a pointer's or a screen reader's:
  // on the web with semantics on, a click focuses the pressed control's node
  // and reaches the app as a tap, before the press (if ever). A Tab that
  // moves the browser's focus holds its key.
  static void _semantics(SemanticsActionEvent event) {
    _input(FocusManager.instance).pressed = false;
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

  // Whether a pointer's press came last of all input.
  bool pressed = false;

  // The primary focus last classified, and how it arrived.
  FocusNode? primary;
  RawFocusArrival arrival = RawFocusArrival.keyboard;
}

/// The listeners of [RawFocusVisible], which are removed with the last
/// [release].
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

  /// Stops listening, if nothing else needs it.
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

  bool _key(KeyEvent event) {
    RawOpenerFocus.key(event);
    return RawFocusVisible._key(event);
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) RawOpenerFocus.pointer();
    RawFocusVisible._pointer(event);
  }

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
      RawOpenerFocus.focusMoved();
    }
  }
}
