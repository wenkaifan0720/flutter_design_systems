import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corner.dart';
import '../../parts/error_field.dart';
import '../../chrome_metrics.dart';
import '../../editing.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/bare_field.dart';
import '../../parts/cap.dart';
import '../../parts/css_shadow.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/field_owner.dart';
import '../../parts/field_text.dart';
import '../../parts/field_words.dart';
import '../../parts/hit_slop.dart';
import '../../internal/in_field.dart';
import '../../parts/measure.dart' show FrostedFieldWidth;
import '../../parts/styled.dart';
import '../../parts/suggestion.dart';
import '../../parts/well.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../icon-button/round_button.dart';
import '../menu/menu.dart';
import '../pickers/pickers.dart'
    show frostedShowDateRangeCard, showFrostedDatePicker;
import '../pressable/pressable.dart';

// metric: `.stepper .inp--amt { width: 3ch }`, the stepper's figure room
// (FrostedChromeMetrics names the well, not the input's width).
const int _stepperFigureChars = 3;

// metric: `.inp--amt::placeholder { color: rgba(21,21,45,.22) }`, the amount
// well's placeholder share of the ink (no FrostedThemeData role names it).
const double _amountPlaceholderOpacity = 0.22;

// metric: `.search { font: 400 16px var(--font-t) }`, the search pill's
// line, as high as every other field's: words longer than the pill keep the
// feet of their letters (FrostedChromeMetrics names the pill's height, inset
// and glyph).
const double _searchLine = 19.2;

// metric: `.search--on { background: rgba(255,255,255,.9) }`, the search
// pill's face once it holds a query, as a share of the plane.
const double _searchTypedOpacity = 0.9;

// metric: `.swap span { box-shadow: ..., 0 4px 10px -6px rgba(42,36,100,.3) }`,
// the swap disc's lift in the raised shade (FrostedThemeData.raisedShadow is the
// softer 0 2px 6px -2px at .18).

// ---------------------------------------------------------------------------
// Text field
// ---------------------------------------------------------------------------

