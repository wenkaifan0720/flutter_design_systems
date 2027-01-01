/// A field for a one-time code, drawn as boxes.
library;

import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'internal/browser_menu.dart';
import 'internal/control_click.dart';
import 'internal/decimal.dart' show digitValue;
import 'internal/desktop_semantics.dart';
import 'internal/field_menu_keys.dart';
import 'internal/hidden_text.dart';
import 'internal/key_owner.dart' show opensContextMenu;
import 'internal/page_scrolls.dart';
import 'localizations.dart';

/// Holds the code of a [RawOtpField]. You create it and dispose it.
///
/// ```dart
/// RawOtpController(length: 6)
/// ```
///
/// {@category Forms & fields}
class RawOtpController extends ChangeNotifier {
  /// A code of [length] characters that starts with [initialValue]. With [text]
  /// the code is in that controller, which you dispose, and [initialValue]
  /// isn't used.
  RawOtpController({
    required this.length,
    String initialValue = '',
    RegExp? allowed,
    TextEditingController? text,
  }) : assert(length > 0),
       allowed = allowed ?? RegExp(r'\d'),
       _ownsText = text == null {
    this.text = text ?? TextEditingController(text: _clean(initialValue));
    if (!_ownsText) {
      // Only an input holding what the code does not take is rewritten: a
      // clean one (the usual, empty) is left alone, so the form's listeners
      // hear nothing while the field is being built.
      final clean = _clean(this.text.text);
      if (clean != this.text.text) {
        this.text.value = TextEditingValue(
          text: clean,
          selection: TextSelection.collapsed(offset: clean.length),
        );
      }
      _last = clean;
    }
    this.text.addListener(_changed);
  }

  final bool _ownsText;

  /// The number of characters.
  final int length;

  /// Which characters it takes; digits by default. Digits of other scripts
  /// become 0 to 9.
  final RegExp allowed;

  /// The text controller behind the boxes.
  late final TextEditingController text;

  String _last = '';

  /// The code so far.
  String get value => text.text;

  /// Whether the code is complete.
  bool get isComplete => text.text.length == length;

  /// The box for the next character, from 0; the last box when the code is
  /// complete.
  int get activeIndex =>
      text.text.length >= length ? length - 1 : text.text.length;

  /// The character in box [index]; empty when there is none.
  String charAt(int index) => index < text.text.length ? text.text[index] : '';

  /// Clears the code.
  void clear() => text.clear();

  /// Sets the code to [raw], without the characters that aren't allowed or
  /// don't fit.
  void fill(String raw) {
    final clean = _clean(raw);
    text.value = TextEditingValue(
      text: clean,
      selection: TextSelection.collapsed(offset: clean.length),
    );
  }

  /// Sets the code from the clipboard, for a Paste button of yours.
  Future<void> paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text;
    if (raw != null) fill(raw);
  }

  // [character] as the code holds it: a digit of any script as 0 to 9 where
  // the code takes that; null for one it does not take.
  String? _held(String character) {
    if (allowed.hasMatch(character)) return character;
    final digit = digitValue(character);
    return digit != null && allowed.hasMatch('$digit') ? '$digit' : null;
  }

  String _clean(String raw) {
    final kept = [for (final character in raw.split('')) ?_held(character)]
        .join();
    return kept.length > length ? kept.substring(0, length) : kept;
  }

  void _changed() {
    final value = text.value;
    final clean = _clean(value.text);
    // The caret always sits after the last character: one model, no
    // selection inside the code.
    final end = TextSelection.collapsed(offset: clean.length);
    if (clean != value.text || value.selection != end) {
      text.value = value.copyWith(
        text: clean,
        selection: end,
        composing: TextRange.empty,
      );
      return;
    }
    if (clean != _last) {
      _last = clean;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    text.removeListener(_changed);
    if (_ownsText) text.dispose();
    super.dispose();
  }
}

/// What [RawOtpField.slotBuilder] gets to draw a box.
///
/// {@category Forms & fields}
@immutable
class RawOtpSlot {
  /// Made by the field.
  const RawOtpSlot({
    required this.index,
    required this.character,
    required this.active,
    required this.focused,
    required this.enabled,
    required this.isError,
    required this.obscured,
    this.hovered = false,
  });

  /// The place of the box, from 0.
  final int index;

  /// The character to show, a digit in the user's script; empty when there is
  /// none. When [obscured], show a dot instead.
  final String character;

  /// Whether the next character goes here. Draw a caret or a ring when it is
  /// also [focused].
  final bool active;

