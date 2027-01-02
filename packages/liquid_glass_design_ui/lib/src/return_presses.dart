import 'dart:async' show scheduleMicrotask;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'reader.dart' show knowsFlagsAlone;

/// Lets Return press one button of a sheet, a popover or an alert wherever the keyboard is in it, as the default button on a Mac and on an
/// iPad with a keyboard: on another button too, which Space presses, and in a field ([ReturnField]). In one where Return starts
/// a line it does that, and while a word is composed it ends that word. In a browser on a phone or a tablet Return in a field is the field's:
/// there the return key of the keyboard on the screen is told as a real one.
///
/// The button is the last [ReturnButton] in [child], on the page of it that is in use. In an alert Return does [press], as Apple's always presses the answer it suggests: also from
/// a field with an `onSubmitted` of its own, which is called first.
class ReturnPresses extends StatefulWidget {
  /// Hears Return in [child].
  const ReturnPresses({
    super.key,
    this.press,
    this.only = false,
    this.name,
    required this.child,
  });

  /// What Return does in an alert.
  final VoidCallback? press;

  /// Whether Return does [press] or nothing, whatever button the keyboard is on, and the arrows take it to no other button, as in a Mac's alert.
  final bool only;

  /// What the sheet, the popover or the alert is called. A screen reader on a computer reads what has the keyboard, so this while none of its
  /// buttons and fields has.
  final String? name;

  /// The content.
  final Widget child;

  /// Whether the Return that is held now has pressed the button already. A browser tells the field of it too, after that.
  static bool answers(BuildContext context) =>
      (context.getInheritedWidgetOfExactType<_Presses>()?.state._answered ??
          false) &&
      HardwareKeyboard.instance.logicalKeysPressed.any(_returns.contains);

  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static var web = kIsWeb;

  // Whether Return may come from a keyboard on the screen. In a browser on a phone or a tablet its return key is told as a real one, and
  // the two can't be told apart.
  static bool get _mayBeOnScreen =>
      web &&
      switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.android => true,
        _ => false,
      };

  static final _returns = {
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.numpadEnter,
      },
      _arrows = {
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      };

  @override
  State<ReturnPresses> createState() => _ReturnPressesState();
}

class _ReturnPressesState extends State<ReturnPresses> {
  final _node = FocusNode(debugLabel: 'ReturnPresses', skipTraversal: true);
  final List<_ReturnButtonState> _buttons = [];

  // Not a button of a page that another one lies over, in a sheet with pages of its own.
  VoidCallback? get _press =>
      widget.press ??
      _buttons
          .where((button) => ModalRoute.isCurrentOf(button.context) ?? true)
          .lastOrNull
          ?.widget
          .onPressed;

