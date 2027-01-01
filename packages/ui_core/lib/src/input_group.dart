/// [RawInputGroup], a frame round a text field with icons and buttons, and
/// [RawPasswordReveal], for a password that can be shown.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'internal/text_field_scope.dart';
import 'localizations.dart';

/// Builds the frame round [child] for its [states]: focused when anything in it
/// has the focus, hovered, disabled, and error.
///
/// {@category Forms & fields}
typedef RawInputGroupBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget child,
);

/// One frame round a text field and what stands beside it, such as an icon or a
/// button. A press on the frame focuses the field.
///
/// ```dart
/// RawInputGroup(
///   focusNode: focusNode,
///   builder: (context, states, child) => child,
///   child: const Text('kg'),
/// )
/// ```
///
/// {@category Forms & fields}
class RawInputGroup extends StatefulWidget {
  /// A frame round [child], which holds the text field with [focusNode].
  const RawInputGroup({
    super.key,
    required this.focusNode,
    required this.builder,
    required this.child,
    this.enabled = true,
    this.isError = false,
    this.mouseCursor = SystemMouseCursors.text,
  });

  /// The focus node of the text field, which you dispose.
  final FocusNode focusNode;

  /// Builds the frame.
  final RawInputGroupBuilder builder;

  /// The text field and what stands beside it, in your own layout.
  final Widget child;

  /// Whether it can be used. When false, nothing in it can be focused, but you
  /// still have to disable the text field and the buttons.
  final bool enabled;

  /// Whether it shows an error. A [RawInputDecorator] round it with an error
  /// turns this on too.
  final bool isError;

  /// The mouse cursor over the frame.
  final MouseCursor mouseCursor;

  @override
  State<RawInputGroup> createState() => _RawInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(ObjectFlagProperty<RawInputGroupBuilder>.has('builder', builder))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: SystemMouseCursors.text,
        ),
      );
  }
}

class _RawInputGroupState extends State<RawInputGroup> {
  bool _focused = false;
  bool _hovered = false;

  @override
  void didUpdateWidget(RawInputGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && widget.focusNode.hasFocus) {
      widget.focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (_focused && widget.enabled) WidgetState.focused,
      if (_hovered && widget.enabled) WidgetState.hovered,
      if (!widget.enabled) WidgetState.disabled,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    Widget group = widget.builder(context, states, widget.child);
    group = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: group,
    );
    // A tap the add-ons do not take (their own buttons win the arena) puts
    // the caret in the field. In a text field's builder the field takes it,
    // placing the caret where the tap is, as a tap on the text does.
    if (!TextFieldDecorationScope.isIn(context)) {
      group = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: widget.enabled ? widget.focusNode.requestFocus : null,
        child: group,
      );
    }
    group = MouseRegion(
      cursor: widget.enabled ? widget.mouseCursor : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: group,
    );
    if (!widget.enabled) group = ExcludeFocus(child: group);
    return group;
  }
}

/// Holds whether a password is hidden. You create it and dispose it.
///
/// ```dart
/// RawPasswordController(obscured: false)
/// ```
///
/// {@category Forms & fields}
class RawPasswordController extends ValueNotifier<bool> {
  /// A controller for a password that is hidden at first, unless [obscured] is
  /// false.
  RawPasswordController({bool obscured = true}) : super(obscured);

  /// Whether the password is hidden.
  bool get obscured => value;

  /// Shows the password, or hides it.
  void toggle() => value = !value;
}

/// What a [RawPasswordReveal]'s builder gets to draw the field and its button.
///
/// {@category Forms & fields}
@immutable
class RawPasswordDetails {
  /// Made by the [RawPasswordReveal].
  const RawPasswordDetails({
    required this.obscured,
    required this.toggle,
    required this.toggleLabel,
    this.hasButton = true,
    this.onHold,
  });

  /// Whether the password is hidden, for the `obscureText` of the field.
  final bool obscured;

  /// Shows or hides the password, for the `onPressed` of the button.
  final VoidCallback toggle;

  /// The name of the button for a screen reader, "Show password" or "Hide
  /// password". Also give the button `semanticSelected: !obscured`.
  final String toggleLabel;

