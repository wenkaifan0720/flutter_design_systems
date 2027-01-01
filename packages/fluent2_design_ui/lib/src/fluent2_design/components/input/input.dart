import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/measure.dart';
import '../../parts/mobile.dart';
import '../../parts/search_states.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../field/field.dart';
import '../pressable/pressable.dart';
import 'field_core.dart';

import 'package:ui_core/ui_core.dart';

import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// The editor of a text field or a text area.
class _Editor extends StatelessWidget {
  const _Editor({
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.enabled,
    this.label,
    this.placeholder,
    this.placeholderWidget,
    this.suggestion,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.readOnly = false,
    this.obscureText = false,
    this.multiline = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofocus = false,
    this.appearance = Fluent2InputAppearance.outline,
    this.invalid = false,
    this.placeholderLines,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle style;
  final bool enabled;
  final String? label;
  final String? placeholder;
  final Widget? placeholderWidget;

  /// The most lines of the hint; no limit when null.
  final int? placeholderLines;
  final String? suggestion;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final bool readOnly;
  final bool obscureText;
  final bool multiline;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final Fluent2InputAppearance appearance;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final ink = enabled
        ? t.colors.neutralForeground1
        : t.colors.neutralForegroundDisabled;
    final hint = enabled
        ? fluent2PlaceholderColor(t, appearance)
        : t.colors.neutralForegroundDisabled;
    return Semantics(
      label: label,
      child: Fluent2FieldEditor(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        readOnly: readOnly,
        obscureText: obscureText,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        keyboardType:
            keyboardType ?? (multiline ? TextInputType.multiline : null),
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        maxLines: multiline ? null : 1,
        style: style.c(ink),
        hint: placeholder,
        hintWidget: placeholderWidget,
        hintMaxLines: placeholderLines,
        hintStyle: style.c(hint),
        suggestion: suggestion,
        isError: invalid,
      ),
    );
  }
}

/// A text field for one line. For several lines, use [Fluent2TextArea].
///
/// Give it a [value] with [onChanged], or a [controller]. With neither [onChanged] nor a [controller] it is disabled.
/// For a label and an error text, put it in a [Fluent2FormField].
///
/// ```dart
/// Fluent2TextField(semanticLabel: 'Project name', hintText: 'Northwind launch', value: name, onChanged: (v) => setState(() => name = v))
/// ```
class Fluent2TextField extends StatefulWidget {
  /// A text field.
  const Fluent2TextField({
    this.semanticLabel,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.focusNode,
    this.hintText,
    this.suggestion,
    this.hint,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.prefixIcon,
    this.suffixIcon,
    this.trailing,
    this.password = false,
    this.invalid = false,
    this.readOnly = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofocus = false,
    this.obscureText = false,
    this.validationMessage,
    this.validation,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The name for a screen reader; when null, the label of the form field around it, or the hint.
  final String? semanticLabel;

  /// The text. A new value replaces what is in the field; not used with a [controller].
  final String? value;

  /// {@macro fluent2.onChanged}
  ///
  /// With a [controller] it can be null.
  final ValueChanged<String>? onChanged;

  /// {@macro fluent2.onSubmitted}
  final ValueChanged<String>? onSubmitted;

  /// {@macro fluent2.textController}
  final TextEditingController? controller;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// The whole text as it could go on, starting with what is already typed. The rest shows in grey after the caret; Tab
  /// takes it, Escape hides it, and on a phone a small button takes it.
  final String? suggestion;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// An icon at the start.
  final Widget? prefixIcon;

  /// An icon at the end.
  final Widget? suffixIcon;

  /// A small button at the end.
  final Widget? trailing;

  /// Whether the text is hidden, with a button to show it. On Windows it shows while the button or Alt+F8 is held, and the
  /// button is there only for a password typed just now.
  final bool password;

  /// Whether it has a red border for an error. A [validationMessage] or a form field with an error sets it too.
  final bool invalid;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The keyboard to show; the normal one when null.
  final TextInputType? keyboardType;

  /// The action of the keyboard's enter key; the platform's choice when null.
  final TextInputAction? textInputAction;

  /// Limits or changes what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the text is hidden. A button to show it appears only without a [trailing].
  final bool obscureText;

  /// An error text below the field, which also makes the border red. Not used in a [Fluent2FormField], which has its
  /// own.
  final String? validationMessage;

  /// Shown instead of [validationMessage].
  final Widget? validation;

  @override
  State<Fluent2TextField> createState() => _Fluent2TextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(fluent2WidgetProperty('prefixIcon', prefixIcon, defaultValue: null))
      ..add(fluent2WidgetProperty('suffixIcon', suffixIcon, defaultValue: null))
      ..add(FlagProperty('password', value: password, ifTrue: 'password'))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(
        StringProperty(
          'validationMessage',
          validationMessage,
          defaultValue: null,
        ),
      )
      ..add(
        fluent2WidgetProperty('validation', validation, defaultValue: null),
      );
  }
}

class _Fluent2TextFieldState extends State<Fluent2TextField>
    with Fluent2FieldOwner<Fluent2TextField> {
  // A hidden field brings a button that shows the text, unless the caller puts
  // a control of its own at the end: two would stand side by side.
  bool get _hasReveal =>
      widget.password || (widget.obscureText && widget.trailing == null);

  @override
  TextEditingController? controllerOf(Fluent2TextField w) => w.controller;

  @override
  String? valueOf(Fluent2TextField w) => w.value;

  @override
  FocusNode? focusNodeOf(Fluent2TextField w) => w.focusNode;

  @override
  Widget build(BuildContext context) =>
      _hasReveal && fluent2OnWindows(context.fluent2Theme)
      ? RawPasswordReveal.peek(
          textController: fieldController,
          focusNode: fieldFocus,
          builder: _box,
        )
      : RawPasswordReveal(focusNode: fieldFocus, builder: _box);

  Widget _box(BuildContext context, RawPasswordDetails reveal) {
    final t = context.fluent2Theme;
    final scope = Fluent2FieldScope.maybeOf(context);
    final enabled = widget.onChanged != null || widget.controller != null;
    final m = Fluent2FieldMetrics.of(widget.size, t, widget.appearance);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? m.glyph;
    final slot = enabled
        ? t.colors.neutralForeground3
        : t.colors.neutralForegroundDisabled;
    final before = widget.prefixIcon;
    final hidden = widget.password || widget.obscureText;
    final peeks = reveal.onHold != null;
    final after = <Widget>[
      if (widget.suffixIcon case final glyph?)
        fluent2IconSlot(glyph, size: glyphSize, color: slot),
      ?widget.trailing,
      if (_hasReveal && reveal.hasButton)
        RawPasswordPeek(
          password: reveal,
          child: Fluent2IconButton(
            Fluent2Icon(
              peeks || reveal.obscured ? Fluent2Icons.eye : Fluent2Icons.eyeOff,
            ),
            semanticLabel: reveal.toggleLabel,
            appearance: peeks
                ? Fluent2ButtonAppearance.subtle
                : Fluent2ButtonAppearance.transparent,
            // `TextControlButtonForeground*`.
            style: peeks
                ? Fluent2Style(
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.pressed)
                          ? Fluent2WinColors.of(t).textFillColorTertiary
                          : Fluent2WinColors.of(t).textFillColorSecondary,
                    ),
                  )
                : null,
            size: widget.size == Fluent2InputSize.large
                ? Fluent2ButtonSize.medium
                : Fluent2ButtonSize.small,
            onPressed: !enabled
                ? null
                : peeks
                ? () {}
                : reveal.toggle,
          ),
        ),
    ];
    final validationMessage = scope == null ? widget.validationMessage : null;
    final validation = scope == null ? widget.validation : null;
    final wrong =
        widget.invalid ||
        validationMessage != null ||
        validation != null ||
        (scope?.invalid ?? false);
    final input = Fluent2FieldFrame(
      appearance: widget.appearance,
      style: widget.style,
      focused: fieldFocus.hasFocus,
      enabled: enabled,
      invalid: wrong,
      textNode: true,
      minHeight: m.height,
      // The room at a side with no slot stands in the frame's padding, as a
      // select's and a date field's do, so a density moves the words of every
      // field alike and a column of fields keeps one start line.
      padding: EdgeInsetsDirectional.only(
        start: before != null ? m.root : m.combined,
        end: after.isNotEmpty ? m.root : m.combined,
      ),
      child: Row(
        spacing: m.gap,
        children: [
          if (before != null)
            fluent2IconSlot(before, size: glyphSize, color: slot),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: before != null ? m.inner : 0,
                end: after.isNotEmpty ? m.inner : 0,
              ),
              child: _Editor(
                appearance: widget.appearance,
                invalid: wrong,
                controller: fieldController,
                focusNode: fieldFocus,
                style: Fluent2FieldMetrics.typeOf(
                  t,
                  widget.size,
                ).merge(look.textStyle),
                enabled: enabled,
                label:
                    widget.semanticLabel ??
                    scope?.label ??
                    (widget.hintText == null
                        ? fluent2PlainText(widget.hint)
                        : null),
                placeholder: widget.hintText,
                suggestion: widget.suggestion,
                placeholderWidget: widget.hint,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                readOnly: widget.readOnly,
                obscureText: hidden && !(_hasReveal && !reveal.obscured),
                keyboardType: hidden
                    ? TextInputType.visiblePassword
                    : widget.keyboardType,
                textInputAction: widget.textInputAction,
                inputFormatters: widget.inputFormatters,
                autofocus: widget.autofocus,
              ),
            ),
          ),
          for (final own in after) fluent2InField(context, own, m.height),
        ],
      ),
    );
    // Under a Fluent2FormField (the caller's, or the one a validation
    // message brings) the frame leaves its node to the field: the entry's
    // node is the field's, its label, help and error read on it, and a
    // button at its end (a password's reveal) keeps a node of its own in
    // it, as Material's text field with a suffix button.
    if (validationMessage == null && validation == null) return input;
    return Fluent2FormField(
      validationMessage: validationMessage,
      validation: validation,
      child: input,
    );
  }
}

