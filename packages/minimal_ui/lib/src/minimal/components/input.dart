/// The text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../helpers/text_field_frame.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import '../helpers/message_reveal.dart';
import 'icon_button.dart';
import 'pressable.dart';

/// A text field with a label above and a help or error text below.
///
/// With more than one line in [maxLines] it is a notes field; with [bare] it is
/// only text, as for the title of a document.
///
/// ```dart
/// MinimalTextField(labelText: 'Name', hintText: 'Stretch before bed', controller: name)
/// ```
class MinimalTextField extends StatefulWidget {
  /// A field with [labelText] above it.
  const MinimalTextField({
    super.key,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.errorText,
    this.error,
    this.icon,
    this.controller,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.bare = false,
    this.textStyle,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions,
    this.helperText,
    this.helper,
    this.clearable = false,
    this.onFocusChange,
    this.mono = false,
    this.suffix,
    this.inputFormatters,
    this.onEditingComplete,
    this.trailing,
    this.invalid = false,
    this.required = false,
    this.fieldBuilder,
    this.suggestion,
    this.style,
  }) : assert(maxLines >= 1, 'maxLines starts at 1'),
       assert(minLines == null || minLines >= 1, 'minLines starts at 1'),
       assert(
         minLines == null || minLines <= maxLines,
         'a field cannot rest taller than it grows',
       ),
       assert(
         !obscureText || maxLines == 1,
         'an obscured field is single-line',
       ),
       assert(
         !bare ||
             (labelText == null &&
                 label == null &&
                 errorText == null &&
                 error == null &&
                 icon == null &&
                 trailing == null &&
                 !invalid),
         'a bare field is the page: no label, no error, no icon, no control',
       ),
       assert(
         textStyle == null || bare,
         'only the bare register takes a style step; a boxed field wears the '
         'control register',
       );

  /// The label above it.
  final String? labelText;

  /// Custom label content. A screen reader reads [labelText], or else the text
  /// in it.
  final Widget? label;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the text.
  final bool required;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content. A screen reader reads [hintText], or else the text in
  /// it.
  final Widget? hint;

  /// The error text under it; the border turns red.
  final String? errorText;

  /// Custom error content; the border turns red. A screen reader reads
  /// [errorText], or else the text in it.
  final Widget? error;

  /// An icon at the start.
  final Widget? icon;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// The most lines it grows to; then it scrolls.
  final int maxLines;

  /// The fewest lines it shows; [maxLines] when null.
  final int? minLines;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it is only text, without a border, a label, an icon or an error.
  final bool bare;

