import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/scroll.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/fonts.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'editing.dart';
import 'field.dart';
import 'focus.dart';
import 'select.dart';

part 'tag_input.dart';

/// A text field: a sunken well with its words set in device pixels, so the
/// glyphs, the caret (one art pixel wide), the selection and the composing
/// underline all sit on the art grid at any density, through every edit,
/// scroll and selection. Its label sits over the well, its help or error
/// under it; focus is the corner brackets round the well.
///
/// [maxLines] above 1 (or null) makes a text area.
///
/// ```dart
/// PixelTextField(labelText: 'Title', hintText: 'A book', onChanged: (v) => title = v)
/// ```
///
/// {@category Forms}
class PixelTextField extends StatefulWidget {
  /// A text field.
  const PixelTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.prefixText,
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.contextMenuBuilder = PixelTextContextMenu.editable,
    this.statesController,
    this.style,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.required = false,
  }) : _bare = false;

  // The editable alone, for a well drawn round more than its words (the tag
  // input's): no well, no frame.
  const PixelTextField._bare({
    this.controller,
    this.focusNode,
    this.hintText,
    this.onEditingComplete,
    this.enabled = true,
    this.style,
  }) : _bare = true,
       onChanged = null,
       labelText = null,
       helperText = null,
       errorText = null,
       semanticLabel = null,
       leading = null,
       trailing = null,
       prefixText = null,
       suffixText = null,
       onSubmitted = null,
       keyboardType = null,
       textInputAction = null,
       textCapitalization = TextCapitalization.none,
       obscureText = false,
       autofillHints = null,
       inputFormatters = null,
       readOnly = false,
       autofocus = false,
       maxLines = 1,
       minLines = null,
       maxLength = null,
       contextMenuBuilder = PixelTextContextMenu.editable,
       statesController = null,
       validator = null,
       onSaved = null,
       autovalidateMode = null,
       required = false;

  final bool _bare;

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The words over the well.
  final String? labelText;

  /// The words in an empty well.
  final String? hintText;

  /// Help under the well.
  final String? helperText;

  /// What is wrong, under the well; it marks the field in error.
  final String? errorText;

  /// Its name for a screen reader when there is no [labelText].
  final String? semanticLabel;

  /// A glyph at the well's start.
  final Widget? leading;

  /// A glyph or a short word at the well's end.
  final Widget? trailing;

  /// Words before the text inside the well, muted ("https://", "\$").
  final String? prefixText;

  /// Words after the text inside the well, muted ("kg", ".com").
  final String? suffixText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing finishes.
  final VoidCallback? onEditingComplete;

  /// The keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden.
  final bool obscureText;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// Rules for what may be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the field is on.
  final bool enabled;

  /// Whether the text can be read and selected but not changed.
  final bool readOnly;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// The menu over a selection: Pixel's ([PixelTextContextMenu]) unless
  /// given; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// States to hold on (as a state sheet does).
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.textFieldStyle], for the well in each
  /// state: its face (`backgroundColor`), its outline (`sideColor`; an
  /// error keeps the danger colour), the words (`foregroundColor`,
  /// `textStyle`), the glyphs at its ends (`iconColor`), the room inside
  /// (`padding`, 5, 3, 4, 3 art pixels of its own) and the least size
  /// (`minimumSize`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `sideColor`, `padding`, `minimumSize` and `textStyle`.
  final PixelStyle? style;

  /// Checks the text in a `RawForm` (or a [Form]): what is wrong, or null.
  /// Its answer shows under the well, as [errorText] does; [errorText] wins.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs on its own; null: the form's mode.
  final AutovalidateMode? autovalidateMode;

  /// Whether an answer is required: a star after the label, and said.
  final bool required;

  @override
  State<PixelTextField> createState() => _PixelTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _PixelTextFieldState extends State<PixelTextField> {
  PixelScrollController? _scroll;
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  TextSelectionControls? _handles;
  (TargetPlatform, double, double)? _handlesFor;

  // The selection handles, kept while the platform and the text's scale
  // hold.
  TextSelectionControls _handlesOf(double unit, double scale) {
    final key = (defaultTargetPlatform, unit, scale);
    if (key != _handlesFor) {
      _handlesFor = key;
      _handles = pixelSelectionControls(key.$1, unit: unit, scale: scale);
    }
    return _handles!;
  }

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'PixelTextField'));

  PixelScrollController _scrollFor(PixelGrid grid) {
    final inside = grid.inDevicePixels;
    final scroll = _scroll ??= PixelScrollController(grid: inside);
    scroll.grid = inside;
    return scroll;
  }

  @override
  void dispose() {
    _scroll?.dispose();
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final saved = widget.onSaved;
    if (validator == null && saved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: saved == null ? null : (_) => saved(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) =>
          _field(context, widget.errorText ?? state.errorText, (value) {
            state.didChange(value);
            widget.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final disabled = !widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = PixelStyleOf(layers, {if (disabled) WidgetState.disabled});
    final style = steady.text(theme.textTheme.body);
    final face = PixelFace.ofFamily(style.fontFamily) ?? PixelFace.ten;
    final fontPixel = (style.fontSize ?? 20) * grid.devicePixelRatio / face.em;
    final ink = disabled ? c.textFaint : steady.words(c.text);
    final u = grid.unit;
    final raw = RawTextField(
      controller: _controller,
      focusNode: _focus,
      statesController: widget.statesController,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      style: style.copyWith(color: ink),
      // In the device box, layout units are device pixels: the caret is one
      // art pixel wide and twelve font pixels tall, square, never fading.
      cursorWidth: grid.devicePixels.toDouble(),
      // Flutter draws an Apple caret two pixels taller than asked and centres
      // it; asking two less keeps its ends on the grid.
      cursorHeight: 12 * fontPixel - (_appleCaret ? 2 : 0),
      cursorRadius: Radius.zero,
      cursorOpacityAnimates: false,
      // Apple platforms move the caret two physical pixels to the left; a
      // pixel caret sits on the glyph edge on every platform.
      cursorOffset: Offset.zero,
      cursorColor: ink,
      // The text is laid out in device pixels and scaled to the screen; the
      // handles and the menu follow it, so they undo that scale.
      selectionControls: _handlesOf(
        u,
        PixelDeviceBox.blockScale(style, grid.devicePixelRatio) /
            grid.devicePixelRatio,
      ),
      contextMenuBuilder: switch (widget.contextMenuBuilder) {
        final menu? => (context, state) => pixelUnscaledMenu(
          state,
          menu(context, state),
        ),
        null => null,
      },
      magnifierConfiguration: PixelTextMagnifier.configuration,
      scrollController: _scrollFor(grid),
      builder: (context, details) {
        final states = details.states;
        final hovered = details.hovered || states.contains(WidgetState.hovered);
        final look = PixelStyleOf(layers, states);
        final glyphInk = look.glyph(c.textMuted);
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3);
        final text = Stack(
          children: [
            if (details.isEmpty && widget.hintText != null)
              Positioned.fill(
                child: PixelDeviceBox(
                  style: style,
                  child: Text(
                    widget.hintText!,
                    style: style.copyWith(
                      color: disabled ? c.textFaint : c.textMuted,
                    ),
                    maxLines: widget.maxLines == 1 ? 1 : null,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            PixelDeviceBox(style: style, child: details.editableText),
          ],
        );
        if (widget._bare) return text;
        final error = details.isError;
        final end = error
            ? PixelIcon(PixelIcons.error, color: c.danger.face)
            : widget.trailing;
        final oneLine = widget.maxLines == 1;
        // The well's room above and below what it holds.
        Widget inRoom(Widget child) => Padding(
          padding: EdgeInsets.only(top: room.top * u, bottom: room.bottom * u),
          child: child,
        );
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: look.artMinimumSize(grid) ?? (24, 20),
            painter: (canvas) => canvas.well(
              colors: c,
              effects: theme.effects,
              hovered: hovered,
              disabled: disabled,
              error: error,
              fill: disabled ? null : look.backgroundColor,
              edge: look.sideColor,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: room.left * u,
                right: room.right * u,
              ),
              // One line: its glyphs centred beside it; more: on the first.
              child: Row(
                crossAxisAlignment: oneLine
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (widget.leading case final lead?) ...[
                    inRoom(
                      IconTheme.merge(
                        data: IconThemeData(color: glyphInk),
                        child: lead,
                      ),
                    ),
                    const PixelGapX(3),
                  ],
                  if (widget.prefixText case final prefix?) ...[
                    inRoom(
                      pixelLabel(
                        Text(_isolated(prefix)),
                        style: style,
                        color: c.textMuted,
                      ),
                    ),
                    const PixelGapX(2),
                  ],
                  Expanded(child: inRoom(text)),
                  if (widget.suffixText case final suffix?) ...[
                    const PixelGapX(2),
                    inRoom(
                      pixelLabel(
                        Text(_isolated(suffix)),
                        style: style,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                  if (end != null) ...[
                    const PixelGapX(2),
                    // On one line a key at the end takes the well's room
                    // above and below for its target, as tall as the well.
                    IconTheme.merge(
                      data: IconThemeData(color: glyphInk),
                      child: oneLine ? end : inRoom(end),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    if (widget._bare) return raw;
    final name = widget.semanticLabel;
    return PixelField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: widget.labelText == null && name != null
          ? Semantics(container: true, label: name, child: raw)
          : raw,
    );
  }
}

// [words] set in the direction of their own first letter, whatever the
// field's: "https://" stays as written in a right-to-left field.
String _isolated(String words) => '\u2068$words\u2069';

bool get _appleCaret => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
