import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// The keys of a dialog: Return presses the default button among those in
/// [child], and Escape or ⌘. the one that cancels. The button is dark for a
/// moment first, as if it were pressed.
///
/// While the keyboard is on another button, Return presses that one, and while
/// another one is held, only that one is blue.
class MacOsXDefaults extends StatefulWidget {
  /// Looks after the buttons in [child].
  const MacOsXDefaults({super.key, this.isDialog = false, required this.child});

  /// Whether it is a dialog. Its first text field has the focus when it appears,
  /// and its keys work wherever the focus is in it.
  final bool isDialog;

  /// The content of the dialog.
  final Widget child;

  @override
  State<MacOsXDefaults> createState() => _MacOsXDefaultsState();
}

class _MacOsXDefaultsState extends State<MacOsXDefaults> {
  // The buttons with a key, the newest last.
  final List<_MacOsXKeyedButtonState> _buttons = [];
  // The button with the focus, or null.
  final ValueNotifier<_MacOsXKeyedButtonState?> _focused = ValueNotifier(null);
  // The button that the pointer holds, or null.
  final ValueNotifier<_MacOsXKeyedButtonState?> _held = ValueNotifier(null);
  final FocusNode _node = FocusNode(
    debugLabel: 'MacOsXDefaults',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // That of a dialog, which has the focus itself until something in it takes it.
  FocusScopeNode? _scope;
  // What heard its keys before, which comes after this.
  FocusOnKeyEventCallback? _given;

  @override
  void initState() {
    super.initState();
    if (!widget.isDialog) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // With a finger a field would open the keyboard.
      if (!mounted || _node.hasFocus || MacOsXTheme.isTouched(context)) {
        return;
      }
      final field = _node.traversalDescendants
          .where(
            (node) =>
                node.context?.findAncestorWidgetOfExactType<EditableText>() !=
                null,
          )
          .firstOrNull;
      field?.requestFocus();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isDialog) return;
    final scope = FocusScope.of(context);
    if (scope == _scope) return;
    _leave();
    _scope = scope;
    _given = scope.onKeyEvent;
    scope.onKeyEvent = _scopeKey;
  }

  void _leave() {
    final scope = _scope;
    if (scope != null && scope.onKeyEvent == _scopeKey) {
      scope.onKeyEvent = _given;
    }
  }

  KeyEventResult _scopeKey(FocusNode node, KeyEvent event) {
    final result = _key(node, event);
    return result == KeyEventResult.ignored
        ? _given?.call(node, event) ?? result
        : result;
  }

  @override
  void dispose() {
    _leave();
    _focused.dispose();
    _held.dispose();
    _node.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final cancels =
        key == LogicalKeyboardKey.escape ||
        (key == LogicalKeyboardKey.period && keys.isMetaPressed);
    final enters =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!cancels && !enters) return KeyEventResult.ignored;
    final button = _buttons
        .where(
          (button) =>
              cancels ? button.widget.isCancel : button.widget.isDefault,
        )
        .lastOrNull;
    if (button?.widget.onPressed == null) return KeyEventResult.ignored;
    if (enters) {
      final focused = FocusManager.instance.primaryFocus?.context;
      // Another button with the focus presses itself.
      if (focused?.findAncestorStateOfType<_MacOsXKeyedButtonState>() != null) {
        return KeyEventResult.ignored;
      }
      // Return starts a new line, or takes what is being composed.
      final field = focused?.findAncestorWidgetOfExactType<EditableText>();
      final composing = field?.controller.value.composing;
      if (field != null &&
          (field.maxLines != 1 ||
              (composing!.isValid && !composing.isCollapsed))) {
        return KeyEventResult.ignored;
      }
    }
    button!._flash();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    onKeyEvent: widget.isDialog ? null : _key,
    child: _DefaultsScope(defaults: this, child: widget.child),
  );
}

class _DefaultsScope extends InheritedWidget {
  const _DefaultsScope({required this.defaults, required super.child});

  final _MacOsXDefaultsState defaults;

