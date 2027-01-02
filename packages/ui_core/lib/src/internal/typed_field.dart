/// The controller and the focus of a field whose text is set apart while it is
/// typed. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

import 'focus_leaving.dart';

/// Keeps the controller and the focus node of a field, the app's or its own.
mixin TypedField<W extends StatefulWidget> on State<W> {
  /// The controller the app gave, or null.
  TextEditingController? get givenController;

  /// The focus node the app gave, or null.
  FocusNode? get givenFocusNode;

  /// Whether the app lets the user change it.
  bool get isChangeable;

  /// Whether it can only be read and copied.
  bool get readOnly;

  /// Whether it can have the focus.
  bool get enabled => readOnly || isChangeable;

  /// Whether the user can change it.
  bool get isEditable => isChangeable && !readOnly;

  /// Whether it takes the focus when it first appears.
  bool get autofocus;

  /// The user changed the text.
  void typed();

  /// The focus left the field.
  void left();

  /// The controller in use.
  TextEditingController get controller => _controller;
  late TextEditingController _controller;
  TextEditingController? _ownController;

  /// The focus node in use.
  FocusNode get focusNode => _node;
  late FocusNode _node;
  FocusNode? _ownNode;

  bool _autofocused = false;
  bool _writes = false;

  late final _leaving = RawFocusLeaving(
    hasFocus: () => !mounted || _node.hasFocus,
    left: left,
  );

  TextEditingController get _wantedController =>
      givenController ?? (_ownController ??= TextEditingController());
  FocusNode get _wantedNode =>
      givenFocusNode ?? (_ownNode ??= FocusNode(debugLabel: '$W'));

  @override
  void initState() {
    super.initState();
    _controller = _wantedController..addListener(_textChanged);
    _node = _wantedNode..addListener(_focusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!autofocus || _autofocused || !enabled) return;
    _autofocused = true;
    FocusScope.of(context).autofocus(_node);
  }

  /// Takes the app's new controller and focus node. Returns whether the
  /// controller is another one, which has to be written to.
  bool updateField() {
    final controller = _wantedController, node = _wantedNode;
    final other = controller != _controller;
    if (other) {
      _controller.removeListener(_textChanged);
      _controller = controller..addListener(_textChanged);
    }
    if (node != _node) {
      _node.removeListener(_focusChanged);
      _node = node..addListener(_focusChanged);
    }
    if (!enabled && _node.hasFocus) _node.unfocus();
    return other;
  }

  @override
  void dispose() {
    _leaving.dispose();
    _node.removeListener(_focusChanged);
    _controller.removeListener(_textChanged);
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  /// Writes what the field shows itself, without [typed].
  void write(String text) {
    if (_controller.text == text) return;
    _writes = true;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _writes = false;
  }

  /// Gives the field the focus, with the caret after the text.
  void takeFocus() {
    // On the web and on desktops a text field selects all of its text as it gets
    // the focus, and the next key replaces it, unless it asked for it itself.
    final field = _node.context?.findAncestorStateOfType<EditableTextState>();
    field == null ? _node.requestFocus() : field.requestKeyboard();
    _writes = true;
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    _writes = false;
  }

  void _textChanged() {
    if (!_writes && _controller.value.composing.isCollapsed) typed();
  }

  void _focusChanged() {
    if (!_node.hasFocus) _leaving.lost();
    setState(() {});
  }

  /// The states a field shows.
  Set<WidgetState> statesOf({required bool isError}) => {
    if (!enabled) WidgetState.disabled,
    if (enabled && _node.hasFocus) WidgetState.focused,
    if (isError) WidgetState.error,
  };
}
