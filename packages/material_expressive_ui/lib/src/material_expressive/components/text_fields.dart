/// Text entry, text areas, password fields and number fields.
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

/// A text field's container: Compose's two text fields.
enum ExpressiveTextFieldKind {
  /// `TextField`: a filled container with an active indicator along its
  /// bottom edge, the label inside.
  filled,

  /// `OutlinedTextField`: an outline, the label minimized into a cutout in
  /// it.
  outlined,
}

/// Where a text field's label rests once minimized (Compose's
/// `TextFieldLabelPosition`).
enum ExpressiveLabelPosition {
  /// Inside the container, above the input (`Inside`): a filled field's,
  /// and a tonal field's.
  inside,

  /// In a cutout across the outline's top edge (`Cutout`): an outlined
  /// field's.
  cutout,
}

/// A single-line text field (Compose's `TextField` and `OutlinedTextField`;
/// `SecureTextField` and `OutlinedSecureTextField` when `secure`).
///
/// [style] picks the container, [rounded] Expressive's rounded shape
/// (`TextFieldDefaults.roundedShape`) and [tonal] its tonal colours
/// (`TextFieldDefaults.tonalColors()`). The [labelText] rests inside the field
/// while it is empty and unfocused and moves to its minimized place — the
/// top of a filled field, the outline's cutout — on focus or input.
/// [helperText] sits under the field; [errorText] replaces it in the
/// error colours and puts the field in error (an empty one keeps
/// [helperText]'s line, in the error colours). A
/// [maxLength] adds the counter at the supporting line's end.
///
/// The field keeps Compose's minimum size (280 × 56dp) where its parent
/// leaves it free, and stretches where its parent stretches it.
///
/// Given a [validator], [onSaved] or [autovalidateMode], the field is one of
/// an enclosing [Form]'s fields: the Form's `validate()` shows the
/// validator's message, `save()` calls [onSaved] and `reset()` puts back
/// the text the Form first saw. Without them, a [Form] passes it by and its
/// text stays: check its text when the reader saves and give a problem to
/// [errorText]. To empty it after a save, clear its [controller]
/// (`controller.clear()`).
class ExpressiveTextField extends StatefulWidget {
  /// A single-line text field.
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

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// The focus node; the field makes its own when null.
  final FocusNode? focusNode;

  /// Filled or outlined.
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides before the component theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `elevation` and `shadows`. A plain `side` (the same out of error) keeps
  /// the error colour in error, at its own width.
  final ExpressiveComponentThemeData? style;

  /// Expressive's rounded container (`TextFieldDefaults.roundedShape`)
  /// instead of the style's own.
  final bool rounded;

  /// Expressive's tonal colours (`tonalColors()`): a filled field on
  /// `surfaceContainer` with no indicator, an outlined one on `onPrimary`
  /// with an `outlineVariant` outline.
  final bool tonal;

  /// The label: inside the field when it is empty and unfocused, minimized
  /// otherwise.
  final String? labelText;

  /// The label as a widget, drawn in the label's type and colour as it
  /// springs between its places; over [labelText] when both are given. A
  /// [Text]'s text names the field.
  final Widget? label;

  /// Where the label rests once minimized; null is the style's own —
  /// inside a filled or tonal field, in an outlined field's cutout.
  final ExpressiveLabelPosition? labelPosition;

  /// Whether the label stays minimized even when the field is empty and
  /// unfocused (Compose's label position with `alwaysMinimize = true`).
  final bool alwaysMinimizeLabel;

  /// Shown while the field is empty and its label minimized.
  final String? hintText;

  /// A widget shown in place of [hintText], as `InputDecoration.hint`: drawn
  /// in the hint's style, while the field is empty and its label minimized.
  /// A field takes one or the other.
  final Widget? hint;

  /// The leading icon (an `Icon` or `ExpressiveIcon`), in the field's icon
  /// colour at 24dp, centred in Compose's 48dp icon box.
  final Widget? leading;

  /// The trailing icon or icon button, like [leading]. A [obscureText] field
  /// that is [revealable] puts its visibility toggle here when this is null.
  final Widget? trailing;

  /// Before the input (`Text('$')`, `Text('+1')`), shown with the input,
  /// in the input's type and the prefix colour.
  final Widget? prefix;

  /// After the input (`Text('kg')`, `Text('.com')`), shown with the
  /// input, in the input's type and the suffix colour.
  final Widget? suffix;

  /// The line under the field: help, a format, a hint of what goes here.
  final String? helperText;

