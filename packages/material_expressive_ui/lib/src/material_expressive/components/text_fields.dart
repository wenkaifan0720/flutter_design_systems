/// Text fields, text areas, number fields and fields for a code.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../parts/field_node.dart';
import '../parts/cap_label.dart';
import '../parts/corners.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/filled_text_field_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/outlined_text_field_tokens.g.dart';
import '../internal/tokens/small_icon_button_tokens.g.dart';
import '../parts/style_side.dart';
import '../motion.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/part_style.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';
import 'text_editing.dart';

/// The kinds of text fields.
enum ExpressiveTextFieldKind {
  /// With a background and a line at the bottom.
  filled,

  /// With a border all around.
  outlined,
}

/// Where the label goes when the field has text or the focus.
enum ExpressiveLabelPosition {
  /// Inside the field, above the text.
  inside,

  /// In a gap in the top border.
  cutout,
}

/// A text field with one line.
///
/// Its label is inside while it is empty, and moves up when it gets text or the
/// focus. In a [Form], use [validator] and [onSaved]; without a form, check the
/// text yourself and set [errorText].
class ExpressiveTextField extends StatefulWidget {
  /// A text field with one line.
  const ExpressiveTextField({
    this.controller,
    this.focusNode,
    this.kind = ExpressiveTextFieldKind.filled,
    this.style,
    this.rounded = false,
    this.tonal = false,
    this.labelText,
    this.label,
    this.labelPosition,
    this.alwaysMinimizeLabel = false,
    this.hintText,
    this.hint,
    this.suggestion,
    this.leading,
    this.trailing,
    this.prefix,
    this.suffix,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.maxLength,
    this.obscureText = false,
    this.revealable = true,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.semanticLabel,
    this.decorate,
    this.textStyle,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    super.key,
  }) : _singleLine = true,
       _minLines = null,
       _maxLines = 1;

