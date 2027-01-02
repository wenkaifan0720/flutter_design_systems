import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'list_surface.dart';

/// A label whose underlined letter does what a press on its control does.
abstract interface class Win95AccessLabel {
  /// The letter; null for none.
  String? get accessKey;

  /// Where the label is.
  BuildContext get place;
}

/// The control that an access key in [child] is for, when [child] isn't in the
/// control itself.
class Win95AccessTarget extends InheritedWidget {
  /// Labels for the first control below [node].
  const Win95AccessTarget({
    super.key,
    required this.node,
    required super.child,
  });

  /// The node round the control.
  final FocusNode node;

  @override
  bool updateShouldNotify(Win95AccessTarget oldWidget) =>
      node != oldWidget.node;
}

/// The keys of a window: Enter presses the default button among those in
/// [child], and the black frame goes from it to the button with the focus. Alt
/// with an underlined letter presses what has it.
class Win95Defaults extends StatefulWidget {
  /// Looks after the buttons in [child].
  const Win95Defaults({super.key, this.isDialog = false, required this.child});

  /// Whether it is a dialog. What is in it takes the focus when it appears: the
  /// default button if nothing else can, or asks to. And an underlined letter
  /// works without Alt.
  final bool isDialog;

  /// The content of a window.
  final Widget child;

  /// The one round [context]; null outside a window.
  static Win95DefaultsState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DefaultsScope>()?.defaults;

  @override
  State<Win95Defaults> createState() => Win95DefaultsState();
}

/// The state of a [Win95Defaults].
class Win95DefaultsState extends State<Win95Defaults> {
  /// The labels in it that may have an access key.
  final Set<Win95AccessLabel> labels = {};

  // The default buttons, with the newest last.
  final List<_Win95DefaultButtonState> _buttons = [];
  // What has the focus and is pressed by Enter itself, or null.
  final ValueNotifier<Object?> _focused = ValueNotifier(null);
  final FocusNode _node = FocusNode(
    debugLabel: 'Win95Defaults',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
    if (!widget.isDialog) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // With a finger that would open the keyboard.
      if (!mounted || _node.hasFocus || Win95Theme.isTouched(context)) return;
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
    FocusManager.instance.removeListener(_focusMoved);
    _focused.dispose();
    _node.dispose();
    super.dispose();
  }

  // The button that [node] belongs to.
  static _Win95DefaultButtonState? _buttonOf(FocusNode? node) =>
      node?.context?.findAncestorStateOfType<_Win95DefaultButtonState>();

  void _focusMoved() => _focused.value = _pressedByEnter();

  // The button with the focus, a link or what else does something. What keeps a
  // value, such as a checkbox or a select, leaves Enter to the default button.
  Object? _pressedByEnter() {
    final focused = FocusManager.instance.primaryFocus;
    if (!_node.hasFocus || focused?.context?.mounted != true) return null;
    final button = _buttonOf(focused);
    if (button != null) return button;
    final other = focused!.context!.findAncestorWidgetOfExactType<RawButton>();
    return switch (other?.role) {
      RawButtonRole.checkbox ||
      RawButtonRole.radio ||
      RawButtonRole.toggleSwitch => null,
      _ when other?.semanticValue != null => null,
      _ => other,
    };
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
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
    if (_pressedByEnter() != null ||
        focused?.context?.findAncestorWidgetOfExactType<Win95ListSurface>() !=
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
          .getInheritedWidgetOfExactType<Win95AccessTarget>()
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

  final Win95DefaultsState defaults;

  @override
  bool updateShouldNotify(_DefaultsScope oldWidget) =>
      defaults != oldWidget.defaults;
}

/// Tells the [Win95Defaults] round it about a button.
class Win95DefaultButton extends StatefulWidget {
  /// A button that [builder] builds.
  const Win95DefaultButton({
    super.key,
    required this.isDefault,
    required this.onPressed,
    required this.builder,
  });

  /// Whether Enter presses it.
  final bool isDefault;

  /// What Enter does.
  final VoidCallback? onPressed;

  /// Builds the button, with whether it has the black frame while it isn't
  /// focused.
  final Widget Function(BuildContext context, bool framed) builder;

  @override
  State<Win95DefaultButton> createState() => _Win95DefaultButtonState();
}

class _Win95DefaultButtonState extends State<Win95DefaultButton> {
  Win95DefaultsState? _defaults;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final defaults = Win95Defaults.maybeOf(context);
    if (defaults == _defaults) return;
    _leave();
    _defaults = defaults;
    if (widget.isDefault) defaults?._buttons.add(this);
  }

  @override
  void didUpdateWidget(Win95DefaultButton old) {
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

  void _leave() => _defaults?._buttons.remove(this);

  @override
  Widget build(BuildContext context) {
    final focused = _defaults?._focused;
    if (!widget.isDefault || focused == null) {
      return widget.builder(context, widget.isDefault);
    }
    return ValueListenableBuilder(
      valueListenable: focused,
      builder: (context, button, _) =>
          widget.builder(context, button == null || button == this),
    );
  }
}