  /// The helper line as a widget, in the supporting type and colour; over
  /// [helperText] when both are given. A [Text]'s text is read with the
  /// field.
  final Widget? helper;

  /// What is wrong with the input, as `InputDecoration.errorText`: shown
  /// instead of [helperText] in the error colours, and puts the field in
  /// error. An empty one puts it in error and keeps [helperText]'s line.
  final String? errorText;

  /// The error as a widget, in the supporting type and the error colour,
  /// putting the field in its error state; [errorText] wins when both are
  /// given. A [Text]'s text is read with the field.
  final Widget? error;

  /// The most characters the field takes; shows the counter.
  final int? maxLength;

  /// Obscures the input (`SecureTextField`): no suggestions, no
  /// autocorrect, the input shown as dots.
  final bool obscureText;

  /// Whether a [obscureText] field has a visibility toggle.
  final bool revealable;

  /// Whether the field takes input; a disabled field is dimmed and skipped
  /// by focus.
  final bool enabled;

  /// Whether the text can be selected and copied but not edited.
  final bool readOnly;

  /// Whether the field takes focus when first built.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalizes.
  final TextCapitalization textCapitalization;

  /// What autofill may fill the field with.
  final Iterable<String>? autofillHints;

  /// Formatters every edit runs through.
  final List<TextInputFormatter>? inputFormatters;

  /// Told the text on every edit.
  final ValueChanged<String>? onChanged;

  /// Told the text when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Told when editing completes (the action key), before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Told on a tap on the field (a read-only field that opens a picker).
  final GestureTapCallback? onTap;

  /// What a screen reader calls the field; [labelText], then [hintText],
  /// when null.
  final String? semanticLabel;

  /// Wraps the editable alone, inside the field's own node, so what it adds
  /// to the semantics (a name, a hint) is the input's, and the field's
  /// trailing controls (a reveal toggle, a clear button) stay controls of
  /// their own. A form that names its inputs itself passes its decorator
  /// here, with an empty [semanticLabel] so the name is read once.
  final Widget Function(Widget editable)? decorate;

  /// The typed text's style over the field's `bodyLarge` (its colour
  /// over the field's text colour).
  final TextStyle? textStyle;

  /// Checks the text when an enclosing [Form] validates (or as
  /// [autovalidateMode] says): the message it returns shows as the error,
  /// after [errorText] and [error]. Given this, [onSaved] or
  /// [autovalidateMode], the field is one of the [Form]'s fields.
  final FormFieldValidator<String>? validator;

  /// Told the text when an enclosing [Form] saves.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs on its own; on the [Form]'s word only when
  /// null.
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

/// A multi-line text field that grows with its content (Compose's
/// `TextField` and `OutlinedTextField` with `singleLine = false`): the same
/// containers, colours and label motion as [ExpressiveTextField], its
/// label and input aligned to the top.
class ExpressiveTextArea extends StatelessWidget {
  /// A multi-line text field.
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

  /// See [ExpressiveTextField.controller].
  final TextEditingController? controller;

  /// See [ExpressiveTextField.focusNode].
  final FocusNode? focusNode;

  /// See [ExpressiveTextField.style].
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides before the component theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `elevation` and `shadows`.
  final ExpressiveComponentThemeData? style;

  /// See [ExpressiveTextField.rounded].
  final bool rounded;

  /// See [ExpressiveTextField.tonal].
  final bool tonal;

  /// See [ExpressiveTextField.labelText].
  final String? labelText;

  /// See [ExpressiveTextField.label].
  final Widget? label;

  /// See [ExpressiveTextField.labelPosition].
  final ExpressiveLabelPosition? labelPosition;

  /// See [ExpressiveTextField.alwaysMinimizeLabel].
  final bool alwaysMinimizeLabel;

  /// See [ExpressiveTextField.hintText].
  final String? hintText;

  /// See [ExpressiveTextField.hint].
  final Widget? hint;

  /// See [ExpressiveTextField.leading].
  final Widget? leading;

  /// See [ExpressiveTextField.trailing].
  final Widget? trailing;

  /// See [ExpressiveTextField.helperText].
  final String? helperText;

  /// See [ExpressiveTextField.helper].
  final Widget? helper;

  /// See [ExpressiveTextField.errorText].
  final String? errorText;

  /// See [ExpressiveTextField.error].
  final Widget? error;

  /// See [ExpressiveTextField.maxLength].
  final int? maxLength;

  /// The lines the area shows when empty.
  final int? minLines;

