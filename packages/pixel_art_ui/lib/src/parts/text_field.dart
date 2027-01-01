import 'dart:math' as math;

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
import 'button.dart';
import 'common.dart';
import 'editing.dart';
import 'field.dart';
import 'field_rows.dart';
import 'focus.dart';
import 'in_field.dart';
import 'inputs.dart' show PixelFieldButton;
import 'select.dart';

part 'tag_input.dart';

/// A text field with a label above it and a help or error text below.
///
/// With [maxLines] above 1 or null it has several lines.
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
    this.suggestion,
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
       required = false,
       suggestion = null;

  final bool _bare;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// An icon before the text.
  final Widget? leading;

  /// An icon, a button or a short text after the text. A field with an error
  /// shows the error icon instead.
  final Widget? trailing;

  /// A text before the user's text, such as "https://" or a currency.
  final String? prefixText;

  /// A text after the user's text, such as a unit.
  final String? suffixText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user submits the text, before [onSubmitted].
  ///
  /// When null, the focus also moves: to the next field, or out of this one
  /// when it is done.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard to show, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden.
  final bool obscureText;

  /// What autofill can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// Builds the menu for selected text; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `padding`, `minimumSize` and `textStyle`.
  final PixelStyle? style;

  /// Checks the text in a `RawForm` or a [Form] and returns the error, or null
  /// when it is good.
  ///
  /// An [errorText] is shown instead of it.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] checks the text; as the form does when null.
  final AutovalidateMode? autovalidateMode;

  /// Whether it must be filled in. The label then has a star.
  final bool required;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret. Tab takes it, typing on makes it
  /// shorter, and Escape hides it. A phone shows a button.
  final String? suggestion;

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
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null));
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
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.textMuted),
      suggestionButtonBuilder: (context, take) => _TakeKey(
        take: take,
        // In text of several lines Flutter sets what stands among the letters
        // as much larger as they are: the key is drawn on the page's own grid.
        grid: widget.maxLines == 1 ? null : grid,
      ),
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
            pixelRoom(
              theme,
              pixelInsetsFor(Directionality.of(context), 5, 3, 4, 3),
            );
        final text = Stack(
          children: [
            if (details.isEmpty && widget.hintText != null)
              Positioned.fill(
                // The field reads it itself.
                child: ExcludeSemantics(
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
              ),
            PixelDeviceBox(style: style, child: details.editableText),
          ],
        );
        if (widget._bare) return text;
        final error = details.isError;
        // A button stays in error, such as the one that shows a password.
        final end = error && widget.trailing is! PixelFieldButton
            ? PixelIcon(PixelIcons.error, color: c.danger.face)
            : widget.trailing;
        final oneLine = widget.maxLines == 1;
        final least = look.artMinimumSize(grid) ?? (24, pixelLeast(theme, 20));
        // The well of one line, in art pixels.
        final well = math.max(
          least.$2,
          room.top + room.bottom + pixelLineArt(context, style),
        );
        // The same space after a button with a surface as above it.
        final band = theme.relief.band;
        final faced = pixelHasFace(end);
        final face = math.min(pixelKeyFace(context, theme), well - 4 - band);
        final after = !faced
            ? null
            : math.max(
                0.0,
                (well - band - face) ~/ 2 * u -
                    // The area that can be pressed has a part of this space.
                    (end is PixelIconButton
                        ? math.max(
                            0,
                            (RawTapTargets.of(context).sizeOn().width -
                                    face * u) /
                                2,
                          )
                        : 0),
              );
        final rtl = Directionality.of(context) == TextDirection.rtl;
        // The well's room above and below what it holds.
        Widget inRoom(Widget child) => Padding(
          padding: EdgeInsets.only(top: room.top * u, bottom: room.bottom * u),
          child: child,
        );
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: least,
            painter: (canvas) => canvas.well(
              colors: c,
              effects: look.relief(theme.relief),
              hovered: hovered,
              disabled: disabled,
              error: error,
              fill: disabled ? null : look.backgroundColor,
              edge: look.sideColor,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                left: rtl ? after ?? room.left * u : room.left * u,
                right: rtl ? room.right * u : after ?? room.right * u,
              ),
              // One line: its glyphs centred beside it; more: those before the
              // words on the first, what stands at the end on the last.
              child: Row(
                crossAxisAlignment: oneLine
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.end,
                children: [
                  Expanded(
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
                      ],
                    ),
                  ),
                  if (end != null) ...[
                    const PixelGapX(2),
                    // A key at the end takes the well's room above and below
                    // for its target, as tall as the well of one line.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: oneLine
                            ? 0
                            : (room.top + room.bottom) * u +
                                  style.fontSize! * style.height!,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: PixelInField(
                          most: well - 4 - band,
                          child: IconTheme.merge(
                            data: IconThemeData(color: glyphInk),
                            child: end,
                          ),
                        ),
                      ),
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
          // On the field's own node: with one between, the text would move to
          // another as a button comes beside it with the first letter.
          ? Semantics(label: name, child: raw)
          : raw,
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small key with an arrow. It stands among the text, in device pixels.
class _TakeKey extends StatefulWidget {
  const _TakeKey({required this.take, this.grid});

  final VoidCallback take;

  /// The grid it is drawn on; when null, that of the widgets around it.
  final PixelGrid? grid;

  @override
  State<_TakeKey> createState() => _TakeKeyState();
}

class _TakeKeyState extends State<_TakeKey> {
  bool _down = false;

  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = widget.grid ?? PixelGrid.of(context);
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    final sink = _down ? 1 : 0;
    return PixelGridScope(
      grid: grid,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: widget.take,
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: grid.art(4)),
            child: PixelPaint(
              // No taller than a line of the text.
              size: (touch ? 20 : 22, 12),
              painter: (canvas) {
                canvas.key(
                  c.key,
                  colors: c,
                  effects: theme.relief,
                  corner: PixelCorners.small,
                  front: math.min(1, theme.relief.band),
                  state: _down ? PixelKeyState.pressed : PixelKeyState.rest,
                );
                final sign = touch ? _arrow : _tab;
                canvas.bitmap(
                  sign,
                  (canvas.width - sign.width) ~/ 2,
                  3 + sink,
                  c.key.onFace,
                  mirror: touch && canvas.rtl,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  static final PixelBitmap _arrow = PixelBitmap(const [
    '....#..',
    '.....#.',
    '#######',
    '.....#.',
    '....#..',
  ]);

  // The cap's word, in letters small enough for a line of text.
  static final PixelBitmap _tab = PixelBitmap(const [
    '###..##..##.',
    '.#..#..#.#.#',
    '.#..####.##.',
    '.#..#..#.#.#',
    '.#..#..#.##.',
  ]);
}

// [words] set in the direction of their own first letter, whatever the
// field's: "https://" stays as written in a right-to-left field.
String _isolated(String words) => '\u2068$words\u2069';

bool get _appleCaret => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