  /// Whether to draw the button. Only a [RawPasswordReveal.peek] has times
  /// without one.
  final bool hasButton;

  /// Shows the password while the button of a [RawPasswordReveal.peek] is held,
  /// and hides it. A [RawPasswordPeek] round the button calls it. Null in any
  /// other field.
  final ValueChanged<bool>? onHold;
}

/// Lets the user show and hide a password with a button. Your [builder] builds
/// the text field and the button.
///
/// With [RawPasswordReveal.peek] the password shows only while the button is
/// held, as on Windows.
///
/// ```dart
/// RawPasswordReveal(
///   builder: (context, password) => Text(password.toggleLabel),
/// )
/// ```
///
/// {@category Forms & fields}
class RawPasswordReveal extends StatefulWidget {
  /// A password field with a button that shows the password.
  const RawPasswordReveal({
    super.key,
    required this.builder,
    this.controller,
    this.focusNode,
    this.hideOnBlur = false,
    this.showLabel,
    this.hideLabel,
  }) : textController = null;

  /// A password field whose button shows the password while it is held.
  ///
  /// The button is there only for a password that was typed since the focus came
  /// to the field ([RawPasswordDetails.hasButton]), so that nobody can look at
  /// one that is already in it. Put a [RawPasswordPeek] round it. It is no Tab
  /// stop: Alt+F8, held down, shows the password.
  ///
  /// A screen reader shows the password until more is typed or the focus
  /// leaves.
  ///
  /// ```dart
  /// RawPasswordReveal.peek(
  ///   textController: text,
  ///   focusNode: focusNode,
  ///   builder: (context, password) => Row(
  ///     children: [
  ///       Expanded(
  ///         child: RawTextField(
  ///           controller: text,
  ///           focusNode: focusNode,
  ///           obscureText: password.obscured,
  ///         ),
  ///       ),
  ///       if (password.hasButton)
  ///         RawPasswordPeek(password: password, child: const Text('Show')),
  ///     ],
  ///   ),
  /// )
  /// ```
  const RawPasswordReveal.peek({
    super.key,
    required this.builder,
    required TextEditingController this.textController,
    required FocusNode this.focusNode,
    this.controller,
    this.showLabel,
    this.hideLabel,
  }) : hideOnBlur = true;

  /// Builds the text field with its button.
  final Widget Function(BuildContext context, RawPasswordDetails password)
  builder;

  /// The controller, which you dispose; null creates one.
  final RawPasswordController? controller;

  /// The controller of the text field in a [RawPasswordReveal.peek]; null
  /// otherwise.
  final TextEditingController? textController;

  /// The focus node of the text field, which you dispose. Needed for
  /// [hideOnBlur], and to keep the focus in the field when the button is
  /// pressed.
  final FocusNode? focusNode;

  /// Whether the password is hidden again when the field loses the focus. Needs
  /// a [focusNode].
  final bool hideOnBlur;

  /// The name of the button while the password is hidden; null uses
  /// [RawWidgetsLocalizations.showPasswordLabel].
  final String? showLabel;

  /// The name of the button while the password shows; null uses
  /// [RawWidgetsLocalizations.hidePasswordLabel].
  final String? hideLabel;

  @override
  State<RawPasswordReveal> createState() => _RawPasswordRevealState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawPasswordDetails password)
        >.has('builder', builder),
      )
      ..add(
        DiagnosticsProperty<RawPasswordController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'textController',
          textController,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'hideOnBlur',
          value: hideOnBlur,
          ifTrue: 'hideOnBlur',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('showLabel', showLabel, defaultValue: null))
      ..add(StringProperty('hideLabel', hideLabel, defaultValue: null));
  }
}

class _RawPasswordRevealState extends State<RawPasswordReveal> {
  RawPasswordController? _own;

  RawPasswordController get _controller =>
      widget.controller ?? (_own ??= RawPasswordController());

  // For a peek: whether the password was typed since the focus came, whether
  // its button or its keys are held, and the text before a change.
  bool _isNew = false;
  bool _isHeld = false;
  String _text = '';