  /// The lines it grows to before it scrolls; unbounded when null.
  final int? maxLines;

  /// See [ExpressiveTextField.enabled].
  final bool enabled;

  /// See [ExpressiveTextField.readOnly].
  final bool readOnly;

  /// See [ExpressiveTextField.autofocus].
  final bool autofocus;

  /// The keyboard's action key; a new line when null.
  final TextInputAction? textInputAction;

  /// See [ExpressiveTextField.textCapitalization].
  final TextCapitalization textCapitalization;

  /// See [ExpressiveTextField.inputFormatters].
  final List<TextInputFormatter>? inputFormatters;

  /// See [ExpressiveTextField.onChanged].
  final ValueChanged<String>? onChanged;

  /// Told the text when the keyboard's action key is pressed: a
  /// [textInputAction] other than a new line (Compose's `KeyboardActions`,
  /// which a multi-line field takes too).
  final ValueChanged<String>? onSubmitted;

  /// Told when the keyboard's action key completes editing, before
  /// [onSubmitted]; Flutter's default (let go of focus, or move it for
  /// Next and Previous) when null.
  final VoidCallback? onEditingComplete;

  /// See [ExpressiveTextField.onTap].
  final GestureTapCallback? onTap;

  /// See [ExpressiveTextField.semanticLabel].
  final String? semanticLabel;

  /// See [ExpressiveTextField.decorate].
  final Widget Function(Widget editable)? decorate;

  /// See [ExpressiveTextField.textStyle].
  final TextStyle? textStyle;

  /// See [ExpressiveTextField.validator].
  final FormFieldValidator<String>? validator;

  /// See [ExpressiveTextField.onSaved].
  final FormFieldSetter<String>? onSaved;

  /// See [ExpressiveTextField.autovalidateMode].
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

/// The message under an input that says what is wrong (the error
/// supporting text of Compose's text fields): `bodySmall` in the `error`
/// role, inset like a field's supporting text, announced when it appears.
/// A text field shows its own through `errorText`; this is the same line
/// for a control that has none (a code input, a group of choices).
class ExpressiveFieldError extends StatelessWidget {
  /// An error showing [message].
  const ExpressiveFieldError(
    this.message, {
    this.inset = true,
    this.style,
    super.key,
  });

  /// Visual overrides: the text (textStyle, foregroundColor) and the inset (padding).
  ///
  /// Reads only `foregroundColor`, `padding` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  /// What is wrong, and how to fix it.
  final Widget message;

  /// Whether the line is inset like a field's supporting text (16dp at the
  /// sides, 4dp above); flush when false.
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

/// Segmented entry for a short fixed-length code — a one-time code, a PIN
/// (`code-input`, for sign-in screens): one cell per character, each a text
/// field container, painted on ui_core's `RawOtpField`. It is one input
/// under the cells, so a paste or the platform's one-time-code autofill
/// fills every cell, backspace steps back a cell, and a long press or a
/// secondary click offers Paste. The next cell to fill shows the focused
/// outline; a screen reader hears one field, its length, and when the code
/// is wrong.
///
/// Compose has no code input: the cells are Expressive's, built from the
/// text field's tokens (the 56dp container, the field's shape, outline or
/// indicator and colours, `headlineSmall` characters).
class ExpressiveInputOtp extends StatefulWidget {
  /// A code input of [length] cells.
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

  /// How many characters the code has: one cell each.
  final int length;

  /// The code, read and written here (a form's or the form contract's
  /// controller); the input keeps its own when null. The caller disposes it.
  final TextEditingController? controller;

  /// The focus node; the input makes its own when null.
  final FocusNode? focusNode;

