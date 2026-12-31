/// A select that opens from the keyboard.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'type_to_find.dart' show RawTypedLetters;

/// Opens the list of a select of your own from the keyboard.
///
/// On the closed select Down, Up and Alt with Down open the list. A letter
/// opens it, too, and goes to the first option that starts with it. While the
/// list is open, Alt with Up chooses the option that has the focus and closes
/// the list. A select in the ARIA practices does the same.
///
/// Enter and Space stay with the button in [child]. In the open list a
/// `RawPopover` with `arrowKeyNavigation` takes the arrow keys and the letters,
/// and `RawTypeToFind` the letters elsewhere. `RawSelect` has it all.
///
/// ```dart
/// RawPopover(
///   arrowKeyNavigation: true,
///   anchorBuilder: (context, anchor) => RawSelectKeys(
///     isOpen: anchor.isOpen,
///     onOpen: anchor.open,
///     child: RawButton(
///       onPressed: anchor.toggle,
///       builder: (context, states, _) => const Text('Size'),
///     ),
///   ),
///   overlayBuilder: (context, info) => const Text('Small'),
/// )
/// ```
///
/// {@category Forms & fields}
class RawSelectKeys extends StatefulWidget {
  /// Opens a list from the keyboard while the focus is in [child].
  const RawSelectKeys({
    super.key,
    required this.isOpen,
    required this.onOpen,
    required this.child,
  });

  /// Whether the list is open.
  final bool isOpen;

  /// Opens the list; null for a disabled select.
  final VoidCallback? onOpen;

  /// The select's button.
  final Widget child;

  @override
  State<RawSelectKeys> createState() => _RawSelectKeysState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isOpen', value: isOpen, ifTrue: 'open'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onOpen', onOpen));
  }
}

class _RawSelectKeysState extends State<RawSelectKeys> {
  final FocusNode _node = FocusNode(
    debugLabel: 'RawSelectKeys',
    canRequestFocus: false,
    skipTraversal: true,
  );
  // The letters typed until the list has the focus, for the list.
  final List<KeyEvent> _typed = [];

  @override
  void initState() {
    super.initState();
    if (widget.isOpen) _listen();
  }

  @override
  void didUpdateWidget(RawSelectKeys oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen == oldWidget.isOpen) return;
    widget.isOpen ? _listen() : _ignore();
  }

  @override
  void dispose() {
    _ignore();
    _node.dispose();
    super.dispose();
  }

  // The open list is no descendant of this widget.
  void _listen() => FocusManager.instance.addEarlyKeyEventHandler(_whileOpen);
  void _ignore() =>
      FocusManager.instance.removeEarlyKeyEventHandler(_whileOpen);

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final open = widget.onOpen;
    if (open == null || event is! KeyDownEvent) return KeyEventResult.ignored;
    final isLetter = RawTypedLetters.letterOf(event) != null;
    if (_typed.isNotEmpty) {
      if (!isLetter) return KeyEventResult.ignored;
      _typed.add(event);
      return KeyEventResult.handled;
    }
    if (widget.isOpen || !isLetter && !_isArrow(event)) {
      return KeyEventResult.ignored;
    }
    open();
    if (isLetter) {
      _typed.add(event);
      _handOver();
    }
    return KeyEventResult.handled;
  }

  static bool _isArrow(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    return !keys.isControlPressed &&
        !keys.isMetaPressed &&
        !keys.isShiftPressed &&
        (event.logicalKey == LogicalKeyboardKey.arrowDown ||
            event.logicalKey == LogicalKeyboardKey.arrowUp &&
                !keys.isAltPressed);
  }

  // Gives the letters to the list once it has the focus, which takes a frame or
  // more; a list that never takes it gets none.
  void _handOver([int frames = 30]) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        final list = FocusManager.instance.primaryFocus;
        if (list == null || list is FocusScopeNode || _node.hasFocus) {
          frames > 0 ? _handOver(frames - 1) : _typed.clear();
          return;
        }
        final typed = [..._typed];
        _typed.clear();
        typed.forEach(_type);
      })
      ..ensureVisualUpdate();
  }

  static void _type(KeyEvent letter) {
    final focused = FocusManager.instance.primaryFocus!;
    for (final node in [focused, ...focused.ancestors]) {
      if (node.onKeyEvent?.call(node, letter) == KeyEventResult.handled) break;
    }
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  // Alt with Up in the open list: what Enter does on an option. Where no option
  // has the focus it only closes the list.
  KeyEventResult _whileOpen(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.arrowUp ||
        !keys.isAltPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final focused = FocusManager.instance.primaryFocus;
    final context = focused?.context;
    if (focused == null || context == null || _node.hasFocus) {
      return KeyEventResult.ignored;
    }
    final onOption =
        focused is! FocusScopeNode && focused.traversalDescendants.isEmpty;
    Actions.maybeInvoke(
      context,
      onOption ? const ActivateIntent() : const DismissIntent(),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    includeSemantics: false,
    onKeyEvent: _onKeyEvent,
    child: widget.child,
  );
}