  bool _asked = false, _answered = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_rest);
    _rest();
  }

  // Where nothing in it has the keyboard, as in a sheet that opens without a field, the keyboard rests here, on no button, so that Return is
  // heard; Tab goes on to the first. After a field's own autofocus has had its turn.
  void _rest() {
    if (_asked) return;
    _asked = true;
    WidgetsBinding.instance
      ..addPostFrameCallback(
        (_) => scheduleMicrotask(() {
          _asked = false;
          if (!mounted || _press == null && !widget.only) return;
          final now = FocusManager.instance.primaryFocus;
          if ((now == null || _node.ancestors.contains(now)) &&
              (ModalRoute.isCurrentOf(context) ?? true)) {
            _node.requestFocus();
          }
        }),
      )
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_rest);
    _node.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final arrow =
        widget.only && ReturnPresses._arrows.contains(event.logicalKey);
    if (!arrow && !ReturnPresses._returns.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    if (!arrow && event is! KeyRepeatEvent) _answered = false;
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // With another key it isn't the default button's.
    final keys = HardwareKeyboard.instance;
    if (keys.isMetaPressed || keys.isControlPressed || keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final press = _press, at = FocusManager.instance.primaryFocus?.context;
    // Return in a popover that lies over a sheet is the popover's.
    if (press == null && !widget.only ||
        at?.getInheritedWidgetOfExactType<_Presses>()?.state != this) {
      return KeyEventResult.ignored;
    }
    final text = at!.findAncestorStateOfType<EditableTextState>();
    // The arrows select words in a read-only field too.
    if (arrow && text != null) return KeyEventResult.ignored;
    if (text != null && !text.widget.readOnly) {
      final field = at.getInheritedWidgetOfExactType<ReturnField>(),
          composing = text.textEditingValue.composing;
      if (press == null ||
          _startsLine(text.widget) ||
          composing.isValid && !composing.isCollapsed ||
          (field?.keeps ?? false) ||
          widget.press == null &&
              (ReturnPresses._mayBeOnScreen ||
                  field?.submit != null ||
                  text.widget.textInputAction == TextInputAction.next ||
                  text.widget.textInputAction == TextInputAction.previous)) {
        return KeyEventResult.ignored;
      }
      if (event is KeyDownEvent) {
        field?.tell?.call();
        field?.submit?.call();
      }
    }
    // Held, it presses once.
    if (!arrow && press != null && event is KeyDownEvent) {
      _answered = true;
      press();
    }
    return KeyEventResult.handled;
  }

  // Whether Return starts a line in [field], as [EditableText] has it: not in a title that grows and yet ends at Return.
  static bool _startsLine(EditableText field) =>
      field.maxLines != 1 &&
      (field.textInputAction ??
              (field.keyboardType == TextInputType.multiline
                  ? TextInputAction.newline
                  : TextInputAction.done)) ==
          TextInputAction.newline;

  @override
  Widget build(BuildContext context) => _Presses(
    state: this,
    // Else a screen reader hears nothing of it: as a node of its own it would take the plain lines of the content in, all as one.
    child: ListenableBuilder(
      listenable: _node,
      builder: (context, child) {
        final name = knowsFlagsAlone && _node.hasPrimaryFocus
                ? widget.name
                : null,
            rests = name == null ? null : true;
        return Semantics(
          container: name != null,
          explicitChildNodes: name != null,
          focusable: rests,
          focused: rests,
          label: name,
          child: child,
        );
      },
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onKeyEvent: _key,
        child: widget.child,
      ),
    ),
  );
}

class _Presses extends InheritedWidget {
  const _Presses({required this.state, required super.child});

  final _ReturnPressesState state;

  @override
  bool updateShouldNotify(_Presses old) => state != old.state;
}

/// The button that Return presses in the [ReturnPresses] round it.
class ReturnButton extends StatefulWidget {
  /// Round the button [child].
  const ReturnButton({super.key, required this.onPressed, required this.child});

  /// What the button does; Return does nothing when null.
  final VoidCallback? onPressed;

  /// The button.
  final Widget child;

  @override
  State<ReturnButton> createState() => _ReturnButtonState();
}

class _ReturnButtonState extends State<ReturnButton> {
  _ReturnPressesState? _in;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = context.dependOnInheritedWidgetOfExactType<_Presses>()?.state;
    if (now == _in) return;
    _in?._buttons.remove(this);
    _in = now?.._buttons.add(this);
  }

  @override
  void dispose() {
    _in?._buttons.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Says what Return does in the field in [child], where a [ReturnPresses] lies round it.
class ReturnField extends InheritedWidget {
  /// Round a field.
  const ReturnField({
    super.key,
    this.keeps = false,
    this.tell,
    this.submit,
    required super.child,
  });

  /// Whether Return is the field's own now, as while its list of suggestions is open.
  final bool keeps;

  /// Tells the app what has been typed, before the button is pressed, in a field that waits with it.
  final VoidCallback? tell;

  /// Does what the app has given the field to do at Return, if anything. In a sheet and a popover Return is the field's then.
  final VoidCallback? submit;

  /// The one round [context], if any.
  static ReturnField? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType();

  // Read as Return is pressed.
  @override
  bool updateShouldNotify(ReturnField old) => false;
}
