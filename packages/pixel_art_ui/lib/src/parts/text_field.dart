import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/scroll.dart';
import '../icons/icons.dart';
import '../theme/fonts.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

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
    this.statesController,
    this.style,
  });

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

  PixelScrollController _scrollFor(PixelGrid grid) {
    final inside = grid.inDevicePixels;
    final scroll = _scroll ??= PixelScrollController(grid: inside);
    scroll.grid = inside;
    return scroll;
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final error = widget.errorText;
    final disabled = !widget.enabled;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = PixelStyleOf(layers, {
      if (disabled) WidgetState.disabled,
      if (error != null) WidgetState.error,
    });
    final style = steady.text(theme.textTheme.body);
    final face = PixelFace.ofFamily(style.fontFamily) ?? PixelFace.ten;
    final fontPixel = (style.fontSize ?? 20) * grid.devicePixelRatio / face.em;
    final ink = disabled ? c.textFaint : steady.words(c.text);
    final u = grid.unit;
    final raw = RawTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      statesController: widget.statesController,
      hintText: widget.hintText,
      errorText: error,
      isError: error != null,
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
      onChanged: widget.onChanged,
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
      cursorColor: ink,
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
                    overflow: TextOverflow.clip,
                  ),
                ),
              ),
            PixelDeviceBox(style: style, child: details.editableText),
          ],
        );
        final end = error != null
            ? PixelIcon(PixelIcons.error, color: c.danger.face)
            : widget.trailing;
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            minSize: look.artMinimumSize(grid) ?? (24, 20),
            painter: (canvas) => canvas.well(
              colors: c,
              effects: theme.effects,
              hovered: hovered,
              disabled: disabled,
              error: error != null,
              fill: disabled ? null : look.backgroundColor,
              edge: look.sideColor,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                room.left * u,
                room.top * u,
                room.right * u,
                room.bottom * u,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.leading case final lead?) ...[
                    IconTheme.merge(
                      data: IconThemeData(color: glyphInk),
                      child: lead,
                    ),
                    const PixelGapX(3),
                  ],
                  Expanded(child: text),
                  if (end != null) ...[
                    const PixelGapX(2),
                    IconTheme.merge(
                      data: IconThemeData(color: glyphInk),
                      child: end,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    // On Apple platforms RawTextField moves the caret two physical pixels
    // to the left, dividing by the device pixel ratio it reads. The editable
    // is laid out in device pixels here, so that is a fraction of one and
    // the caret would blur. A pixel caret sits on the glyph edge on every
    // platform: the ratio the field reads makes the shift nothing, and the
    // grid and the device box keep the real one.
    final field = PixelGridScope(
      grid: grid,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(devicePixelRatio: 1e9),
        child: raw,
      ),
    );
    final label = widget.labelText;
    final under = error ?? widget.helperText;
    return Semantics(
      label: label ?? widget.semanticLabel,
      container: label != null || widget.semanticLabel != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            ExcludeSemantics(
              child: pixelLabel(
                Text(label),
                style: theme.textTheme.caption,
                color: disabled ? c.textFaint : c.textMuted,
              ),
            ),
            const PixelGapY(2),
          ],
          field,
          if (under != null) ...[
            const PixelGapY(2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (error != null) ...[
                  PixelIcon(PixelIcons.error, color: c.danger.face),
                  const PixelGapX(2),
                ],
                Expanded(
                  child: pixelLabel(
                    Text(under),
                    style: theme.textTheme.caption,
                    color: error != null ? c.dangerText : c.textMuted,
                    maxLines: null,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

bool get _appleCaret => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};