  @override
  bool updateShouldNotify(_DefaultsScope oldWidget) =>
      defaults != oldWidget.defaults;
}

/// What a button knows of the others in its [MacOsXDefaults].
typedef MacOsXKeyed = ({
  /// Whether Return presses it now and no other button is held, so that it is
  /// blue.
  bool isBlue,

  /// Whether the pointer holds it, also outside of it.
  bool isHeld,

  /// Whether its key presses it at the moment.
  bool flashes,
});

/// Tells the [MacOsXDefaults] round it about a button.
class MacOsXKeyedButton extends StatefulWidget {
  /// A button that [builder] builds.
  const MacOsXKeyedButton({
    super.key,
    required this.isDefault,
    required this.isCancel,
    required this.onPressed,
    required this.builder,
  });

  /// Whether Return presses it.
  final bool isDefault;

  /// Whether Escape presses it.
  final bool isCancel;

  /// What its key does.
  final VoidCallback? onPressed;

  /// Builds the button for what the others do. Call `onStatesChanged` with its
  /// states.
  final Widget Function(
    BuildContext context,
    MacOsXKeyed keyed,
    ValueChanged<Set<WidgetState>> onStatesChanged,
  )
  builder;

  @override
  State<MacOsXKeyedButton> createState() => _MacOsXKeyedButtonState();
}

class _MacOsXKeyedButtonState extends State<MacOsXKeyedButton> {
  _MacOsXDefaultsState? _defaults;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final defaults = context
        .dependOnInheritedWidgetOfExactType<_DefaultsScope>()
        ?.defaults;
    if (defaults == _defaults) return;
    _leave();
    _defaults = defaults;
    defaults?._buttons.add(this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _leave();
    super.dispose();
  }

  void _leave() {
    final defaults = _defaults;
    defaults?._buttons.remove(this);
    if (defaults == null ||
        (defaults._focused.value != this && defaults._held.value != this)) {
      return;
    }
    // Not while the tree is built.
    scheduleMicrotask(() {
      if (!defaults.mounted) return;
      if (defaults._focused.value == this) defaults._focused.value = null;
      if (defaults._held.value == this) defaults._held.value = null;
    });
  }

  // The button on its own, without a [MacOsXDefaults].
  bool _isHeldAlone = false;

  void _hold(bool held) {
    final notifier = _defaults?._held;
    if (notifier == null) return setState(() => _isHeldAlone = held);
    if (held) {
      notifier.value = this;
    } else if (notifier.value == this) {
      notifier.value = null;
    }
  }

  void _changed(Set<WidgetState> states) {
    final focused = _defaults?._focused;
    if (focused == null) return;
    if (states.contains(WidgetState.focused)) {
      focused.value = this;
    } else if (focused.value == this) {
      focused.value = null;
    }
  }

  // Dark for eight sixtieths of a second, then it acts.
  void _flash() {
    if (_timer != null) return;
    if (RawMotionPolicy.of(context).mode == RawMotionMode.off) {
      return widget.onPressed!();
    }
    setState(() {
      _timer = Timer(const Duration(milliseconds: 133), () {
        setState(() => _timer = null);
        widget.onPressed?.call();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final defaults = _defaults;
    Widget built({required bool isBlue, required bool isHeld}) =>
        widget.builder(context, (
          isBlue: isBlue,
          isHeld: isHeld,
          flashes: _timer != null,
        ), _changed);
    return Listener(
      onPointerDown: widget.onPressed == null ? null : (_) => _hold(true),
      onPointerUp: (_) => _hold(false),
      onPointerCancel: (_) => _hold(false),
      child: defaults == null
          ? built(isBlue: widget.isDefault, isHeld: _isHeldAlone)
          : ListenableBuilder(
              listenable: Listenable.merge([defaults._focused, defaults._held]),
              builder: (context, _) {
                final focused = defaults._focused.value;
                final held = defaults._held.value;
                return built(
                  isBlue:
                      widget.isDefault &&
                      (focused == null || focused == this) &&
                      (held == null || held == this),
                  isHeld: held == this,
                );
              },
            ),
    );
  }
}