/// A text field for several lines. It grows with its text up to 260 (200 when small, 320 when large) and then scrolls.
///
/// Give it a [value] with [onChanged], or a [controller]. With neither [onChanged] nor a [controller] it is disabled.
///
/// ```dart
/// Fluent2TextArea(semanticLabel: 'Notes', hintText: 'What should the team know?', value: notes, onChanged: (v) => setState(() => notes = v))
/// ```
class Fluent2TextArea extends StatefulWidget {
  /// A text area. It doesn't allow [Fluent2InputAppearance.underline].
  const Fluent2TextArea({
    this.semanticLabel,
    this.value,
    this.onChanged,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.hintText,
    this.suggestion,
    this.hint,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
    this.readOnly = false,
    this.style,
    super.key,
  }) : assert(
         appearance != Fluent2InputAppearance.underline,
         "Fluent's Textarea has no underline face",
       );

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses
  /// `depth` and `shadows`.
  final Fluent2Style? style;

  /// The name for a screen reader; when null, the surrounding form field's label.
  final String? semanticLabel;

  /// The text. A new value replaces what is in the field; not used with a [controller].
  final String? value;

  /// {@macro fluent2.onChanged}
  ///
  /// With a [controller] it can be null.
  final ValueChanged<String>? onChanged;