  /// The text style of a [bare] field; [MinimalThemeData.bodyLarge] when null.
  final TextStyle? textStyle;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro minimal.readOnly}
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// Whether the keyboard corrects spelling; never for an [obscureText] field.
  final bool autocorrect;

  /// Whether the keyboard suggests words and learns them. When null, unless the
  /// text is [obscureText]. Set it to false for a password that can be shown.
  final bool? enableSuggestions;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content. A screen reader reads [helperText], or else the
  /// text in it.
  final Widget? helper;

  /// Whether it has a clear button while it holds text.
  final bool clearable;

  /// Called when it gains or loses the focus.
  final ValueChanged<bool>? onFocusChange;

  /// Whether the text is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// Something at the end, such as a unit.
  final Widget? suffix;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the keyboard's action button is pressed, before [onSubmitted].
  /// When null, Next moves the focus on and Done removes it.
  ///
  /// To keep the focus after Enter, as for adding several things, use this one
  /// and leave [onSubmitted] null. In a browser the field takes no more text
  /// otherwise.
  final VoidCallback? onEditingComplete;

  /// A control at the end, such as a small [MinimalIconButton] that shows the
  /// password.
  final Widget? trailing;

  /// Whether the border is red without an error text, for an app that shows the
  /// error elsewhere.
  final bool invalid;

  /// Wraps the text input, to give a screen reader your own name or hint for it
  /// with a [Semantics].
  final Widget Function(Widget field)? fieldBuilder;

  /// How the text could go on: the whole text, from its first letter. What it
  /// adds stands faintly after the caret while that is at the end. Tab takes
  /// all of it, Alt (Ctrl on Windows) with the arrow key one word, and Escape
  /// hides it; a phone shows a button.
  final String? suggestion;

  /// Its style, over [MinimalComponentThemes.textField]. A [bare] field uses
  /// none.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalTextField> createState() => _MinimalTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('bare', value: bare, ifTrue: 'bare'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
        ),
      )
      ..add(
        FlagProperty(
          'autocorrect',
          value: autocorrect,
          ifFalse: 'autocorrect: false',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'enableSuggestions',
          enableSuggestions,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'clearable'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onFocusChange',
          onFocusChange,
        ),
      )
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(DiagnosticsProperty<Widget>('suffix', suffix, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        ObjectFlagProperty<Widget Function(Widget field)>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalTextFieldState extends State<MinimalTextField>
    with MinimalFieldOwner<MinimalTextField> {
  @override
  TextEditingController? get externalController => widget.controller;

  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  void focusChanged(bool focused) => widget.onFocusChange?.call(focused);

  @override
  void didUpdateWidget(MinimalTextField old) {
    super.didUpdateWidget(old);
    syncField(oldController: old.controller, oldFocusNode: old.focusNode);
  }

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // The words a screen reader hears: the strings, else a widget's words.
    final label = widget.labelText ?? minimalSlotText(widget.label);
    final hintWords = widget.hintText ?? minimalSlotText(widget.hint);
    // Words that name the field: its label or its hint.
    final named =
        (label?.isNotEmpty ?? false) || (hintWords?.isNotEmpty ?? false);
    final error = widget.errorText ?? minimalSlotText(widget.error);
    final failed = error != null || widget.error != null;
    final helper = widget.helperText ?? minimalSlotText(widget.helper);
    final icon = widget.icon;
    final suffix = widget.suffix;
    final bare = widget.bare;
    final multiline = widget.maxLines > 1;
    final focused = focusNode.hasFocus;
    final muted = !widget.enabled || widget.readOnly;

    // A boxed field's value takes its style's `textStyle` over the body (or
    // the mono figures); the bare register reads no style.
    final valueStyle = bare
        ? (widget.textStyle ?? t.bodyLarge)
        : (widget.mono ? t.monoValue : t.body).merge(
            RawStyleOf([
              widget.style,
              t.components.textField,
            ], const {}).textStyle,
          );
    final ink = widget.enabled ? t.foreground : t.mutedForeground;

    final entry = MinimalBareTextField(
      controller: controller,
      focusNode: focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.autocorrect && !widget.obscureText,
      enableSuggestions: widget.enableSuggestions ?? !widget.obscureText,
      obscureText: widget.obscureText,
      onChanged: widget.onChanged,
      suggestion: widget.suggestion,
      maxLines: widget.maxLines,
      minLines: widget.minLines ?? widget.maxLines,
      style: valueStyle.c(ink),
      hint: hintWords,
      // A hint widget draws over the field; its words stay the field's hint
      // for a screen reader, drawn clear.
      hintStyle: valueStyle.c(
        widget.hint == null ? t.mutedForeground : const Color(0x00000000),
      ),
    );
    Widget frame(Widget editable) {
      Widget field = editable;
      if (widget.hint case final hint?) {
        field = Stack(
          alignment: multiline
              ? AlignmentDirectional.topStart
              : AlignmentDirectional.centerStart,
          children: [
            field,
            ListenableBuilder(
              listenable: controller,
              // Suggested words stand where the hint would.
              builder: (context, _) =>
                  controller.text.isNotEmpty ||
                      focusNode.hasFocus &&
                          (widget.suggestion?.isNotEmpty ?? false)
                  ? const SizedBox.shrink()
                  : IgnorePointer(
                      child: ExcludeSemantics(
                        child: DefaultTextStyle.merge(
                          style: valueStyle.c(t.mutedForeground),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: hint,
                        ),
                      ),
                    ),
            ),
          ],
        );
      }
      // A one-line field's line by its capitals, as every label beside it:
      // caret, hint and taps move with it. A text area keeps its lines.
      if (widget.maxLines == 1) field = minimalCapLabel(field);
      // In a combobox, the input says whether the field's list is showing.
      final open = MinimalFieldOpenScope.maybeOf(context);
      if (open != null) field = Semantics(expanded: open, child: field);
      final fieldBuilder = widget.fieldBuilder;
      if (fieldBuilder != null) field = fieldBuilder(field);
      // At a finger the bare line stands in a band as tall as the floor, so a
      // title and the note under it each keep a finger's height.
      if (bare) return MinimalTapBand(child: field);

      final showClear =
          widget.clearable &&
          controller.text.isNotEmpty &&
          widget.enabled &&
          !widget.readOnly;
      final trailing = widget.trailing;
      final inError =
          failed || widget.invalid || MinimalFieldErrorScope.of(context);
      final ruleColor = inError
          ? t.destructive
          : focused
          ? t.ring
          : t.border;

      final so = RawStyleOf(
        [widget.style, t.components.textField],
        minimalStates(
          enabled: widget.enabled,
          focused: focused,
          error: inError,
        ),
      );
      final shape = so.outline(t, RawCorner.small);
      final least = so.minimumSize;
      // A style's `fixedSize`, `minimumSize` and `maximumSize` hold the box.
      final height = so
          .boxSize(
            Size(
              0,
              least?.height ??
                  minimalGrownHeight(
                    context,
                    t.density.height(MinimalChromeMetrics.control),
                  ),
            ),
          )
          .height;
      // Several lines start where one line stands, centred in [height].
      final padded = so.paddingIn(context) != null;
      final air = multiline && !padded
          ? minimalLinePadding(
              height: height,
              borderWidth: t.borderWidth,
              line: minimalLineHeight(context, valueStyle),
            )
          : 0.0;
      // Beside several lines it has the middle of a field of one line.
      Widget beside(Widget child) => multiline && !padded
          ? SizedBox(
              height: height - 2 * t.borderWidth,
              child: Center(widthFactor: 1, child: child),
            )
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: height - 2 * t.borderWidth,
              ),
              child: child,
            );
      // A button is a square inside the rim, whatever its size elsewhere.
      final square = BoxConstraints(
        maxWidth: trailing is MinimalIconButton
            ? height - 2 * t.borderWidth
            : double.infinity,
      );
      final inset = t.density.padding(
        EdgeInsets.only(
          left: MinimalFieldMetrics.inset,
          right: showClear || trailing != null
              ? MinimalSpacing.s2
              : MinimalFieldMetrics.inset,
        ),
      );
      // The rim and the focus ring lerp to each state: focus, error, rest.
      final box = MinimalAnimatedBox(
        constraints: so.boxConstraints(BoxConstraints(minHeight: height)),
        padding:
            so.paddingIn(context) ??
            EdgeInsetsDirectional.only(start: inset.left, end: inset.right),
        decoration: minimalFrame(
          shape,
          fill: so.backgroundColor ?? (muted ? t.sunken : t.card),
          side: so.borderSide(ruleColor, t.borderWidth),
          shadows: so.lift(t, null),
        ),
        foregroundDecoration: minimalFocusEdge(
          t,
          shown: focused,
          invalid: inError,
          shape: shape,
        ),
        builder: (context, _) => Row(
          // Beside several lines the icon keeps to the first, and what stands
          // at the end to the last.
          crossAxisAlignment: multiline
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: multiline
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Padding(
                      // Under a style's own padding, the first line's middle.
                      padding: EdgeInsets.only(
                        top: multiline && padded ? MinimalSpacing.s2 : 0,
                      ),
                      child: beside(
                        minimalGlyph(
                          icon,
                          size: so.iconSize ?? MinimalIconSize.i16,
                          // Beside a label or a hint the glyph only decorates;
                          // alone, it is what names the field, so it reads at
                          // 3:1.
                          color: named ? t.textTertiary : t.mutedForeground,
                        ),
                      ),
                    ),
                    const SizedBox.square(dimension: MinimalSpacing.s8),
                  ],
                  // The decorator gives the input its node, beside a clear glyph
                  // or an eye too, so the field's words are read with the input.
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: air),
                      child: MinimalFieldTarget(node: false, child: field),
                    ),
                  ),
                ],
              ),
            ),
            if (suffix != null) ...[
              const SizedBox.square(dimension: MinimalSpacing.s8),
              beside(
                DefaultTextStyle.merge(
                  style: t.body.copyWith(
                    fontSize: t.monoValue.fontSize,
                    color: t.mutedForeground,
                  ),
                  child: suffix,
                ),
              ),
            ],
            if (showClear) ...[
              const SizedBox.square(dimension: MinimalSpacing.s4),
              // The glyph keeps a finger's width laid out, inside the box,
              // and the box's height inside its rim (a grown box's too); the
              // band round the box gives it the rest.
              minimalInlineTargets(
                context,
                height: height - 2 * t.borderWidth,
                MinimalPressable(
                  onPressed: _clear,
                  tapAlignment: AlignmentDirectional.centerEnd,
                  semanticLabel: MinimalLocalizations.of(context)
                      .clear(label ?? hintWords),
                  shape: t.shapes.mark,
                  // As tall as the box inside its rim at most: a compact
                  // field (28) keeps its height with the glyph in it.
                  child: SizedBox.square(
                    dimension: math.min(
                      MinimalChromeMetrics.controlSm,
                      height - 2 * t.borderWidth,
                    ),
                    child: MinimalGlyph(
                      RawGlyph.clear,
                      size: MinimalIconSize.i16,
                      // The clear button's only mark: 3:1 at least.
                      color: t.mutedForeground,
                    ),
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox.square(dimension: MinimalSpacing.s4),
              beside(
                minimalInlineTargets(
                  context,
                  height: height - 2 * t.borderWidth,
                  MinimalTapAlignment(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ConstrainedBox(constraints: square, child: trailing),
                  ),
                ),
              ),
            ],
          ],
        ),
      );

      // ui_core's decorator names the value by the label and gives it the
      // error and the help as its hint, marked invalid while in error, as
      // Material's TextField reads; Minimal draws the words.
      final column = RawInputDecorator(
        labelText: label,
        helperText: helper,
        errorText: error,
        isError: failed || widget.invalid,
        required: widget.required,
        requiredHint: MinimalLocalizations.of(context).required,
        enabled: widget.enabled,
        focusNode: focusNode,
        // A tap anywhere on the box focuses the field (the field's own tap,
        // placing the caret, and the clear glyph's win the arena where they
        // land).
        // At a finger the box stands in a band as tall as the floor, laid
        // out: a tap in it lands on the box's nearest edge.
        // Its air is reckoned from one line's height, so a text area's
        // label and help stand as far from its box as a field's do.
        child: MinimalTapBand(childHeight: height, child: box),
        builder: (context, parts) {
          // A widget the app gave stands in the words' place.
          final name = switch (widget.label) {
            final label? => ExcludeSemantics(child: label),
            null => parts.label,
          };
          final message = switch (widget.error) {
            // The field says its words; until it has any, it is read itself.
            final own? => ExcludeSemantics(
              excluding: error != null,
              child: own,
            ),
            null =>
              parts.error ??
                  (widget.helper == null
                      ? parts.helper
                      : ExcludeSemantics(child: widget.helper)),
          };
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (name != null) ...[
                DefaultTextStyle.merge(
                  style: t.caption.medium.c(t.foreground),
                  child: parts.required
                      ? Row(
                          children: [
                            Flexible(child: name),
                            ExcludeSemantics(
                              child: Text(
                                ' *',
                                style: t.caption.medium.c(t.textTertiary),
                              ),
                            ),
                          ],
                        )
                      : name,
                ),
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
              ],
              parts.control,
              // The line grows open and fades in (and out), never jumps.
              MinimalMessageReveal(
                id: parts.errorText ?? (failed ? '' : null),
                child: !(message != null)
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(
                          top: MinimalChromeMetrics.iconGap,
                        ),
                        child: DefaultTextStyle.merge(
                          style: t.caption.c(
                            failed ? t.destructiveText : t.mutedForeground,
                          ),
                          child: message,
                        ),
                      ),
              ),
            ],
          );
        },
      );
      // Disabled, the field says so round its glyphs and words alike.
      return widget.enabled
          ? column
          : Semantics(
              enabled: false,
              child: Opacity(opacity: t.disabledOpacity, child: column),
            );
    }

    // The field round the entry is drawn in the entry's text field: a tap or a
    // long press anywhere on it reaches the text field, as on Flutter's.
    return MinimalTextFieldFrame(
      focusNode: focusNode,
      frame: frame,
      child: entry,
    );
  }
}