  /// Outlined cells (the default) or filled ones.
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides before the component theme.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `borderRadius`, `maximumSize`, `fixedSize`, `alignment`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`. A
  /// plain `side` (the same out of error) keeps the error colour in error, at
  /// its own width.
  final ExpressiveComponentThemeData? style;

  /// Expressive's rounded cells.
  final bool rounded;

  /// Whether the code is digits only (the number keyboard).
  final bool numeric;

  /// Whether the characters are shown as dots (a PIN).
  final bool obscureText;

  /// Whether the input takes input.
  final bool enabled;

  /// Whether the input takes focus when first built.
  final bool autofocus;

  /// Whether the code is wrong, without a message of its own.
  final bool isError;

  /// What is wrong with the code: shown under the cells
  /// ([ExpressiveFieldError]), and puts them in error.
  final String? errorText;

  /// Told the code on every edit.
  final ValueChanged<String>? onChanged;

  /// Told the code when its last cell is filled.
  final ValueChanged<String>? onCompleted;

  /// Told the code when the keyboard's action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called when the action key is pressed; null lets go of the focus, as
  /// any one-line input does.
  final VoidCallback? onEditingComplete;

  /// The keyboard's action key.
  final TextInputAction textInputAction;

  /// The caller's formatters, run before the code's own filter and length,
  /// which have the last word.
  final List<TextInputFormatter> inputFormatters;

  /// What autofill may offer; a one-time code by default.
  final Iterable<String> autofillHints;

  /// What a screen reader calls the input.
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

/// One element's colour in each state (Compose's `TextFieldColors` quads).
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

  /// Resolve [given] against the complete state set at paint time.
  _StateColor themed(WidgetStateProperty<Color?>? given) => given == null
      ? this
      : _StateColor(focused, unfocused, disabled, error, given: given);

  /// Compose's resolution order: disabled, then error, then focus.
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

/// A field's colours: `TextFieldDefaults.colors()` / `tonalColors()` and
/// `OutlinedTextFieldDefaults.colors()` / `tonalColors()`.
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

  /// The style's colours under the text field theme: its container colour
  /// over the container, its outline colour over the indicator line or the
  /// outline (where the style draws one: the tonal filled field draws
  /// none).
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

  /// `TextFieldDefaults.tonalColors()` and
  /// `OutlinedTextFieldDefaults.tonalColors()` (roles stated in Compose's
  /// code until tokens state them; the ones that differ from the default
  /// colours are `ExpressiveTextFieldBehavior`'s).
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

  /// `TextFieldDefaults.colors()`.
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

  /// `OutlinedTextFieldDefaults.colors()`.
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

/// The container's shape: the style's token, or Expressive's rounded one.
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

/// The indicator's (filled) or the outline's (outlined) thickness.
/// In [theme]'s stroke ([ExpressiveThemeData.lineWidth]).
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

/// Half the minimized label's line height (Compose's
/// `minimizedLabelHalfHeight`: `bodySmall`'s line height, which scales as
/// sp).
double _minimizedLabelHalfHeight(BuildContext context) {
  final small = context.expressiveTheme.type.of(
    ExpressiveFilledTextFieldTokens.supportingFont,
  );
  final lineHeight = small.fontSize! * small.height!;
  return MediaQuery.textScalerOf(context).scale(lineHeight) / 2;
}

// --- The text field ----------------------------------------------------------

/// Compose's `InputPhase`.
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

  /// Whether the field's menu is open (a select's, a combobox's).
  bool _expanded = false;

  /// Whether the field shows its focus: it has the focus, or the menu it
  /// opened does, as an exposed dropdown's field stays focused while its
  /// menu is open.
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

  /// The enclosing Form's hold on the field, while it has a validator,
  /// onSaved or autovalidateMode.
  FormFieldState<String>? _form;
  String? _formInitial;

  /// Moves to the phase focus and text now say, springing the label, the
  /// placeholder and the affixes (Compose's `updateTransition` legs).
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

  /// A tap on a read-only one-line value's decoration outside the input
  /// focuses it, as a tap anywhere on Compose's decorated `BasicTextField`
  /// does (every other field's decoration is in its text field's builder).
  // A tap on the decoration (padding, label, a decorative icon) acts like a
  // tap on the text: it focuses the field if needed and always reports
  // [ExpressiveTextField.onTap], so a read-only anchor (an exposed dropdown)
  // reopens its menu while it keeps focus.
  void _focusFromDecoration() {
    if (!widget.enabled) return;
    if (!_focusNode.hasFocus) _focusNode.requestFocus();
    widget.onTap?.call();
  }

  /// Whether [text] needs more than one line of an entry [width] wide (its
  /// caret's space kept): a read-only value then wraps.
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

  /// The field, showing [formError] (its validator's) when the app gives
  /// no error of its own.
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
    final textStart = widget.prefix == null ? startPadding : 0.0;
    final inputStyle = bodyLarge.merge(widget.textStyle);
    final textEnd = widget.suffix == null ? endPadding : 0.0;

    // Read-only choices keep their full value visible: one line while it
    // fits the entry's width, its capitals on the line's middle as a typed
    // value's and the hint's are, and wrapped onto more lines only when it
    // does not. The editable retains focus, selection and the field's
    // semantics either way.
    final valueScaler = MediaQuery.textScalerOf(context);
    final valueDirection = Directionality.of(context);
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
    Widget frame(Widget? editable) {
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
      if ((hint != null || widget.hintText != null) && text.isEmpty) {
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
                      '${text.characters.length}/${widget.maxLength}',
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
                textDirection: Directionality.of(context),
                leading: leading == null
                    ? null
                    : iconSlot(leading, resolve(colors.leading)),
                trailing: trailing == null
                    ? null
                    : iconSlot(trailing, resolve(colors.trailing)),
                prefix: affix(widget.prefix, colors.prefix, isPrefix: true),
                suffix: affix(widget.suffix, colors.suffix, isPrefix: false),
                label: label,
                placeholder: placeholder,
                input: input,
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
            builder: (context, field) => frame(field.editableText),
          );
  }
}

/// A field's parts from its decorator, for its supporting line.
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

/// The supporting line's text: the decorator's error, else its help.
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

/// What the input adds to the field's node: whether its menu is open
/// (under a select or a combobox) and whether its value is invalid. The
/// field's decorator ([RawInputDecorator]) makes the node, over the whole
/// field as Material's text field's is, and names it: the input joins it,
/// alone or beside a key of its own (a password's reveal, a combobox's
/// toggle).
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

/// [child] at [opacity]'s value, gone (and silent) at zero: Compose drops
/// a transparent placeholder or affix (b/261061240).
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

/// A secure field's visibility toggle: a standard icon button (40dp,
/// round, pressed morph) flipping between `visibility` and
/// `visibility_off`.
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

/// The decoration's children (Compose's layout ids).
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

/// Compose's `InsideTextFieldLayout` / `CutoutTextFieldLayout` with its
/// container: one render object that measures and places the children as
/// `TextFieldMeasurePolicy` / `OutlinedTextFieldMeasurePolicy` do, and
/// paints the container (its fill, the filled indicator or the outline and
/// its cutout) under them.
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

  /// The most the container takes: its width the whole field's, its height the
  /// container's alone (the supporting line below it).
  final Size maximumSize;

  /// The shadow the container casts, in dp.
  final double elevation;

  /// Shadows the container casts as given.
  final List<BoxShadow>? shadows;

  /// What paints [elevation]'s shadow.
  final ExpressiveElevation? elevationPainter;
  final double iconPadding;
  final double minimizedLabelHalfHeight;
  final OutlinedBorder shape;
  final Color containerColor;
  final Color indicatorColor;
  final double indicatorWidth;
  final TextDirection textDirection;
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

/// Where one layout pass (dry or real) put everything.
class _Placement {
  _Placement(this.size, this.height, this.label);

  /// The whole field, supporting text included.
  final Size size;

  /// The container's height: the field without its supporting text.
  final double height;

  /// The label's measured size, for the outline's cutout.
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
        w.textDirection != _textDirection;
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

  /// Compose's `defaultMinSize(MinWidth, MinHeight)`: the minimum size where
  /// the parent leaves the field free.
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

  /// `EasingEmphasizedAccelerateCubicBezier.transform(t)`: the cubic
  /// Bézier through (0,0), (x1,y1), (x2,y2), (1,1), solved for x = [t]. A
  /// layout mapping of the label's spring-driven progress, not a timing
  /// curve.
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

  /// Measures and places every child under [incoming], laying the children
  /// out with [layoutChild] (a real or a dry layout).
  _Placement _measure(BoxConstraints incoming, ChildLayouter layoutChild) {
    final c = _withMinSize(incoming);
    final p = _labelProgress;
    final loose = c.loosen();
    final top = _padding.top;
    final bottom = _padding.bottom;
    final horizontal = _padding.horizontal;
    Size sizeOf(_Slot slot, BoxConstraints constraints) {
      final child = childForSlot(slot);
      return child == null ? Size.zero : layoutChild(child, constraints);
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
    // minimized.
    final labelOffset = _cutout
        ? lerpDouble(occupied + horizontal, horizontal, p)!
        : occupied;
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
    final rtl = _textDirection == TextDirection.rtl;
    // A start-relative x (Compose's `placeRelative`) as a left edge.
    double x(double start, double childWidth) =>
        rtl ? width - start - childWidth : start;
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
      final padStart = rtl ? _padding.right : _padding.left;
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
          x(lerpDouble(startX, padStart, p)!, label.width),
          lerpDouble(startY, endY, p)!,
        );
      }
      placeText(
        (h) => math.max(_singleLine ? centred(h) : top, label.height / 2),
      );
    } else if (hasLabel) {
      final startY = _singleLine ? centred(label.height) : top + _halfLabel;
      offsets[_Slot.label] = Offset(
        x(leading.width, label.width),
        lerpDouble(startY, top, p)!,
      );
      final textY = top + label.height;
      placeText((_) => textY);
    } else {
      placeText((h) => _singleLine ? centred(h) : top);
    }
    offsets[_Slot.supporting] = Offset(0, height);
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
    final outer = _shape.getOuterPath(rect, textDirection: _textDirection);
    // A style's elevation and shadows, under the container.
    if (_elevation > 0) {
      _elevationPainter?.paintShadow(canvas, outer, _elevation);
    }
    for (final shadow in _shadows ?? const <BoxShadow>[]) {
      canvas.drawPath(
        _shape.getOuterPath(
          rect.shift(shadow.offset).inflate(shadow.spreadRadius),
          textDirection: _textDirection,
        ),
        shadow.toPaint(),
      );
    }
    canvas.save();
    // Compose's `outlineCutout`: the container is drawn less a gap for the
    // minimized label across its top edge.
    final label = (_placement?.label ?? Size.zero) * _labelProgress;
    if (_cutout && label.width > 0) {
      const inner = ExpressiveTextFieldBehavior.cutoutPadding;
      final rtl = _textDirection == TextDirection.rtl;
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
            .paint(canvas, rect, textDirection: _textDirection);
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

  /// ui_core's code over the caller's controller, when there is one (a
  /// form's, the form contract's), so the code is read and written there.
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        field,
        if (widget.errorText != null)
          ExpressiveFieldError(Text(widget.errorText!)),
      ],
    );
  }
}

/// A code cell's container: the field's fill and its indicator or outline.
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

/// A password field: [ExpressiveTextField] with its text hidden and the
/// eye after it (the secure text field's own toggle, a 40dp round icon
/// button in `onSurfaceVariant`, `error` in error) that shows and hides it.
/// The reveal is ui_core's `RawPasswordReveal`: the toggle is named
/// "Show password" or "Hide password" and reads as a toggle, and with
/// [hideOnBlur] the text hides again when the field loses focus. Autofill
/// offers saved passwords.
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

  /// The text; one is made when null.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// Filled or outlined.
  final ExpressiveTextFieldKind kind;

  /// The label.
  final String? labelText;

  /// Stateful visual overrides before the text field theme, as [ExpressiveTextField.style].
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `elevation` and `shadows`.
  final ExpressiveComponentThemeData? style;

  /// Shown while it is empty.
  final String? hintText;

  /// A line under the field.
  final String? helperText;

  /// What is wrong, under the field in `error`.
  final String? errorText;

  /// Checks the password when an enclosing [Form] validates (or as
  /// [autovalidateMode] says): the message it returns shows as the error,
  /// after [errorText]. Given this, [onSaved] or [autovalidateMode], the
  /// field is one of the [Form]'s fields.
  final FormFieldValidator<String>? validator;

  /// Told the password when an enclosing [Form] saves.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs on its own; on the [Form]'s word only when
  /// null.
  final AutovalidateMode? autovalidateMode;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when first built.
  final bool autofocus;

  /// Whether the text hides again when the field loses focus.
  final bool hideOnBlur;

  /// What autofill offers.
  final Iterable<String> autofillHints;

  /// The keyboard's action.
  final TextInputAction? textInputAction;

  /// Each edit.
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

/// The space an editable line keeps past its text for the caret: its 2dp
/// width and the 1dp gap before it.
const double _caretRoom = 3;

/// Builds a read-only entry as it is laid out, from the constraints it is
/// given, so its value takes a second line only when one is too narrow for
/// it. Unlike a [LayoutBuilder], it answers intrinsics and dry layout with
/// the entry it last built.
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

/// A supporting line given as a widget, in the line's [style]: its text
/// left to the decorator to read when they are plain text.
Widget _drawnLine(Widget line, TextStyle style) {
  final drawn = DefaultTextStyle.merge(style: style, child: line);
  return expressiveChildText(line) == null
      ? drawn
      : ExcludeSemantics(child: drawn);
}

/// An app's plain side on a disabled field fades as the field's own edge
/// does: an outline to 12%, a filled field's indicator to 38%.
double _edgeFade(ExpressiveTextFieldKind kind) => switch (kind) {
  ExpressiveTextFieldKind.outlined =>
    ExpressiveOutlinedTextFieldTokens.disabledOutlineOpacity,
  _ => ExpressiveFilledTextFieldTokens.disabledActiveIndicatorOpacity,
};