/// A text field with a label above it and a help text or an error message below.
///
/// Your app keeps the text in [value] and [onChanged], or in a [controller]. With neither [onChanged] nor a controller
/// the field is read-only.
///
/// ```dart
/// FrostedTextField(labelText: 'Name', hintText: 'What are you saving for?', value: name, onChanged: (v) => setState(() => name = v))
/// ```
class FrostedTextField extends StatefulWidget {
  /// A text field.
  const FrostedTextField({
    this.labelText,
    this.label,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.errorText,
    this.error,
    this.enabled = true,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.suggestion,
    this.style,
    this.textDirection,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The direction of the text; null uses that of the page. Codes, addresses and hex values need [TextDirection.ltr],
  /// so that they are right on a page from right to left too.
  final TextDirection? textDirection;

  /// The smallest number of lines; null for one.
  final int? minLines;

  /// The greatest number of lines, before it scrolls; 1 is a single line, and null has no limit. For several lines use
  /// [FrostedTextArea].
  final int? maxLines;

  /// The whole text with a suggestion for how it goes on, which is grey after the cursor; null for none. Tab takes it,
  /// and Option (Ctrl on Windows) with the arrow key takes one word. Escape hides it.
  final String? suggestion;

  /// The error message below the field, instead of [helperText]; the border has its colour too.
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text is hidden, as for a passcode.
  final bool obscureText;

  /// What the platform can fill in, as `AutofillHints.email`.
  final Iterable<String>? autofillHints;

  /// Change or refuse what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// The greatest number of characters.
  final int? maxLength;

  /// The text, when your app keeps it.
  final String? value;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text at Enter, and then the field loses the focus. For a field that keeps the focus use
  /// [onEditingComplete] instead, never both.
  final ValueChanged<String>? onSubmitted;

  /// Called at Enter instead of [onSubmitted], for a field that keeps the focus, as to add one thing after another. In
  /// a browser a field that keeps the focus in [onSubmitted] can't be typed in any more.
  final VoidCallback? onEditingComplete;

  /// The controller of the text; null uses its own.
  final TextEditingController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The hint in the empty field.
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// An icon or a word before the text.
  final Widget? leading;

  /// A control after the text.
  final Widget? trailing;

  /// The type of the on-screen keyboard.
  final TextInputType? keyboardType;

  /// Its style, over [FrostedComponentThemes.textField], also in the states `focused`, `error` and `disabled`.
  ///
  /// ```dart
  /// FrostedTextField(
  ///   labelText: 'Name',
  ///   value: name,
  ///   onChanged: setName,
  ///   style: FrostedStyle(
  ///     sideColor: WidgetStateProperty.resolveWith(
  ///       (states) => states.contains(WidgetState.focused)
  ///           ? const Color(0xFF5B5BD6)
  ///           : null,
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  @override
  State<FrostedTextField> createState() => _FrostedTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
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
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _FrostedTextFieldState extends State<FrostedTextField>
    with FrostedFieldOwner<FrostedTextField> {
  @override
  TextEditingController? controllerOf(FrostedTextField w) => w.controller;

  @override
  String? valueOf(FrostedTextField w) => w.value;

  @override
  FocusNode? focusNodeOf(FrostedTextField w) => w.focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: widget.labelText,
      helper: widget.helper,
      helperText: widget.helperText,
      error: widget.error,
      errorText: widget.errorText,
    );
    // .inp { height: 48px; padding: 0 14px; border-radius: 12px;
    //   font: 400 16px/1.2 var(--font-t); color: var(--ink) }
    // .inp::placeholder { color: var(--ink-3) }
    final layers = FrostedStyleLayers(
      widget.style,
      t.components.textField,
      const <WidgetState>{},
      t,
    );
    final style = layers
        .at({
          if (fieldFocus.hasFocus) WidgetState.focused,
          if (fw.hasError || RawInputDecorator.isErrorOf(context))
            WidgetState.error,
          if (!widget.enabled) WidgetState.disabled,
        })
        .resolveTextStyle(t.textTheme.bodyLarge.line(19.2));
    final readOnly = widget.onChanged == null && widget.controller == null;
    final multi = widget.maxLines != 1;
    // The well is at least the field's height and grows with larger text;
    // one line stands on its centre by alignment. Several lines start
    // where the one line stands: half the well's room over the line.
    final line =
        (MediaQuery.textScalerOf(context).scale(style.fontSize ?? 16) *
                (style.height ?? 1.2))
            .roundToDouble();
    final room = layers.constraintsOr(frostedFieldHeight(context));
    // The height of the field, which is at least the smallest height that can
    // be pressed.
    final high = math.max(
      room.minHeight,
      FrostedBreakpoints.hitTargetOf(context),
    );
    // A style's own padding is the well's.
    final padded = layers.paddingIn(Directionality.of(context)) != null;
    // A border from a style is inside this height.
    final edge = layers.at(const {}).side?.width ?? 0;
    final over = multi && !padded
        ? ((high - line) / 2 - edge).clamp(0.0, double.infinity)
        : 0.0;
    // The same space after a button with a surface as above it.
    final after = switch (frostedFieldEnd(context, widget.trailing, high)) {
      (:final end, air: _) => math.max(0.0, end - edge),
      null => FrostedChromeMetrics.fieldInset,
    };
    // Beside several lines it has the middle of a field of one line.
    Widget beside(Widget child) => FrostedInField(
      most: high - 8,
      child: multi && !padded
          ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: high - 2 * edge),
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            )
          : child,
    );
    final maxLength = widget.maxLength;
    // The label, the well and the help or error are drawn in the text field's
    // builder: a tap or a long press anywhere on the field reaches it, as on
    // Flutter's text field's decoration.
    return RawTextField(
      contextMenuBuilder: FrostedTextContextMenu.editable,
      selectionControls: FrostedTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      controller: fieldController,
      focusNode: fieldFocus,
      textDirection: widget.textDirection,
      autofocus: widget.autofocus,
      readOnly: readOnly,
      enabled: widget.enabled,
      obscureText: widget.obscureText,
      autofillHints:
          widget.autofillHints, // The length is held by a formatter: the field
      // draws no counter.
      inputFormatters: [
        ...?widget.inputFormatters,
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      keyboardType:
          widget.keyboardType ?? (multi ? TextInputType.multiline : null),
      textInputAction:
          widget.textInputAction ?? (multi ? TextInputAction.newline : null),
      style: frostedFieldBaseStyle(t).merge(style),
      cursorColor: t.colorScheme.textPrimary,
      selectionColor: t.colorScheme.accent.withValues(alpha: 0.3),
      keyboardAppearance: t.brightness,
      magnifierConfiguration: FrostedTextMagnifier.configuration,
      suggestion: widget.suggestion,
      suggestionStyle: frostedSuggestionStyle(t),
      suggestionButtonBuilder: frostedSuggestionButton,
      hintText: widget.hint == null
          ? widget.hintText
          : frostedPlainText(widget.hint),
      builder: (context, field) {
        final Widget well = frostedFieldFloor(
          context,
          ConstrainedBox(
            constraints: room,
            child: FrostedWell(
              layers: layers,
              focused: fieldFocus.hasFocus,
              error: fw.hasError || RawInputDecorator.isErrorOf(context),
              enabled: widget.enabled,
              padding: EdgeInsetsDirectional.only(
                start: FrostedChromeMetrics.fieldInset,
                end: after,
              ).resolve(Directionality.of(context)),
              // The line answers taps from the well's top to its bottom.
              child: FrostedFieldLineBox(
                child: Row(
                  // What stands at the end keeps to the last line, what
                  // stands before the words to the first.
                  crossAxisAlignment: multi
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: multi
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          if (widget.leading case final leading?) ...[
                            beside(
                              DefaultTextStyle.merge(
                                style: style.c(t.colorScheme.textTertiary),
                                child: IconTheme.merge(
                                  data: IconThemeData(
                                    size:
                                        layers.iconSize ?? FrostedIconSize.i18,
                                    color: t.colorScheme.textTertiary,
                                  ),
                                  child: leading,
                                ),
                              ),
                            ),
                            const SizedBox(width: FrostedSpacing.s8),
                          ],
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: over),
                              child: FrostedFieldTarget(
                                label: fw.labelPlainText,
                                // The field round it names the node.
                                ownNode: false,
                                child: frostedOpenEntry(
                                  context,
                                  DefaultTextStyle(
                                    style: frostedMaterialBodyStyle(t),
                                    child: frostedCapCentredEntry(
                                      style,
                                      frostedFieldHint(
                                            t,
                                            hintText: widget.hintText,
                                            hint: widget.hint,
                                            style: style,
                                            hintStyle: style.c(
                                              t.colorScheme.textTertiary,
                                            ),
                                          )?.call(context, field) ??
                                          field.editableText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // A trailing key keeps to the field's end keyline.
                    // A key beside the entry (a password's reveal) keeps a node
                    // of its own, so the entry's node stays the field's.
                    if (widget.trailing case final trailing?) ...[
                      const SizedBox(width: FrostedSpacing.s8),
                      beside(
                        FrostedTargetSide(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Semantics(
                            container: true,
                            child: layers.iconSize == null
                                ? trailing
                                : IconTheme.merge(
                                    data: IconThemeData(size: layers.iconSize),
                                    child: trailing,
                                  ),
                          ),
                        ),
                      ),
                    ]
                    // Wrong, the field shows the danger's mark at its end; the
                    // message under it says what is wrong.
                    else
                      beside(
                        _ErrorMarkSlot(
                          shown:
                              fw.hasError ||
                              RawInputDecorator.isErrorOf(context),
                          gap: FrostedSpacing.s8,
                          mark: _errorMark(t),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        // In a combobox the words are the combobox's: its list hangs from the
        // well alone.
        if (FrostedEntryOpen.maybeOf(context) != null) return well;
        // The label, help and error are read on the field's one node; what is
        // drawn of them stays out of the tree.
        return RawInputDecorator(
          labelText: fw.labelPlainText,
          helperText: fw.helperPlainText,
          errorText: fw.errorPlainText,
          isError: fw.hasError,
          enabled: widget.enabled,
          focusNode: fieldFocus,
          builder: fw.builder(frostedFieldColumn),
          child: well,
        );
      },
    );
  }
}

/// A [FrostedTextField] for several lines, as for a note. It grows from [minLines] to [maxLines] and then scrolls.
/// Enter begins a new line.
///
/// ```dart
/// FrostedTextArea(labelText: 'Notes', hintText: 'Anything the team should know', value: notes, onChanged: (v) => setState(() => notes = v))
/// ```
class FrostedTextArea extends StatelessWidget {
  /// A field for several lines.
  const FrostedTextArea({
    this.labelText,
    this.label,
    this.value,
    this.onChanged,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength,
    this.minLines = 3,
    this.maxLines = 8,
    this.suggestion,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The text, when your app keeps it.
  final String? value;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// The controller of the text; null uses its own.
  final TextEditingController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The hint in the empty field.
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// The help text below the field.
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// The error message below the field, instead of [helperText].
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// The greatest number of characters.
  final int? maxLength;

  /// How many lines it has when it is empty.
  final int minLines;

  /// How many lines it has at most, before it scrolls.
  final int maxLines;

  /// The whole text with a suggestion for how it goes on, which is grey after the cursor; null for none. Tab takes it,
  /// and Option (Ctrl on Windows) with the arrow key takes one word. Escape hides it.
  final String? suggestion;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedTextField(
    style: style,
    labelText: labelText,
    label: label,
    value: value,
    onChanged: onChanged,
    controller: controller,
    focusNode: focusNode,
    hintText: hintText,
    hint: hint,
    helperText: helperText,
    helper: helper,
    errorText: errorText,
    error: error,
    enabled: enabled,
    autofocus: autofocus,
    maxLength: maxLength,
    minLines: minLines,
    maxLines: maxLines,
    suggestion: suggestion,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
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
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: 3))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 8))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Amount field
// ---------------------------------------------------------------------------

/// The sizes of a [FrostedAmountField].
enum FrostedAmountFieldSize {
  /// For the main amount of a page: 64 high, with large digits.
  regular,

  /// For a field of a form: 48 high, with the text size of the others.
  small,
}

// Round the amount of a number field, whose node has the name and the steps.
class _InNumberField extends InheritedWidget {
  const _InNumberField({required super.child});

  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InNumberField>() != null;

  @override
  bool updateShouldNotify(_InNumberField oldWidget) => false;
}

/// A field for an amount of money, with its currency [sign] and large digits.
///
/// It takes digits and a decimal sign, also those of the reader's language, and always gives them as 0 to 9 and a
/// point. Your app keeps the text in [value] and [onChanged], or in a [controller]; with neither it is read-only.
///
/// ```dart
/// FrostedAmountField(labelText: 'Amount', value: amount, onChanged: (v) => setState(() => amount = v))
/// ```
class FrostedAmountField extends StatefulWidget {
  /// A field for an amount.
  const FrostedAmountField({
    this.labelText,
    this.label,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.controller,
    this.focusNode,
    this.inputFormatters,
    this.keyboardType,
    this.hintText = '0',
    this.helperText,
    this.helper,
    this.sign = r'$',
    this.suffix,
    this.size = FrostedAmountFieldSize.regular,
    this.centered = false,
    this.showLabel = true,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The amount as text, when your app keeps it, as "500.00".
  final String? value;

  /// Called when the amount changes.
  final ValueChanged<String>? onChanged;

  /// Called with the amount at Enter.
  final ValueChanged<String>? onSubmitted;

  /// Called at Enter when the field keeps the focus; null for no action.
  final VoidCallback? onEditingComplete;

  /// Change or refuse what is typed; null allows digits and a decimal sign.
  final List<TextInputFormatter>? inputFormatters;

  /// The type of the on-screen keyboard; null is for decimal numbers.
  final TextInputType? keyboardType;

  /// The controller of the text; null uses its own.
  final TextEditingController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The hint in the empty field, after the sign.
  final String hintText;

  /// The currency sign before the amount; null for none.
  final String? sign;

  /// The text after the amount, as "people"; null for none.
  final String? suffix;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// Its size.
  final FrostedAmountFieldSize size;

  /// Whether the amount is in the middle of the field.
  final bool centered;

  /// Whether [labelText] is shown above the field. A screen reader always reads it.
  final bool showLabel;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `iconSize`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedAmountField> createState() => _FrostedAmountFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('sign', sign, defaultValue: r'$'))
      ..add(StringProperty('suffix', suffix, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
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
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: '0'))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(
        EnumProperty<FrostedAmountFieldSize>(
          'size',
          size,
          defaultValue: FrostedAmountFieldSize.regular,
        ),
      )
      ..add(FlagProperty('centered', value: centered, ifTrue: 'centered'))
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _FrostedAmountFieldState extends State<FrostedAmountField>
    with FrostedFieldOwner<FrostedAmountField> {
  // Figures and one sign for the decimals. The reader's own (٤٢٫٥, 42,5) are
  // written as 0 to 9 and a point, which is what the page reads.
  List<TextInputFormatter> _amount(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final sign = words.formatDecimal(1.5).substring(1, 2);
    return [
      TextInputFormatter.withFunction(
        (_, next) => next.copyWith(
          text: next.text
              .split('')
              .map(
                (c) =>
                    c == sign ? '.' : '${words.parseDecimal(c)?.toInt() ?? c}',
              )
              .join(),
        ),
      ),
      FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
    ];
  }

  // The empty well's words, its stock nought in the reader's digits.
  String _hint(BuildContext context) => widget.hintText == '0'
      ? RawWidgetsLocalizations.of(context).formatDecimal(0)
      : widget.hintText;

  @override
  TextEditingController? controllerOf(FrostedAmountField w) => w.controller;

  @override
  String? valueOf(FrostedAmountField w) => w.value;

  @override
  FocusNode? focusNodeOf(FrostedAmountField w) => w.focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final small = widget.size == FrostedAmountFieldSize.small;
    // .amount-in { align-items: flex-start; gap: 2px; height: 64px;
    //   padding: 12px 16px 0; border-radius: 14px }
    // .amount-in .cur { font: 500 16px/1 var(--font-d); color: var(--ink-q);
    //   margin-top: 6px }
    // .inp--amt { height: 40px; font: 500 40px/1 var(--font-d);
    //   letter-spacing: -.03em; font-variant-numeric: tabular-nums }
    // .amount-in--sm { height: 48px; align-items: center; padding: 0 14px;
    //   border-radius: 12px }  .amount-in--sm .cur { margin-top: 0 }
    // .amount-in--sm .inp--amt { font: 400 16px/1.2 var(--font-t) }
    final layers = FrostedStyleLayers(
      widget.style,
      t.components.textField,
      const <WidgetState>{},
      t,
    );
    final style =
        (small
                ? t.textTheme.bodyLarge.line(19.2)
                : t.textTheme.displaySmall
                      .line(FrostedChromeMetrics.amountWellFigure)
                      .tracked(-0.03)
                      .tabular)
            .merge(layers.textStyle);
    final placeholderInk = small
        ? t.colorScheme.textTertiary
        : t.colorScheme.textPrimary.withValues(
            alpha: _amountPlaceholderOpacity,
          );
    final readOnly = widget.onChanged == null && widget.controller == null;
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: widget.labelText,
      helper: widget.helper,
      helperText: widget.helperText,
    );
    Widget input = FrostedFieldTarget(
      label: fw.labelPlainText,
      // Under its shown label the decorator names the field, and the line
      // joins that node, as it joins a number field's; with the label hidden,
      // the line names it.
      ownNode: !widget.showLabel && !_InNumberField.isRound(context),
      child: DefaultTextStyle(
        style: frostedMaterialBodyStyle(t),
        child: frostedCapCentredEntry(
          style,
          RawTextField(
            contextMenuBuilder: FrostedTextContextMenu.editable,
            selectionControls: FrostedTextSelectionControls.of(
              RawPlatformScope.of(context),
            ),
            controller: fieldController,
            focusNode: fieldFocus,
            autofocus: widget.autofocus,
            readOnly: readOnly,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            onEditingComplete: widget.onEditingComplete,
            keyboardType:
                widget.keyboardType ??
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: widget.inputFormatters ?? _amount(context),
            style: frostedFieldBaseStyle(t).merge(style),
            cursorColor: t.colorScheme.textPrimary,
            selectionColor: t.colorScheme.accent.withValues(alpha: 0.3),
            keyboardAppearance: t.brightness,
            magnifierConfiguration: FrostedTextMagnifier.configuration,
            hintText: _hint(context),
            builder: frostedFieldHint(
              t,
              hintText: _hint(context),
              style: style,
              hintStyle: style.c(placeholderInk),
            ),
          ),
        ),
      ),
    );
    if (widget.centered) {
      // The room the rounds leave the figure where the row is narrow: three
      // zeros' own advance, without the figure's tracking or its tabular
      // figures.
      final room = TextPainter(
        text: TextSpan(
          text:
              RawWidgetsLocalizations.of(context).formatDecimal(0) *
              _stepperFigureChars,
          style: style.copyWith(letterSpacing: 0, fontFeatures: const []),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = room.width;
      room.dispose();
      // A stepper's figure: its entry as tall as the rounds beside it
      // (48), so the row shows one top and one bottom; its capitals stay on
      // the middle.
      // Flexible: a figure too long even for [_ShrinkToRoom] scrolls.
      input = Flexible(
        child: _FigureFloor(
          floor: width,
          child: IntrinsicWidth(
            child: ConstrainedBox(
              // As wide as its figure, so the figure stands in the middle;
              // an empty one keeps a digit's room for the cursor.
              constraints: BoxConstraints(
                minWidth: width / _stepperFigureChars,
                minHeight: FrostedChromeMetrics.stepper,
              ),
              child: input,
            ),
          ),
        ),
      );
    } else {
      input = Expanded(child: input);
    }
    // In a stepper the figure's line stands 4 lower in its 48 entry.
    final quietTop = small
        ? 0.0
        : FrostedChromeMetrics.amountWellCurrencyDrop +
              (widget.centered
                  ? (FrostedChromeMetrics.stepper -
                            FrostedChromeMetrics.amountWellFigure) /
                        2
                  : 0);
    final quiet = t.textTheme.titleMedium.display
        .line(FrostedChromeMetrics.amountWellCurrency)
        .c(t.colorScheme.textTertiary);
    final sign = widget.sign == null
        ? null
        : Padding(
            padding: EdgeInsets.only(top: quietTop),
            child: Text(
              widget.sign!,
              textScaler: TextScaler.noScaling,
              style: quiet,
            ),
          );
    // A unit after the figure, on the sign's line; words, so it grows with
    // the reader's text. It shares a narrow well with the figure rather than
    // pushing past it (a stepper's in a dialog).
    Widget? suffix;
    if (widget.suffix case final words?) {
      suffix = Padding(
        padding: EdgeInsets.only(top: quietTop),
        child: Text(
          words,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: quiet,
        ),
      );
      if (!widget.centered) suffix = Flexible(child: suffix);
    }
    if (widget.centered) {
      // In a narrow well a long figure and its unit get smaller together,
      // until both are whole.
      input = Flexible(
        child: _ShrinkToRoom(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FrostedChromeMetrics.amountWellGap,
            children: [input, ?suffix],
          ),
        ),
      );
      suffix = null;
    }
    // The well is at least its height and grows with larger text; the sign
    // and figure stand on its centre line by alignment, which at the
    // figure's own size is the source's 12 under the top.
    // The figure's line answers a tap anywhere in the well: a stepper's, which
    // is no wider than its figure, across all of it.
    Widget inWell(Widget line) =>
        widget.centered ? line : FrostedFieldLineBox(child: line);
    Widget well = ConstrainedBox(
      constraints: layers.constraintsOr(
        small
            ? FrostedChromeMetrics.amountWellSmall
            : FrostedChromeMetrics.amountWell,
      ),
      child: FrostedWell(
        // A form field round it in error.
        error: RawInputDecorator.isErrorOf(context),
        layers: layers,
        radius: small
            ? t.corner(
                RawCorner.medium,
                FrostedChromeMetrics.amountWellSmallRadius,
              )
            : t.corner(RawCorner.medium, FrostedChromeMetrics.amountWellRadius),
        focused: fieldFocus.hasFocus,
        padding: EdgeInsets.symmetric(
          horizontal: small
              ? FrostedChromeMetrics.amountWellSmallInset
              : FrostedChromeMetrics.amountWellInset,
        ),
        // heightFactor: given room to spare (a dialog, a tile with a
        // ceiling) the well keeps its own height rather than filling it.
        child: inWell(
          Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            // The sign before the figure, and the figure typed left to right,
            // in any language ("$500.00", never "500.00 $").
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: widget.centered
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                crossAxisAlignment: small
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                spacing: FrostedChromeMetrics.amountWellGap,
                children: [?sign, input, ?suffix],
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.centered) well = FrostedFieldLineBox(across: true, child: well);
    if (!widget.showLabel &&
        fw.helperPlainText == null &&
        widget.helper == null) {
      return well;
    }
    return RawInputDecorator(
      labelText: widget.showLabel ? fw.labelPlainText : null,
      helperText: fw.helperPlainText,
      focusNode: fieldFocus,
      builder: (context, parts) => frostedFieldColumn(
        context,
        widget.showLabel
            ? fw.drawn(parts)
            : FrostedFieldLabels(helper: widget.helper).drawn(parts),
      ),
      child: well,
    );
  }
}

// ---------------------------------------------------------------------------
// Text form field
// ---------------------------------------------------------------------------

/// A [FrostedTextField] for a [Form], as Material's `TextFormField`: the [validator] gives its error message, [onSaved]
/// gets the text, and a reset brings [initialValue] back.
///
/// Use a [controller] or an [initialValue], not both. With a controller a reset brings back the text that the
/// controller had when the field was last built, so to empty a form reset it first and then clear its controllers.
///
/// ```dart
/// FrostedTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Give the book a title' : null, onSaved: (v) => title = v!)
/// ```
class FrostedTextFormField extends FormField<String> {
  /// A field for a form. [label], [hint] and [helper] replace the texts beside them, as in a [FrostedTextField].
  FrostedTextFormField({
    String? labelText,
    Widget? label,
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    String? hintText,
    Widget? hint,
    String? helperText,
    Widget? helper,
    Widget? leading,
    Widget? trailing,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool autofocus = false,
    bool obscureText = false,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    int? minLines,
    int? maxLines = 1,
    this.onChanged,
    ValueChanged<String>? onFieldSubmitted,
    VoidCallback? onEditingComplete,
    TextDirection? textDirection,
    FrostedStyle? style,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       ),
       assert(
         initialValue == null || controller == null,
         'Start the text in the controller or at initialValue, not both.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (field) {
           final state = field as _FrostedTextFormFieldState;
           return FrostedTextField(
             labelText: labelText,
             label: label,
             controller: state._controller,
             focusNode: focusNode,
             hintText: hintText,
             hint: hint,
             helperText: helperText,
             helper: helper,
             errorText: field.errorText,
             leading: leading,
             trailing: trailing,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             autofocus: autofocus,
             obscureText: obscureText,
             autofillHints: autofillHints,
             inputFormatters: inputFormatters,
             maxLength: maxLength,
             minLines: minLines,
             maxLines: maxLines,
             enabled: field.widget.enabled,
             textDirection: textDirection,
             style: style,
             onChanged: (text) {
               field.didChange(text);
               onChanged?.call(text);
             },
             onSubmitted: onFieldSubmitted,
             onEditingComplete: onEditingComplete,
           );
         },
       );

  /// The controller of the text; null uses its own, which starts with the initial value.
  final TextEditingController? controller;

  /// Called when the text changes, and with the initial text at a reset.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _FrostedTextFormFieldState();
}

class _FrostedTextFormFieldState extends FormFieldState<String> {
  TextEditingController? _own;

  FrostedTextFormField get _field => widget as FrostedTextFormField;

  TextEditingController get _controller => _field.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (_field.controller == null) {
      _own = TextEditingController(text: widget.initialValue);
    }
    _controller.addListener(_fromController);
  }

  @override
  void didUpdateWidget(covariant FrostedTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_field.controller == oldWidget.controller) return;
    (oldWidget.controller ?? _own)?.removeListener(_fromController);
    if (_field.controller == null) {
      _own = TextEditingController.fromValue(oldWidget.controller?.value);
    } else {
      _own?.dispose();
      _own = null;
      setValue(_field.controller!.text);
    }
    _controller.addListener(_fromController);
  }

  @override
  void dispose() {
    _controller.removeListener(_fromController);
    _own?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    // The text goes back first, so the controller's listener finds nothing
    // changed.
    _controller.text = widget.initialValue ?? '';
    super.reset();
    _field.onChanged?.call(_controller.text);
  }

  // Text set on the controller by the page counts as the field's value.
  void _fromController() {
    if (_controller.text != value) didChange(_controller.text);
  }
}

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

// How high a search pill is: as high as the theme's fields or its own style say,
// and at least a finger's target.
double _searchHeight(BuildContext context, FrostedStyle? style) => math.max(
  FrostedStyleLayers(
    style,
    const FrostedStyle(),
    const {},
    context.frostedTheme,
  ).constraintsOr(frostedFieldHeight(context)).minHeight,
  FrostedBreakpoints.touchTargetOf(context),
);

/// The background of a search field, which is lighter while there is text in it.
class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.typed,
    required this.child,
    this.clearing = false,
    this.focused = false,
    this.error = false,
    this.style,
  });

  final bool typed;

  /// The style of the field.
  final FrostedStyle? style;

  /// Whether the clear button is at the end.
  final bool clearing;

  /// Whether the field has the focus.
  final bool focused;

  /// Whether the form field round it has an error.
  final bool error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // .search { gap: 10px; height: 44px; padding: 0 16px;
    //   border-radius: 999px; background: var(--glass-hi);
    //   box-shadow: var(--rim), var(--edge); color: var(--ink-3);
    //   font: 400 16px/1 var(--font-t) }  .search .i { 18px }
    // .search--on { color: var(--ink); background: rgba(255,255,255,.9) }
    // .search-x { margin-right: -6px }
    // The source's 44, at least a finger's target on every platform (the
    // pill is the box a tap reaches and a screen reader outlines), growing
    // with larger text; the line stands on its centre by the row's
    // alignment.
    final s = FrostedStyleLayers(style, const FrostedStyle(), {
      if (focused) WidgetState.focused,
      if (error) WidgetState.error,
    }, t);
    final room = s.constraintsOr(frostedFieldHeight(context));
    final height = math.max(
      room.minHeight,
      FrostedBreakpoints.touchTargetOf(context),
    );
    final (edge, edges) = s.edgeOf(null, FrostedChromeMetrics.outline);
    final cut = s.cut(FrostedCorners.full);
    final round = FrostedStyleLayers.radiusOf(cut, height, height / 2);
    // Under a resting pointer it clears a little, as a well does.
    return FrostedPointerHover(
      builder: (context, hovered) => FrostedFocusRing(
        shown: focused,
        hovered: hovered,
        radius: round,
        child: ConstrainedBox(
          constraints: room.copyWith(
            minHeight: height,
            maxHeight: math.max(height, room.maxHeight),
          ),
          child: FrostedGlass(
            material: FrostedMaterial.well,
            radius: BorderRadius.circular(round),
            shape: cut,
            color:
                s.fill ??
                (typed || (focused && !t.isDark)
                    ? t.glass.plane.withValues(alpha: _searchTypedOpacity)
                    : null),
            // In light mode the well wears one even lit rim all round, in dark mode the
            // dark glass's rim; holding focus the glass lights up as every
            // part's does (FrostedFocusRing, round the pill below). Never a dark
            // line.
            overlayColor: s.overlay ?? (error ? t.colorScheme.overTint : null),
            sheen: t.isDark ? t.glass.rim : null,
            ring: s.side != null
                ? null
                : s.edge ?? (t.isDark ? null : FrostedChromeMetrics.litEdge),
            edge: s.side != null ? edge : null,
            edges: edges,
            shadows: s.lift([
              if (t.isDark)
                frostedShadow(
                  color: t.controlEdge,
                  spread: FrostedChromeMetrics.outline,
                ),
            ]),
            child: Padding(
              padding:
                  s.paddingIn(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(
                    start: FrostedChromeMetrics.searchInset,
                    end: clearing
                        ? FrostedChromeMetrics.searchInset -
                              FrostedChromeMetrics.searchClearPull
                        : FrostedChromeMetrics.searchInset,
                  ),
              // The line answers taps from the pill's top to its bottom.
              child: FrostedFieldLineBox(
                child: Row(
                  spacing: FrostedChromeMetrics.searchGap,
                  children: [
                    FrostedGlyph(
                      RawGlyph.search,
                      size: s.iconSize ?? FrostedChromeMetrics.searchGlyph,
                      color: typed
                          ? t.colorScheme.textPrimary
                          : t.colorScheme.textTertiary,
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A search field with a clear button.
///
/// Your app keeps the text in [value] and [onChanged], or in a [controller]. The clear button empties the field, or
/// calls [onClear] when it is given. A screen reader reads [labelText], or else [hintText].
///
/// ```dart
/// FrostedSearchField(hintText: 'Search activity', value: query, onChanged: (v) => setState(() => query = v))
/// ```
class FrostedSearchField extends StatefulWidget {
  /// A search field.
  const FrostedSearchField({
    this.hintText,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.focusNode,
    this.labelText,
    this.autofocus = false,
    this.onClear,
    this.clearLabel,
    this.clearKey,
    this.style,
    super.key,
  });

  /// The hint in the empty field; null uses `RawWidgetsLocalizations.searchFieldLabel`, "Search".
  final String? hintText;

  /// The text, when your app keeps it.
  final String? value;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text at the search key of the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The controller of the text; null uses its own.
  final TextEditingController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// Its name for a screen reader; null uses [hintText].
  final String? labelText;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// Called by the clear button instead of emptying the field, as to leave the search.
  final VoidCallback? onClear;

  /// The name of the clear button for a screen reader; null uses `RawWidgetsLocalizations.clearButtonTooltip`, "Clear".
  final String? clearLabel;

  /// The key of the clear button.
  final Key? clearKey;

  /// Its style, for the field and its text.
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
  final FrostedStyle? style;

  @override
  State<FrostedSearchField> createState() => _FrostedSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('hintText', hintText))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onClear', onClear))
      ..add(StringProperty('clearLabel', clearLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Key>('clearKey', clearKey, defaultValue: null));
  }
}

class _FrostedSearchFieldState extends State<FrostedSearchField>
    with FrostedFieldOwner<FrostedSearchField> {
  @override
  TextEditingController? controllerOf(FrostedSearchField w) => w.controller;

  @override
  String? valueOf(FrostedSearchField w) => w.value;

  @override
  FocusNode? focusNodeOf(FrostedSearchField w) => w.focusNode;

  void _clear() {
    fieldController.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final typed = fieldController.text.isNotEmpty;
    final hint =
        widget.hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel;
    final own = FrostedStyleLayers(
      widget.style,
      const FrostedStyle(),
      const <WidgetState>{},
      t,
    );
    final style = t.textTheme.bodyLarge.line(_searchLine).merge(own.textStyle);
    // .search-x { width: 28px; height: 28px; border-radius: 999px;
    //   background: var(--wash); color: var(--ink-2) }  .search-x .i { 14px }
    // The clear keeps to the pill's end keyline, its target growing inward.
    final clear = FrostedTargetSide(
      alignment: AlignmentDirectional.centerEnd,
      child: FrostedPressable(
        key: widget.clearKey,
        onPressed: widget.onClear ?? _clear,
        semanticLabel:
            widget.clearLabel ??
            RawWidgetsLocalizations.of(context).clearButtonTooltip,
        role: widget.onClear == null
            ? FrostedPressRole.button
            : FrostedPressRole.link,
        radius: t.roundEnd(FrostedChromeMetrics.searchClear / 2),
        child: SizedBox.square(
          dimension: FrostedChromeMetrics.searchClear,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(
              t.roundEnd(FrostedChromeMetrics.searchClear / 2),
            ),
            color: t.glass.tint,
            child: Center(
              child: FrostedGlyph(
                RawGlyph.close,
                size: own.iconSize ?? FrostedChromeMetrics.searchClearGlyph,
                color: t.colorScheme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
    return RawEscapeClears(
      child: _SearchPill(
        style: widget.style,
        typed: typed,
        clearing: typed,
        focused: fieldFocus.hasFocus,
        // A form field round it in error.
        error: RawInputDecorator.isErrorOf(context),
        // As tall as the pill, so the line's room reaches its top and bottom.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: _searchHeight(context, widget.style),
          ),
          child: Row(
            spacing: FrostedChromeMetrics.searchGap,
            children: [
              Expanded(
                child: FrostedFieldTarget(
                  label: widget.labelText ?? hint,
                  child: DefaultTextStyle(
                    style: frostedMaterialBodyStyle(t),
                    child: frostedCapCentredEntry(
                      style,
                      RawTextField(
                        contextMenuBuilder: FrostedTextContextMenu.editable,
                        selectionControls: FrostedTextSelectionControls.of(
                          RawPlatformScope.of(context),
                        ),
                        controller: fieldController,
                        focusNode: fieldFocus,
                        autofocus: widget.autofocus,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        textInputAction: TextInputAction.search,
                        style: frostedFieldBaseStyle(t)
                            .merge(style.c(t.colorScheme.textPrimary)),
                        cursorColor: t.colorScheme.textPrimary,
                        selectionColor: t.colorScheme.accent.withValues(
                          alpha: 0.3,
                        ),
                        keyboardAppearance: t.brightness,
                        magnifierConfiguration:
                            FrostedTextMagnifier.configuration,
                        hintText: hint,
                        builder: frostedFieldHint(
                          t,
                          hintText: hint,
                          style: style.c(t.colorScheme.textPrimary),
                          hintStyle: style.c(t.colorScheme.textTertiary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (typed) clear,
            ],
          ),
        ),
      ),
    );
  }
}

/// A link that looks like a [FrostedSearchField] and opens the search. It shows [value], or else [hintText].
///
/// ```dart
/// FrostedSearchLink(hintText: 'Search activity', onPressed: () => Navigator.of(context).pushNamed('/activity/search'))
/// ```
class FrostedSearchLink extends StatelessWidget {
  /// A link to the search.
  const FrostedSearchLink({
    this.hintText,
    required this.onPressed,
    this.value,
    this.labelText,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The text while there is no [value]; null uses `RawWidgetsLocalizations.searchFieldLabel`, "Search".
  final String? hintText;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The text that is searched for at the moment.
  final String? value;

  /// Its name for a screen reader; null uses [hintText].
  final String? labelText;

  /// Its style, over [FrostedComponentThemes.row], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.row],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final typed = value != null && value!.isNotEmpty;
    final hint =
        hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel;
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: labelText ?? hint,
      value: typed ? value : null,
      role: FrostedPressRole.link,
      radius: context.frostedTheme.roundEnd(FrostedChromeMetrics.search / 2),
      child: _SearchPill(
        typed: typed,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: frostedCapCentred(
            Text(
              typed ? value! : hint,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.bodyLarge
                  .line(_searchLine)
                  .c(
                    typed
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.textTertiary,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('hintText', hintText))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

// ---------------------------------------------------------------------------
// Picker row and swap
// ---------------------------------------------------------------------------

/// A button that shows a choice and opens a list to change it: a [label] above it, and in it a [leading] mark, the
/// [title], the [subtitle], and what is at the end ([trailing]).
///
/// ```dart
/// FrostedPickerRow(label: Text('From'), title: Text('Everyday'), subtitle: Text('Checking ·· 4821'), leading: FrostedIconMark(Icon(FrostedGlyphs.wallet), hue: t.hues.cyan), trailing: const FrostedAmount(6248.30, signed: false), onPressed: pickFrom)
/// ```
class FrostedPickerRow extends StatelessWidget {
  /// A button for a choice.
  const FrostedPickerRow({
    required this.label,
    required this.title,
    required this.onPressed,
    this.leading,
    this.subtitle,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The label above it, as "From".
  final Widget label;

  /// The name of the choice.
  final Widget title;

  /// The text below the name.
  final Widget? subtitle;

  /// The mark before the name.
  final Widget? leading;

  /// What is before the arrow, such as a balance.
  final Widget? trailing;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.row], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.row],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // .pick-r { gap: 12px; min-height: 60px; padding: 10px 14px 10px 10px;
    //   border-radius: 14px }  .pick-r .i-chevron-down { 16px; ink-3 }
    // .row-main { gap: 1px }  .row-t { font: 500 16px/1.25 var(--font-t) }
    // .row-s { font: 400 14px/1.3 var(--font-t); color: var(--ink-2) }
    const inset = FrostedChromeMetrics.pickerInset;
    final well = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: FrostedChromeMetrics.picker),
      child: FrostedWell(
        radius: t.corner(RawCorner.medium, FrostedChromeMetrics.pickerRadius),
        padding: EdgeInsetsDirectional.fromSTEB(
          inset.left,
          inset.top,
          inset.right,
          inset.bottom,
        ).resolve(Directionality.of(context)),
        child: Row(
          spacing: FrostedChromeMetrics.pickerGap,
          children: [
            ?leading,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FrostedChromeMetrics.rowLineGap,
                children: [
                  frostedText(
                    context,
                    title,
                    t.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                  if (subtitle case final subtitle?)
                    frostedText(
                      context,
                      subtitle,
                      t.textTheme.bodyMedium.line(18.2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                ],
              ),
            ),
            ?trailing,
            FrostedGlyph(
              RawGlyph.dropdown,
              size: FrostedChromeMetrics.pickerGlyph,
              color: t.colorScheme.textTertiary,
            ),
          ],
        ),
      ),
    );
    // Off, the label dims with the row, once (FrostedDim).
    return FrostedDim(
      off: onPressed == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: FrostedChromeMetrics.fieldLabelGap,
        children: [
          FrostedFieldLabel(label),
          FrostedPressable(
            focusNode: focusNode,
            autofocus: autofocus,
            onPressed: onPressed,
            semanticLabel: subtitle == null
                ? '${frostedPlainText(label) ?? ''}: ${frostedPlainText(title) ?? ''}'
                : '${frostedPlainText(label) ?? ''}: ${frostedPlainText(title) ?? ''}, ${frostedPlainText(subtitle) ?? ''}',
            radius: t.corner(
              RawCorner.medium,
              FrostedChromeMetrics.pickerRadius,
            ),
            child: well,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// ---------------------------------------------------------------------------
// Stepper
// ---------------------------------------------------------------------------

/// A field for a number with a minus and a plus button. With [unit] it is a number of something, as "2 people", and
/// with [money] an amount.
///
/// The buttons go to the next multiple of [step] from [min], again and again while they are held, and the up and down
/// keys do the same.
///
/// A number typed between [min] and [max] counts at once. Any other is corrected at Enter or when the field loses the
/// focus. With null as [onChanged] it is disabled.
///
/// ```dart
/// FrostedNumberField(value: guests, onChanged: (v) => setState(() => guests = v), labelText: 'Guests', min: 1, max: 12, step: 1, unit: (n) => n == 1 ? 'person' : 'people')
/// ```
class FrostedNumberField extends StatelessWidget {
  /// A field with a [value].
  const FrostedNumberField({
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.step = 10,
    this.min = 0,
    this.max,
    this.note,
    this.unit,
    this.money = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.errorText,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       ),
       assert(step > 0, 'A number field steps by a positive amount.'),
       assert(
         max == null || max >= min,
         'A number field\'s max is at least its min.',
       ),
       assert(
         value >= min && (max == null || value <= max),
         'A number field\'s value lies between its min and max.',
       );

  /// The number.
  final int value;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The error message below it; null for none. A FrostedFormField with an error marks it too.
  final String? errorText;

  /// Its name for a screen reader.
  final String? labelText;

  /// The label as a widget, whose text a screen reader reads when there is no [labelText].
  final Widget? label;

  /// How much one press changes the number.
  final int step;

  /// The lowest number.
  final int min;

  /// The highest number; null for no limit.
  final int? max;

  /// The text below it, as "a month".
  final Widget? note;

  /// The text after the number, as "person" or "people"; null for none.
  final String Function(int value)? unit;

  /// Whether it is an amount of money, with the currency sign before it.
  final bool money;

  /// Its style, over [FrostedComponentThemes.textField]. The minus and plus buttons use
  /// [FrostedComponentThemes.numberField].
  ///
  /// Doesn't use `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => frostedErrorField(
    errorText: errorText,
    enabled: onChanged != null,
    builder: (context, _) => _stepper(context),
  );

  Widget _stepper(BuildContext context) {
    final t = context.frostedTheme;
    final live = onChanged != null;
    final words = unit?.call(value);
    final digits = RawWidgetsLocalizations.of(context);
    final figure = digits.formatDecimal(value);
    // .stepper { gap: 12px }  .step-b { width: 48px; height: 48px }
    // .stepper .amount-in { flex: 1; justify-content: center }
    // .stepper-c { text-align: center; margin-top: -8px }
    final row = RawNumberField(
      value: value.toDouble(),
      // An emptied well takes no number: the value stands.
      onChanged: live
          ? (v) {
              if (v != null) onChanged!(v.round());
            }
          : null,
      min: min.toDouble(),
      max: max?.toDouble(),
      step: step.toDouble(),
      fractionDigits: 0,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: labelText ?? frostedPlainText(label),
      // Inert, the well dims with its rounds, as a disabled field does, and
      // shows its value alone.
      // Without a unit the figure's line joins the stepping node, which takes
      // its value from it: the number is heard once, with its name and its
      // steps. With one that node says "2 nights", as Flutter asks of a node
      // that names its next values, and the line stands on a node under it.
      fieldBuilder: (context, field) {
        final entry = FrostedDim(
          off: !live,
          child: FrostedAmountField(
            style: style,
            focusNode: field.focusNode,
            labelText: labelText,
            label: label,
            controller: live ? field.controller : null,
            value: live ? null : figure,
            onEditingComplete: field.onEditingComplete,
            // ui_core hands a typed figure back as it is taken; a page
            // whose Save takes no focus (a sheet's) would read the last
            // one. A whole figure within the bounds goes back as it is
            // typed too; one outside waits to be clamped as it is taken,
            // so typing 12 over a floor of 5 never snaps at the 1.
            onChanged: live
                ? (text) {
                    final read = RawWidgetsLocalizations.of(context)
                        .parseDecimal(text);
                    if (read == null || read != read.roundToDouble()) return;
                    final n = read.round();
                    if (n == value || n < min || (max != null && n > max!)) {
                      return;
                    }
                    onChanged!(n);
                  }
                : null,
            inputFormatters: field.inputFormatters,
            keyboardType: field.keyboardType,
            hintText: digits.formatDecimal(0),
            centered: true,
            showLabel: false,
            sign: money ? r'$' : null,
            suffix: words,
          ),
        );
        if (words == null) return _InNumberField(child: entry);
        return ListenableBuilder(
          listenable: field.controller,
          builder: (context, child) => Semantics(
            value: [live ? field.controller.text : figure, words].join(' '),
            child: child,
          ),
          child: entry,
        );
      },
      // Each round is a disc as tall as the well its row lays it beside
      // (_StepperRow), at any text size: 48 rounds beside a 64 well stood at
      // two heights in one row.
      buttonBuilder: (context, button) => LayoutBuilder(
        builder: (context, box) => frostedIconButtonSurface(
          context,
          FrostedGlyph(button.isIncrement ? RawGlyph.add : RawGlyph.remove),
          states: button.states,
          enabled: !button.states.contains(WidgetState.disabled),
          size: FrostedIconButtonSize.large,
          diameter: box.hasBoundedHeight ? box.maxHeight : null,
          style: t.components.numberField,
        ),
      ),
      layoutBuilder: (context, field, lower, raise) =>
          _StepperRow(children: [lower, field, raise]),
    );
    if (note == null) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        const SizedBox(
          height:
              FrostedChromeMetrics.formGap -
              FrostedChromeMetrics.stepperNotePull,
        ),
        frostedText(
          context,
          note!,
          t.textTheme.labelMedium.line(15.6),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(IntProperty('value', value))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(IntProperty('step', step, defaultValue: 10))
      ..add(IntProperty('min', min, defaultValue: 0))
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(ObjectFlagProperty<Function>.has('unit', unit))
      ..add(FlagProperty('money', value: money, ifTrue: 'money'));
  }
}

/// Draws its child smaller when it is wider than the space, down to [_least] of its size. Its height stays the same.
class _ShrinkToRoom extends SingleChildRenderObjectWidget {
  const _ShrinkToRoom({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderShrinkToRoom();
}

class _RenderShrinkToRoom extends RenderProxyBox {
  static const double _least = .3;

  BoxConstraints _inner(BoxConstraints constraints) => constraints.copyWith(
    minWidth: 0,
    maxWidth: constraints.maxWidth / _least,
  );

  double _scaleOf(Size child, BoxConstraints constraints) =>
      child.width <= constraints.maxWidth
      ? 1
      : constraints.maxWidth / child.width;

  Size _sizeOf(Size child, BoxConstraints constraints) => constraints.constrain(
    Size(child.width * _scaleOf(child, constraints), child.height),
  );

  Matrix4? get _shrink {
    final child = this.child;
    if (child == null) return null;
    final scale = _scaleOf(child.size, constraints);
    if (scale == 1) return null;
    return Matrix4.translationValues(0, size.height / 2 * (1 - scale), 0)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _sizeOf(
    child?.getDryLayout(_inner(constraints)) ?? Size.zero,
    constraints,
  );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final own = child?.getDistanceToActualBaseline(baseline);
    if (own == null) return null;
    final middle = size.height / 2;
    return middle + (own - middle) * _scaleOf(child!.size, constraints);
  }

  @override
  void performLayout() {
    child?.layout(_inner(constraints), parentUsesSize: true);
    size = _sizeOf(child?.size ?? Size.zero, constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shrink = _shrink;
    if (shrink == null) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushTransform(
        needsCompositing,
        offset,
        shrink,
        super.paint,
        oldLayer: layer as TransformLayer?,
      );
    }
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    if (_shrink case final shrink?) transform.multiply(shrink);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _shrink,
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position),
      );
}

/// Gives the number a smallest width for three digits ([floor]). A longer number becomes smaller.
class _FigureFloor extends SingleChildRenderObjectWidget {
  const _FigureFloor({required this.floor, super.child});

  final double floor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFigureFloor(floor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFigureFloor renderObject,
  ) => renderObject.floor = floor;
}

class _RenderFigureFloor extends RenderProxyBox implements RawPaintsNothing {
  _RenderFigureFloor(this._floor);

  double _floor;
  set floor(double value) {
    if (value == _floor) return;
    _floor = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _floor;
}

/// The layout of the field between its two buttons. The buttons are squares as high as the field. Where the row is too
/// narrow for three digits they become smaller, but not smaller than a large icon button.
class _StepperRow extends MultiChildRenderObjectWidget {
  const _StepperRow({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStepperRow(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStepperRow renderObject,
  ) => renderObject.direction = Directionality.of(context);
}

class _StepperRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderStepperRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StepperRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StepperRowData>
    implements RawPaintsNothing {
  _RenderStepperRow(this._direction);

  static const double _gap = FrostedChromeMetrics.stepperGap;

  /// The size of a button before the field is measured.
  static final double _guess = FrostedIconButtonSize.large.diameter;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StepperRowData) {
      child.parentData = _StepperRowData();
    }
  }

  RenderBox get _lower => firstChild!;
  RenderBox get _well => childAfter(firstChild!)!;
  RenderBox get _raise => lastChild!;

  double _wellWidth(double width, double round) =>
      math.max(0, width - 2 * (round + _gap));

  /// The size of a button beside a field with the height [tall], in a row of [width].
  double _side(double width, double tall) {
    final room = (width - _well.getMinIntrinsicWidth(tall)) / 2 - _gap;
    return math.min(tall, math.max(math.min(tall, _guess), room));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _well.getMinIntrinsicHeight(_wellWidth(width, _guess));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _well.getMaxIntrinsicHeight(_wellWidth(width, _guess));

  @override
  double computeMinIntrinsicWidth(double height) =>
      _well.getMinIntrinsicWidth(height) + 2 * (height + _gap);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _well.getMaxIntrinsicWidth(height) + 2 * (height + _gap);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final width = constraints.maxWidth;
    var tall = _well
        .getDryLayout(BoxConstraints.tightFor(width: _wellWidth(width, _guess)))
        .height;
    final side = _side(width, tall);
    tall = _well
        .getDryLayout(BoxConstraints.tightFor(width: _wellWidth(width, side)))
        .height;
    return constraints.constrain(Size(width, tall));
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    // The well's height decides the rounds' side, and the rounds' side the
    // well's width: measure at a large round's side, then lay the well out
    // again at its own height's (a well's height does not follow its width).
    _well.layout(
      BoxConstraints.tightFor(width: _wellWidth(width, _guess)),
      parentUsesSize: true,
    );
    var tall = _well.size.height;
    var side = _side(width, tall);
    if (side != _guess) {
      _well.layout(
        BoxConstraints.tightFor(width: _wellWidth(width, side)),
        parentUsesSize: true,
      );
      tall = _well.size.height;
      side = math.min(side, tall);
    }
    final round = BoxConstraints.tight(Size.square(side));
    _lower.layout(round);
    _raise.layout(round);
    size = constraints.constrain(Size(width, tall));
    final rtl = _direction == TextDirection.rtl;
    final start = rtl ? _raise : _lower;
    final end = rtl ? _lower : _raise;
    final drop = (tall - side) / 2;
    (start.parentData! as _StepperRowData).offset = Offset(0, drop);
    (_well.parentData! as _StepperRowData).offset = Offset(side + _gap, 0);
    (end.parentData! as _StepperRowData).offset = Offset(
      size.width - side,
      drop,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// ---------------------------------------------------------------------------
// Select
// ---------------------------------------------------------------------------

/// An option of a [FrostedSelect].
@immutable
class FrostedSelectOption<T> {
  /// An option with a [label] for a [value].
  const FrostedSelectOption(
    this.value,
    this.label, {
    this.note,
    this.enabled = true,
  });

  /// The value that it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// The text at the end of its row.
  final Widget? note;

  /// Whether it can be selected.
  final bool enabled;
}

/// A field to select one of several [options] from a menu, with a label above it and a help text or an error message
/// below.
///
/// Without a [value] it shows the [hintText]. With null as [onChanged] it is disabled. Enter, Space and the up and down
/// keys open the menu. A screen reader reads a button with the label and the selected option.
///
/// ```dart
/// FrostedSelect<String>(labelText: 'Room', options: const [FrostedSelectOption('k', Text('Kitchen')), FrostedSelectOption('s', Text('Study'))], value: room, onChanged: (v) => setState(() => room = v))
/// ```
class FrostedSelect<T> extends StatefulWidget {
  /// A field for [options].
  const FrostedSelect({
    required this.options,
    this.value,
    this.onChanged,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The options.
  final List<FrostedSelectOption<T>> options;

  /// The selected value; null shows the hint.
  final T? value;

  /// Called with the selected value; null disables it.
  final ValueChanged<T>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The hint while nothing is selected; null uses "Select".
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// The help text below the field.
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// The error message below the field, instead of [helperText].
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedSelect<T>> createState() => _FrostedSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedSelectOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

class _FrostedSelectState<T> extends State<FrostedSelect<T>> {
  // Whether its list is open. The line under the well fades out with the
  // list dropping over it, so no letter of it peeks past the list's rounded
  // corner, and back in as the list goes.
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final FrostedSelect<T>(
      :options,
      :value,
      :onChanged,
      labelText: labelWords,
      hintText: prompt,
      helperText: helperWords,
      errorText: errorWords,
      :style,
    ) = widget;
    final layers = FrostedStyleLayers(
      style,
      context.frostedTheme.components.textField,
      const <WidgetState>{},
      context.frostedTheme,
    );
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: labelWords,
      helper: widget.helper,
      helperText: helperWords,
      error: widget.error,
      errorText: errorWords,
    );
    final label = fw.labelPlainText;
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final chosen = options.where((o) => o.value == value).firstOrNull;
    final change = onChanged;
    final shown = chosen?.label ?? widget.hint ?? Text(prompt ?? words.select);
    Future<void> open(BuildContext anchor, ValueChanged<T> change) async {
      setState(() => _open = true);
      final picked = await FrostedMenu.show<T>(
        anchor,
        fitAnchor: true,
        semanticLabel: label ?? words.select,
        items: [
          for (final o in options)
            FrostedMenuItem<T>(
              o.value,
              o.label,
              checked: o.value == value,
              enabled: o.enabled,
              trailing: o.note == null
                  ? null
                  : frostedText(context, o.note!, t.textTheme.bodySmall),
            ),
        ],
      );
      if (mounted) setState(() => _open = false);
      if (picked != null && picked != value) change(picked);
    }

    final field = Builder(
      // By a key, the chosen item takes the focus (FrostedMenu.show).
      builder: (anchor) => RawSelectKeys(
        isOpen: _open,
        onOpen: change == null ? null : () => open(anchor, change),
        child: FrostedPressable(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          onPressed: change == null ? null : () => open(anchor, change),
          expanded: change == null ? null : _open,
          // Under its label the field names the press (ui_core's decorator:
          // a button's own name is not the field's, so both would be read);
          // with no label the press names itself.
          semanticLabel: label == null ? words.select : null,
          value: frostedPlainText(chosen?.label),
          radius: t.corner(RawCorner.medium, FrostedCorners.r12),
          shape: _wellCut(t, layers),
          child: ConstrainedBox(
            constraints: layers.constraintsOr(frostedFieldHeight(context)),
            child: FrostedWell(
              layers: layers,
              error: fw.hasError || RawInputDecorator.isErrorOf(context),
              enabled: change != null,
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedChromeMetrics.fieldInset,
              ),
              child: Row(
                spacing: FrostedSpacing.s8,
                children: [
                  Expanded(
                    // The press says the chosen option as its value.
                    child: ExcludeSemantics(
                      child: frostedText(
                        context,
                        shown,
                        (chosen == null
                                ? t.textTheme.bodyLarge
                                      .line(19.2)
                                      .c(t.colorScheme.textTertiary)
                                : t.textTheme.bodyLarge.line(19.2))
                            .merge(layers.textStyle),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        cap: true,
                      ),
                    ),
                  ),
                  // The chevron turns while the list stands open.
                  AnimatedRotation(
                    turns: _open ? .5 : 0,
                    duration: FrostedMotion.of(context).base,
                    curve: FrostedMotion.of(context).curve,
                    child: FrostedGlyph(
                      RawGlyph.dropdown,
                      size: layers.iconSize ?? FrostedChromeMetrics.pickerGlyph,
                      color: t.colorScheme.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Like a text field, it takes its column's width at every size, so a
    // form's fields share one edge; alone in a row, its content's.
    return FrostedFieldWidth(
      child: RawInputDecorator(
        labelText: label,
        helperText: fw.helperPlainText,
        errorText: fw.errorPlainText,
        isError: fw.hasError,
        enabled: change != null,
        focusNode: widget.focusNode,
        builder: (context, parts) => frostedFieldColumn(
          context,
          fw.drawn(parts),
          hintBuilder: (hint) => AnimatedOpacity(
            opacity: _open ? 0 : 1,
            duration: FrostedMotion.of(context).fast,
            child: hint,
          ),
        ),
        child: field,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date field
// ---------------------------------------------------------------------------

/// A field for a day, which opens a calendar ([showFrostedDatePicker]) with the days from [firstDate] to [lastDate].
/// Without a [value] it shows the [hintText]. With [unit] it is for a whole week, month, quarter or year, and [value]
/// is its first day.
///
/// A calendar that is cancelled changes nothing. With null as [onChanged] the field is disabled. A screen reader reads
/// a button with the label and the day.
///
/// ```dart
/// FrostedDateField(labelText: 'Finished', value: finished, lastDate: DateTime.now(), onChanged: (day) => setState(() => finished = day))
/// ```
class FrostedDateField extends StatelessWidget {
  /// A field for a day.
  const FrostedDateField({
    this.labelText,
    this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field, which is also the title of the calendar.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The day; null shows the hint.
  final DateTime? value;

  /// Called with the selected day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be selected; null for no limit.
  final DateTime? firstDate;

  /// The last day that can be selected; null for no limit.
  final DateTime? lastDate;

  /// What is selected: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows them where weeks are selected.
  final bool? showWeekNumbers;

  /// The hint while no day is selected; null uses "Select a date".
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = FrostedLocalizations.of(context);
    final day = value;
    final change = onChanged;
    final fw = FrostedFieldLabels(
      label: label,
      labelText: labelText,
      helper: helper,
      helperText: helperText,
      error: error,
      errorText: errorText,
    );
    Future<void> pick(ValueChanged<DateTime> change) async {
      final picked = await showFrostedDatePicker(
        context,
        initialDate: day,
        first: firstDate,
        last: lastDate,
        unit: unit,
        currentDate: currentDate,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        title: fw.labelPlainText,
      );
      if (picked != null && picked != day) change(picked);
    }

    return _frostedPickedField(
      context,
      fw: fw,
      shown: day == null
          ? null
          : unit == RawCalendarUnit.day
          ? words.shortDate(day)
          : RawPeriodWords.of(context).dateLabel(
              day,
              unit: unit,
              firstWeekday: firstWeekday,
              numbersWeeks: showWeekNumbers ?? true,
            ),
      hint: hint,
      hintText: hintText ?? words.selectDate,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: change == null ? null : () => pick(change),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A field for a range of days, as [FrostedDateField] is for one day. It opens a [FrostedDateRangePicker], in which the
/// first press sets the start and the second the end. With [unit] the range is of whole weeks, months, quarters or years.
///
/// A calendar that is cancelled changes nothing. With null as [onChanged] the field is disabled. A screen reader reads
/// a button with the label and the range.
///
/// ```dart
/// FrostedDateRangeField(labelText: 'Trip', value: trip, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (span) => setState(() => trip = span))
/// ```
class FrostedDateRangeField extends StatelessWidget {
  /// A field for a range of days.
  const FrostedDateRangeField({
    this.labelText,
    this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.namedRanges = const [],
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field, which is also the title of the calendar.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The range; null, or a range without an end, shows the hint.
  final RawDateRange? value;

  /// Called with the selected range, with both ends; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// What is selected: days, or whole weeks, months, quarters or years. The range is then from the first day of one to
  /// the last day of another.
  final RawCalendarUnit unit;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows them where weeks are selected.
  final bool? showWeekNumbers;

  /// The ranges by name in the calendar, as "Last 7 days". The one that is the same as the selected range is marked.
  final List<RawNamedDateRange> namedRanges;

  /// The hint while no range is selected; null uses ui_core's `dateRangePickerHelpText`, "Select range".
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = FrostedLocalizations.of(context);
    final raw = RawWidgetsLocalizations.of(context);
    final span = value;
    final start = span?.start;
    final end = span?.end;
    final change = onChanged;
    final fw = FrostedFieldLabels(
      label: label,
      labelText: labelText,
      helper: helper,
      helperText: helperText,
      error: error,
      errorText: errorText,
    );
    Future<void> pick(ValueChanged<RawDateRange> change) async {
      final picked = await frostedShowDateRangeCard(
        context,
        value: span,
        firstDate: firstDate,
        lastDate: lastDate,
        unit: unit,
        currentDate: currentDate,
        firstWeekday: firstWeekday,
        showWeekNumbers: showWeekNumbers,
        namedRanges: namedRanges,
        title: fw.labelPlainText,
      );
      if (picked != null && picked != span) change(picked);
    }

    return _frostedPickedField(
      context,
      fw: fw,
      shown: start == null || end == null
          ? null
          : unit != RawCalendarUnit.day
          ? RawPeriodWords.of(context).rangeLabel(
              span!,
              unit: unit,
              firstWeekday: firstWeekday,
              numbersWeeks: showWeekNumbers ?? true,
            )
          : '${start.year == end.year ? raw.formatShortMonthDay(start) : words.shortDate(start)}'
                ' – ${words.shortDate(end)}',
      hint: hint,
      hintText: hintText ?? raw.dateRangePickerHelpText,
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: change == null ? null : () => pick(change),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The outline a style cuts a field's well to, as [FrostedWell] draws it: what a
// pointer, a finger and the focus bring follows it. Null for the theme's corner.
OutlinedBorder? _wellCut(FrostedThemeData t, FrostedStyleLayers layers) =>
    layers.given(
      FrostedCorners.small,
      own: t.corner(RawCorner.medium, FrostedCorners.r12),
    );

// A value chosen in a card, in a field's well: the date fields' one well.
// [shown] (or the hint, in the tertiary text colour) with the calendar glyph
// at its end, the error mark taking its place while the field is wrong; the
// whole well one press that [onPressed] answers (null fades it), heard by its
// label with [shown] as its value.
Widget _frostedPickedField(
  BuildContext context, {
  required FrostedFieldLabels fw,
  required String? shown,
  required Widget? hint,
  required String hintText,
  required FrostedStyle? style,
  required FocusNode? focusNode,
  required bool autofocus,
  required VoidCallback? onPressed,
}) {
  final t = context.frostedTheme;
  final ownHint = shown == null ? hint : null;
  final layers = FrostedStyleLayers(
    style,
    t.components.textField,
    const <WidgetState>{},
    t,
  );
  final field = FrostedPressable(
    focusNode: focusNode,
    autofocus: autofocus,
    onPressed: onPressed,
    // Under its label the field names the press; the value is its value.
    value: shown,
    radius: t.corner(RawCorner.medium, FrostedCorners.r12),
    shape: _wellCut(t, layers),
    child: ConstrainedBox(
      constraints: layers.constraintsOr(frostedFieldHeight(context)),
      child: FrostedWell(
        layers: layers,
        error: fw.hasError || RawInputDecorator.isErrorOf(context),
        enabled: onPressed != null,
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedChromeMetrics.fieldInset,
          vertical: FrostedSpacing.s4,
        ),
        child: Row(
          spacing: FrostedSpacing.s8,
          children: [
            Expanded(
              // A long date takes a second line rather than losing its year.
              child: ExcludeSemantics(
                child: ownHint != null
                    ? DefaultTextStyle.merge(
                        style: t.textTheme.bodyLarge
                            .line(19.2)
                            .c(t.colorScheme.textTertiary)
                            .merge(layers.textStyle),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        child: ownHint,
                      )
                    : frostedCapCentred(
                        Text(
                          shown ?? hintText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              (shown == null
                                      ? t.textTheme.bodyLarge
                                            .line(19.2)
                                            .c(t.colorScheme.textTertiary)
                                      : t.textTheme.bodyLarge.line(19.2))
                                  .merge(layers.textStyle),
                        ),
                      ),
              ),
            ),
            // Wrong, the mark takes the calendar's place, crossing to it.
            AnimatedSwitcher(
              duration: FrostedMotion.of(context).fast,
              child: fw.hasError || RawInputDecorator.isErrorOf(context)
                  ? KeyedSubtree(
                      key: const ValueKey<bool>(true),
                      child: _errorMark(t),
                    )
                  : FrostedGlyph(
                      key: const ValueKey<bool>(false),
                      RawGlyph.calendar,
                      size: layers.iconSize ?? FrostedChromeMetrics.pickerGlyph,
                      color: t.colorScheme.textTertiary,
                    ),
            ),
          ],
        ),
      ),
    ),
  );
  // Its column's width, as a text field's; alone in a row, its content's.
  return FrostedFieldWidth(
    child: RawInputDecorator(
      labelText: fw.labelPlainText,
      helperText: fw.helperPlainText,
      errorText: fw.errorPlainText,
      isError: fw.hasError,
      enabled: onPressed != null,
      focusNode: focusNode,
      builder: fw.builder(frostedFieldColumn),
      child: field,
    ),
  );
}

// The mark's place at a text field's end: while the field is wrong the mark
// fades in there, the entry giving it its room ([gap] and the mark's width)
// as it comes, and out as the field is put right; nothing stands there while
// it is right. Under Reduce Motion it cuts.
class _ErrorMarkSlot extends StatelessWidget {
  const _ErrorMarkSlot({
    required this.shown,
    required this.gap,
    required this.mark,
  });

  final bool shown;
  final double gap;
  final Widget mark;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: shown ? 1 : 0),
      duration: motion.fast,
      curve: motion.curve,
      builder: (context, v, child) => switch (v) {
        <= 0 => const SizedBox.shrink(),
        >= 1 => child!,
        _ => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: v,
            heightFactor: 1,
            child: Opacity(opacity: v, child: child),
          ),
        ),
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: gap),
        child: mark,
      ),
    );
  }
}

// A wrong field's mark at its end: the danger's glyph in its ink, silent (the
// field reads its message).
Widget _errorMark(FrostedThemeData t) => ExcludeSemantics(
  child: FrostedGlyph(
    RawGlyph.error,
    size: FrostedChromeMetrics.pickerGlyph,
    color: t.colorScheme.over,
  ),
);
