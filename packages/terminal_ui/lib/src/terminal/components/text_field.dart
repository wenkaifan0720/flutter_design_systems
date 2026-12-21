/// The text field: one line of input in a box-drawn frame, its label cut
/// into the top line and its help or error into the bottom one.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../primitives/list_open.dart';
import '../primitives/control.dart';
import '../primitives/field_frame.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'editing.dart';
import '../primitives/style_slots.dart';

/// A text field drawn as a terminal form draws one: three lines tall, a
/// frame whose top line carries [labelText] and whose bottom line carries
/// [helperText] or, while there is one, [errorText] after a `✗`; the text
/// typed on the line between, after an optional [prompt] (`$`, `>`, `~/`).
///
/// The frame doubles in the accent while the field has focus, and draws in
/// the danger colour while it has an error. The caret is a block on the cell
/// after the text (before them, right to left), behind the character it
/// is on, blinking between solid and hollow so it always shows where the
/// next key lands; under Reduce Motion it holds still.
/// A note too long for the frame's line drops under the frame, wrapped.
///
/// It takes ui_core's [RawTextField] arguments by their names; [controller]
/// and [focusNode], when given, are the caller's to dispose.
///
/// ```dart
/// TermTextField(
///   labelText: 'branch',
///   hintText: 'main',
///   prompt: const Text('\u{E0A0}'),
///   onSubmitted: (value) => deploy(value),
/// )
/// ```
///
/// A form checks its answers where `TextFormField` takes a `validator`:
/// when the reader saves, give each problem to its field's [errorText], as
/// text (`titleError = title.text.trim().isEmpty ? 'enter a title' : null`),
/// and move the focus to the first one (`titleFocus.requestFocus()`); clear
/// it as they type.
///
/// ```dart
/// TermTextField(
///   labelText: 'title',
///   controller: title,
///   focusNode: titleFocus,
///   errorText: titleError,
///   onChanged: (_) => setState(() => titleError = null),
/// )
/// ```
///
/// Reads [TermStyle]'s `edge` (the frame), `foreground` (the text typed)
/// and `textStyle`.
class TermTextField extends StatefulWidget {
  /// A one-line text field in a three-line frame.
  const TermTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prompt,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.textDirection,
    this.style,
    this.lines = 1,
    this.prefixText,
    this.suffixText,
    this.suffix,
    this.framed = true,
  }) : assert(lines >= 1),
       inline = false,
       labelCols = null;

  /// A text field on one line, as a config file lays one out: the label,
  /// then the text typed in brackets, `name [ atlas-api ]`, the help or
  /// the error on the line under them. [labelCols] gives the label a width
  /// in cells, so the brackets of a column of fields line up.
  ///
  /// ```dart
  /// TermTextField.inline(
  ///   labelText: 'timeout',
  ///   labelCols: 16,
  ///   controller: timeout,
  ///   errorText: valid ? null : 'a number and s, m or h',
  /// )
  /// ```
  const TermTextField.inline({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prompt,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.textDirection,
    this.style,
    this.labelCols,
    this.prefixText,
    this.suffixText,
    this.suffix,
  }) : inline = true,
       framed = true,
       lines = 1;

  /// Whether it stands on one line ([TermTextField.inline]) rather than in
  /// a three-line frame.
  final bool inline;

  /// Whether it draws its own frame; false: its text alone on one line
  /// (the minimum tap target's height), for a part that frames them with more, as
  /// [TermTagInput] frames its tags and its text together. Its label and
  /// its help are then what a screen reader reads on it, drawn by the part
  /// round it.
  final bool framed;

  /// On one line, the label's width in cells; null for the label's own.
  final int? labelCols;

  /// The text; one given is the caller's to dispose.
  final TextEditingController? controller;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// What the field is, cut into the top line and read as its name.
  final String? labelText;

  /// The dim text shown while the field is empty.
  final String? hintText;

  /// Help, cut into the bottom line.
  final String? helperText;

  /// What is wrong with the value, cut into the bottom line in place of
  /// [helperText]; null while it is fine.
  final String? errorText;

  /// The label as a widget, in place of [labelText]'s text: a [Text] is cut
  /// into the top line as [labelText] is; any other widget (an icon and
  /// text) stands in the line as laid out. A screen reader reads
  /// [labelText], or a [Text]'s text.
  final Widget? label;

  /// The hint as a widget, in place of [hintText], dim while the field is
  /// empty.
  final Widget? hint;

  /// The help as a widget, in place of [helperText]: a [Text] goes into the
  /// bottom line while it fits; any other widget stands under the frame.
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: the field is in error
  /// while it is given, and it shows after the `✗` as [helper] does.
  final Widget? error;

  /// A glyph or two before the input, dim: `Text('$')`, `Text('>')`, an
  /// icon.
  final Widget? prompt;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called on Return, the field then giving up its focus. A field that
  /// keeps the focus after Return takes it in [onEditingComplete] instead.
  final ValueChanged<String>? onSubmitted;

  /// Called on Return in place of giving up the focus: a field that keeps
  /// it after Return (a tag input's, a combobox's, an add-another field)
  /// takes Return here, with no [onSubmitted]. Given both, Flutter
  /// restarts the text input of a field that kept its focus, and in a
  /// browser the restarted input takes no more typing.
  final VoidCallback? onEditingComplete;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, each character written `*`.
  final bool obscureText;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Whether the platform corrects spelling as you type.
  final bool autocorrect;

  /// The keyboard a phone shows.
  final TextInputType? keyboardType;

  /// The action key a phone shows.
  final TextInputAction? textInputAction;

  /// Rules each edit passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill may put here.
  final Iterable<String>? autofillHints;

  /// The direction the text runs in, when not the app's: left to right
  /// for a path, a command or a config value in a right-to-left app.
  final TextDirection? textDirection;

  /// Overrides, over the theme's [TermComponentThemes.textField]: `edge`
  /// (the frame), `foreground` (the text typed) and `textStyle` (their
  /// colour and weight).
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `mouseCursor`.
  final TermStyle? style;

  /// The lines of text the frame holds: more than one makes it a text
  /// area, Return starting a new line.
  final int lines;

  /// An add-on before the text typed, dim, ruled off from them:
  /// `https://`. It is not part of the value.
  final String? prefixText;

  /// An add-on after the text typed, dim, ruled off from them:
  /// `.slipway.dev`, `MB`.
  final String? suffixText;

  /// A control at the end of the line, inside the frame: a `[show]` that
  /// reveals a password, a `[×]` that clears.
  final Widget? suffix;

  @override
  State<TermTextField> createState() => _TermTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('prompt', prompt, defaultValue: null))
      ..add(FlagProperty('inline', value: inline, ifTrue: 'inline'))
      ..add(IntProperty('lines', lines, defaultValue: 1))
      ..add(StringProperty('prefixText', prefixText, defaultValue: null))
      ..add(StringProperty('suffixText', suffixText, defaultValue: null))
      ..add(IntProperty('labelCols', labelCols, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'),
      );
  }
}

