import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// The keys of a dialog: Return presses the default button among those in
/// [child], and Escape or ⌘. the one that cancels. The button is dark for a
/// moment first, as if it were pressed.
///
/// While the keyboard is on another button, Return presses that one, and the
/// default one has no ring.
class MacOs9Defaults extends StatefulWidget {
  /// Looks after the buttons in [child].
  const MacOs9Defaults({super.key, this.isDialog = false, required this.child});

  /// Whether it is a dialog. It takes the keyboard when it appears: its first text
  /// field does, or the dialog itself, whose keys then work at once.
  final bool isDialog;

  /// The content of the dialog.
  final Widget child;

  @override
  State<MacOs9Defaults> createState() => _MacOs9DefaultsState();
}

class _MacOs9DefaultsState extends State<MacOs9Defaults> {
  // The buttons with a key, the newest last.
  final List<_MacOs9KeyedButtonState> _buttons = [];
  // The button with the focus, or null.
  final ValueNotifier<_MacOs9KeyedButtonState?> _focused = ValueNotifier(null);
  late final FocusNode _node = FocusNode(
    debugLabel: 'MacOs9Defaults',
    canRequestFocus: widget.isDialog,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.isDialog) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _node.hasFocus) return;
      // With a finger a field would open the keyboard.
      final field = MacOs9Theme.isTouched(context)
          ? null
          : _node.traversalDescendants
                .where(
                  (node) =>
                      node.context
                          ?.findAncestorWidgetOfExactType<EditableText>() !=
                      null,
                )
                .firstOrNull;
      (field ?? _node).requestFocus();
    });
  }

  @override
  void dispose() {
    _focused.dispose();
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
      if (focused?.findAncestorStateOfType<_MacOs9KeyedButtonState>() != null) {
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
    onKeyEvent: _key,
    child: _DefaultsScope(defaults: this, child: widget.child),
  );
}

class _DefaultsScope extends InheritedWidget {
  const _DefaultsScope({required this.defaults, required super.child});

  final _MacOs9DefaultsState defaults;

  @override
  bool updateShouldNotify(_DefaultsScope oldWidget) =>
      defaults != oldWidget.defaults;
}

/// Tells the [MacOs9Defaults] round it about a button.
class MacOs9KeyedButton extends StatefulWidget {
  /// A button that [builder] builds.
  const MacOs9KeyedButton({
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

  /// Builds the button: whether it has the ring of the default one, and whether
  /// its key presses it at the moment. Call `onStatesChanged` with its states.
  final Widget Function(
    BuildContext context,
    bool ringed,
    bool flashes,
    ValueChanged<Set<WidgetState>> onStatesChanged,
  )
  builder;

  @override
  State<MacOs9KeyedButton> createState() => _MacOs9KeyedButtonState();
}

class _MacOs9KeyedButtonState extends State<MacOs9KeyedButton> {
  _MacOs9DefaultsState? _defaults;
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
    if (defaults == null || defaults._focused.value != this) return;
    // Not while the tree is built.
    scheduleMicrotask(() {
      if (defaults.mounted && defaults._focused.value == this) {
        defaults._focused.value = null;
      }
    });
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
    final focused = _defaults?._focused, flashes = _timer != null;
    if (!widget.isDefault || focused == null) {
      return widget.builder(context, widget.isDefault, flashes, _changed);
    }
    return ValueListenableBuilder(
      valueListenable: focused,
      builder: (context, button, _) => widget.builder(
        context,
        button == null || button == this,
        flashes,
        _changed,
      ),
    );
  }
}