  /// Whether the field has the focus.
  final bool focused;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the code is wrong.
  final bool isError;

  /// Whether the characters are hidden.
  final bool obscured;

  /// Whether the pointer is over any of the boxes, also when the field is
  /// disabled.
  final bool hovered;

  /// Whether it has a character.
  bool get filled => character.isNotEmpty;
}

/// Builds a box.
///
/// {@category Forms & fields}
typedef RawOtpSlotBuilder = Widget Function(
  BuildContext context,
  RawOtpSlot slot,
);

/// Lays out the boxes, such as with a dash in the middle.
///
/// {@category Forms & fields}
typedef RawOtpLayoutBuilder = Widget Function(
  BuildContext context,
  List<Widget> slots,
);

/// Builds the menu of a long press or a right click, at [anchors]. [items] has
/// one item, Paste.
///
/// {@category Forms & fields}
typedef RawOtpContextMenuBuilder = Widget Function(
  BuildContext context,
  TextSelectionToolbarAnchors anchors,
  List<ContextMenuButtonItem> items,
);

/// A field for a one-time code, with a box for each character.
///
/// It is a single text field, so pasting a code or taking it from a text
/// message fills all the boxes.
///
/// ```dart
/// RawOtpField(
///   length: 4,
///   slotBuilder: (context, slot) => Text(slot.character),
/// )
/// ```
///
/// {@category Forms & fields}
class RawOtpField extends StatefulWidget {
  /// A code field with [length] boxes.
  const RawOtpField({
    super.key,
    required this.slotBuilder,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.layoutBuilder,
    this.onChanged,
    this.onCompleted,
    this.autofocus = false,
    this.enabled = true,
    this.isError = false,
    this.obscureText = false,
    this.keyboardType = TextInputType.number,
    this.textDirection = TextDirection.ltr,
    this.semanticLabel,
    this.textInputAction,
    this.onEditingComplete,
    this.contextMenuBuilder,
    this.onSubmitted,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.mouseCursor,
  });

  /// The mouse cursor; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the text cursor.
  final MouseCursor? mouseCursor;

  /// Builds a box.
  final RawOtpSlotBuilder slotBuilder;

  /// The number of boxes. Not used with a [controller], which sets it.
  final int length;

  /// The code, which you dispose; null creates one.
  final RawOtpController? controller;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Lays out the boxes; null uses a row.
  final RawOtpLayoutBuilder? layoutBuilder;

  /// Called with the code when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code each time it becomes complete.
  final ValueChanged<String>? onCompleted;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the code is wrong. It is also shown as wrong when a
  /// `RawInputDecorator` round it has an error.
  final bool isError;

  /// Whether the characters are hidden, as in a PIN.
  final bool obscureText;

  /// The type of keyboard.
  final TextInputType keyboardType;

  /// The order of the boxes: left to right by default, also in a right-to-left
  /// app.
  final TextDirection textDirection;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.oneTimeCodeLabel]. Give an empty string when a
  /// label round the field names it.
  final String? semanticLabel;

  /// The keyboard's action button; null uses Done.
  final TextInputAction? textInputAction;

  /// Called when the user presses the action button; null moves the focus as
  /// the button says, such as out of the field for Done.
  final VoidCallback? onEditingComplete;

  /// Builds the menu of a long press, a right click or the Menu key, which
  /// offers Paste when there is text to paste. Null shows none.
  final RawOtpContextMenuBuilder? contextMenuBuilder;

  /// Called with the code when the user presses the action button.
  final ValueChanged<String>? onSubmitted;

  /// Change what is typed, such as to capitals, before the characters that
  /// aren't allowed are removed.
  final List<TextInputFormatter> inputFormatters;

  /// What the platform may fill in; a one-time code by default.
  final Iterable<String> autofillHints;

  @override
  State<RawOtpField> createState() => _RawOtpFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        ObjectFlagProperty<RawOtpSlotBuilder>.has('slotBuilder', slotBuilder),
      )
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(
        DiagnosticsProperty<RawOtpController>(
          'controller',
          controller,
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
        ObjectFlagProperty<RawOtpLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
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
        FlagProperty(
          'obscureText',
          value: obscureText,
          ifTrue: 'obscureText',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: TextInputType.number,
        ),
      )
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: TextDirection.ltr,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOtpContextMenuBuilder>.has(
          'contextMenuBuilder',
          contextMenuBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const <TextInputFormatter>[],
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.oneTimeCode],
        ),
      );
  }
}