class _TermTextFieldState extends State<TermTextField> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  TextEditingController? _ownController;
  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  final _input = GlobalKey();

  // The caret's blink: solid for half a second, hollow for half, and solid
  // again from the start at every edit and move, as a terminal's is. Hollow,
  // it still marks the cell the next key lands on.
  final _caretOn = ValueNotifier<bool>(true);
  Timer? _blink;
  FocusNode? _heardFocus;
  TextEditingController? _heardController;
  var _steady = false;
  var _half = const Duration(milliseconds: 500);

  void _hear() {
    final focus = _focus;
    final controller = _controller;
    if (!identical(focus, _heardFocus)) {
      _heardFocus?.removeListener(_restartBlink);
      _heardFocus = focus..addListener(_restartBlink);
    }
    if (!identical(controller, _heardController)) {
      _heardController?.removeListener(_restartBlink);
      _heardController = controller..addListener(_restartBlink);
    }
  }

  void _restartBlink() {
    _blink?.cancel();
    _blink = null;
    _caretOn.value = true;
    if (!mounted || _steady || !_focus.hasFocus) return;
    _blink = Timer.periodic(_half, (_) => _caretOn.value = !_caretOn.value);
  }

  @override
  void dispose() {
    _blink?.cancel();
    _heardFocus?.removeListener(_restartBlink);
    _heardController?.removeListener(_restartBlink);
    _caretOn.dispose();
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final enabled = widget.enabled;
    final hasError =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (hasError) WidgetState.error,
      if (_focus.hasFocus) WidgetState.focused,
    };
    final own = RawStyleOf([widget.style, theme.components.textField], states);
    // The input is as tall as its frame (three lines; on one line, the tap
    // floor), its words on the middle line: the padding round them is
    // still the field's, so a tap anywhere in the frame reaches it.
    final lh = grid.lineHeight;
    final floor = termMinTapTargetSize(context).height;
    final multiline = widget.lines > 1;
    final tall = widget.inline || !widget.framed
        ? math.max(lh, floor)
        : lh * (widget.lines + 2);
    final pad = multiline ? lh : (tall - lh) / 2;
    final words = theme.textStyle
        .merge(own.textStyle)
        .copyWith(
          color:
              own.foregroundColor ?? (enabled ? theme.foreground : theme.rule),
        );

    // The caret is the field's own block, not Flutter's. Flutter's stands
    // two pixels before its place on iOS and macOS (Material's offset for a
    // hairline caret), and holds a margin as wide as itself at the line's
    // end, which right to left is the start: the words typed stood a cell
    // inside the label and the hint. So Flutter's caret has no width and is
    // never shown, and the block is painted behind the words on the cell
    // the caret is at. Under Reduce Motion it holds still.
    final steady = rawReduceMotionOf(context) || theme.cursor.steady;
    final half = theme.cursor.blink ?? const Duration(milliseconds: 500);
    if (steady != _steady || half != _half) {
      _steady = steady;
      _half = half;
      // After this build: the notifier may have listeners painting.
      scheduleMicrotask(_restartBlink);
    }
    _hear();
    final caret = hasError ? theme.danger : theme.cursorColor;
    final rtl =
        (widget.textDirection ?? Directionality.of(context)) ==
        TextDirection.rtl;
    // The one pixel Flutter still keeps after the last character (its
    // caret's gap) is, right to left, before the first: the input stands a
    // pixel further out and its hint a pixel back in, so the words and the
    // hint both start on the cell the label does.
    final gap = rtl ? 1.0 : 0.0;
    final hint = widget.hintText;

    // ui_core's field. Its style restates what Material's laid under
    // Terminal's words (a theme's body text: 16 on a line of 1.5, letters
    // 0.5 apart, on the alphabetic baseline); every value the words set
    // wins, as they did over Material's.
    final fieldStyle = _materialBody.merge(words);
    final hintLine = widget.hint != null || rtl && hint != null
        ? Padding(
            padding: EdgeInsetsDirectional.only(start: gap),
            child: termLabel(
              context,
              widget.hint ?? Text(hint!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.dimStyle,
            ),
          )
        : hint == null
        ? null
        : Text(hint, style: fieldStyle.merge(theme.dimStyle));
    // The label, the frame and its help are the field's builder: a tap or a
    // long press anywhere in them reaches the field, as on Flutter's text
    // field's decoration, the space over and under the words too.
    return RawTextField(
      mouseCursor: termStateCursor([
        widget.style,
        TermTheme.of(context).components.textField,
      ], standard: WidgetStateMouseCursor.textable),
      controller: _controller,
      showCursor: false,
      focusNode: _focus,
      enabled: enabled,
      readOnly: widget.readOnly,
      obscureText: widget.obscureText,
      obscuringCharacter: '*',
      autofocus: widget.autofocus,
      autocorrect: widget.autocorrect,
      // Brought into view, the field shows its whole frame, the lines
      // over and under its words too, and a line of the page past them.
      scrollPadding: EdgeInsets.symmetric(
        horizontal: grid.cols(2),
        vertical: pad + grid.lineHeight,
      ),
      keyboardType:
          widget.keyboardType ?? (multiline ? TextInputType.multiline : null),
      textInputAction:
          widget.textInputAction ??
          (multiline ? TextInputAction.newline : null),
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      textDirection: widget.textDirection,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      maxLines: widget.lines,
      minLines: widget.lines,
      style: fieldStyle,
      cursorWidth: 0,
      cursorHeight: grid.fontSize * 1.25,
      keyboardAppearance: theme.brightness,
      hintText: hint,
      contextMenuBuilder: TermTextContextMenu.editable,
      selectionControls: TermTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: TermTextMagnifier.configuration,
      builder: (context, field) {
        Widget control = Padding(
          padding: EdgeInsets.symmetric(vertical: pad),
          child: hintLine == null
              ? field.editableText
              : RawTextFieldHint(field: field, hint: hintLine),
        );
        if (gap > 0) {
          control = Transform.translate(offset: Offset(gap, 0), child: control);
        }
        // The input of a field that opens a list (a combobox's, a tag input's)
        // says whether the list is up, as a select says it on its button.
        final open = TermListOpen.maybeOf(context);
        if (open != null) control = Semantics(expanded: open, child: control);
        if (enabled && !widget.readOnly) {
          control = CustomPaint(
            painter: _Caret(
              field: _input,
              focus: _focus,
              controller: _controller,
              on: _caretOn,
              color: caret,
              width: grid.cellWidth,
              height: grid.fontSize * 1.25,
              stroke: termStrokeWidth(theme, grid),
              shape: theme.cursor.shape,
              mark: termCursorMarkWidth(theme, grid),
              rtl: rtl,
            ),
            child: KeyedSubtree(key: _input, child: control),
          );
        }

        return RawInputDecorator(
          labelText: widget.labelText ?? termTextOf(widget.label),
          helperText: widget.helperText ?? termTextOf(widget.helper),
          errorText: widget.errorText ?? termTextOf(widget.error),
          isError: widget.error != null,
          enabled: enabled,
          focusNode: _focus,
          builder: (context, parts) {
            // The input takes the frame's whole height (its words centred on
            // the line), so the frame's area is the field's.
            // An add-on stands on the first line, ruled off from the words; at
            // most [most] wide, its words cut with an ellipsis, the rule whole.
            Widget addOn(String text, {required bool before, double? most}) {
              // A drawn rule: nothing a screen reader says.
              final rule = ExcludeSemantics(
                child: Text(
                  before ? ' │' : '│ ',
                  style: theme.textStyle.copyWith(color: theme.rule),
                ),
              );
              return Align(
                alignment: multiline
                    ? AlignmentDirectional.topStart
                    : AlignmentDirectional.center,
                widthFactor: 1,
                child: Padding(
                  padding: EdgeInsets.only(top: multiline ? pad : 0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: most ?? double.infinity,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!before) rule,
                        Flexible(
                          child: Text(
                            text,
                            style: theme.dimStyle,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (before) rule,
                      ],
                    ),
                  ),
                ),
              );
            }

            // The add-ons whole while they leave the words [_wordsCols] cells;
            // past that (larger text on a phone) the longer is cut first, each
            // to no less than its rule and three cells of words (two letters
            // and the ellipsis).
            (double?, double?) addOnWidths(double width) {
              final before = widget.prefixText;
              final after = widget.suffixText;
              if (!width.isFinite || (before == null && after == null)) {
                return (null, null);
              }
              double whole(String? t) =>
                  t == null ? 0 : grid.widthOf(t) + grid.cols(2);
              final a = whole(before);
              final b = whole(after);
              final prompt = widget.prompt;
              final promptWords = termTextOf(prompt);
              final room =
                  width -
                  grid.cols(_wordsCols) -
                  (prompt == null
                      ? 0
                      : (promptWords == null
                                ? grid.cols(2)
                                : grid.widthOf(promptWords)) +
                            grid.cellWidth) -
                  (before == null ? 0 : grid.cellWidth) -
                  (after == null ? 0 : grid.cellWidth) -
                  (widget.suffix == null ? 0 : grid.cols(4));
              if (a + b <= room) return (null, null);
              final least = grid.cols(5);
              if (before == null) return (null, math.max(least, room));
              if (after == null) return (math.max(least, room), null);
              final half = room / 2;
              if (a <= half) return (null, math.max(least, room - a));
              if (b <= half) return (math.max(least, room - b), null);
              return (math.max(least, half), math.max(least, half));
            }

            Widget rowIn(double width) {
              final (mostBefore, mostAfter) = addOnWidths(width);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.prompt != null) ...[
                    Align(
                      widthFactor: 1,
                      alignment: multiline
                          ? AlignmentDirectional.topStart
                          : AlignmentDirectional.center,
                      child: Padding(
                        padding: EdgeInsets.only(top: multiline ? pad : 0),
                        child: ExcludeSemantics(
                          child: termLabel(
                            context,
                            widget.prompt!,
                            style: theme.dimStyle,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: grid.cellWidth),
                  ],
                  if (widget.prefixText != null) ...[
                    addOn(widget.prefixText!, before: true, most: mostBefore),
                    SizedBox(width: grid.cellWidth),
                  ],
                  Expanded(
                    child: multiline || widget.obscureText
                        ? parts.control
                        : _EndMark(
                            controller: _controller,
                            focus: _focus,
                            child: parts.control,
                          ),
                  ),
                  if (widget.suffixText != null) ...[
                    SizedBox(width: grid.cellWidth),
                    addOn(widget.suffixText!, before: false, most: mostAfter),
                  ],
                  if (widget.suffix != null) ...[
                    SizedBox(width: grid.cellWidth),
                    Center(widthFactor: 1, child: widget.suffix),
                  ],
                ],
              );
            }

            final Widget row =
                widget.prefixText == null && widget.suffixText == null
                ? rowIn(double.infinity)
                : LayoutBuilder(builder: (context, box) => rowIn(box.maxWidth));
            // A field whose words run their own way (code, a path in a
            // right-to-left app) lays its prompt and words out that way too, so
            // the prompt stands before its words: `/ token`, not `token … /`.
            final textDirection = widget.textDirection;
            final line = textDirection == null
                ? row
                : Directionality(textDirection: textDirection, child: row);
            final Widget field;
            if (!widget.framed) {
              field = SizedBox(height: tall, child: line);
            } else if (widget.inline) {
              field = TermFieldLine(
                parts: parts,
                active: parts.focused,
                edge: own.sideColor,
                style: own,
                labelCols: widget.labelCols,
                label: widget.label,
                helper: widget.helper,
                error: widget.error,
                child: line,
              );
            } else {
              field = TermFieldFrame(
                parts: parts,
                active: parts.focused,
                edge: own.sideColor,
                style: own,
                lines: widget.lines,
                label: widget.label,
                helper: widget.helper,
                error: widget.error,
                child: line,
              );
            }
            if (widget.prefixText == null &&
                widget.suffixText == null &&
                widget.suffix == null) {
              return field;
            }
            // With add-ons the frame is one control: a tap on an add-on puts
            // the caret in the words, and the frame is focused while anything
            // in it is.
            return RawInputGroup(
              focusNode: _focus,
              enabled: enabled,
              isError: hasError,
              builder: (context, states, child) => child,
              child: field,
            );
          },
          child: control,
        );
      },
    );
  }
}