  /// {@macro fluent2.textController}
  final TextEditingController? controller;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Shown while it is empty.
  final String? hintText;

  /// How the text could go on; see [Fluent2TextField.suggestion].
  final String? suggestion;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// {@macro fluent2.invalid}
  final bool invalid;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  @override
  State<Fluent2TextArea> createState() => _Fluent2TextareaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'));
  }
}

class _Fluent2TextareaState extends State<Fluent2TextArea>
    with Fluent2FieldOwner<Fluent2TextArea> {
  @override
  TextEditingController? controllerOf(Fluent2TextArea w) => w.controller;

  @override
  String? valueOf(Fluent2TextArea w) => w.value;

  @override
  FocusNode? focusNodeOf(Fluent2TextArea w) => w.focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final scope = Fluent2FieldScope.maybeOf(context);
    final enabled = widget.onChanged != null || widget.controller != null;
    // Fluent's Textarea: small min 40 / max 200, 4 by 8; medium 52 / 260,
    // 6 by 12; large 64 / 320, 8 by 14; the root 2 under (the focus
    // underline's room).
    var (min, max, v, h) = switch (widget.size) {
      Fluent2InputSize.small => (40.0, 200.0, 4.0, 8.0),
      Fluent2InputSize.medium => (52.0, 260.0, 6.0, 12.0),
      Fluent2InputSize.large => (64.0, 320.0, 8.0, 14.0),
    };
    if (fluent2OnMobile(t)) {
      // The kits' text field with two lines at rest.
      final type = Fluent2FieldMetrics.typeOf(t, widget.size);
      v = switch (widget.size) {
        Fluent2InputSize.small => t.spacing.s,
        Fluent2InputSize.medium => t.spacing.m,
        Fluent2InputSize.large => t.spacing.l,
      };
      h = fluent2FieldIsLine(t, widget.appearance) ? 0 : t.spacing.m;
      min = 2 * type.fontSize! * (type.height ?? 1.2) + 2 * v;
    }
    final type = Fluent2FieldMetrics.typeOf(t, widget.size).merge(
      Fluent2StyleOf([widget.style, t.textFieldTheme], const {}).textStyle,
    );
    final line =
        MediaQuery.textScalerOf(context).scale(type.fontSize!) *
        (type.height ?? 1.2);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: max + 2 + t.strokes.thick),
      child: Fluent2FieldFrame(
        appearance: widget.appearance,
        style: widget.style,
        focused: fieldFocus.hasFocus,
        enabled: enabled,
        invalid: widget.invalid || (scope?.invalid ?? false),
        textNode: true,
        minHeight: min + 2 + t.strokes.thick,
        padding: EdgeInsets.fromLTRB(h, v, h, v + t.strokes.thick),
        child: _Editor(
          appearance: widget.appearance,
          invalid: widget.invalid || (scope?.invalid ?? false),
          controller: fieldController,
          focusNode: fieldFocus,
          autofocus: widget.autofocus,
          style: type,
          enabled: enabled,
          label: widget.semanticLabel ?? scope?.label,
          placeholder: widget.hintText,
          suggestion: widget.suggestion,
          placeholderWidget: widget.hint,
          // The box ends here, so the hint does.
          placeholderLines: math.max(1, (max - 2 * v) ~/ line),
          onChanged: widget.onChanged,
          readOnly: widget.readOnly,
          multiline: true,
        ),
      ),
    );
  }
}

