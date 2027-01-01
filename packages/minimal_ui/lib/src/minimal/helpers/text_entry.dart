import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/text_selection.dart';
import '../glyphs.dart';
import '../theme.dart';
import 'field.dart';
import 'styled.dart';
import 'text_field_frame.dart';

/// Only the text of a field, without a border or a label, for a field you draw
/// yourself.
class MinimalBareTextField extends StatelessWidget {
  /// A text input with the hint [hint].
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
    this.suggestion,
    this.textDirection,
  });

  /// The text, as `TextField.controller`.
  final TextEditingController? controller;

  /// The focus, as `TextField.focusNode`.
  final FocusNode? focusNode;

  /// The style of the text.
  final TextStyle? style;

  /// Shown while it is empty.
  final String? hint;

  /// The style of [hint].
  final TextStyle? hintStyle;

  /// The most lines of the hint. Give 1 to a field of one line, or a long hint
  /// makes it taller.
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

  /// How the text could go on, as [RawTextField.suggestion].
  final String? suggestion;

  /// As `TextField.textDirection`.
  final TextDirection? textDirection;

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
      textDirection: textDirection,
      cursorColor: context.minimalTheme.primary,
      selectionColor: minimalSelectionColor(context.minimalTheme),
      cursorWidth: MinimalFieldMetrics.cursor,
      keyboardAppearance: _brightness(context),
      style: _materialBase.merge(style),
      hintText: hint,
      suggestion: suggestion,
      suggestionStyle: TextStyle(color: context.minimalTheme.mutedForeground),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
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

/// The height of a line in [style] at the reader's text size.
double minimalLineHeight(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
    (style.height ?? 1);

/// The padding above and below several lines, so that the first stands where a
/// single line would in a field of [height]. It is never less than [least].
double minimalLinePadding({
  required double height,
  required double borderWidth,
  required double line,
  double least = 0,
}) {
  final padding = (height - line) / 2 - borderWidth;
  return padding < least ? least : padding;
}

/// The handles of selected text on this platform: none on a desktop.
TextSelectionControls minimalSelectionControls(BuildContext context) =>
    MinimalTextSelectionControls.forPlatform(RawPlatformScope.of(context));

/// The colour behind selected text.
Color minimalSelectionColor(MinimalThemeData t) =>
    t.primary.withValues(alpha: 0.24);

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: take,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: MinimalSpacing.s8),
        child: Container(
          // No taller than a line of the text.
          height: 18,
          width: touch ? 32 : null,
          padding: EdgeInsets.symmetric(
            horizontal: touch ? 0 : MinimalSpacing.s4 + 1,
          ),
          decoration: minimalFrame(
            t.shapes.mark,
            fill: t.muted,
            side: minimalLineSide(t.border, t.borderWidth),
          ),
          child: Center(
            widthFactor: touch ? null : 1,
            child: touch
                ? MinimalGlyph(
                    RawGlyph.chevronEnd,
                    size: MinimalIconSize.i14,
                    color: t.foreground,
                  )
                : Text(
                    'Tab',
                    textScaler: TextScaler.noScaling,
                    style: t.mono.medium
                        .copyWith(fontSize: 11, height: 1)
                        .c(t.mutedForeground),
                  ),
          ),
        ),
      ),
    );
  }
}