// The cells a field's words keep however long its add-ons are: a letter and
// the caret. As in Material's InputDecorator, the add-ons stay whole and the
// words have the rest, scrolling under the caret.
const _wordsCols = 2;

// The caret: a block on the cell the field's caret is at (after the
// words; before them, right to left), behind the words, while the field has
// the focus and nothing is selected: solid while the blink [on] shows it,
// else its outline in [stroke], as a terminal draws its cursor.
class _Caret extends CustomPainter {
  _Caret({
    required this.field,
    required this.focus,
    required this.controller,
    required this.on,
    required this.color,
    required this.width,
    required this.height,
    required this.stroke,
    required this.shape,
    required this.mark,
    required this.rtl,
  }) : super(repaint: Listenable.merge([focus, controller, on]));

  final GlobalKey field;
  final FocusNode focus;
  final TextEditingController controller;
  final ValueListenable<bool> on;
  final Color color;
  final double width;
  final double height;
  final double stroke;
  final TermCursorShape shape;
  final double mark;
  final bool rtl;

  static RenderEditable? _editable(RenderObject? node) {
    if (node == null || node is RenderEditable) return node as RenderEditable?;
    RenderEditable? found;
    node.visitChildren((child) => found ??= _editable(child));
    return found;
  }

  /// Where the block stands in [root]'s box, or null while there is no
  /// caret to show.
  static Rect? place(
    RenderObject? root, {
    required double width,
    required double height,
    required bool rtl,
  }) {
    final editable = _editable(root);
    if (root == null || editable == null || !editable.hasSize) return null;
    final selection = editable.selection;
    if (selection == null || !selection.isValid || !selection.isCollapsed) {
      return null;
    }
    // The caret's place on its line: the line's foot at the caret, with
    // none of the platform's offsets for a hairline.
    final foot = editable.getEndpointsForSelection(selection).first.point;
    final line = editable.preferredLineHeight;
    final top = foot.dy - line + (line - height) / 2;
    final left = rtl ? foot.dx - width : foot.dx;
    return MatrixUtils.transformRect(
      editable.getTransformTo(root),
      Rect.fromLTWH(left, top, width, height),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!focus.hasFocus) return;
    final rect = place(
      field.currentContext?.findRenderObject(),
      width: width,
      height: height,
      rtl: rtl,
    );
    if (rect == null) return;
    if (shape != TermCursorShape.block) {
      // A bar, an underline or an outline shows while the blink is on and is
      // gone while it is off, as a terminal's is.
      if (on.value) {
        termPaintCursorShape(
          canvas,
          rect,
          shape,
          Paint()..color = color,
          width: mark,
          rtl: rtl,
        );
      }
    } else if (on.value) {
      canvas.drawRect(rect, Paint()..color = color);
    } else {
      canvas.drawRect(
        rect.deflate(stroke / 2),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_Caret old) =>
      old.color != color ||
      old.focus != focus ||
      old.controller != controller ||
      old.on != on ||
      old.field != field ||
      old.width != width ||
      old.height != height ||
      old.stroke != stroke ||
      old.shape != shape ||
      old.mark != mark ||
      old.rtl != rtl;
}

// Words longer than their line, while the keyboard is elsewhere: the last
// cell says there is more (`feat/rate-l…`), as a pager marks a line that runs
// past the screen, rather than the words stopping as if they were whole.
// Typing in the field, the words scroll under the caret as readline's do.
class _EndMark extends StatelessWidget {
  const _EndMark({
    required this.controller,
    required this.focus,
    required this.child,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focus]),
      child: child,
      builder: (context, field) => LayoutBuilder(
        builder: (context, c) {
          final more =
              !focus.hasFocus &&
              c.maxWidth.isFinite &&
              grid.widthOf(controller.text) > c.maxWidth + 0.5;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: field!),
              if (more)
                ExcludeSemantics(
                  child: SizedBox(
                    width: grid.cellWidth,
                    child: Center(
                      child: Text(
                        context.termGlyphs.more,
                        style: theme.dimStyle,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