  const ExpressiveTextField._multiline({
    required this._minLines,
    required this._maxLines,
    required this.controller,
    required this.focusNode,
    required this.kind,
    required this.style,
    required this.rounded,
    required this.tonal,
    required this.labelText,
    required this.label,
    required this.labelPosition,
    required this.alwaysMinimizeLabel,
    required this.hintText,
    required this.hint,
    required this.suggestion,
    required this.leading,
    required this.trailing,
    required this.helperText,
    required this.helper,
    required this.errorText,
    required this.error,
    required this.maxLength,
    required this.enabled,
    required this.readOnly,
    required this.autofocus,
    required this.textInputAction,
    required this.textCapitalization,
    required this.inputFormatters,
    required this.onChanged,
    required this.onSubmitted,
    required this.onEditingComplete,
    required this.onTap,
    required this.semanticLabel,
    required this.decorate,
    required this.textStyle,
    required this.validator,
    required this.onSaved,
    required this.autovalidateMode,
  }) : _singleLine = false,
       prefix = null,
       suffix = null,
       obscureText = false,
       revealable = false,
       keyboardType = TextInputType.multiline,
       autofillHints = null;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Its style, over [ExpressiveThemeData.textFieldTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`. A `side` keeps its width but not its colour while
  /// there is an error.
  final ExpressiveComponentThemeData? style;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The label.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Where the label goes when the field has text or the focus; when null, it
  /// depends on [kind] and [tonal].
  final ExpressiveLabelPosition? labelPosition;

  /// Whether the label is always small, also while the field is empty.
  final bool alwaysMinimizeLabel;

  /// Shown while the field is empty and its label is small.
  final String? hintText;

  /// A widget in place of [hintText]. Give only one of them.
  final Widget? hint;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret. Tab takes all of it, Alt (Ctrl on
  /// Windows) with the arrow key one word, and Escape hides it. A phone shows a
  /// button.
  final String? suggestion;

  /// An icon at the start.
  final Widget? leading;

  /// An icon or a small button at the end. When null, a [revealable] password
  /// has the button to show it there.
  final Widget? trailing;

  /// A text before the input, such as "$".
  final Widget? prefix;

  /// A text after the input, such as "kg".
  final Widget? suffix;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, in place of [helperText]. An empty text shows the
  /// error but keeps the help text.
  final String? errorText;

  /// A widget in place of [errorText], which comes first when both are given.
  final Widget? error;

  /// The most characters. A counter then shows how many there are.
  final int? maxLength;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// Whether a hidden text has a button to show it.
  final bool revealable;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capital.
  final TextCapitalization textCapitalization;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Rules that change the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. When null, the field loses the focus.
  final VoidCallback? onEditingComplete;

  /// Called when the field is pressed.
  final GestureTapCallback? onTap;

  /// The name for a screen reader; when null, [labelText] or else [hintText].
  final String? semanticLabel;

  /// Wraps only the input, to give a screen reader your own name for it. Set
  /// [semanticLabel] to an empty text then.
  final Widget Function(Widget editable)? decorate;

  /// The style of the text.
  final TextStyle? textStyle;

  /// Checks the text in a [Form], and returns the error text, or null when the
  /// text is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself; when null, only with the [Form].
  final AutovalidateMode? autovalidateMode;

  final bool _singleLine;
  final int? _minLines;
  final int? _maxLines;

  @override
  State<ExpressiveTextField> createState() => _ExpressiveTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveLabelPosition>(
          'labelPosition',
          labelPosition,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysMinimizeLabel',
          value: alwaysMinimizeLabel,
          ifTrue: 'alwaysMinimizeLabel',
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('prefix', prefix, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('suffix', suffix, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>?>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<String>?>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        DiagnosticsProperty<bool>('revealable', revealable, defaultValue: true),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType?>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction?>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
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
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(ObjectFlagProperty<GestureTapCallback?>.has('onTap', onTap))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<Widget Function(Widget)?>.has('decorate', decorate),
      );
  }
}

/// A text field with several lines, which grows with its text.
class ExpressiveTextArea extends StatelessWidget {
  /// A text field with several lines.
  const ExpressiveTextArea({
    this.controller,
    this.focusNode,
    this.kind = ExpressiveTextFieldKind.filled,
    this.style,
    this.rounded = false,
    this.tonal = false,
    this.labelText,
    this.label,
    this.labelPosition,
    this.alwaysMinimizeLabel = false,
    this.hintText,
    this.hint,
    this.suggestion,
    this.leading,
    this.trailing,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.maxLength,
    this.minLines = 3,
    this.maxLines,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.semanticLabel,
    this.decorate,
    this.textStyle,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    super.key,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Its style, over [ExpressiveThemeData.textFieldTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Whether it is rounder.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The label.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// As [ExpressiveTextField.labelPosition].
  final ExpressiveLabelPosition? labelPosition;

  /// Whether the label is always small, also while the field is empty.
  final bool alwaysMinimizeLabel;

  /// Shown while the field is empty and its label is small.
  final String? hintText;

  /// How the text could go on, as [ExpressiveTextField.suggestion].
  final String? suggestion;

  /// A widget in place of [hintText]. Give only one of them.
  final Widget? hint;

  /// An icon at the start.
  final Widget? leading;

  /// An icon or a small button at the end.
  final Widget? trailing;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it, as [ExpressiveTextField.errorText].
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The most characters. A counter then shows how many there are.
  final int? maxLength;

  /// How many lines it shows at least.
  final int? minLines;

  /// How many lines it grows to before it scrolls; null for no limit.
  final int? maxLines;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The button on an on-screen keyboard; a new line when null.
  final TextInputAction? textInputAction;

  /// Which letters the on-screen keyboard makes capital.
  final TextCapitalization textCapitalization;

  /// Rules that change the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the button on the keyboard is pressed, if
  /// [textInputAction] isn't a new line.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. When null, the field loses the focus.
  final VoidCallback? onEditingComplete;

  /// Called when the field is pressed.
  final GestureTapCallback? onTap;

  /// The name for a screen reader; when null, [labelText] or else [hintText].
  final String? semanticLabel;

  /// Wraps only the input, as [ExpressiveTextField.decorate].
  final Widget Function(Widget editable)? decorate;

  /// The style of the text.
  final TextStyle? textStyle;

  /// Checks the text in a [Form], and returns the error text, or null when the
  /// text is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself; when null, only with the [Form].
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) => ExpressiveTextField._multiline(
    minLines: minLines,
    maxLines: maxLines,
    controller: controller,
    focusNode: focusNode,
    kind: kind,
    style: style,
    rounded: rounded,
    tonal: tonal,
    labelText: labelText,
    label: label,
    labelPosition: labelPosition,
    alwaysMinimizeLabel: alwaysMinimizeLabel,
    hintText: hintText,
    hint: hint,
    suggestion: suggestion,
    leading: leading,
    trailing: trailing,
    helperText: helperText,
    helper: helper,
    errorText: errorText,
    error: error,
    maxLength: maxLength,
    enabled: enabled,
    readOnly: readOnly,
    autofocus: autofocus,
    textInputAction: textInputAction,
    textCapitalization: textCapitalization,
    inputFormatters: inputFormatters,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    onEditingComplete: onEditingComplete,
    onTap: onTap,
    semanticLabel: semanticLabel,
    decorate: decorate,
    textStyle: textStyle,
    validator: validator,
    onSaved: onSaved,
    autovalidateMode: autovalidateMode,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveLabelPosition>(
          'labelPosition',
          labelPosition,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'alwaysMinimizeLabel',
          value: alwaysMinimizeLabel,
          ifTrue: 'alwaysMinimizeLabel',
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>?>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<String>?>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: 3))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputAction?>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.sentences,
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
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(ObjectFlagProperty<GestureTapCallback?>.has('onTap', onTap))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<Widget Function(Widget)?>.has('decorate', decorate),
      );
  }
}

/// An error text under a control that has none of its own, such as a group of
/// choices.
class ExpressiveFieldError extends StatelessWidget {
  /// The error text [message].
  const ExpressiveFieldError(
    this.message, {
    this.inset = true,
    this.style,
    super.key,
  });

  /// Its style. The theme has none for it.
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  /// What is wrong, and how to mend it.
  final Widget message;

  /// Whether it has the same space at its sides as the help text of a field.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    final text = expressiveTextChild(
      message,
      style: own.text(
        t.type.of(ExpressiveFilledTextFieldTokens.supportingFont),
        color: t.colors.role(
          ExpressiveFilledTextFieldTokens.errorSupportingColor,
        ),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: inset
          ? Padding(
              padding:
                  own.padding ??
                  const EdgeInsetsDirectional.only(
                    start: ExpressiveTextFieldBehavior.padding,
                    top: ExpressiveTextFieldBehavior.supportingTopPadding,
                    end: ExpressiveTextFieldBehavior.padding,
                  ),
              child: text,
            )
          : text,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<bool>('inset', inset, defaultValue: true))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A field for a one-time code or a PIN, with a box for each character.
///
/// Pasting works too, and so does a code from a text message.
class ExpressiveInputOtp extends StatefulWidget {
  /// A field for [length] characters.
  const ExpressiveInputOtp({
    this.length = 6,
    this.controller,
    this.focusNode,
    this.kind = ExpressiveTextFieldKind.outlined,
    this.style,
    this.rounded = false,
    this.numeric = true,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.isError = false,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.onEditingComplete,
    this.textInputAction = TextInputAction.done,
    this.inputFormatters = const <TextInputFormatter>[],
    this.autofillHints = const <String>[AutofillHints.oneTimeCode],
    this.semanticLabel,
    super.key,
  }) : assert(length > 0, 'a code has at least one character');

  /// How many characters the code has.
  final int length;

  /// The controller of the code; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether the boxes have a border or are filled.
  final ExpressiveTextFieldKind kind;

  /// Its style, over [ExpressiveThemeData.inputOtpTheme].
  ///
  /// Doesn't use `iconSize`, `iconColor`, `elevation` and `shadows`. Also uses
  /// `tapTargetSize`. A `side` keeps its width but not its colour while there
  /// is an error.
  final ExpressiveComponentThemeData? style;

  /// Whether the boxes are rounder.
  final bool rounded;

  /// Whether the code has only digits.
  final bool numeric;

  /// Whether the characters are hidden, as for a PIN.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the code is wrong, without a text that says so.
  final bool isError;

  /// The error text under it.
  final String? errorText;

  /// Called with the new code.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called before [onSubmitted]. When null, the field loses the focus.
  final VoidCallback? onEditingComplete;

  /// The button for done on an on-screen keyboard.
  final TextInputAction textInputAction;

  /// Your own rules for what is typed, such as only capitals. They run before
  /// those of the field.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill can offer.
  final Iterable<String> autofillHints;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<ExpressiveInputOtp> createState() => _ExpressiveCodeInputState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.outlined,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(DiagnosticsProperty<bool>('numeric', numeric, defaultValue: true))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscure'))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: TextInputAction.done,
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
          defaultValue: const <String>[AutofillHints.oneTimeCode],
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// --- Colours -----------------------------------------------------------------

/// A colour for each state of a field.
@immutable
class _StateColor {
  const _StateColor(
    this.focused,
    this.unfocused,
    this.disabled,
    this.error, {
    this.given,
  });

  const _StateColor.all(Color color, {required this.disabled})
    : given = null,
      focused = color,
      unfocused = color,
      error = color;

  final Color focused;
  final Color unfocused;
  final Color disabled;
  final Color error;

  final WidgetStateProperty<Color?>? given;

  /// These with the colour from a style.
  _StateColor themed(WidgetStateProperty<Color?>? given) => given == null
      ? this
      : _StateColor(focused, unfocused, disabled, error, given: given);

  /// The colour for a state: disabled counts most, then an error, then the
  /// focus.
  Color resolve({
    required bool enabled,
    required bool isError,
    required bool focused,
    Set<WidgetState> extraStates = const {},
  }) {
    final override = given?.resolve({
      ...extraStates,
      if (!enabled) WidgetState.disabled,
      if (isError) WidgetState.error,
      if (focused) WidgetState.focused,
    });
    if (override != null) return override;
    if (!enabled) return disabled;
    if (isError) return error;
    return focused ? this.focused : unfocused;
  }
}

/// The colours of a field.
@immutable
class _FieldColors {
  const _FieldColors({
    required this.text,
    required this.container,
    required this.indicator,
    required this.leading,
    required this.trailing,
    required this.label,
    required this.placeholder,
    required this.supporting,
    required this.prefix,
    required this.suffix,
    required this.cursor,
    required this.errorCursor,
  });

  /// The colours of a field in this theme.
  factory _FieldColors.of(
    ExpressiveThemeData theme,
    ExpressiveTextFieldKind style, {
    required bool tonal,
  }) {
    final colors = tonal
        ? _tonal(theme, style)
        : switch (style) {
            ExpressiveTextFieldKind.filled => _filled(theme),
            ExpressiveTextFieldKind.outlined => _outlined(theme),
          };
    final slots = theme.textFieldTheme;
    if (slots.isEmpty) return colors;
    final indicator = tonal && style == ExpressiveTextFieldKind.filled
        ? colors.indicator
        : colors.indicator.themed(slots.outline);
    return _FieldColors(
      text: colors.text.themed(slots.foregroundColor),
      container: colors.container.themed(slots.backgroundColor),
      indicator: indicator,
      leading: colors.leading.themed(slots.foregroundColor),
      trailing: colors.trailing.themed(slots.foregroundColor),
      label: colors.label.themed(slots.foregroundColor),
      placeholder: colors.placeholder.themed(slots.foregroundColor),
      supporting: colors.supporting,
      prefix: colors.prefix.themed(slots.foregroundColor),
      suffix: colors.suffix.themed(slots.foregroundColor),
      cursor: colors.cursor,
      errorCursor: colors.errorCursor,
    );
  }

  /// The tonal colours.
  static _FieldColors _tonal(
    ExpressiveThemeData theme,
    ExpressiveTextFieldKind style,
  ) {
    final c = theme.colors;
    const disabled = ExpressiveFilledTextFieldTokens.disabledInputOpacity;
    final outlined = style == ExpressiveTextFieldKind.outlined;
    final container = c.role(
      outlined
          ? ExpressiveTextFieldBehavior.tonalOutlinedContainerColor
          : ExpressiveTextFieldBehavior.tonalContainerColor,
    );
    final variant = c.onSurfaceVariant;
    final variantDisabled = variant.withValues(alpha: disabled);
    final onBackground = c.role(
      ExpressiveTextFieldBehavior.tonalFocusedTextColor,
    );
    final outline = c.role(ExpressiveTextFieldBehavior.tonalOutlineColor);
    final clear = c.surface.withAlpha(0);
    return _FieldColors(
      text: _StateColor(
        onBackground,
        c.onSurface,
        c.onSurface.withValues(alpha: disabled),
        onBackground,
      ),
      container: _StateColor(
        container,
        container,
        container.withValues(alpha: container.a * disabled),
        c.role(ExpressiveTextFieldBehavior.tonalErrorContainerColor),
      ),
      indicator: outlined
          ? _StateColor(outline, outline, outline, c.error)
          : _StateColor.all(clear, disabled: clear),
      leading: _StateColor.all(variant, disabled: variantDisabled),
      trailing: _StateColor(variant, variant, variantDisabled, c.error),
      label: _StateColor(
        variant,
        variant,
        variant.withValues(
          alpha: ExpressiveFilledTextFieldTokens.disabledLabelOpacity,
        ),
        c.error,
      ),
      placeholder: _StateColor.all(variant, disabled: variantDisabled),
      supporting: _StateColor(
        onBackground,
        onBackground,
        onBackground.withValues(
          alpha: ExpressiveFilledTextFieldTokens.disabledSupportingOpacity,
        ),
        c.error,
      ),
      prefix: _StateColor(onBackground, variant, variantDisabled, variant),
      suffix: _StateColor(onBackground, variant, variantDisabled, variant),
      cursor: c.primary,
      errorCursor: c.error,
    );
  }

  /// The colours of a filled field.
  static _FieldColors _filled(ExpressiveThemeData theme) {
    final c = theme.colors;
    Color role(ExpressiveColorRole r, [double opacity = 1]) =>
        opacity == 1 ? c.role(r) : c.role(r).withValues(alpha: opacity);
    // Compose paints the container token in every state, disabled too.
    final container = role(ExpressiveFilledTextFieldTokens.containerColor);
    return _FieldColors(
      text: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusInputColor),
        role(ExpressiveFilledTextFieldTokens.inputColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledInputColor,
          ExpressiveFilledTextFieldTokens.disabledInputOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorInputColor),
      ),
      container: _StateColor.all(container, disabled: container),
      indicator: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusActiveIndicatorColor),
        role(ExpressiveFilledTextFieldTokens.activeIndicatorColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledActiveIndicatorColor,
          ExpressiveFilledTextFieldTokens.disabledActiveIndicatorOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorActiveIndicatorColor),
      ),
      leading: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusLeadingIconColor),
        role(ExpressiveFilledTextFieldTokens.leadingIconColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledLeadingIconColor,
          ExpressiveFilledTextFieldTokens.disabledLeadingIconOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorLeadingIconColor),
      ),
      trailing: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusTrailingIconColor),
        role(ExpressiveFilledTextFieldTokens.trailingIconColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledTrailingIconColor,
          ExpressiveFilledTextFieldTokens.disabledTrailingIconOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorTrailingIconColor),
      ),
      label: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusLabelColor),
        role(ExpressiveFilledTextFieldTokens.labelColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledLabelColor,
          ExpressiveFilledTextFieldTokens.disabledLabelOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorLabelColor),
      ),
      placeholder: _StateColor.all(
        role(ExpressiveFilledTextFieldTokens.inputPlaceholderColor),
        disabled: role(
          ExpressiveFilledTextFieldTokens.disabledInputColor,
          ExpressiveFilledTextFieldTokens.disabledInputOpacity,
        ),
      ),
      supporting: _StateColor(
        role(ExpressiveFilledTextFieldTokens.focusSupportingColor),
        role(ExpressiveFilledTextFieldTokens.supportingColor),
        role(
          ExpressiveFilledTextFieldTokens.disabledSupportingColor,
          ExpressiveFilledTextFieldTokens.disabledSupportingOpacity,
        ),
        role(ExpressiveFilledTextFieldTokens.errorSupportingColor),
      ),
      prefix: _StateColor.all(
        role(ExpressiveFilledTextFieldTokens.inputPrefixColor),
        disabled: role(
          ExpressiveFilledTextFieldTokens.inputPrefixColor,
          ExpressiveFilledTextFieldTokens.disabledInputOpacity,
        ),
      ),
      suffix: _StateColor.all(
        role(ExpressiveFilledTextFieldTokens.inputSuffixColor),
        disabled: role(
          ExpressiveFilledTextFieldTokens.inputSuffixColor,
          ExpressiveFilledTextFieldTokens.disabledInputOpacity,
        ),
      ),
      cursor: role(ExpressiveFilledTextFieldTokens.caretColor),
      errorCursor: role(ExpressiveFilledTextFieldTokens.errorFocusCaretColor),
    );
  }

  /// The colours of an outlined field.
  static _FieldColors _outlined(ExpressiveThemeData theme) {
    final c = theme.colors;
    Color role(ExpressiveColorRole r, [double opacity = 1]) =>
        opacity == 1 ? c.role(r) : c.role(r).withValues(alpha: opacity);
    // The outlined tokens name no container: Compose's is transparent.
    final clear = c.surface.withAlpha(0);
    return _FieldColors(
      text: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusInputColor),
        role(ExpressiveOutlinedTextFieldTokens.inputColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledInputColor,
          ExpressiveOutlinedTextFieldTokens.disabledInputOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorInputColor),
      ),
      container: _StateColor.all(clear, disabled: clear),
      indicator: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusOutlineColor),
        role(ExpressiveOutlinedTextFieldTokens.outlineColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledOutlineColor,
          ExpressiveOutlinedTextFieldTokens.disabledOutlineOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorOutlineColor),
      ),
      leading: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusLeadingIconColor),
        role(ExpressiveOutlinedTextFieldTokens.leadingIconColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledLeadingIconColor,
          ExpressiveOutlinedTextFieldTokens.disabledLeadingIconOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorLeadingIconColor),
      ),
      trailing: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusTrailingIconColor),
        role(ExpressiveOutlinedTextFieldTokens.trailingIconColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledTrailingIconColor,
          ExpressiveOutlinedTextFieldTokens.disabledTrailingIconOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorTrailingIconColor),
      ),
      label: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusLabelColor),
        role(ExpressiveOutlinedTextFieldTokens.labelColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledLabelColor,
          ExpressiveOutlinedTextFieldTokens.disabledLabelOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorLabelColor),
      ),
      placeholder: _StateColor.all(
        role(ExpressiveOutlinedTextFieldTokens.inputPlaceholderColor),
        disabled: role(
          ExpressiveOutlinedTextFieldTokens.disabledInputColor,
          ExpressiveOutlinedTextFieldTokens.disabledInputOpacity,
        ),
      ),
      supporting: _StateColor(
        role(ExpressiveOutlinedTextFieldTokens.focusSupportingColor),
        role(ExpressiveOutlinedTextFieldTokens.supportingColor),
        role(
          ExpressiveOutlinedTextFieldTokens.disabledSupportingColor,
          ExpressiveOutlinedTextFieldTokens.disabledSupportingOpacity,
        ),
        role(ExpressiveOutlinedTextFieldTokens.errorSupportingColor),
      ),
      prefix: _StateColor.all(
        role(ExpressiveOutlinedTextFieldTokens.inputPrefixColor),
        disabled: role(
          ExpressiveOutlinedTextFieldTokens.inputPrefixColor,
          ExpressiveOutlinedTextFieldTokens.disabledInputOpacity,
        ),
      ),
      suffix: _StateColor.all(
        role(ExpressiveOutlinedTextFieldTokens.inputSuffixColor),
        disabled: role(
          ExpressiveOutlinedTextFieldTokens.inputSuffixColor,
          ExpressiveOutlinedTextFieldTokens.disabledInputOpacity,
        ),
      ),
      cursor: role(ExpressiveOutlinedTextFieldTokens.caretColor),
      errorCursor: role(ExpressiveOutlinedTextFieldTokens.errorFocusCaretColor),
    );
  }

  final _StateColor text;
  final _StateColor container;
  final _StateColor indicator;
  final _StateColor leading;
  final _StateColor trailing;
  final _StateColor label;
  final _StateColor placeholder;
  final _StateColor supporting;
  final _StateColor prefix;
  final _StateColor suffix;
  final Color cursor;
  final Color errorCursor;
}

/// The shape of the field.
OutlinedBorder _shapeOf(
  ExpressiveThemeData theme,
  ExpressiveTextFieldKind style, {
  required bool rounded,
}) => theme.shapes.of(
  rounded
      ? ExpressiveTextFieldBehavior.roundedShape
      : switch (style) {
          ExpressiveTextFieldKind.filled =>
            ExpressiveFilledTextFieldTokens.containerShape,
          ExpressiveTextFieldKind.outlined =>
            ExpressiveOutlinedTextFieldTokens.containerShape,
        },
);

/// The width of the line or of the border.
double _indicatorWidthOf(
  ExpressiveThemeData theme,
  ExpressiveTextFieldKind style, {
  required bool on,
}) => theme.lineWidth(switch (style) {
  ExpressiveTextFieldKind.filled =>
    on
        ? ExpressiveFilledTextFieldTokens.focusActiveIndicatorHeight
        : ExpressiveFilledTextFieldTokens.activeIndicatorHeight,
  ExpressiveTextFieldKind.outlined =>
    on
        ? ExpressiveOutlinedTextFieldTokens.focusOutlineWidth
        : ExpressiveOutlinedTextFieldTokens.outlineWidth,
});

/// Half the height of the small label.
double _minimizedLabelHalfHeight(BuildContext context) {
  final small = context.expressiveTheme.type.of(
    ExpressiveFilledTextFieldTokens.supportingFont,
  );
  final lineHeight = small.fontSize! * small.height!;
  return MediaQuery.textScalerOf(context).scale(lineHeight) / 2;
}

// --- The text field ----------------------------------------------------------

/// Whether the field has the focus, and whether it is empty.
enum _Phase { focused, unfocusedEmpty, unfocusedNotEmpty }

class _ExpressiveTextFieldState extends State<ExpressiveTextField>
    with TickerProviderStateMixin {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  bool _revealed = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  bool _hovered = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  late _Phase _phase = _phaseNow;

  /// Whether the menu of a select is open.
  bool _expanded = false;

  /// Whether to show the focus: also while its menu is open.
  bool get _owning => _focusNode.hasFocus || _expanded;

  bool get _showExpandedLabel =>
      (widget.labelText != null || widget.label != null) &&
      !widget.alwaysMinimizeLabel;

  _Phase get _phaseNow {
    if (_owning) return _Phase.focused;
    return _controller.text.isEmpty
        ? _Phase.unfocusedEmpty
        : _Phase.unfocusedNotEmpty;
  }

  double _labelTarget(_Phase phase) => switch (phase) {
    _Phase.focused || _Phase.unfocusedNotEmpty => 1,
    _Phase.unfocusedEmpty => _showExpandedLabel ? 0 : 1,
  };

  double _placeholderTarget(_Phase phase) => switch (phase) {
    _Phase.focused => 1,
    _Phase.unfocusedEmpty => _showExpandedLabel ? 0 : 1,
    _Phase.unfocusedNotEmpty => 0,
  };

  double _affixTarget(_Phase phase) => switch (phase) {
    _Phase.focused || _Phase.unfocusedNotEmpty => 1,
    _Phase.unfocusedEmpty => _showExpandedLabel ? 0 : 1,
  };

  late final AnimationController _label = AnimationController.unbounded(
    vsync: this,
    value: _labelTarget(_phase),
  );
  late final AnimationController _placeholder = AnimationController.unbounded(
    vsync: this,
    value: _placeholderTarget(_phase),
  );
  late final AnimationController _affix = AnimationController.unbounded(
    vsync: this,
    value: _affixTarget(_phase),
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    _focusNode.addListener(_update);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final expanded = ExpressiveFieldNodeHost.expandedOf(context) ?? false;
    if (expanded != _expanded) {
      _expanded = expanded;
      _settle();
    }
  }

  @override
  void didUpdateWidget(ExpressiveTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_update);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_update);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_update);
      if (widget.focusNode != null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_update);
    }
    if (oldWidget.labelText != widget.labelText ||
        (oldWidget.label == null) != (widget.label == null) ||
        oldWidget.alwaysMinimizeLabel != widget.alwaysMinimizeLabel) {
      _phase = _phaseNow;
      _label.value = _labelTarget(_phase);
      _placeholder.value = _placeholderTarget(_phase);
      _affix.value = _affixTarget(_phase);
    } else {
      _settle();
    }
  }

  void _update() {
    if (!mounted) return;
    // A Form's field follows the text.
    final form = _form;
    if (form != null && form.mounted && form.value != _controller.text) {
      form.didChange(_controller.text);
    }
    setState(_settle);
  }

  /// The field in a [Form], when it is in one.
  FormFieldState<String>? _form;
  String? _formInitial;

  /// Moves the label to its new place.
  void _settle() {
    final next = _phaseNow;
    if (next == _phase) return;
    final from = _phase;
    _phase = next;
    final motion = ExpressiveMotion.of(context);
    _label.springTo(
      _labelTarget(next),
      motion.spring(ExpressiveTextFieldBehavior.labelMotion),
    );
    final slow =
        (from == _Phase.unfocusedEmpty && next == _Phase.focused) ||
        (from == _Phase.unfocusedNotEmpty && next == _Phase.unfocusedEmpty);
    _placeholder.springTo(
      _placeholderTarget(next),
      motion.spring(
        slow
            ? ExpressiveTextFieldBehavior.slowFadeMotion
            : ExpressiveTextFieldBehavior.fadeMotion,
      ),
    );
    _affix.springTo(
      _affixTarget(next),
      motion.spring(ExpressiveTextFieldBehavior.fadeMotion),
    );
  }

  @override
  void dispose() {
    (widget.controller ?? _ownController)?.removeListener(_update);
    (widget.focusNode ?? _ownFocusNode)?.removeListener(_update);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    _label.dispose();
    _placeholder.dispose();
    _affix.dispose();
    super.dispose();
  }

  /// Gives the field the focus on a press outside its text.
  // A tap on the decoration (padding, label, a decorative icon) acts like a
  // tap on the text: it focuses the field if needed and always reports
  // [ExpressiveTextField.onTap], so a read-only anchor (an exposed dropdown)
  // reopens its menu while it keeps focus.
  void _focusFromDecoration() {
    if (!widget.enabled) return;
    if (!_focusNode.hasFocus) _focusNode.requestFocus();
    widget.onTap?.call();
  }

  /// Whether [text] needs more than one line.
  static bool _wraps(
    String text,
    double width, {
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    if (text.isEmpty || !width.isFinite) return false;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout(maxWidth: math.max(0.0, width - _caretRoom));
    final wraps = painter.didExceedMaxLines;
    painter.dispose();
    return wraps;
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final onSaved = widget.onSaved;
    if (validator == null &&
        onSaved == null &&
        widget.autovalidateMode == null) {
      _form = null;
      return _field(context, null);
    }
    // A Form's reset puts back the text the Form first saw.
    final initial = _formInitial ??= _controller.text;
    return FormField<String>(
      initialValue: initial,
      validator: validator == null ? null : (_) => validator(_controller.text),
      onSaved: onSaved == null ? null : (_) => onSaved(_controller.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      onReset: () => _controller.text = initial,
      builder: (field) {
        _form = field;
        return _field(context, field.errorText);
      },
    );
  }

  /// The field, with the error text of the form when it has none of its own.
  Widget _field(BuildContext context, String? formError) {
    final theme = context.expressiveTheme;
    final type = theme.type;
    final enabled = widget.enabled;
    // The error shown: the app's words, else its widget, else the
    // validator's words.
    final errorWidget = widget.errorText == null ? widget.error : null;
    final errorWords =
        widget.errorText ??
        (errorWidget == null ? formError : expressiveChildText(errorWidget));
    final helperWidget = widget.helperText == null ? widget.helper : null;
    final helperWords = widget.helperText ?? expressiveChildText(helperWidget);
    // Its own error, or the error of a field round it.
    final isError =
        errorWords != null ||
        errorWidget != null ||
        RawInputDecorator.isErrorOf(context);
    final focused = _owning;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (isError) WidgetState.error,
      if (focused) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
    };
    final styled = theme.textFieldTheme.layeredUnder(widget.style);
    final colors = _FieldColors.of(
      theme.copyWith(textFieldTheme: styled),
      widget.kind,
      tonal: widget.tonal,
    );
    final customShape = styled.outlineIn(theme, states);
    final shape =
        customShape ??
        expressiveCornersOver(
          theme,
          styled.corners?.resolve(states),
          _shapeOf(theme, widget.kind, rounded: widget.rounded),
        );
    final side = expressiveStyleSide(
      styled.side,
      states,
      opacity: _edgeFade(widget.kind),
    );
    // A plain side (the same out of error) keeps the error colour in error,
    // at its own width; one that names its error colour keeps that.
    final sideColor =
        side != null &&
            isError &&
            styled.side!.resolve(
                  <WidgetState>{...states}..remove(WidgetState.error),
                ) ==
                side
        ? null
        : side?.color;
    final width =
        side?.width ??
        _indicatorWidthOf(
          context.expressiveTheme,
          widget.kind,
          on: focused && enabled,
        );
    final inset = customShape != null || side != null
        ? shape
              .copyWith(side: BorderSide(width: width))
              .dimensions
              .resolve(Directionality.of(context))
        : EdgeInsets.zero;
    Color resolve(_StateColor c) => c.resolve(
      enabled: enabled,
      isError: isError,
      focused: focused,
      extraStates: states,
    );
    final outlined = widget.kind == ExpressiveTextFieldKind.outlined;
    // A pointer over an enabled, unfocused field: M3's hover tokens (Compose's
    // TextFieldColors has none), as ExpressiveFieldFrame's outline. The
    // indicator or outline turns `onSurface` (`onErrorContainer` in error)
    // and a filled field's container takes the hover state layer. A tonal
    // field, or a theme property for the outline, fill or overlay, keeps its own.
    final hoverFace = _hovered && enabled && !focused && !widget.tonal;
    final hoverIndicator =
        hoverFace && sideColor == null && colors.indicator.given == null
        ? theme.colors.role(
            outlined
                ? (isError
                      ? ExpressiveOutlinedTextFieldTokens.errorHoverOutlineColor
                      : ExpressiveOutlinedTextFieldTokens.hoverOutlineColor)
                : (isError
                      ? ExpressiveFilledTextFieldTokens
                            .errorHoverActiveIndicatorColor
                      : ExpressiveFilledTextFieldTokens
                            .hoverActiveIndicatorColor),
          )
        : null;
    final hoverLayer =
        hoverFace &&
            !outlined &&
            colors.container.given == null &&
            styled.overlayColor?.resolve(states) == null
        ? theme.stateLayers.layerOf(theme.colors.onSurface, const <WidgetState>{
            WidgetState.hovered,
          })
        : null;
    // A button that stands on the line of the text, such as that of a phone
    // number's country.
    final beside = ExpressiveFieldSide.maybeOf(context);
    final direction = beside?.textDirection ?? Directionality.of(context);
    final startButton = beside?.isStart ?? true ? beside?.button : null;
    final endButton = beside?.isStart ?? true ? null : beside?.button;
    final hasLabel = widget.labelText != null || widget.label != null;
    // Compose's defaults: Inside for TextField, Cutout for OutlinedTextField;
    // tonal colours are meant for Inside (`tonalColors()`'s doc).
    final position =
        widget.labelPosition ??
        (outlined && !widget.tonal && customShape == null
            ? ExpressiveLabelPosition.cutout
            : ExpressiveLabelPosition.inside);
    final cutout = hasLabel && position == ExpressiveLabelPosition.cutout;
    final labelInside = hasLabel && !cutout;
    final showToggle =
        widget.obscureText && widget.revealable && widget.trailing == null;
    final hasTrailing = widget.trailing != null || showToggle;

    // Compose's contentPaddingWithLabel / contentPaddingWithoutLabel.
    const pad = ExpressiveTextFieldBehavior.padding;
    final vertical = labelInside
        ? ExpressiveTextFieldBehavior.labelVerticalPadding
        : pad;
    // Density moves the field's height, not where its words start (as
    // Flutter's InputDecorator): they stay on the keyline a section
    // header's and a list row's words share.
    final contentPadding =
        (styled.padding?.resolve(states)?.resolve(Directionality.of(context)) ??
            theme.density
                .padding(
                  EdgeInsets.symmetric(horizontal: pad, vertical: vertical),
                )
                .copyWith(left: pad, right: pad)) +
        inset;
    // `textFieldHorizontalIconPadding`: the 24dp icon inside its touch
    // target (none where touch targets are shrunk).
    final iconPadding = ExpressiveMinimumInteractiveSize.enforcedAt(context)
        ? (ExpressiveHostBehavior.minimumInteractiveComponentSize -
                  ExpressiveFilledTextFieldTokens.leadingIconSize) /
              2
        : 0.0;
    final startPadding = widget.leading != null
        ? math.max(contentPadding.left - iconPadding, 0.0)
        : contentPadding.left;
    final endPadding = hasTrailing
        ? math.max(contentPadding.right - iconPadding, 0.0)
        : contentPadding.right;
    final halfLabel = _minimizedLabelHalfHeight(context);

    final bodyLarge = type
        .of(ExpressiveFilledTextFieldTokens.inputFont)
        .merge(styled.textStyle?.resolve(states));
    final bodySmall = type.of(ExpressiveFilledTextFieldTokens.supportingFont);
    final labelLarge = type.of(ExpressiveFilledTextFieldTokens.labelFont);
    final text = _controller.text;

    Widget iconSlot(Widget icon, Color color) => IconTheme.merge(
      data: IconThemeData(
        color: color,
        size:
            styled.iconSize?.resolve(states) ??
            ExpressiveFilledTextFieldTokens.leadingIconSize,
      ),
      // Compose's 48dp icon box, where the icon stands 12dp in: a visual
      // measure (the icon is not a target; a button in it keeps its own).
      child: ExpressiveMinimumInteractiveSize(
        size: ExpressiveHostBehavior.minimumInteractiveComponentSize,
        child: icon,
      ),
    );

    // Compose's text-line boxes: at least 24dp tall, content centred, the
    // start and end padding unless an affix takes it.
    Widget line(
      Widget child, {
      double start = 0,
      double end = 0,
      double minHeight = ExpressiveTextFieldBehavior.minTextLineHeight,
    }) => Padding(
      padding: EdgeInsetsDirectional.only(start: start, end: end),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          // A one-line field's lines (the entry, its hint, affixes and
          // label) by their capitals on the line's middle; the caret, the
          // hint and taps move with the entry.
          child: widget._singleLine ? expressiveCapLabel(child) : child,
        ),
      ),
    );
    final textStart = widget.prefix == null && startButton == null
        ? startPadding
        : 0.0;
    final inputStyle = bodyLarge.merge(widget.textStyle);
    final textEnd = widget.suffix == null && endButton == null
        ? endPadding
        : 0.0;

    // Read-only choices keep their full value visible: one line while it
    // fits the entry's width, its capitals on the line's middle as a typed
    // value's and the hint's are, and wrapped onto more lines only when it
    // does not. The editable retains focus, selection and the field's
    // semantics either way.
    final valueScaler = MediaQuery.textScalerOf(context);
    final valueDirection = direction;
    final textColour = resolve(colors.text);
    // The pointer's cursor over the whole field, its container and label
    // too, as Material's TextField shows it: the text cursor where it takes
    // typing, the click cursor over a read-only field that opens something
    // (a select's, a date's); a disabled field defers to what it stands on.
    final MouseCursor cursor = !enabled
        ? MouseCursor.defer
        : widget.readOnly && widget.onTap != null
        ? SystemMouseCursors.click
        : SystemMouseCursors.text;
    Widget entry({
      required bool wraps,
      RawTextFieldBuilder? builder,
    }) => RawTextField(
      controller: _controller,
      focusNode: _focusNode,
      textDirection: beside?.textDirection,
      contextMenuBuilder: ExpressiveTextContextMenu.editable,
      style: inputStyle.copyWith(color: widget.textStyle?.color ?? textColour),
      cursorColor: isError ? colors.errorCursor : colors.cursor,
      keyboardType:
          widget.keyboardType ??
          (widget.obscureText ? TextInputType.visiblePassword : null),
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.obscureText && !_revealed,
      autocorrect: !widget.obscureText,
      enableSuggestions: !widget.obscureText,
      minLines: widget._minLines,
      maxLines: wraps ? null : widget._maxLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      enabled: enabled,
      readOnly: widget.readOnly,
      // A read-only field that opens something (a select's, a date's) is
      // a button over its value: its words are not selected on focus or
      // by a drag, as `DropdownMenu`'s field that takes no typing.
      enableInteractiveSelection: !(widget.readOnly && widget.onTap != null),
      mouseCursor: enabled ? cursor : null,
      autofocus: widget.autofocus,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTap: widget.onTap,
      selectionControls: ExpressiveTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: ExpressiveTextMagnifier.configuration,
      keyboardAppearance: ExpressiveTheme.of(context).brightness,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: resolve(colors.placeholder)),
      suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
      builder: builder,
    );
    // A read-only one-line value decides its lines from the width it is laid
    // out in; every other field is a text field round its whole decoration,
    // so a tap or a long press anywhere on it (its container, label,
    // padding, supporting line) reaches the text field and places the caret
    // as a tap on the words does, as on Material's text field.
    final valueLines =
        widget.readOnly && widget._singleLine && !widget.obscureText;
    final decorate = widget.decorate;
    Widget decorated(Widget editable) =>
        decorate == null ? editable : decorate(editable);
    Widget frame(Widget? editable, {bool suggested = false}) {
      // Everything but the label and the supporting line.
      Widget along(Widget child) => beside?.textDirection == null
          ? child
          : Directionality(textDirection: direction, child: child);
      // The button, in the colour of a prefix. A field in what it opens has no
      // button from here.
      Widget? button(Widget? child) => child == null
          ? null
          : ExpressiveFieldSide(
              button: null,
              child: along(
                DefaultTextStyle.merge(
                  style: bodyLarge.copyWith(color: resolve(colors.prefix)),
                  child: child,
                ),
              ),
            );
      final input = _InputNode(
        expanded: ExpressiveFieldNodeHost.expandedOf(context),
        invalid: isError,
        child: line(
          decorated(
            valueLines
                // Its lines are decided as it is laid out, from the width it is
                // given, so the same width always draws the same lines: a parent
                // that tries two widths in one frame (a select's widest option)
                // leaves it settled, with no frame after.
                ? _ValueLines(
                    builder: (context, constraints) => entry(
                      wraps: _wraps(
                        text,
                        constraints.maxWidth,
                        style: inputStyle,
                        scaler: valueScaler,
                        direction: valueDirection,
                      ),
                    ),
                  )
                : editable!,
          ),
          start: textStart,
          end: textEnd,
        ),
      );

      Widget? placeholder;
      final hint = widget.hint;
      // Suggested words stand where the hint would.
      if ((hint != null || widget.hintText != null) &&
          text.isEmpty &&
          !suggested) {
        final hintStyle = bodyLarge.copyWith(
          color: resolve(colors.placeholder),
        );
        final maxLines = widget._singleLine ? 1 : null;
        final overflow = widget._singleLine ? TextOverflow.ellipsis : null;
        placeholder = _Faded(
          opacity: _placeholder,
          child: line(
            hint != null
                ? DefaultTextStyle.merge(
                    style: hintStyle,
                    maxLines: maxLines,
                    overflow: overflow,
                    child: hint,
                  )
                : Text(
                    widget.hintText!,
                    maxLines: maxLines,
                    overflow: overflow,
                    style: hintStyle,
                  ),
            start: textStart,
            end: textEnd,
          ),
        );
      }

      Widget? affix(
        Widget? value,
        _StateColor color, {
        required bool isPrefix,
      }) {
        if (value == null) return null;
        return _Faded(
          opacity: _affix,
          child: line(
            DefaultTextStyle.merge(
              style: bodyLarge.copyWith(color: resolve(color)),
              child: value,
            ),
            start: isPrefix
                ? startPadding
                : ExpressiveTextFieldBehavior.affixPadding,
            end: isPrefix
                ? ExpressiveTextFieldBehavior.affixPadding
                : endPadding,
          ),
        );
      }

      Widget? label;
      if (hasLabel) {
        label = IgnorePointer(
          child: ExcludeSemantics(
            child: ExpressiveSpringColor(
              value: resolve(colors.label),
              motion: ExpressiveTextFieldBehavior.fadeMotion,
              builder: (context, color, _) => AnimatedBuilder(
                animation: _label,
                builder: (context, _) {
                  final p = _label.value;
                  final style = TextStyle.lerp(
                    labelLarge,
                    bodySmall,
                    p,
                  )!.copyWith(color: color);
                  final given = widget.label;
                  return line(
                    given != null
                        ? DefaultTextStyle.merge(
                            style: style,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: given,
                          )
                        : Text(
                            widget.labelText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: style,
                          ),
                    start: labelInside ? startPadding : 0,
                    end: labelInside ? endPadding : 0,
                    minHeight: lerpDouble(
                      ExpressiveTextFieldBehavior.minTextLineHeight,
                      ExpressiveTextFieldBehavior.minFocusedLabelLineHeight,
                      p,
                    )!,
                  );
                },
              ),
            ),
          ),
        );
      }

      final error = errorWords;
      final supportingLine = error == null || error.isEmpty
          ? helperWords
          : error;
      final shownError = error == null || error.isEmpty ? null : error;
      // A widget given for the line it shows draws itself; the decorator
      // reads its words.
      final drawn =
          errorWidget ?? (error == null || error.isEmpty ? helperWidget : null);
      Widget? supporting;
      if (supportingLine != null || drawn != null || widget.maxLength != null) {
        final style = bodySmall.copyWith(color: resolve(colors.supporting));
        supporting = Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ExpressiveTextFieldBehavior.padding,
            top: ExpressiveTextFieldBehavior.supportingTopPadding,
            end: ExpressiveTextFieldBehavior.padding,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight:
                  ExpressiveTextFieldBehavior.minSupportingTextLineHeight,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: drawn != null
                      ? _drawnLine(drawn, style)
                      : supportingLine == null
                      ? const SizedBox.shrink()
                      // A disabled field's supporting line is the field's
                      // (Compose's decoration box, in its disabled node).
                      // The decorator's words: read on the field's node
                      // as its hint, and the error announced as it shows.
                      : _SupportingWords(style: style),
                ),
                if (widget.maxLength != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveTextFieldBehavior.padding,
                    ),
                    child: Text(
                      '${RawWidgetsLocalizations.of(context).formatDecimal(text.characters.length)}/${RawWidgetsLocalizations.of(context).formatDecimal(widget.maxLength!)}',
                      style: style,
                    ),
                  ),
              ],
            ),
          ),
        );
      }

      var trailing = widget.trailing;
      if (showToggle) {
        trailing = _RevealToggle(
          revealed: _revealed,
          enabled: enabled,
          color: resolve(colors.trailing),
          onChanged: (value) => setState(() => _revealed = value),
        );
      }

      final leading = widget.leading;
      // The container between the style's least, most and own size; the supporting
      // line stays outside the height.
      final bounds = expressiveStyleBounds(
        Size(
          ExpressiveTextFieldBehavior.minWidth,
          theme.density.height(ExpressiveTextFieldBehavior.minHeight),
        ),
        minimum: styled.minimumSize?.resolve(states),
        maximum: styled.maximumSize?.resolve(states),
        fixed: styled.fixedSize?.resolve(states),
      );
      Widget field = ExpressiveSpringColor(
        value: Color.alphaBlend(
          styled.overlayColor?.resolve(states) ??
              hoverLayer ??
              expressiveTransparent,
          resolve(colors.container),
        ),
        motion: ExpressiveTextFieldBehavior.fadeMotion,
        builder: (context, containerColor, _) => ExpressiveSpringColor(
          // A disabled field's indicator snaps (Compose's `snap()`).
          key: ValueKey<bool>(enabled),
          value: sideColor ?? hoverIndicator ?? resolve(colors.indicator),
          motion: ExpressiveTextFieldBehavior.fadeMotion,
          builder: (context, indicatorColor, _) => ExpressiveSpringValue(
            key: ValueKey<bool>(enabled),
            value:
                side?.width ??
                _indicatorWidthOf(
                  context.expressiveTheme,
                  widget.kind,
                  on: focused && enabled,
                ),
            motion: ExpressiveTextFieldBehavior.indicatorWidthMotion,
            builder: (context, width, _) => AnimatedBuilder(
              animation: _label,
              builder: (context, _) => _FieldLayout(
                outlined: outlined,
                cutout: cutout,
                singleLine: widget._singleLine,
                labelProgress: _label.value,
                contentPadding: contentPadding,
                minimumSize: Size(bounds.minWidth, bounds.minHeight),
                maximumSize: Size(bounds.maxWidth, bounds.maxHeight),
                elevation: styled.elevation?.resolve(states) ?? 0,
                shadows: styled.shadows?.resolve(states),
                elevationPainter: theme.elevation,
                iconPadding: iconPadding,
                minimizedLabelHalfHeight: halfLabel,
                shape: shape,
                containerColor: containerColor,
                indicatorColor: indicatorColor,
                indicatorWidth: math.max(width, 0),
                textDirection: direction,
                labelDirection: Directionality.of(context),
                button: startButton != null
                    ? _Slot.prefix
                    : endButton != null
                    ? _Slot.suffix
                    : null,
                leading: leading == null
                    ? null
                    : iconSlot(leading, resolve(colors.leading)),
                trailing: trailing == null
                    ? null
                    : iconSlot(trailing, resolve(colors.trailing)),
                prefix:
                    button(startButton) ??
                    _along(
                      affix(widget.prefix, colors.prefix, isPrefix: true),
                      along,
                    ),
                suffix:
                    button(endButton) ??
                    _along(
                      affix(widget.suffix, colors.suffix, isPrefix: false),
                      along,
                    ),
                label: label,
                placeholder: _along(placeholder, along),
                input: along(input),
                supporting: supporting,
              ),
            ),
          ),
        ),
      );
      // A disabled field is one disabled control, as Compose's decoration box
      // is: its drawn label (excluded, the input carries the name), its input
      // and its supporting line stand in one disabled node, so their disabled
      // colour (onSurface at 38%, which WCAG exempts) is a disabled control's.
      // The input keeps its own node inside it.
      if (!enabled) {
        field = Semantics(
          container: true,
          explicitChildNodes: true,
          enabled: false,
          child: field,
        );
      }
      if (editable == null) {
        field = GestureDetector(
          onTap: _focusFromDecoration,
          excludeFromSemantics: true,
          child: field,
        );
      }
      // `topPaddingForLabelCutout`: room above the outline for the label.
      if (cutout) {
        field = Padding(
          padding: EdgeInsets.only(top: halfLabel),
          child: field,
        );
      }
      // ui_core's decorator reads the field: its help and error are the
      // input's hint, and the supporting line draws its words.
      field = RawInputDecorator(
        labelText:
            widget.semanticLabel ??
            widget.labelText ??
            expressiveChildText(widget.label) ??
            widget.hintText,
        helperText: helperWords,
        errorText: shownError,
        isError: isError,
        enabled: enabled,
        focusNode: _focusNode,
        builder: (context, parts) =>
            _FieldParts(parts: parts, child: parts.control),
        child: field,
      );
      return MouseRegion(
        cursor: cursor,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: field,
      );
    }

    return valueLines
        ? frame(null)
        : entry(
            wraps: false,
            builder: (context, field) =>
                frame(field.editableText, suggested: field.suggested != null),
          );
  }
}

// What takes the suggested words, behind them: the Tab key's name, or on a phone
// a small button with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ExpressiveSpacing.s8,
          ),
          // A tonal button, no taller than a line of the text.
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.secondaryContainer,
              shape: t.shapes.full,
            ),
            child: SizedBox(
              height: 20,
              width: touch ? 36 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: touch ? 0 : ExpressiveSpacing.s8,
                ),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? ExpressiveGlyph(
                          RawGlyph.forward,
                          size: 16,
                          color: c.onSecondaryContainer,
                        )
                      : Text(
                          'Tab',
                          textScaler: TextScaler.noScaling,
                          style: t.type.labelSmall.copyWith(
                            color: c.onSecondaryContainer,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The label and texts of a field, for the widgets in it.
class _FieldParts extends InheritedWidget {
  const _FieldParts({required this.parts, required super.child});

  final RawInputDecoratorDetails parts;

  static RawInputDecoratorDetails? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FieldParts>()?.parts;

  @override
  bool updateShouldNotify(_FieldParts oldWidget) =>
      parts.helper != oldWidget.parts.helper ||
      parts.error != oldWidget.parts.error;
}

/// The error text, or else the help text.
class _SupportingWords extends StatelessWidget {
  const _SupportingWords({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final parts = _FieldParts.maybeOf(context);
    final words = parts?.error ?? parts?.helper;
    return words == null
        ? const SizedBox.shrink()
        : DefaultTextStyle(style: style, child: words);
  }
}

/// Tells a screen reader whether the menu is open and whether the value is
/// wrong.
class _InputNode extends SingleChildRenderObjectWidget {
  const _InputNode({
    required this.expanded,
    required this.invalid,
    required super.child,
  });

  final bool? expanded;
  final bool invalid;

  @override
  _RenderInputNode createRenderObject(BuildContext context) =>
      _RenderInputNode(expanded, invalid);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderInputNode renderObject,
  ) => renderObject
    ..expanded = expanded
    ..invalid = invalid;
}

class _RenderInputNode extends RenderProxyBox {
  _RenderInputNode(this._expanded, this._invalid);

  bool? _expanded;
  set expanded(bool? value) {
    if (value == _expanded) return;
    _expanded = value;
    markNeedsSemanticsUpdate();
  }

  bool _invalid;
  set invalid(bool value) {
    if (value == _invalid) return;
    _invalid = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_expanded != null) config.isExpanded = _expanded;
    config.validationResult = _invalid
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none;
  }
}

/// [child] at this [opacity]; gone at 0.
class _Faded extends StatelessWidget {
  const _Faded({required this.opacity, required this.child});

  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: opacity,
    builder: (context, child) {
      final value = opacity.value.clamp(0.0, 1.0);
      return IgnorePointer(
        child: value <= 0
            ? const SizedBox.shrink()
            : Opacity(opacity: value, child: child),
      );
    },
    child: child,
  );
}

/// The button that shows and hides a password.
class _RevealToggle extends StatelessWidget {
  const _RevealToggle({
    required this.revealed,
    required this.enabled,
    required this.color,
    required this.onChanged,
  });

  final bool revealed;
  final bool enabled;
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final shapes = context.expressiveTheme.shapes;
    // The 40dp button keeps its touch target (an `IconButton` in Compose's
    // trailing box): the size is the container's, inside the press.
    return ExpressivePressable(
      shapes: ExpressivePressShapes(
        shape: shapes.of(ExpressiveSmallIconButtonTokens.containerShapeRound),
        pressed: shapes.of(
          ExpressiveSmallIconButtonTokens.pressedContainerShape,
        ),
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: color.withAlpha(0),
      contentColor: color,
      role: ExpressivePressRole.toggle,
      selected: revealed,
      semanticLabel: revealed
          ? ExpressiveLocalizations.of(context).hidePassword
          : ExpressiveLocalizations.of(context).showPassword,
      onPressed: enabled ? () => onChanged(!revealed) : null,
      child: SizedBox.square(
        dimension: ExpressiveSmallIconButtonTokens.containerHeight,
        child: Center(
          child: ExpressiveGlyph(
            revealed ? RawGlyph.conceal : RawGlyph.reveal,
            size: ExpressiveSmallIconButtonTokens.iconSize,
            color: color,
          ),
        ),
      ),
    );
  }
}

// --- The decoration's layout -------------------------------------------------

/// The widgets in a field.
enum _Slot {
  leading,
  trailing,
  prefix,
  suffix,
  label,
  placeholder,
  input,
  supporting,
}

Widget? _along(Widget? child, Widget Function(Widget child) along) =>
    child == null ? null : along(child);

/// Lays out the widgets of a field, and paints its background and border.
class _FieldLayout
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _FieldLayout({
    required this.outlined,
    required this.cutout,
    required this.singleLine,
    required this.labelProgress,
    required this.contentPadding,
    required this.minimumSize,
    this.maximumSize = Size.infinite,
    this.elevation = 0,
    this.shadows,
    this.elevationPainter,
    required this.iconPadding,
    required this.minimizedLabelHalfHeight,
    required this.shape,
    required this.containerColor,
    required this.indicatorColor,
    required this.indicatorWidth,
    required this.textDirection,
    required this.labelDirection,
    this.button,
    required this.input,
    this.leading,
    this.trailing,
    this.prefix,
    this.suffix,
    this.label,
    this.placeholder,
    this.supporting,
  });

  final bool outlined;
  final bool cutout;
  final bool singleLine;
  final double labelProgress;
  final EdgeInsets contentPadding;
  final Size minimumSize;

  /// The largest width of the field and the largest height of its box.
  final Size maximumSize;

  /// The height of the shadow.
  final double elevation;

  /// The shadows, in place of those of [elevation].
  final List<BoxShadow>? shadows;

  /// Paints the shadow of [elevation].
  final ExpressiveElevation? elevationPainter;
  final double iconPadding;
  final double minimizedLabelHalfHeight;
  final OutlinedBorder shape;
  final Color containerColor;
  final Color indicatorColor;
  final double indicatorWidth;
  final TextDirection textDirection;
  final TextDirection labelDirection;

  /// The slot with a button: as high as there is room on either side of the
  /// line of the text. It doesn't make the field higher.
  final _Slot? button;
  final Widget input;
  final Widget? leading;
  final Widget? trailing;
  final Widget? prefix;
  final Widget? suffix;
  final Widget? label;
  final Widget? placeholder;
  final Widget? supporting;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.leading => leading,
    _Slot.trailing => trailing,
    _Slot.prefix => prefix,
    _Slot.suffix => suffix,
    _Slot.label => label,
    _Slot.placeholder => placeholder,
    _Slot.input => input,
    _Slot.supporting => supporting,
  };

  @override
  _RenderField createRenderObject(BuildContext context) =>
      _RenderField().._configure(this);

  @override
  void updateRenderObject(BuildContext context, _RenderField renderObject) =>
      renderObject._configure(this);
}

/// Where everything is.
class _Placement {
  _Placement(this.size, this.height, this.label);

  /// The size of the field with its help text.
  final Size size;

  /// The height of the field without its help text.
  final double height;

  /// The size of the label.
  final Size label;

  final Map<_Slot, Offset> offsets = <_Slot, Offset>{};
}

class _RenderField extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  bool _outlined = false;
  bool _cutout = false;
  bool _singleLine = true;
  double _labelProgress = 0;
  EdgeInsets _padding = EdgeInsets.zero;
  Size _minimumSize = const Size(
    ExpressiveTextFieldBehavior.minWidth,
    ExpressiveTextFieldBehavior.minHeight,
  );
  Size _maximumSize = Size.infinite;
  double _elevation = 0;
  List<BoxShadow>? _shadows;
  ExpressiveElevation? _elevationPainter;
  double _iconPadding = 0;
  double _halfLabel = 0;
  OutlinedBorder _shape = const RoundedRectangleBorder();
  Color? _containerColor;
  Color? _indicatorColor;
  double _indicatorWidth = 0;
  TextDirection _textDirection = TextDirection.ltr;
  TextDirection _labelDirection = TextDirection.ltr;
  _Slot? _button;

  _Placement? _placement;

  void _configure(_FieldLayout w) {
    final relayout =
        w.outlined != _outlined ||
        w.cutout != _cutout ||
        w.singleLine != _singleLine ||
        w.labelProgress != _labelProgress ||
        w.contentPadding != _padding ||
        w.minimumSize != _minimumSize ||
        w.maximumSize != _maximumSize ||
        w.iconPadding != _iconPadding ||
        w.minimizedLabelHalfHeight != _halfLabel ||
        w.textDirection != _textDirection ||
        w.labelDirection != _labelDirection ||
        w.button != _button;
    final repaint =
        w.shape != _shape ||
        w.containerColor != _containerColor ||
        w.indicatorColor != _indicatorColor ||
        w.indicatorWidth != _indicatorWidth ||
        w.elevation != _elevation ||
        !listEquals(w.shadows, _shadows) ||
        w.elevationPainter != _elevationPainter;
    _outlined = w.outlined;
    _cutout = w.cutout;
    _singleLine = w.singleLine;
    _labelProgress = w.labelProgress;
    _padding = w.contentPadding;
    _minimumSize = w.minimumSize;
    _maximumSize = w.maximumSize;
    _elevation = w.elevation;
    _shadows = w.shadows;
    _elevationPainter = w.elevationPainter;
    _iconPadding = w.iconPadding;
    _halfLabel = w.minimizedLabelHalfHeight;
    _shape = w.shape;
    _containerColor = w.containerColor;
    _indicatorColor = w.indicatorColor;
    _indicatorWidth = w.indicatorWidth;
    _textDirection = w.textDirection;
    _labelDirection = w.labelDirection;
    _button = w.button;
    if (relayout) {
      markNeedsLayout();
    } else if (repaint) {
      markNeedsPaint();
    }
  }

  static const List<_Slot> _paintOrder = <_Slot>[
    _Slot.leading,
    _Slot.trailing,
    _Slot.prefix,
    _Slot.placeholder,
    _Slot.input,
    _Slot.suffix,
    _Slot.label,
    _Slot.supporting,
  ];

  @override
  Iterable<RenderBox> get children => <RenderBox>[
    for (final slot in _paintOrder) ?childForSlot(slot),
  ];

  /// Gives the field its least size when the parent leaves it free.
  BoxConstraints _withMinSize(BoxConstraints incoming) {
    // A style's most (or own) width, as far as the parent allows.
    final c = incoming.copyWith(
      maxWidth: math.max(
        incoming.minWidth,
        math.min(incoming.maxWidth, _maximumSize.width),
      ),
    );
    return _withLeast(c);
  }

  BoxConstraints _withLeast(BoxConstraints c) => c.copyWith(
    minWidth: c.minWidth == 0
        ? math.min<double>(_minimumSize.width, c.maxWidth)
        : c.minWidth,
    minHeight: c.minHeight == 0
        ? math.min<double>(_minimumSize.height, c.maxHeight)
        : c.minHeight,
  );

  static double _less(double value, double amount) =>
      value.isInfinite ? value : math.max(0, value - amount);

  /// A curve for the label's place.
  static double _emphasizedAccelerate(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    const x1 = ExpressiveTextFieldBehavior.labelHeightEasingX1;
    const y1 = ExpressiveTextFieldBehavior.labelHeightEasingY1;
    const x2 = ExpressiveTextFieldBehavior.labelHeightEasingX2;
    const y2 = ExpressiveTextFieldBehavior.labelHeightEasingY2;
    double bezier(double a, double b, double s) {
      final r = 1 - s;
      return 3 * a * r * r * s + 3 * b * r * s * s + s * s * s;
    }

    var lo = 0.0;
    var hi = 1.0;
    var s = t;
    for (var i = 0; i < 32; i++) {
      s = (lo + hi) / 2;
      if (bezier(x1, x2, s) < t) {
        lo = s;
      } else {
        hi = s;
      }
    }
    return bezier(y1, y2, s);
  }

  /// Measures and places every widget.
  _Placement _measure(BoxConstraints incoming, ChildLayouter layoutChild) {
    final c = _withMinSize(incoming);
    final p = _labelProgress;
    final loose = c.loosen();
    final top = _padding.top;
    final bottom = _padding.bottom;
    final horizontal = _padding.horizontal;
    Size sizeOf(_Slot slot, BoxConstraints constraints) {
      final child = childForSlot(slot);
      if (child == null) return Size.zero;
      // A button gets its height at the end.
      return slot == _button
          ? Size(child.getDryLayout(constraints).width, 0)
          : layoutChild(child, constraints);
    }

    BoxConstraints beside(double occupied) =>
        loose.copyWith(maxWidth: _less(loose.maxWidth, occupied));

    var occupied = 0.0;
    final leading = sizeOf(_Slot.leading, loose);
    occupied += leading.width;
    final trailing = sizeOf(_Slot.trailing, beside(occupied));
    occupied += trailing.width;
    final prefix = sizeOf(_Slot.prefix, beside(occupied));
    occupied += prefix.width;
    final suffix = sizeOf(_Slot.suffix, beside(occupied));
    occupied += suffix.width;

    // The label: beside the icons inside a filled field; in an outlined
    // one, beside them while expanded and across the padded width once
    // minimized. Over a button it has the width of the button too.
    final labelOffset = _cutout
        ? lerpDouble(occupied + horizontal, horizontal, p)!
        : _button == null
        ? occupied
        : leading.width + trailing.width;
    final label = sizeOf(
      _Slot.label,
      loose.copyWith(
        maxWidth: _less(loose.maxWidth, labelOffset),
        maxHeight: _less(loose.maxHeight, bottom),
      ),
    );

    final supportingChild = childForSlot(_Slot.supporting);
    final supportingReserve = supportingChild == null
        ? 0.0
        : supportingChild.getMinIntrinsicHeight(c.minWidth);

    // The input: Compose measures it at the field's minimum width less what
    // is beside it, and lets it grow with its text; Flutter's editing core
    // always fills its width, so a field left free keeps its minimum width
    // and scrolls its text instead.
    final inputTop = _cutout
        ? math.max(label.height / 2, top)
        : top + label.height;
    final inputWidth = math.max(0.0, c.minWidth - occupied);
    final inputMaxHeight = _less(
      c.maxHeight,
      inputTop + bottom + supportingReserve,
    );
    final input = sizeOf(
      _Slot.input,
      BoxConstraints(
        minWidth: inputWidth,
        maxWidth: inputWidth,
        maxHeight: inputMaxHeight,
      ),
    );
    final placeholder = sizeOf(
      _Slot.placeholder,
      BoxConstraints(maxWidth: inputWidth, maxHeight: inputMaxHeight),
    );
    final occupiedVertically = math.max(
      math.max(leading.height, trailing.height),
      math.max(input.height, placeholder.height) + inputTop + bottom,
    );

    // calculateWidth.
    final affixes = prefix.width + suffix.width;
    final text = math.max(input.width, placeholder.width) + affixes;
    final double width;
    if (_cutout) {
      final middle = math.max(text, lerpDouble(label.width, 0, p)!);
      width = c.constrainWidth(
        math.max(
          leading.width + middle + trailing.width,
          (label.width + horizontal) * p,
        ),
      );
    } else {
      width = c.constrainWidth(
        leading.width + math.max(text, label.width) + trailing.width,
      );
    }

    final supporting = sizeOf(
      _Slot.supporting,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: _less(loose.maxHeight, occupiedVertically),
      ),
    );

    // calculateHeight.
    final inputField = <double>[
      input.height,
      placeholder.height,
      prefix.height,
      suffix.height,
      lerpDouble(label.height, 0, p)!,
    ].reduce(math.max);
    final double middle;
    if (_cutout) {
      final actualTop = lerpDouble(top, math.max(top, label.height / 2), p)!;
      middle = actualTop + inputField + bottom;
    } else {
      // The label's allowance: a baseline height while it overlaps the
      // input, so the field keeps its height through the animation.
      final allowance = label.height > 0
          ? math.max(_halfLabel * 2, label.height * _emphasizedAccelerate(p))
          : 0.0;
      middle = top + bottom + allowance + inputField;
    }
    // A style's most (or own) height bounds the container, not its supporting
    // line.
    final face = math.min(
      math.max(math.max(leading.height, trailing.height), middle),
      _maximumSize.height,
    );
    final totalHeight = c.constrainHeight(face + supporting.height);
    final height = totalHeight - supporting.height;

    final placement = _Placement(Size(width, totalHeight), height, label);
    final offsets = placement.offsets;
    // A start-relative x (Compose's `placeRelative`) as a left edge.
    double along(TextDirection direction, double start, double childWidth) =>
        direction == TextDirection.rtl ? width - start - childWidth : start;
    double x(double start, double childWidth) =>
        along(_textDirection, start, childWidth);
    double labelX(double start, double childWidth) =>
        along(_labelDirection, start, childWidth);
    double centred(double childHeight) => (height - childHeight) / 2;

    offsets[_Slot.leading] = Offset(
      x(0, leading.width),
      centred(leading.height),
    );
    offsets[_Slot.trailing] = Offset(
      x(width - trailing.width, trailing.width),
      centred(trailing.height),
    );
    final textX = leading.width + prefix.width;
    final suffixX = width - trailing.width - suffix.width;

    void placeText(double Function(double childHeight) y) {
      offsets[_Slot.prefix] = Offset(
        x(leading.width, prefix.width),
        y(prefix.height),
      );
      offsets[_Slot.input] = Offset(x(textX, input.width), y(input.height));
      offsets[_Slot.placeholder] = Offset(
        x(textX, placeholder.width),
        y(placeholder.height),
      );
      offsets[_Slot.suffix] = Offset(
        x(suffixX, suffix.width),
        y(suffix.height),
      );
    }

    final hasLabel = childForSlot(_Slot.label) != null;
    if (_cutout) {
      final padStart = _labelDirection == TextDirection.rtl
          ? _padding.right
          : _padding.left;
      if (hasLabel) {
        final startY = _singleLine ? centred(label.height) : top;
        final endY = -(label.height / 2);
        // Start alignment: the expanded label rests after the leading icon
        // and its padding; the minimized one at the outline's start
        // padding.
        final startX = leading.width > 0
            ? leading.width + math.max(padStart - _iconPadding, 0)
            : padStart;
        offsets[_Slot.label] = Offset(
          labelX(lerpDouble(startX, padStart, p)!, label.width),
          lerpDouble(startY, endY, p)!,
        );
      }
      placeText(
        (h) => math.max(_singleLine ? centred(h) : top, label.height / 2),
      );
    } else if (hasLabel) {
      final startY = _singleLine ? centred(label.height) : top + _halfLabel;
      offsets[_Slot.label] = Offset(
        labelX(leading.width, label.width),
        lerpDouble(startY, top, p)!,
      );
      final textY = top + label.height;
      placeText((_) => textY);
    } else {
      placeText((h) => _singleLine ? centred(h) : top);
    }
    offsets[_Slot.supporting] = Offset(0, height);
    final button = _button == null ? null : childForSlot(_button!);
    if (button != null) {
      final line = offsets[_Slot.input]!.dy + input.height / 2;
      final reach = math.max(0.0, math.min(line, height - line));
      layoutChild(
        button,
        BoxConstraints.tight(
          Size(
            _button == _Slot.prefix ? prefix.width : suffix.width,
            reach * 2,
          ),
        ),
      );
      offsets[_button!] = Offset(offsets[_button!]!.dx, line - reach);
    }
    return placement;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(double.infinity));

  double _intrinsicWidth(double Function(RenderBox child) measure) {
    double w(_Slot slot) {
      final child = childForSlot(slot);
      return child == null ? 0 : measure(child);
    }

    final affixes = w(_Slot.prefix) + w(_Slot.suffix);
    final middle = <double>[
      w(_Slot.input) + affixes,
      w(_Slot.placeholder) + affixes,
      w(_Slot.label),
    ].reduce(math.max);
    return math.max(
      ExpressiveTextFieldBehavior.minWidth,
      w(_Slot.leading) + middle + w(_Slot.trailing),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _measure(
    BoxConstraints(maxWidth: width),
    ChildLayoutHelper.dryLayoutChild,
  ).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final placement = _measure(constraints, ChildLayoutHelper.layoutChild);
    for (final slot in _Slot.values) {
      final child = childForSlot(slot);
      if (child == null) continue;
      (child.parentData! as BoxParentData).offset =
          placement.offsets[slot] ?? Offset.zero;
    }
    _placement = placement;
    size = placement.size;
  }

  Rect get _container =>
      Offset.zero & Size(size.width, _placement?.height ?? size.height);

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final rect = _container.shift(offset);
    final outer = _shape.getOuterPath(rect, textDirection: _labelDirection);
    // A style's elevation and shadows, under the container.
    if (_elevation > 0) {
      _elevationPainter?.paintShapeShadow(
        canvas,
        _shape,
        rect,
        _elevation,
        textDirection: _labelDirection,
      );
    }
    for (final shadow in _shadows ?? const <BoxShadow>[]) {
      paintBoxShadow(
        canvas,
        RRect.fromRectXY(rect.inflate(shadow.spreadRadius), 0, 0),
        shadow,
        shape: _shape,
        textDirection: _labelDirection,
      );
    }
    canvas.save();
    // Compose's `outlineCutout`: the container is drawn less a gap for the
    // minimized label across its top edge.
    final label = (_placement?.label ?? Size.zero) * _labelProgress;
    if (_cutout && label.width > 0) {
      const inner = ExpressiveTextFieldBehavior.cutoutPadding;
      final rtl = _labelDirection == TextDirection.rtl;
      final space = rect.width - _padding.horizontal;
      final aligned = rtl ? space - label.width : 0.0;
      final halfWidth = label.width / 2;
      final halfHeight = label.height / 2;
      final centre = rect.left + _padding.left + aligned + halfWidth;
      final gap = Rect.fromLTRB(
        math.max(centre - halfWidth - inner, rect.left),
        rect.top - halfHeight,
        math.min(centre + halfWidth + inner, rect.right),
        rect.top + halfHeight,
      );
      // The gap as an even-odd hole, not Path.combine(difference): the web
      // renderer leaves a difference uncut, and the outline ran through the
      // label there.
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(_indicatorWidth + label.height))
          ..addRect(gap),
      );
    }
    final fill = _containerColor;
    if (fill != null && fill.a > 0) {
      canvas.drawPath(outer, Paint()..color = fill);
    }
    final stroke = _indicatorColor;
    if (_indicatorWidth > 0 && stroke != null && stroke.a > 0) {
      if (_outlined) {
        // The outline inside the container's edge (Compose's
        // `Modifier.border`).
        _shape
            .copyWith(
              side: BorderSide(
                color: stroke,
                width: _indicatorWidth,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            )
            .paint(canvas, rect, textDirection: _labelDirection);
      } else {
        // The indicator: a strip along the bottom edge, clipped to the
        // container's shape (Compose's `IndicatorLineNode`). A clip, not
        // Path.combine(intersect): the web renderer leaves a combined path
        // uncut, and the strip ran on past rounded corners.
        canvas
          ..save()
          ..clipPath(outer)
          ..drawRect(
            Rect.fromLTRB(
              rect.left,
              rect.bottom - _indicatorWidth,
              rect.right,
              rect.bottom,
            ),
            Paint()..color = stroke,
          )
          ..restore();
      }
    }
    canvas.restore();
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestSelf(Offset position) => _container.contains(position);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}

// --- The code input ----------------------------------------------------------

class _ExpressiveCodeInputState extends State<ExpressiveInputOtp> {
  late RawOtpController _code = _makeCode();

  /// The code in the controller you gave, or in one of its own.
  RawOtpController _makeCode() => RawOtpController(
    length: widget.length,
    allowed: widget.numeric ? RegExp(r'\d') : RegExp(r'\S'),
    text: widget.controller,
  );

  @override
  void didUpdateWidget(ExpressiveInputOtp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.length != widget.length ||
        oldWidget.numeric != widget.numeric) {
      final old = _code;
      _code = _makeCode();
      // Once the field has moved its listeners onto the new code.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final styled = theme.textFieldTheme
        .layeredUnder(theme.inputOtpTheme)
        .layeredUnder(widget.style);
    final colors = _FieldColors.of(
      theme.copyWith(textFieldTheme: styled),
      widget.kind,
      tonal: false,
    );
    final enabled = widget.enabled;
    final isError =
        widget.isError ||
        widget.errorText != null ||
        RawInputDecorator.isErrorOf(context);
    final outlined = widget.kind == ExpressiveTextFieldKind.outlined;
    final glyph = theme.type.headlineSmall;

    Widget cell(RawOtpSlot slot) {
      final on = slot.focused && slot.active;
      final states = <WidgetState>{
        if (!enabled) WidgetState.disabled,
        if (isError) WidgetState.error,
        if (on) WidgetState.focused,
      };
      final customShape = styled.outlineIn(theme, states);
      final shape =
          customShape ??
          expressiveCornersOver(
            theme,
            styled.corners?.resolve(states),
            _shapeOf(theme, widget.kind, rounded: widget.rounded),
          );
      final side = expressiveStyleSide(
        styled.side,
        states,
        opacity: _edgeFade(widget.kind),
      );
      final padding =
          (styled.padding
                  ?.resolve(states)
                  ?.resolve(Directionality.of(context)) ??
              EdgeInsets.zero) +
          (customShape != null || side != null
              ? shape
                    .copyWith(
                      side: BorderSide(
                        width:
                            side?.width ??
                            _indicatorWidthOf(
                              context.expressiveTheme,
                              widget.kind,
                              on: on && enabled,
                            ),
                      ),
                    )
                    .dimensions
                    .resolve(Directionality.of(context))
              : EdgeInsets.zero);
      final minimum = styled.minimumSize?.resolve(states);
      // A style's own or most size over the cell's 48dp by the field's
      // height; a cell lower than the minimum touch target stands in a row that keeps
      // it.
      final natural = Size(
        minimum?.width ?? ExpressiveSpacing.s48,
        minimum?.height ??
            theme.density.height(
              ExpressiveOutlinedTextFieldTokens.containerHeight,
            ),
      );
      final fixed = styled.fixedSize?.resolve(states);
      final most = styled.maximumSize?.resolve(states);
      final cellSize = fixed == null && most == null
          ? natural
          : expressiveStyleBounds(
              natural,
              minimum: minimum,
              maximum: most,
              fixed: fixed,
            ).constrain(natural);
      Color resolve(_StateColor c) => c.resolve(
        enabled: enabled,
        isError: isError,
        focused: on,
        extraStates: states,
      );
      // A plain side (the same out of error) keeps the error colour in
      // error, at its own width.
      final plain =
          side != null &&
          isError &&
          styled.side!.resolve(
                <WidgetState>{...states}..remove(WidgetState.error),
              ) ==
              side;
      final character = slot.filled ? slot.character : null;
      final Widget painted = ExpressiveSpringColor(
        value: (plain ? null : side?.color) ?? resolve(colors.indicator),
        motion: ExpressiveTextFieldBehavior.fadeMotion,
        builder: (context, indicatorColor, _) => ExpressiveSpringValue(
          value:
              side?.width ??
              _indicatorWidthOf(
                context.expressiveTheme,
                widget.kind,
                on: on && enabled,
              ),
          motion: ExpressiveTextFieldBehavior.indicatorWidthMotion,
          builder: (context, width, _) => CustomPaint(
            painter: _CellPainter(
              outlined: outlined,
              shape: shape,
              containerColor: Color.alphaBlend(
                styled.overlayColor?.resolve(states) ?? expressiveTransparent,
                resolve(colors.container),
              ),
              indicatorColor: indicatorColor,
              indicatorWidth: math.max(width, 0),
              textDirection: Directionality.of(context),
            ),
            child: SizedBox(
              width: cellSize.width,
              height: cellSize.height,
              child: Padding(
                padding: padding,
                child: Center(
                  child: character == null
                      ? null
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            slot.obscured ? '•' : character,
                            style: glyph
                                .merge(styled.textStyle?.resolve(states))
                                .copyWith(color: resolve(colors.text)),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
      final floor = ExpressiveMinimumInteractiveSize.minimumSizeAt(context)
          .height;
      return cellSize.height >= floor
          ? painted
          : SizedBox(
              height: floor,
              child: Center(widthFactor: 1, child: painted),
            );
    }

    // ui_core's code field: one input under the cells (a paste or the
    // platform's one-time-code autofill fills every cell, backspace steps
    // back, the caret stays at the end), its name, length and error on one
    // node, and Paste on a long press or a secondary click, in the menu
    // Expressive's text fields offer.
    final field = RawOtpField(
      controller: _code,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: enabled,
      isError: isError,
      obscureText: widget.obscureText,
      keyboardType: widget.numeric ? TextInputType.number : TextInputType.text,
      textInputAction: widget.textInputAction,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      semanticLabel:
          widget.semanticLabel ??
          ExpressiveLocalizations.of(context).codeInput(widget.length),
      onChanged: widget.onChanged,
      onCompleted: widget.onCompleted,
      contextMenuBuilder: (context, anchors, items) =>
          ExpressiveTextContextMenu(anchors: anchors, buttonItems: items),
      slotBuilder: (context, slot) => cell(slot),
      // A code reads left to right in every language (the field lays its
      // cells out left to right under a right-to-left page too). The cells
      // share the row: the code spans its field's width, as the actions
      // under it do.
      layoutBuilder: (context, slots) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < slots.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: ExpressiveSpacing.s8),
            Expanded(child: slots[i]),
          ],
        ],
      ),
    );
    return RawErrorBelow(
      errorText: widget.errorText,
      enabled: enabled,
      crossAxisAlignment: CrossAxisAlignment.start,
      errorBuilder: (context, error) =>
          ExcludeSemantics(child: ExpressiveFieldError(error)),
      child: field,
    );
  }
}

/// Paints one box of a code.
class _CellPainter extends CustomPainter {
  const _CellPainter({
    required this.outlined,
    required this.shape,
    required this.containerColor,
    required this.indicatorColor,
    required this.indicatorWidth,
    required this.textDirection,
  });

  final bool outlined;
  final OutlinedBorder shape;
  final Color containerColor;
  final Color indicatorColor;
  final double indicatorWidth;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outer = shape.getOuterPath(rect, textDirection: textDirection);
    if (containerColor.a > 0) {
      canvas.drawPath(outer, Paint()..color = containerColor);
    }
    if (indicatorWidth <= 0 || indicatorColor.a <= 0) return;
    if (outlined) {
      shape
          .copyWith(
            side: BorderSide(
              color: indicatorColor,
              width: indicatorWidth,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          )
          .paint(canvas, rect, textDirection: textDirection);
    } else {
      // Clipped, not Path.combine(intersect), which the web renderer
      // leaves uncut (see the field's own indicator).
      canvas
        ..save()
        ..clipPath(outer)
        ..drawRect(
          Rect.fromLTRB(
            rect.left,
            rect.bottom - indicatorWidth,
            rect.right,
            rect.bottom,
          ),
          Paint()..color = indicatorColor,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CellPainter old) =>
      old.outlined != outlined ||
      old.shape != shape ||
      old.containerColor != containerColor ||
      old.indicatorColor != indicatorColor ||
      old.indicatorWidth != indicatorWidth ||
      old.textDirection != textDirection;
}

// ---------------------------------------------------------------------------
// The password field
// ---------------------------------------------------------------------------

/// A text field for a password, with a button to show it.
///
/// Autofill offers saved passwords.
///
/// ```dart
/// ExpressivePasswordField(labelText: 'Password', controller: password)
/// ```
class ExpressivePasswordField extends StatelessWidget {
  /// A password field.
  const ExpressivePasswordField({
    this.controller,
    this.focusNode,
    this.kind = ExpressiveTextFieldKind.filled,
    this.style,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.hideOnBlur = false,
    this.autofillHints = const <String>[AutofillHints.password],
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    super.key,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// The label.
  final String? labelText;

  /// Its style, over [ExpressiveThemeData.textFieldTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Checks the text in a [Form], and returns the error text, or null when the
  /// text is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself; when null, only with the [Form].
  final AutovalidateMode? autovalidateMode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// What a password manager can fill in. Use [AutofillHints.newPassword] for a
  /// new account.
  final Iterable<String> autofillHints;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Enter.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final strings = ExpressiveLocalizations.of(context);
    final error = errorText != null;
    return RawPasswordReveal(
      focusNode: focusNode,
      hideOnBlur: hideOnBlur,
      showLabel: strings.showPassword,
      hideLabel: strings.hidePassword,
      builder: (context, password) => ExpressiveTextField(
        controller: controller,
        focusNode: focusNode,
        kind: kind,
        style: style,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        enabled: enabled,
        autofocus: autofocus,
        obscureText: password.obscured,
        revealable: false,
        autofillHints: autofillHints,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        validator: validator,
        onSaved: onSaved,
        autovalidateMode: autovalidateMode,
        trailing: _RevealToggle(
          revealed: !password.obscured,
          enabled: enabled,
          color: !enabled
              ? t.colors.onSurface.withValues(alpha: 0.38)
              : error
              ? t.colors.error
              : t.colors.onSurfaceVariant,
          onChanged: (_) => password.toggle(),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController?>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>?>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<String>?>.has('onSaved', onSaved),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('hideOnBlur', value: hideOnBlur, ifTrue: 'hideOnBlur'))
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const <String>[AutofillHints.password],
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction?>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      );
  }
}

/// The space for the caret after the text.
const double _caretRoom = 3;

/// Lets a field that can't be edited use a second line when its text is too
/// long for one.
class _ValueLines extends ConstrainedLayoutBuilder<BoxConstraints> {
  const _ValueLines({required super.builder});

  @override
  RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox>
  createRenderObject(BuildContext context) => _RenderValueLines();
}

class _RenderValueLines extends RenderProxyBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox> {
  @override
  void performLayout() {
    runLayoutCallback();
    super.performLayout();
  }
}

/// Shows a widget as the text under a field.
Widget _drawnLine(Widget line, TextStyle style) {
  final drawn = DefaultTextStyle.merge(style: style, child: line);
  return expressiveChildText(line) == null
      ? drawn
      : ExcludeSemantics(child: drawn);
}

/// How weak the border of a disabled field is.
double _edgeFade(ExpressiveTextFieldKind kind) => switch (kind) {
  ExpressiveTextFieldKind.outlined =>
    ExpressiveOutlinedTextFieldTokens.disabledOutlineOpacity,
  _ => ExpressiveFilledTextFieldTokens.disabledActiveIndicatorOpacity,
};
