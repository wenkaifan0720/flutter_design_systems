import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'list_surface.dart';

/// A label whose underlined letter does what a press on its control does.
abstract interface class WinXpAccessLabel {
  /// The letter; null for none.
  String? get accessKey;

  /// Where the label is.
  BuildContext get place;
}

/// The control that an access key in [child] is for, when [child] isn't in the
/// control itself.
class WinXpAccessTarget extends InheritedWidget {
  /// Labels for the first control below [node].
  const WinXpAccessTarget({
    super.key,
    required this.node,
    required super.child,
  });

  /// The node round the control.
  final FocusNode node;

  @override
  bool updateShouldNotify(WinXpAccessTarget oldWidget) =>
      node != oldWidget.node;
}

/// The keys of a window: Enter presses the default button among those in
/// [child], and the blue ring goes from it to the button with the focus. Alt
/// with an underlined letter presses what has it.
class WinXpDefaults extends StatefulWidget {
  /// Looks after the buttons in [child].
  const WinXpDefaults({super.key, this.isDialog = false, required this.child});

  /// Whether it is a dialog. What is in it takes the focus when it appears: the
  /// default button if nothing else can, or asks to. And an underlined letter
  /// works without Alt.
  final bool isDialog;

  /// The content of a window.
  final Widget child;

  /// The one round [context]; null outside a window.
  static WinXpDefaultsState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DefaultsScope>()?.defaults;

  @override
  State<WinXpDefaults> createState() => WinXpDefaultsState();
}

/// The state of a [WinXpDefaults].
class WinXpDefaultsState extends State<WinXpDefaults> {
  /// The labels in it that may have an access key.
  final Set<WinXpAccessLabel> labels = {};

  /// Whether the access keys have their lines: once Alt has been pressed.
  final ValueNotifier<bool> showsKeys = ValueNotifier(false);

  // The default buttons, with the newest last.
  final List<_WinXpDefaultButtonState> _buttons = [];
  // The button with the focus, or null.
  final ValueNotifier<_WinXpDefaultButtonState?> _focused = ValueNotifier(null);
  final FocusNode _node = FocusNode(
    debugLabel: 'WinXpDefaults',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.isDialog) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // With a finger that would open the keyboard.
      if (!mounted || _node.hasFocus || WinXpTheme.isTouched(context)) {
        return;
      }
      final nodes = _node.traversalDescendants;
      if (nodes.isEmpty) return;
      var first = nodes.first;
      if (_buttonOf(first) != null && _buttons.isNotEmpty) {
        first = nodes.firstWhere(
          (node) => _buttonOf(node) == _buttons.last,
          orElse: () => first,
        );
      }
      first.requestFocus();
    });
  }

  @override
  void dispose() {
    showsKeys.dispose();
    _focused.dispose();
    _node.dispose();
    super.dispose();
  }

  // The button that [node] belongs to.
  static _WinXpDefaultButtonState? _buttonOf(FocusNode? node) =>
      node?.context?.findAncestorStateOfType<_WinXpDefaultButtonState>();

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    if (keys.isAltPressed) showsKeys.value = true;
    if (event is! KeyDownEvent ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final enter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!enter) return _letter(key.keyLabel, alt: keys.isAltPressed);
    final button = _buttons.isEmpty ? null : _buttons.last;
    if (keys.isAltPressed || button?.widget.onPressed == null) {
      return KeyEventResult.ignored;
    }
    final focused = FocusManager.instance.primaryFocus;
    // Another button with the focus presses itself, and an open list takes the
    // option.
    if (_buttonOf(focused) != null ||
        focused?.context?.findAncestorWidgetOfExactType<WinXpListSurface>() !=
            null) {
      return KeyEventResult.ignored;
    }
    final field = focused?.context
        ?.findAncestorWidgetOfExactType<EditableText>();
    final composing = field?.controller.value.composing;
    // Enter starts a new line, or takes what is being composed.
    if (field != null &&
        (field.maxLines != 1 ||
            (composing!.isValid && !composing.isCollapsed))) {
      return KeyEventResult.ignored;
    }
    button!.widget.onPressed!();
    return KeyEventResult.handled;
  }

  // On a Mac, Alt types other characters, and in a browser it opens the
  // browser's own menu.
  static bool get _usesAlt =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  KeyEventResult _letter(String letter, {required bool alt}) {
    final focused = FocusManager.instance.primaryFocus;
    final typing =
        focused?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (alt ? !_usesAlt : !widget.isDialog || typing) {
      return KeyEventResult.ignored;
    }
    final found = <(FocusNode, bool)>[];
    for (final label in labels) {
      if (label.accessKey != letter.toUpperCase()) continue;
      final context = label.place;
      final target = context
          .getInheritedWidgetOfExactType<WinXpAccessTarget>()
          ?.node
          .traversalDescendants
          .firstOrNull;
      // The label of a button, or of a field that is beside or below it.
      final presses = target == null;
      final node = target ?? Focus.maybeOf(context, createDependency: false);
      if (node != null && node.canRequestFocus) found.add((node, presses));
    }
    if (found.isEmpty) return KeyEventResult.ignored;
    // Of several with the same letter, each in turn gets only the focus.
    final at = found.indexWhere((control) => control.$1.hasFocus);
    final (node, presses) = found[(at + 1) % found.length];
    node.requestFocus();
    if (presses && found.length == 1) {
      Actions.maybeInvoke(node.context!, const ActivateIntent());
    }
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

  final WinXpDefaultsState defaults;

  @override
  bool updateShouldNotify(_DefaultsScope oldWidget) =>
      defaults != oldWidget.defaults;
}

/// Tells the [WinXpDefaults] round it about a button.
class WinXpDefaultButton extends StatefulWidget {
  /// A button that [builder] builds.
  const WinXpDefaultButton({
    super.key,
    required this.isDefault,
    required this.onPressed,
    required this.builder,
  });

  /// Whether Enter presses it.
  final bool isDefault;

  /// What Enter does.
  final VoidCallback? onPressed;

  /// Builds the button, with whether it has the blue ring while it isn't
  /// focused. Call `onStatesChanged` with its states.
  final Widget Function(
    BuildContext context,
    bool ringed,
    ValueChanged<Set<WidgetState>> onStatesChanged,
  )
  builder;

  @override
  State<WinXpDefaultButton> createState() => _WinXpDefaultButtonState();
}

class _WinXpDefaultButtonState extends State<WinXpDefaultButton> {
  WinXpDefaultsState? _defaults;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final defaults = WinXpDefaults.maybeOf(context);
    if (defaults == _defaults) return;
    _leave();
    _defaults = defaults;
    if (widget.isDefault) defaults?._buttons.add(this);
  }

  @override
  void didUpdateWidget(WinXpDefaultButton old) {
    super.didUpdateWidget(old);
    if (old.isDefault == widget.isDefault) return;
    final buttons = _defaults?._buttons;
    widget.isDefault ? buttons?.add(this) : buttons?.remove(this);
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final focused = _defaults?._focused;
    if (!widget.isDefault || focused == null) {
      return widget.builder(context, widget.isDefault, _changed);
    }
    return ValueListenableBuilder(
      valueListenable: focused,
      builder: (context, button, _) =>
          widget.builder(context, button == null || button == this, _changed),
    );
  }
}
