/// Text fields.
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
import 'key_hint.dart';
import '../primitives/style_slots.dart';

/// A text field in a frame, for one line or, with [lines], for several.
///
/// [TermTextField.inline] has no frame around its label. It has no `validator`:
/// check the text yourself and give the result to [errorText].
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
/// ```dart
/// TermTextField(
///   labelText: 'title',
///   controller: title,
///   focusNode: titleFocus,
///   errorText: titleError,
///   onChanged: (_) => setState(() => titleError = null),
/// )
/// ```
class TermTextField extends StatefulWidget {
  /// A field in a frame.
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
    this.maxLines,
    this.prefixText,
    this.suffixText,
    this.suffix,
    this.suggestion,
    this.framed = true,
  }) : assert(lines >= 1),
       assert(
         maxLines == null || maxLines >= lines,
         'maxLines is no less than lines.',
       ),
       assert(
         maxLines == null || maxLines == lines || framed && !obscureText,
         'Only words that can be read, in a frame of their own, take more '
         'lines.',
       ),
       inline = false,
       labelCols = null;

  /// A field on one line, with the label before it.
  ///
  /// Give several the same [labelCols], so that they line up.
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
    this.suggestion,
  }) : inline = true,
       framed = true,
       maxLines = null,
       lines = 1;

  /// Whether it is on one line.
  final bool inline;

  /// Whether it draws its frame. If false, draw it yourself, with the label and
  /// the help text.
  final bool framed;

  /// The width of the label in cells, for one on one line; null takes the
  /// label's own.
  final int? labelCols;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro term.focusNode}
  final FocusNode? focusNode;

  /// The label, in the top of the frame.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What is before the text, such as a "$" or an icon.
  final Widget? prompt;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed. The field then loses the
  /// focus; to keep it, use [onEditingComplete] instead.
  final ValueChanged<String>? onSubmitted;

  /// Called when Enter is pressed. The field keeps the focus then. Don't give
  /// it together with [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// {@macro term.autofocus}
  final bool autofocus;

  /// Whether the device corrects the spelling.
  final bool autocorrect;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// The direction of the text; null takes the app's. Set it for a path or a
  /// command.
  final TextDirection? textDirection;

  /// Its style, over [TermComponentThemes.textField]. `sideColor` is the colour
  /// of the frame.
  ///
  /// Doesn't use `backgroundColor` and `alignment`.
  final TermStyle? style;

  /// The number of lines. With more than one, Enter starts a new line.
  final int lines;

  /// The number of lines it grows to before it scrolls; null keeps it at
  /// [lines].
  final int? maxLines;

  /// A fixed text before what is typed, such as "https://".
  final String? prefixText;

  /// A fixed text after what is typed, such as "MB".
  final String? suffixText;

  /// A button at the end, such as one to clear the text.
  final Widget? suffix;

  /// The whole text as it could go on; what is still missing is shown after the
  /// caret, in grey.
  ///
  /// Tab takes all of it, Alt or Ctrl with the arrow key one word, and Escape
  /// hides it.
  final String? suggestion;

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
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(StringProperty('prefixText', prefixText, defaultValue: null))
      ..add(StringProperty('suffixText', suffixText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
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
    final most = widget.maxLines ?? widget.lines;
    final grows = most > widget.lines;
    final multiline = most > 1;
    final tall = widget.inline || !widget.framed
        ? math.max(lh, floor)
        : lh * (widget.lines + 2);
    final pad = multiline ? lh : (tall - lh) / 2;
    // The frame is drawn along the middle of its first and last line: the input,
    // which a screen reader and a browser outline, ends there.
    final rim = widget.framed && !widget.inline ? lh / 2 : 0.0;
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
    final hint = widget.hintText;

    // ui_core's field. Its style restates what Material's laid under
    // Terminal's words (a theme's body text: 16 on a line of 1.5, letters
    // 0.5 apart, on the alphabetic baseline); every value the words set
    // wins, as they did over Material's.
    final fieldStyle = _materialBody.merge(words);
    final hintLine = widget.hint != null
        ? termLabel(
            context,
            widget.hint!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.dimStyle,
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
      maxLines: most,
      minLines: widget.lines,
      style: fieldStyle,
      cursorWidth: 0,
      cursorHeight: grid.fontSize * 1.25,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: theme.dim),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      keyboardAppearance: theme.brightness,
      hintText: hint,
      contextMenuBuilder: TermTextContextMenu.editable,
      selectionControls: TermTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: TermTextMagnifier.configuration,
      builder: (context, field) {
        Widget control = Padding(
          padding: EdgeInsets.symmetric(vertical: pad - rim),
          child: hintLine == null
              ? field.editableText
              : RawTextFieldHint(
                  field: field,
                  // A hint of two lines, in large letters, doesn't hold a
                  // field that grows two lines high once something is written.
                  hint: grows && !field.isEmpty
                      ? const SizedBox.shrink()
                      : hintLine,
                ),
        );
        // The input of a field that opens a list (a combobox's, a tag input's)
        // says whether the list is up, as a select says it on its button.
        final open = TermListOpen.maybeOf(context);
        if (open != null) control = Semantics(expanded: open, child: control);
        if (enabled && !widget.readOnly) {
          // The caret stands behind the letter it is on. Before suggested words it
          // is over their first, with the letter in the colour of words on it.
          final next = field.suggested?.characters.first;
          final painter = _Caret(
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
            letter: next == null || next.trim().isEmpty ? null : next,
            letterStyle: words.copyWith(
              color: theme.onAccent,
              fontSize: grid.fontSize,
            ),
          );
          control = CustomPaint(
            painter: next == null ? painter : null,
            foregroundPainter: next == null ? null : painter,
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
              final row = Row(
                // A frame that grows is as high as its words are.
                crossAxisAlignment: grows
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.stretch,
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
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: rim),
                      child: multiline || widget.obscureText
                          ? parts.control
                          : _EndMark(
                              controller: _controller,
                              focus: _focus,
                              child: parts.control,
                            ),
                    ),
                  ),
                  if (widget.suffixText != null) ...[
                    SizedBox(width: grid.cellWidth),
                    addOn(widget.suffixText!, before: false, most: mostAfter),
                  ],
                  if (widget.suffix != null && !grows) ...[
                    SizedBox(width: grid.cellWidth),
                    Center(widthFactor: 1, child: widget.suffix),
                  ],
                ],
              );
              if (widget.suffix == null || !grows) return row;
              // Beside words that grow it stands on the last line.
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: row),
                  SizedBox(width: grid.cellWidth),
                  SizedBox(
                    height: lh + 2 * pad,
                    child: Center(widthFactor: 1, child: widget.suffix),
                  ),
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
                grows: grows,
                padded: grows,
                label: widget.label,
                helper: widget.helper,
                error: widget.error,
                child: line,
              );
            }
            // The frame is one control: a tap on an add-on puts the caret in
            // the words, and the frame is focused while anything in it is. It
            // is one without add-ons too: a clear button that comes with the
            // first letter then leaves the words where they stand.
            return RawInputGroup(
              focusNode: _focus,
              enabled: enabled,
              isError: hasError,
              // The field's own, over the whole frame.
              mouseCursor: MouseCursor.defer,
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
    this.letter,
    this.letterStyle,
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

  // The letter it covers, drawn over it: the first of suggested words.
  final String? letter;
  final TextStyle? letterStyle;

  static RenderEditable? _editable(RenderObject? node) {
    if (node == null || node is RenderEditable) return node as RenderEditable?;
    RenderEditable? found;
    node.visitChildren((child) => found ??= _editable(child));
    return found;
  }

  /// Where the cursor is; null while there is none.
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
      if (letter case final letter?) {
        final painter = TextPainter(
          text: TextSpan(text: letter, style: letterStyle),
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        )..layout();
        painter.paint(
          canvas,
          Offset(
            rtl ? rect.right - painter.width : rect.left,
            rect.center.dy - painter.height / 2,
          ),
        );
        painter.dispose();
      }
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
      old.rtl != rtl ||
      old.letter != letter ||
      old.letterStyle != letterStyle;
}

// What takes the suggested words, behind them: the key's name, or on a phone an
// arrow in brackets.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final keys = termKeysShown(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final glyph = rtl ? theme.glyphs.back : theme.glyphs.forward;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: grid.cellWidth),
          child: ColoredBox(
            color: termNeutralTagGround(theme.rule, theme.background),
            child: Text(
              keys
                  ? ' ${termKeyLabel(const SingleActivator(LogicalKeyboardKey.tab))} '
                  : '  $glyph  ',
              maxLines: 1,
              softWrap: false,
              textDirection: TextDirection.ltr,
              // The cells are the field's, which has grown with the reader's
              // text already.
              textScaler: MediaQuery.textScalerOf(context),
              style: theme.textStyle,
            ),
          ),
        ),
      ),
    );
  }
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
