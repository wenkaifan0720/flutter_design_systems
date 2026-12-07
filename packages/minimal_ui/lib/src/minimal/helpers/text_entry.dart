import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/text_selection.dart';
import '../theme.dart';
import 'field.dart';
import 'text_field_frame.dart';

/// The one way Minimal edits text, on ui_core's [RawTextField]: the look
/// draws the box (its border, fill, ring, side space and a minimum height
/// from a control's height), and the editable inside it is bare, exactly one
/// line of text tall, placed by alignment. A line then stands where the look
/// put it at any density and text size.
///
/// Icons, buttons, add-ons, counters, help and error are the look's own
/// widgets beside or under the box. The caret is the theme's primary,
/// [MinimalFieldMetrics.cursor] wide; the selection menu is
/// [MinimalTextSelectionMenu], the handles [minimalSelectionControls] and
/// the lens [MinimalTextMagnifier]. The rest is [RawTextField]'s.
class MinimalBareTextField extends StatelessWidget {
  /// A bare field showing [hint] in [hintStyle] while empty.
  const MinimalBareTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.style,
    this.hint,
    this.hintStyle,
    this.hintMaxLines,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.autofillHints = const <String>[],
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
  });

  /// The text, as `TextField.controller`.
  final TextEditingController? controller;

  /// The focus, as `TextField.focusNode`.
  final FocusNode? focusNode;

  /// The typed text's style.
  final TextStyle? style;

  /// The text shown while the field is empty.
  final String? hint;

  /// The [hint]'s style.
  final TextStyle? hintStyle;

  /// Caps the hint's lines. A one-line box gives 1: Flutter keeps the box at
  /// the hint's height once text is typed, so a hint that wraps would hold
  /// the box at two lines and leave the typed line at its top.
  final int? hintMaxLines;

  /// As `TextField.enabled`.
  final bool enabled;

  /// As `TextField.readOnly`.
  final bool readOnly;

  /// As `TextField.autofocus`.
  final bool autofocus;

  /// As `TextField.keyboardType`.
  final TextInputType? keyboardType;

  /// As `TextField.textInputAction`.
  final TextInputAction? textInputAction;

  /// As `TextField.textCapitalization`.
  final TextCapitalization textCapitalization;

  /// As `TextField.autocorrect`.
  final bool autocorrect;

  /// As `TextField.enableSuggestions`.
  final bool enableSuggestions;

  /// As `TextField.obscureText`.
  final bool obscureText;

  /// As `TextField.maxLines`.
  final int? maxLines;

  /// As `TextField.minLines`.
  final int? minLines;

  /// As `TextField.inputFormatters`.
  final List<TextInputFormatter>? inputFormatters;

  /// As `TextField.autofillHints`.
  final Iterable<String>? autofillHints;

  /// As `TextField.onChanged`.
  final ValueChanged<String>? onChanged;

  /// As `TextField.onSubmitted`.
  final ValueChanged<String>? onSubmitted;

  /// As `TextField.onEditingComplete`.
  final VoidCallback? onEditingComplete;

  @override
  Widget build(BuildContext context) {
    final frame = MinimalTextFieldFrame.of(context, focusNode);
    return RawTextField(
      controller: controller,
      contextMenuBuilder: MinimalTextSelectionMenu.editable,
      selectionControls: minimalSelectionControls(context),
      magnifierConfiguration: MinimalTextMagnifier.configuration,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: minLines,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      cursorColor: context.minimalTheme.primary,
      selectionColor: minimalSelectionColor(context.minimalTheme),
      cursorWidth: MinimalFieldMetrics.cursor,
      keyboardAppearance: _brightness(context),
      style: _materialBase.merge(style),
      hintText: hint,
      builder: (context, field) {
        final entry = hint == null
            ? field.editableText
            : RawTextFieldHint(
                field: field,
                hint: Text(
                  hint!,
                  style: _materialBase.merge(hintStyle),
                  maxLines: hintMaxLines,
                  overflow: hintMaxLines == null ? null : TextOverflow.ellipsis,
                ),
              );
        // A field round this entry (a text field's label, box and help) is
        // drawn here, so all of it is the text field's.
        return frame?.call(entry) ?? entry;
      },
    );
  }
}

// What Material's TextField laid under the look's style (its theme's bodyLarge): every value Minimal's own style sets
// wins. inherit: false keeps an ambient DefaultTextStyle out, as TextField's theme did.
const TextStyle _materialBase = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);

// The keyboard's look, as TextField took it from the theme.
Brightness _brightness(BuildContext context) => context.minimalTheme.brightness;

/// The height one line of [style] takes at the text scale in [context]: the
/// look's styles set a line height and even leading, so a line's box is its
/// scaled size times its height.
double minimalLineHeight(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
    (style.height ?? 1);

/// The padding above and below a field's text inside its borders so that a
/// first line [line] tall stands where a single line does in a box [height]
/// tall with borders [borderWidth] wide: half of what the line leaves, never
/// under [least]. One line in such a box is centred by alignment; this places
/// the first of several.
double minimalLinePadding({
  required double height,
  required double borderWidth,
  required double line,
  double least = 0,
}) {
  final padding = (height - line) / 2 - borderWidth;
  return padding < least ? least : padding;
}

/// The padding above and below a field's text; the same as
/// [minimalLinePadding].
@Deprecated('Use minimalLinePadding. This was deprecated in minimal_ui 4.1.0.')
double minimalLineAir({
  required double height,
  required double rim,
  required double line,
  double least = 0,
}) => minimalLinePadding(
  height: height,
  borderWidth: rim,
  line: line,
  least: least,
);

/// Minimal's selection handles for the platform
/// ([MinimalTextSelectionControls.forPlatform]): a pin under each end of the
/// selection on a phone or a tablet, none on a desktop. A handle the field
/// hides takes no tap.
TextSelectionControls minimalSelectionControls(BuildContext context) =>
    MinimalTextSelectionControls.forPlatform(defaultTargetPlatform);

/// The colour behind selected text: the primary at 24%.
Color minimalSelectionColor(MinimalThemeData t) =>
    t.primary.withValues(alpha: 0.24);