  bool get _peeks => widget.textController != null;
  bool get _canPeek => _isNew && widget.focusNode!.hasFocus;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    widget.focusNode?.addListener(_focusChanged);
    widget.textController?.addListener(_textChanged);
    _text = widget.textController?.text ?? '';
  }

  @override
  void didUpdateWidget(RawPasswordReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_focusChanged);
      widget.focusNode?.addListener(_focusChanged);
    }
    if (oldWidget.textController != widget.textController) {
      oldWidget.textController?.removeListener(_textChanged);
      widget.textController?.addListener(_textChanged);
      _text = widget.textController?.text ?? '';
      _isNew = _isHeld = false;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    widget.focusNode?.removeListener(_focusChanged);
    widget.textController?.removeListener(_textChanged);
    _own?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _textChanged() {
    final before = _text;
    _text = widget.textController!.text;
    if (_text == before) return;
    final isNew = _text.isNotEmpty && (_isNew || before.isEmpty);
    if (isNew != _isNew) setState(() => _isNew = isNew);
    if (!_isHeld || !isNew) _controller.value = true;
  }

  void _hold(bool isHeld) {
    _isHeld = isHeld && _canPeek;
    _controller.value = !_isHeld;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.f8) {
      return KeyEventResult.ignored;
    }
    if (event is KeyUpEvent) {
      if (!_isHeld) return KeyEventResult.ignored;
      _hold(false);
      return KeyEventResult.handled;
    }
    if (!HardwareKeyboard.instance.isAltPressed) return KeyEventResult.ignored;
    if (event is KeyDownEvent) _hold(true);
    return KeyEventResult.handled;
  }

  void _focusChanged() {
    final node = widget.focusNode!;
    if (_peeks) setState(() => _isNew = _isHeld = false);
    if (widget.hideOnBlur && !node.hasFocus && !_controller.obscured) {
      _controller.value = true;
    }
  }

  void _toggle() {
    if (_peeks && !_canPeek) return;
    final node = widget.focusNode;
    final had = node?.hasFocus ?? false;
    _controller.toggle();
    if (had && !node!.hasFocus) node.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final obscured = _controller.obscured;
    final field = widget.builder(
      context,
      RawPasswordDetails(
        obscured: obscured,
        toggle: _toggle,
        toggleLabel: obscured
            ? widget.showLabel ??
                  RawWidgetsLocalizations.of(context).showPasswordLabel
            : widget.hideLabel ??
                  RawWidgetsLocalizations.of(context).hidePasswordLabel,
        hasButton: !_peeks || _canPeek,
        onHold: _peeks ? _hold : null,
      ),
    );
    if (!_peeks) return field;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: field,
    );
  }
}

/// Goes round the button of a [RawPasswordReveal.peek]: the password shows while
/// a finger or the mouse holds the button, and the focus stays in the field. A
/// screen reader gets a button that shows and hides it.
///
/// In any other [RawPasswordReveal] it is only its [child].
///
/// ```dart
/// RawPasswordPeek(password: password, child: const Text('Show'))
/// ```
///
/// {@category Forms & fields}
class RawPasswordPeek extends StatelessWidget {
  /// Shows [password] while [child] is held.
  const RawPasswordPeek({
    super.key,
    required this.password,
    required this.child,
  });

  /// What the builder of the [RawPasswordReveal] got.
  final RawPasswordDetails password;

  /// The button, which needs no name and does nothing by itself.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onHold = password.onHold;
    if (onHold == null) return child;
    return TextFieldTapRegion(
      child: Semantics(
        container: true,
        button: true,
        selected: !password.obscured,
        label: password.toggleLabel,
        onTap: password.toggle,
        excludeSemantics: true,
        child: ExcludeFocus(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              if (event.buttons == kPrimaryButton) onHold(true);
            },
            onPointerMove: (event) {
              final box = context.findRenderObject()! as RenderBox;
              // As any button, it is let go where the pointer leaves it.
              if (!box.size.contains(box.globalToLocal(event.position))) {
                onHold(false);
              }
            },
            onPointerUp: (_) => onHold(false),
            onPointerCancel: (_) => onHold(false),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty(
        'password',
        value: password.obscured,
        ifTrue: 'hidden',
        ifFalse: 'shown',
      ),
    );
  }
}