class _RawOtpFieldState extends State<RawOtpField> {
  RawOtpController? _own;
  FocusNode? _ownFocus;
  // The whole code the app was last told of; null once it is no longer whole.
  String? _completed;
  bool _hovered = false;
  // It stands where the finger was, so it goes as soon as the page moves.
  late final ContextMenuController _menu = ContextMenuController(
    onRemove: () {
      _moves?.removeListener(_menu.remove);
      _moves = null;
    },
  );
  Listenable? _moves;
  final GlobalKey<EditableTextState> _editable = GlobalKey<EditableTextState>();

  RawOtpController get _controller =>
      widget.controller ?? (_own ??= RawOtpController(length: widget.length));

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'RawOtpField'));

  @override
  void initState() {
    super.initState();
    RawDesktopSemantics.ensure();
    _controller.addListener(_changed);
    _focus.addListener(_focusChanged);
    if (_controller.isComplete) _completed = _controller.value;
  }

  @override
  void didUpdateWidget(RawOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    _menu.remove();
    _menuKeys.dispose();
    _controller.removeListener(_changed);
    _focus.removeListener(_focusChanged);
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _focusChanged() {
    // The menu belongs to the focused field: it goes when focus does.
    if (!_focus.hasFocus) _menu.remove();
    setState(() {});
  }

  void _tapped() {
    _menu.remove();
    // Focuses the input, or brings its keyboard back when it already has
    // focus and the keyboard was put away.
    _editable.currentState?.requestKeyboard();
  }

  // The focus a browser or a screen reader gives the node is the input's,
  // as a text field's: on the web the browser's focus rests on the node's
  // own input (as a route opens, or by a Tab of the browser's), and what is
  // typed there reaches the code only once the input has the app's focus.
  void _focusedFromNode() {
    if (_focus.canRequestFocus && !_focus.hasFocus) {
      _focus.requestFocus();
    } else {
      _editable.currentState?.requestKeyboard();
    }
  }

  late final FieldMenuKeys _menuKeys = FieldMenuKeys(
    isEmpty: () => false,
    close: _menu.remove,
  );

  // The Menu key, or Shift with F10, as in a text field.
  KeyEventResult _onMenuKey(FocusNode node, KeyEvent event) {
    if (_menuKeys.isOpen) return _menuKeys.onKeyEvent(event);
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final field = context.findRenderObject();
    if (apple ||
        !opensContextMenu(event) ||
        widget.contextMenuBuilder == null ||
        RawBrowserMenu.isShown ||
        field is! RenderBox) {
      return KeyEventResult.ignored;
    }
    // Under the box that the next character goes to.
    final box = (_controller.activeIndex + 0.5) / _controller.length;
    final at = widget.textDirection == TextDirection.rtl ? 1 - box : box;
    _openMenu(
      field.localToGlobal(Offset(field.size.width * at, field.size.height)),
      byKey: true,
    );
    return KeyEventResult.handled;
  }

  /// Opens the menu at [position] on the screen, when there is text to paste.
  Future<void> _openMenu(Offset position, {bool byKey = false}) async {
    final builder = widget.contextMenuBuilder;
    if (builder == null || !widget.enabled) return;
    _focus.requestFocus();
    if (!await Clipboard.hasStrings() || !mounted || !_focus.hasFocus) return;
    final items = <ContextMenuButtonItem>[
      ContextMenuButtonItem(
        type: ContextMenuButtonType.paste,
        onPressed: () {
          ContextMenuController.removeAny();
          _controller.paste();
        },
      ),
    ];
    _moves?.removeListener(_menu.remove);
    _moves = Listenable.merge([
      for (final s in scrollablesRound(context)) s.position,
    ])..addListener(_menu.remove);
    if (byKey) _menuKeys.opened();
    _menu.show(
      context: context,
      // A press on it is a press in the field, as on Flutter's own menu: it
      // took the focus, and the menu went before the press was over.
      // The Stack takes a menu that is Positioned, as the overlay does.
      contextMenuBuilder: (context) => TextFieldTapRegion(
        child: Stack(
          fit: StackFit.expand,
          children: [
            FieldMenu(
              keys: _menuKeys,
              child: builder(
                context,
                TextSelectionToolbarAnchors(primaryAnchor: position),
                items,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // A code is one line, so Up, Down, Page Up and Page Down do nothing. The
  // input's own action for them throws in a debug build, as the text is
  // centred.
  static final Map<Type, Action<Intent>> _noLines = {
    ExtendSelectionVerticallyToAdjacentLineIntent: DoNothingAction(),
    ExtendSelectionVerticallyToAdjacentPageIntent: DoNothingAction(),
  };

  void _changed() {
    setState(() {});
    final value = _controller.value;
    widget.onChanged?.call(value);
    // A new code in place of a wrong one is whole again without having been
    // anything else.
    final last = _completed;
    _completed = _controller.isComplete ? value : null;
    if (_completed != null && value != last) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final focused = _focus.hasFocus;
    // Its own error, or that of a field round it.
    final wrong = widget.isError || RawInputDecorator.isErrorOf(context);
    // A code of digits alone stands in the reader's; one with letters as typed.
    final words = RawWidgetsLocalizations.of(context);
    final digits = !c.allowed.hasMatch('A') && !c.allowed.hasMatch('a');
    String shown(String character) {
      final digit = digits ? int.tryParse(character) : null;
      return digit == null ? character : words.formatDecimal(digit);
    }

    final slots = [
      for (var i = 0; i < c.length; i++)
        widget.slotBuilder(
          context,
          RawOtpSlot(
            index: i,
            character: shown(c.charAt(i)),
            active: i == c.activeIndex && widget.enabled,
            focused: focused,
            enabled: widget.enabled,
            isError: wrong,
            obscured: widget.obscureText,
            hovered: _hovered,
          ),
        ),
    ];
    final boxes = Directionality(
      textDirection: widget.textDirection,
      child:
          widget.layoutBuilder?.call(context, slots) ??
          Row(mainAxisSize: MainAxisSize.min, children: slots),
    );
    const clear = Color(0x00000000);
    final input = HiddenText(
      isHidden: widget.obscureText,
      controller: c.text,
      focusNode: _focus,
      obscuringCharacter: '•',
      showKeyboard: () => _editable.currentState?.requestKeyboard(),
      builder: (context, controller, {required waits}) => EditableText(
        key: _editable,
        // The field's own detector takes the tap and the long press; the
        // renderer's would win the long press and open no menu.
        rendererIgnoresPointer: true,
        controller: controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        readOnly: !widget.enabled,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onEditingComplete: widget.onEditingComplete,
        onSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        autocorrect: false,
        enableSuggestions: false,
        showCursor: false,
        mouseCursor: switch (widget.mouseCursor) {
          null => null,
          final cursor => WidgetStateProperty.resolveAs<MouseCursor>(cursor, {
            if (!widget.enabled) WidgetState.disabled,
            if (wrong) WidgetState.error,
          }),
        },
        textAlign: TextAlign.center,
        inputFormatters: [
          if (waits) HiddenText.nothing,
          ...widget.inputFormatters,
          // First the digits of other scripts, one for one, then what is left over
          // goes.
          TextInputFormatter.withFunction(
            (_, next) => next.copyWith(
              text: next.text.split('').map((at) => c._held(at) ?? at).join(),
            ),
          ),
          FilteringTextInputFormatter.allow(c.allowed),
          LengthLimitingTextInputFormatter(c.length),
        ],
        style: const TextStyle(color: clear, fontSize: 1, height: 1),
        cursorColor: clear,
        backgroundCursorColor: clear,
        selectionColor: clear,
      ),
    );
    final keyed = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onMenuKey,
      child: Actions(actions: _noLines, child: input),
    );
    // One node: the input's, with the code's name, its length and whether
    // it is wrong on it. Its tap is the field's own (the input's renderer
    // ignores the pointer, so it gives the node none): a screen reader's
    // double tap focuses the code and brings the keyboard back.
    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel ?? words.oneTimeCodeLabel,
        onTap: widget.enabled ? _tapped : null,
        onFocus: widget.enabled ? _focusedFromNode : null,
        maxValueLength: c.length,
        currentValueLength: c.value.length,
        validationResult: wrong
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        enabled: widget.enabled,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(child: IgnorePointer(child: boxes)),
              // The input covers the boxes, so a tap anywhere on them focuses
              // it; it draws nothing.
              // Disabled, it takes neither focus nor a tap.
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !widget.enabled,
                  child: ExcludeFocus(
                    excluding: !widget.enabled,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: widget.enabled ? _tapped : null,
                      onLongPressStart: widget.contextMenuBuilder == null
                          ? null
                          : (d) => _openMenu(d.globalPosition),
                      onSecondaryTapUp: widget.contextMenuBuilder == null
                          ? null
                          : (d) => _openMenu(d.globalPosition),
                      child: ControlClicks(
                        onTapUp: widget.contextMenuBuilder == null
                            ? null
                            : (d) => _openMenu(d.globalPosition),
                        child: Opacity(
                          opacity: 0,
                          alwaysIncludeSemantics: true,
                          child: keyed,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