/// A suggestion under a [Fluent2SearchBox].
///
/// ```dart
/// Fluent2SearchSuggestion('Bluetooth', icon: const Fluent2Icon(Fluent2Icons.settings), secondary: 'Devices', onSelected: () => Navigator.of(context).pushNamed('/bluetooth'))
/// ```
@immutable
class Fluent2SearchSuggestion {
  /// A suggestion with [label].
  const Fluent2SearchSuggestion(
    this.label, {
    this.labelWidget,
    this.icon,
    this.secondary,
    this.onSelected,
  });

  /// The label, which the field shows once it is selected.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before [label].
  final Widget? icon;

  /// A second, grey text at the end.
  final String? secondary;

  /// Called when it is selected; null calls [Fluent2SearchBox.onSubmitted] with [label].
  final VoidCallback? onSelected;
}

/// A search field with a search icon and a button to clear it. With neither [onChanged] nor a [controller] it is
/// disabled.
///
/// Set [suggestions] to show a list under it while the user types. Enter searches for the text, or selects the suggestion
/// that an arrow key has gone to.
///
/// ```dart
/// Fluent2SearchBox(hintText: 'Search files', value: query, onChanged: (v) => setState(() => query = v))
/// ```
class Fluent2SearchBox extends StatefulWidget {
  /// A search field.
  const Fluent2SearchBox({
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.suggestions,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.semanticLabel,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The text. A new value replaces what is in the field; not used with a [controller].
  final String? value;

  /// {@macro fluent2.onChanged}
  ///
  /// With a [controller] it can be null.
  final ValueChanged<String>? onChanged;

  /// {@macro fluent2.onSubmitted}
  final ValueChanged<String>? onSubmitted;

  /// Called when the clear button is pressed, after [onChanged] with an empty text.
  final VoidCallback? onClear;

  /// Finds the suggestions for the text: at once, or on a server. The list shows "Loading" while it runs, and "Try again"
  /// when it fails.
  ///
  /// It is called with an empty text when the field gets the focus, for example to show what was searched for last. Return
  /// an empty list to show none.
  ///
  /// ```dart
  /// Fluent2SearchBox(
  ///   onChanged: (text) {},
  ///   onSubmitted: search,
  ///   suggestions: (text) => [
  ///     for (final name in names)
  ///       if (text.isNotEmpty && name.toLowerCase().contains(text.toLowerCase()))
  ///         Fluent2SearchSuggestion(name),
  ///   ],
  /// )
  /// ```
  final FutureOr<Iterable<Fluent2SearchSuggestion>> Function(String text)?
  suggestions;

  /// How long to wait after the last key before [suggestions] is called; null calls it on every change.
  final Duration? debounceDuration;

  /// {@macro fluent2.textController}
  final TextEditingController? controller;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// The name for a screen reader; the hint when null.
  final String? semanticLabel;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<Fluent2SearchBox> createState() => _Fluent2SearchBoxState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onClear', onClear))
      ..add(
        ObjectFlagProperty<
          FutureOr<Iterable<Fluent2SearchSuggestion>> Function(String text)?
        >.has('suggestions', suggestions),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _Fluent2SearchBoxState extends State<Fluent2SearchBox>
    with Fluent2FieldOwner<Fluent2SearchBox> {
  @override
  TextEditingController? controllerOf(Fluent2SearchBox w) => w.controller;

  @override
  String? valueOf(Fluent2SearchBox w) => w.value;

  @override
  FocusNode? focusNodeOf(Fluent2SearchBox w) => w.focusNode;

  void _clear() {
    fieldController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    fieldFocus.requestFocus();
  }

  void _select(Fluent2SearchSuggestion suggestion) {
    widget.onChanged?.call(suggestion.label);
    final onSelected = suggestion.onSelected;
    onSelected == null
        ? widget.onSubmitted?.call(suggestion.label)
        : onSelected();
    _hideKeyboard();
  }

  void _submit(String text) {
    widget.onSubmitted?.call(text);
    _hideKeyboard();
  }

  // The keyboard of a phone covers what was found.
  void _hideKeyboard() {
    switch (RawPlatformScope.of(context)) {
      case TargetPlatform.android || TargetPlatform.iOS:
        fieldFocus.unfocus();
      case _:
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions;
    return RawEscapeClears(
      onClear: _clear,
      child: suggestions == null
          ? _box(context)
          : RawCombobox<Fluent2SearchSuggestion>(
              search: suggestions,
              debounceDuration: widget.debounceDuration,
              displayStringForOption: (suggestion) => suggestion.label,
              onSelected: _select,
              onSubmitted: _submit,
              controller: fieldController,
              focusNode: fieldFocus,
              semanticLabel: widget.semanticLabel ?? _hint(context),
              loadingBuilder: fluent2SearchLoading,
              errorBuilder: fluent2SearchFailed,
              emptyBuilder: fluent2NoMatches,
              surfaceBuilder: fluent2OptionsSurface,
              optionBuilder: (context, suggestion, states) => fluent2OptionRow(
                context,
                states,
                label: suggestion.label,
                labelWidget: suggestion.labelWidget,
                icon: suggestion.icon,
                secondary: suggestion.secondary,
                columns: _columns(context),
              ),
              fieldBuilder: _box,
            ),
    );
  }

  String _hint(BuildContext context) =>
      widget.hintText ??
      fluent2PlainText(widget.hint) ??
      RawWidgetsLocalizations.of(context).searchFieldLabel;

  // The suggestions' icons stand under the magnifier and their labels under the
  // text. The list has a padding of its own.
  ({double icon, double label}) _columns(BuildContext context) {
    final t = context.fluent2Theme;
    final m = _metrics(t);
    final icon = math.max(_side(t, m) - t.spacing.xs, t.spacing.xxs);
    return (icon: icon, label: icon + math.max(m.glyph, 20) + _gap(t, m));
  }

  Fluent2FieldMetrics _metrics(Fluent2ThemeData t) => Fluent2FieldMetrics.of(
    widget.size,
    t,
    fluent2BoxAppearance(t, widget.appearance),
  );

  // The space at both sides: 6, 8 and 10 in Fluent's SearchBox.
  double _side(Fluent2ThemeData t, Fluent2FieldMetrics m) =>
      switch (widget.size) {
        _ when fluent2OnMobile(t) => m.combined,
        Fluent2InputSize.small => t.spacing.sNudge,
        Fluent2InputSize.medium => t.spacing.s,
        Fluent2InputSize.large => t.spacing.mNudge,
      };

  // The space between the magnifier and the text.
  double _gap(Fluent2ThemeData t, Fluent2FieldMetrics m) =>
      fluent2OnMobile(t) ? m.gap : t.spacing.sNudge;

  // The field, with its [list] when it has suggestions.
  Widget _box(BuildContext context, [RawComboboxField? list]) {
    final t = context.fluent2Theme;
    final enabled = widget.onChanged != null || widget.controller != null;
    final appearance = fluent2BoxAppearance(t, widget.appearance);
    final m = _metrics(t);
    final look = Fluent2StyleOf([widget.style, t.textFieldTheme], const {});
    final glyphSize = look.iconSize ?? m.glyph;
    final side = _side(t, m);
    final slot = enabled
        ? t.colors.neutralForeground3
        : t.colors.neutralForegroundDisabled;
    final filled = fieldController.text.isNotEmpty;
    final hint = _hint(context);
    final frame = Fluent2FieldFrame(
      appearance: appearance,
      style: widget.style,
      focused: fieldFocus.hasFocus,
      enabled: enabled,
      // In a field in error its stroke turns red, as a text field's does.
      invalid: Fluent2FieldScope.maybeOf(context)?.invalid ?? false,
      textNode: true,
      minHeight: m.height,
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Row(
        children: [
          Icon(Fluent2Icons.search, size: glyphSize, color: slot),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: _gap(t, m),
                end: filled ? 0 : side,
              ),
              child: _Editor(
                invalid: Fluent2FieldScope.maybeOf(context)?.invalid ?? false,
                appearance: appearance,
                controller: fieldController,
                focusNode: fieldFocus,
                style: Fluent2FieldMetrics.typeOf(
                  t,
                  widget.size,
                ).merge(look.textStyle),
                enabled: enabled,
                label: widget.semanticLabel ?? hint,
                placeholder: hint,
                placeholderWidget: widget.hint,
                onChanged: widget.onChanged,
                onSubmitted: list == null ? widget.onSubmitted : null,
                onEditingComplete: list?.submit,
                textInputAction: TextInputAction.search,
                autofocus: widget.autofocus,
              ),
            ),
          ),
          if (filled)
            Padding(
              padding: EdgeInsetsDirectional.only(start: t.spacing.m),
              child: Fluent2Pressable(
                onPressed: enabled ? _clear : null,
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .clearButtonTooltip,
                radius: t.radiusSmall,
                builder: (context, states) => Icon(
                  Fluent2Icons.dismiss,
                  size: glyphSize,
                  color: states.press.pick(
                    t.colors.neutralForeground3,
                    t.colors.neutralForeground3Hover,
                    t.colors.neutralForeground3Pressed,
                    t.colors.neutralForegroundDisabled,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    // Under a Fluent2FormField the frame leaves its node to the field; with
    // the clear button beside the query the field keeps each control's own
    // node, and the entry's is still the frame's size.
    return filled && Fluent2FieldScope.maybeOf(context) != null
        ? Semantics(container: true, child: frame)
        : frame;
  }
}

/// A button that looks like a search field and opens a search page. For a field to type in, use [Fluent2SearchBox].
///
/// ```dart
/// Fluent2SearchEntry(hintText: 'Search Northwind', onPressed: () => Navigator.of(context).pushNamed('/search'))
/// ```
class Fluent2SearchEntry extends StatelessWidget {
  /// A search button that calls [onPressed].
  const Fluent2SearchEntry({
    required this.onPressed,
    this.hintText,
    this.hint,
    this.query,
    this.onFilter,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.style,
    super.key,
  });

  /// Called when pressed, to open the search; null disables it.
  final VoidCallback? onPressed;

  /// Shown while it is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// The current search text, shown instead of the hint.
  final String? query;

  /// Called by a filter button beside it; null shows none.
  final VoidCallback? onFilter;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, around the whole component; see [Fluent2Styled]. The components inside use
  /// [Fluent2ComponentThemes.textField].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final appearance = fluent2BoxAppearance(t, this.appearance);
    final m = Fluent2FieldMetrics.of(size, t, appearance);
    final enabled = onPressed != null;
    final phone = fluent2OnMobile(t);
    final side = switch (size) {
      _ when phone => m.combined,
      Fluent2InputSize.small => t.spacing.sNudge,
      Fluent2InputSize.medium => t.spacing.s,
      Fluent2InputSize.large => t.spacing.mNudge,
    };
    final words = query;
    final own = Fluent2Localizations.of(context);
    final said =
        hintText ??
        fluent2PlainText(hint) ??
        RawWidgetsLocalizations.of(context).searchFieldLabel;
    final entry = RawTapTargetPadding(
      minSize: Fluent2Layout.minTapTargetOf(context),
      child: Fluent2Pressable(
        onPressed: onPressed,
        semanticLabel: words ?? said,
        hint: own.opensSearch,
        builder: (context, states) => Fluent2FieldFrame(
          appearance: appearance,
          focused: false,
          enabled: enabled,
          pressed: states.press == Fluent2Press.pressed,
          cursor: SystemMouseCursors.click,
          minHeight: m.height,
          padding: EdgeInsets.symmetric(horizontal: side),
          child: Row(
            spacing: phone ? m.gap : t.spacing.sNudge,
            children: [
              Icon(
                Fluent2Icons.search,
                size: m.glyph,
                color: enabled
                    ? t.colors.neutralForeground3
                    : t.colors.neutralForegroundDisabled,
              ),
              Expanded(
                child: fluent2Text(
                  words != null ? Text(words) : hint ?? Text(said),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Fluent2FieldMetrics.typeOf(t, size).c(
                    !enabled
                        ? t.colors.neutralForegroundDisabled
                        : words != null
                        ? t.colors.neutralForeground1
                        : fluent2PlaceholderColor(t, appearance),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // On larger screens the field is at most 320 wide, with its filter beside it.
    final roomy = fluent2Roomy(context);
    final filter = onFilter;
    if (filter == null) {
      return roomy
          ? fluent2KeepsOwnWidth(
              context,
              content: fluent2ControlMax,
              child: entry,
            )
          : entry;
    }
    return Row(
      spacing: t.spacing.s,
      children: [
        if (roomy)
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: fluent2ControlMax),
              child: entry,
            ),
          )
        else
          Expanded(child: entry),
        Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.filter),
          semanticLabel: own.filters,
          appearance: Fluent2ButtonAppearance.secondary,
          size: switch (size) {
            Fluent2InputSize.small => Fluent2ButtonSize.small,
            Fluent2InputSize.medium => Fluent2ButtonSize.medium,
            Fluent2InputSize.large => Fluent2ButtonSize.large,
          },
          onPressed: enabled ? filter : null,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('query', query, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFilter', onFilter))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      );
  }
}
