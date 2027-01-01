/// Text areas, and fields for a search, a password, a code, a number, options,
/// tags and files.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'button_look.dart';
import 'corners.dart';
import 'entry_well.dart';
import 'plate.dart';
import 'searching.dart';
import 'spring_value.dart';
import 'states.dart';
import 'ornaments.dart';
import 'parts/field_rows.dart';
import 'text_field.dart';
import 'theme.dart';

String _words(Object option) => option.toString();

/// Creates a controller and a focus node where none are given.
mixin _OwnsEntry<W extends StatefulWidget> on State<W> {
  TextEditingController? get givenController;
  FocusNode? get givenFocusNode;

  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get controller =>
      givenController ?? (_ownController ??= TextEditingController());
  FocusNode get focusNode => givenFocusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }
}

/// A field for several lines of text, which grows from [minLines] as they are
/// typed.
///
/// ```dart
/// const LacquerTextArea(labelText: 'Note', hintText: 'What stayed with you')
/// ```
class LacquerTextArea extends StatelessWidget {
  /// A text area.
  const LacquerTextArea({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.validator,
    this.onSaved,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 3,
    this.maxLines,
    this.suggestion,
    this.style,
  }) : assert(minLines > 0);

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// The least number of lines it is high.
  final int minLines;

  /// The most lines before it scrolls; null has no limit.
  final int? maxLines;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret, and Tab takes it. A phone shows a
  /// button. See [LacquerTextField.suggestion].
  final String? suggestion;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) => LacquerTextField(
    controller: controller,
    focusNode: focusNode,
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    errorText: errorText,
    onChanged: onChanged,
    validator: validator,
    onSaved: onSaved,
    enabled: enabled,
    readOnly: readOnly,
    minLines: minLines,
    maxLines: maxLines == null ? null : math.max(maxLines!, minLines),
    suggestion: suggestion,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    textCapitalization: TextCapitalization.sentences,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: 3))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null));
  }
}

/// A search field, with a button that clears it once it has text.
///
/// ```dart
/// LacquerSearchField(hintText: 'Search your shelf', onChanged: filter)
/// ```
class LacquerSearchField extends StatefulWidget {
  /// A search field.
  const LacquerSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Shown while it is empty; "Search" in the app's language when null.
  final String? hintText;

  /// Called when the text changes, also with an empty text when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name for a screen reader; [hintText] when null.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  State<LacquerSearchField> createState() => _LacquerSearchFieldState();
}

class _LacquerSearchFieldState extends State<LacquerSearchField>
    with _OwnsEntry<LacquerSearchField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final hint = widget.hintText ?? words.searchFieldLabel;
    return RawEscapeClears(
      child: LacquerTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: widget.semanticLabel ?? hint,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: widget.style,
        leading: lacquerGlyph(context, RawGlyph.search),
        trailing: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty || !widget.enabled
              ? const SizedBox.shrink()
              : LacquerIconButton(
                  icon: lacquerGlyph(context, RawGlyph.clear),
                  semanticLabel: words.clearButtonTooltip,
                  onPressed: _clear,
                  style: const LacquerStyle(
                    iconSize: WidgetStatePropertyAll(18),
                  ),
                ),
        ),
      ),
    );
  }
}

/// A text field for a password, with a button that shows it.
///
/// ```dart
/// LacquerPasswordField(labelText: 'Password', onChanged: (value) {})
/// ```
class LacquerPasswordField extends StatefulWidget {
  /// A password field.
  const LacquerPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.hideOnBlur = false,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can offer: a saved password by default. Use
  /// [AutofillHints.newPassword] where one is made.
  final Iterable<String> autofillHints;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  State<LacquerPasswordField> createState() => _LacquerPasswordFieldState();
}

class _LacquerPasswordFieldState extends State<LacquerPasswordField>
    with _OwnsEntry<LacquerPasswordField> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => LacquerTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      obscureText: password.obscured,
      enabled: widget.enabled,
      autofillHints: widget.autofillHints,
      keyboardType: TextInputType.visiblePassword,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      validator: widget.validator,
      onSaved: widget.onSaved,
      style: widget.style,
      trailing: LacquerIconButton(
        icon: lacquerGlyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        onPressed: widget.enabled ? password.toggle : null,
        style: const LacquerStyle(iconSize: WidgetStatePropertyAll(18)),
      ),
    ),
  );
}

/// A text field with a fixed text before or after it, such as "https://" or
/// "kg".
///
/// ```dart
/// const LacquerInputGroup(labelText: 'Goal', suffixText: 'pages', keyboardType: TextInputType.number)
/// ```
class LacquerInputGroup extends StatefulWidget {
  /// A field with add-ons.
  const LacquerInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.prefix,
    this.suffix,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.enabled = true,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A fixed text at the start.
  final String? prefixText;

  /// A fixed text at the end.
  final String? suffixText;

  /// A widget at the start, in place of [prefixText].
  final Widget? prefix;

  /// A widget at the end, in place of [suffixText].
  final Widget? suffix;

  /// An icon at the start.
  final Widget? leading;

  /// Something at the end, such as an icon or a button.
  final Widget? trailing;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  State<LacquerInputGroup> createState() => _LacquerInputGroupState();
}

class _LacquerInputGroupState extends State<LacquerInputGroup>
    with _OwnsEntry<LacquerInputGroup> {
  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;

  Widget _addOn(LacquerThemeData theme, Widget text) {
    final c = theme.colors;
    return Flexible(
      child: RawCapCenter(
        capHeightFactor: lacquerCapHeightFactor,
        child: lacquerText(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.body.copyWith(
            color: widget.enabled ? c.textMuted : c.textDisabled,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final gap = 14 + theme.density.paddingDelta / 2;
    final prefix =
        widget.prefix ??
        (widget.prefixText == null ? null : Text(widget.prefixText!));
    final suffix =
        widget.suffix ??
        (widget.suffixText == null ? null : Text(widget.suffixText!));
    return LayoutBuilder(
      builder: (context, box) {
        // Each add-on keeps at most a third of the well, so the entry keeps
        // room for its words.
        final most = box.maxWidth.isFinite ? box.maxWidth / 3 : 160.0;
        return LacquerTextField(
          controller: controller,
          focusNode: focusNode,
          labelText: widget.labelText,
          hintText: widget.hintText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          validator: widget.validator,
          onSaved: widget.onSaved,
          style: widget.style,
          leading: prefix == null
              ? widget.leading
              : ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: most),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: LacquerSpacing.small),
                      ],
                      _addOn(theme, prefix),
                      SizedBox(width: gap),
                      const _Hairline(),
                    ],
                  ),
                ),
          trailing: suffix == null
              ? widget.trailing
              : ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: most),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _Hairline(),
                      SizedBox(width: gap),
                      _addOn(theme, suffix),
                      if (widget.trailing != null) ...[
                        const SizedBox(width: LacquerSpacing.small),
                        widget.trailing!,
                      ] else
                        const SizedBox(width: LacquerSpacing.tight),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

// The brass hairline between a field's words and an add-on's.
class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return SizedBox(
      width: theme.stroke,
      height: 24,
      child: ColoredBox(color: theme.colors.metal.withValues(alpha: 0.6)),
    );
  }
}

/// A field for a one-time code, with a box for each character. Pasting fills
/// them all.
///
/// ```dart
/// LacquerOtpField(length: 6, onCompleted: (code) {})
/// ```
class LacquerOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const LacquerOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.error = false,
    this.obscureText = false,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : assert(length > 0);

  /// The number of characters.
  final int length;

  /// The code; null creates a controller.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the code was wrong; it then has a red mark at its end.
  final bool error;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name for a screen reader; [RawWidgetsLocalizations.oneTimeCodeLabel]
  /// when null.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  ///
  /// Doesn't use `foregroundColor` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    // Its own error, or the error of a field round it.
    final wrong = error || RawInputDecorator.isErrorOf(context);
    // The wells start under the label, as every field's words do.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      child: RawOtpField(
        length: length,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onCompleted: onCompleted,
        enabled: enabled,
        isError: wrong,
        obscureText: obscureText,
        autofocus: autofocus,
        // A code reads left to right in every script.
        textDirection: TextDirection.ltr,
        semanticLabel: semanticLabel,
        layoutBuilder: (context, slots) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, slot) in slots.indexed) ...[
              if (i > 0)
                SizedBox(
                  width: length == 6 && i == 3
                      ? LacquerSpacing.large
                      : LacquerSpacing.small,
                ),
              slot,
            ],
            if (wrong && enabled)
              const Padding(
                padding: EdgeInsets.only(left: LacquerSpacing.medium),
                child: LacquerSeal(),
              ),
          ],
        ),
        slotBuilder: (context, slot) {
          final states = {
            if (!slot.enabled) WidgetState.disabled,
            if (slot.focused && slot.active) WidgetState.focused,
            if (slot.isError) WidgetState.error,
          };
          final layered = RawStyleOf([style, theme.textFieldStyle], states);
          final box = lacquerSizeOf(layered, const Size(44, 52));
          return lacquerTarget(
            layered,
            SizedBox.fromSize(
              size: box,
              child: LacquerSpringValue(
                value: slot.focused && slot.active ? 1 : 0,
                spring: LacquerMotion.of(context).focusSpring,
                spatial: false,
                builder: (context, focus, _) => LacquerWell(
                  focus: focus,
                  hover: 0,
                  enabled: slot.enabled,
                  fill: layered.backgroundColor,
                  corners: layered.corners,
                  shape: layered.shape,
                  borderRadius: layered.borderRadius,
                  side: lacquerStateSide(layered, theme),
                  minHeight: box.height,
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        EdgeInsets.zero,
                    child: Center(
                      child: Text(
                        slot.obscured && slot.character.isNotEmpty
                            ? '•'
                            : slot.character,
                        style: theme.textTheme.title
                            .copyWith(
                              color: slot.enabled ? c.text : c.textDisabled,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            )
                            .merge(layered.textStyle),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(FlagProperty('error', value: error, ifTrue: 'error'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A text field for a number, with buttons for less and more. The up and down
/// arrow keys change it too.
///
/// ```dart
/// LacquerNumberField(value: 20, min: 1, max: 200, onChanged: (value) {}, semanticLabel: 'Pages a day')
/// ```
class LacquerNumberField extends StatelessWidget {
  /// A number field with [value].
  const LacquerNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits = 0,
    this.width = 96,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
    this.errorText,
  });

  /// The number; null when there is none yet.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number; null has no limit.
  final double? min;

  /// The highest number; null has no limit.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// How many decimals it keeps.
  final int fractionDigits;

  /// The width of the field between the buttons.
  final double width;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  /// The error text under it; null when there is no error. In a [LacquerField],
  /// set the error of the field instead.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    if (errorText == null) return _field(context);
    // The field writes the message; the number inside it takes the error.
    return LacquerField(
      errorText: errorText,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Builder(builder: _field),
      ),
    );
  }

  Widget _field(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final side = theme.metrics.controlHeight;
    final height = lacquerGrownHeight(context, side);
    return RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      fieldBuilder: (context, field) {
        final layered = RawStyleOf([style, theme.textFieldStyle], field.states);
        final focused = field.states.contains(WidgetState.focused);
        final hovered = field.states.contains(WidgetState.hovered);
        // The well: [width] by a control's height, taller as its figures grow,
        // or the style's size.
        final box = lacquerSizeOf(layered, Size(width, height));
        final floor = layered.fixedSize == null && layered.maximumSize == null
            ? Size.zero
            : RawTapTargets.of(context).sizeOn();
        // The entry joins the field's node, which takes its value from it: the
        // number is heard once, with its name and its steps.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: LacquerSpacing.small),
          child: MouseRegion(
            cursor: enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? field.focusNode.requestFocus : null,
              child: ConstrainedBox(
                // A target's floor, as lacquerTarget keeps it, without the node
                // that one makes.
                constraints: BoxConstraints(
                  minWidth: floor.width,
                  minHeight: floor.height,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: SizedBox(
                    width: box.width,
                    child: LacquerSpringValue(
                      value: focused && enabled ? 1 : 0,
                      spring: LacquerMotion.of(context).focusSpring,
                      spatial: false,
                      builder: (context, focus, _) => LacquerSpringValue(
                        value: hovered && enabled && !focused ? 1 : 0,
                        spring: LacquerMotion.of(context).hoverSpring,
                        spatial: false,
                        builder: (context, hover, _) => LacquerWell(
                          focus: focus,
                          hover: hover,
                          error: field.states.contains(WidgetState.error),
                          enabled: enabled,
                          fill: layered.backgroundColor,
                          corners: layered.corners,
                          shape: layered.shape,
                          borderRadius: layered.borderRadius,
                          side: lacquerStateSide(layered, theme),
                          minHeight: box.height,
                          child: Padding(
                            padding:
                                layered.padding(Directionality.of(context)) ??
                                const EdgeInsets.symmetric(
                                  horizontal: LacquerSpacing.small,
                                ),
                            child: RawCapCenter(
                              capHeightFactor: lacquerCapHeightFactor,
                              child: LacquerEntryText(
                                controller: field.controller,
                                focusNode: field.focusNode,
                                style: theme.textTheme.body
                                    .copyWith(
                                      color: enabled ? c.text : c.textDisabled,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    )
                                    .merge(layered.textStyle),
                                minHeight: box.height,
                                enabled: enabled,
                                keyboardType: field.keyboardType,
                                inputFormatters: field.inputFormatters,
                                onEditingComplete: field.onEditingComplete,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      buttonBuilder: (context, button) => LacquerStateSprings(
        states: button.states,
        builder: (context, v, _) {
          final layered = RawStyleOf([
            style,
            theme.textFieldStyle,
          ], button.states);
          final off = button.states.contains(WidgetState.disabled);
          final look = lacquerButtonLook(
            theme,
            LacquerButtonKind.lacquer,
            off: off,
          );
          // A key as tall as the well beside it, taller as its figures grow.
          return SizedBox.square(
            dimension: height,
            child: Center(
              child: SizedBox.square(
                dimension: height,
                child: CustomPaint(
                  painter: LacquerPlatePainter(
                    LacquerPlate(
                      shape: lacquerShape(theme, RawCorner.small),
                      colors: c,
                      fill: look.fill,
                      edge: look.edge,
                      inlayInset: LacquerTheme.of(context).metrics.inlayInset,
                      inlay: look.inlay,
                      overlay: lacquerPlateOverlay(
                        v,
                        c.text,
                        metal: c.metal,
                        sheen: theme.ornament.polish,
                      ),
                      lines: look.lines,
                      linesT: v.focus,
                      linesInset: 4,
                      stroke: theme.stroke,
                    ),
                    Directionality.of(context),
                  ),
                  child: Transform.translate(
                    offset: Offset(0, v.press),
                    child: lacquerGlyph(
                      context,
                      button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                      size: layered.iconSize ?? 18,
                      color: off
                          ? c.textDisabled
                          : (layered.foregroundColor ?? look.ink),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: 1))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

// The lacquer panel a field's options float in.
Widget _optionPanel(BuildContext context, Widget list) => Padding(
  // As far from its field as a select's, on both sides: it may open upwards.
  padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.tight + 2),
  child: LacquerMenuReveal(
    animation: RawCombobox.animationOf(context),
    below: RawCombobox.sideOf(context) != RawPopoverSide.above,
    child: LacquerMenuPanel(child: LacquerFieldRows(child: list)),
  ),
);

// As the list of a LacquerSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = LacquerMotion.of(context).panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}

// Nothing matches.
Widget _nothing(BuildContext context) {
  final theme = LacquerTheme.of(context);
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: LacquerFieldRows.insetOf(
        context,
        menu: LacquerSpacing.medium,
      ),
      vertical: LacquerSpacing.medium,
    ),
    child: Text(
      RawWidgetsLocalizations.of(context).noResultsLabel,
      style: theme.textTheme.secondary,
    ),
  );
}

LacquerMenuRow _option(String label, Set<WidgetState> states) => LacquerMenuRow(
  label: Text(label),
  chosen: states.contains(WidgetState.selected),
  enabled: !states.contains(WidgetState.disabled),
  highlighted:
      states.contains(WidgetState.focused) ||
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed),
);

/// A text field with a list of matching options, which opens while typing.
/// Enter takes the highlighted option.
///
/// ```dart
/// const LacquerCombobox<String>(labelText: 'Genre', options: ['Essay', 'Fiction', 'Poetry'])
/// ```
class LacquerCombobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options], or with those that [search] finds.
  const LacquerCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.value,
    this.onSelected,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.requireSelection = false,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The options. The typed text filters them.
  final Iterable<T> options;

  /// Finds the options for a text, such as on a server, in place of filtering
  /// [options].
  final RawOptionSearch<T>? search;

  /// The option taken.
  final T? value;

  /// Called with the option that is selected.
  final ValueChanged<T>? onSelected;

  /// The text of an option; its `toString` when null.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be chosen; null means that all can.
  final bool Function(T option)? isOptionEnabled;

  /// Whether it can only hold an option, and not other text, when it loses the
  /// focus.
  final bool requireSelection;

  /// How long the user must stop typing before [search] runs; null runs it at
  /// once.
  final Duration? debounceDuration;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  final LacquerStyle? style;

  @override
  State<LacquerCombobox<T>> createState() => _LacquerComboboxState<T>();
}

class _LacquerComboboxState<T extends Object>
    extends State<LacquerCombobox<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'Combobox'));

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = widget.displayStringForOption ?? _words;
    final enabled = widget.enabled;
    return LacquerField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: enabled,
      focusNode: _focus,
      child: RawCombobox<T>(
        options: widget.options,
        search: widget.search,
        value: widget.value,
        onSelected: widget.onSelected,
        displayStringForOption: words,
        isOptionEnabled: widget.isOptionEnabled,
        requireSelection: widget.requireSelection,
        controller: widget.controller,
        focusNode: _focus,
        debounceDuration: widget.debounceDuration,
        // One lit row, as the select's menu: the pointer moves it and the
        // keys go on from there.
        highlightFollowsPointer: true,
        focusedByKeysOnly: true,
        semanticLabel: widget.semanticLabel ?? widget.labelText,
        fieldBuilder: (context, field) => LacquerEntryWell(
          controller: field.controller,
          focusNode: field.focusNode,
          style: widget.style,
          error:
              widget.errorText != null || RawInputDecorator.isErrorOf(context),
          hintText: widget.hintText,
          semanticLabel: widget.semanticLabel ?? widget.labelText,
          expanded: field.isOpen,
          enabled: enabled,
          onEditingComplete: field.submit,
          trailing: Padding(
            // Where a select's arrow and a date field's calendar stand: 12
            // from the end, of which the well gives the rest.
            padding: EdgeInsetsDirectional.only(
              end: math.max(0, 2 - theme.density.paddingDelta / 2),
            ),
            child: LacquerListArrow(
              open: field.isOpen,
              child: lacquerGlyph(
                context,
                RawGlyph.dropdown,
                size: 18,
                color: enabled ? c.textMuted : c.textDisabled,
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) =>
            _option(words(option), states),
        motion: _listMotion(context),
        surfaceBuilder: _optionPanel,
        emptyBuilder: _nothing,
        loadingBuilder: lacquerSearching,
        errorBuilder: lacquerSearchFailed,
      ),
    );
  }
}

/// A text field for several values, each shown as a tag. Backspace in the empty
/// field removes the last one.
///
/// ```dart
/// LacquerTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Essays', 'Poetry'], onChanged: setShelves)
/// ```
class LacquerTagInput<T extends Object> extends StatelessWidget {
  /// A field with [values].
  const LacquerTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.onCreate,
    this.displayStringForOption,
    this.isOptionEnabled,
    this.maxTags,
    this.debounceDuration,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// The tags, in order.
  final List<T> values;

  /// Called with the new tags; a disabled input ignores it.
  final ValueChanged<List<T>> onChanged;

  /// The options that are suggested while the user types.
  final Iterable<T> options;

  /// Finds the suggestions for a text, in place of filtering [options].
  final RawOptionSearch<T>? search;

  /// Makes a value from typed text, or returns null to refuse it. When null,
  /// only suggestions can be added.
  final T? Function(String text)? onCreate;

  /// The text of a value; its `toString` when null.
  final String Function(T value)? displayStringForOption;

  /// Whether a suggestion can be chosen; null means that all can.
  final bool Function(T option)? isOptionEnabled;

  /// The most tags; null has no limit.
  final int? maxTags;

  /// How long the user must stop typing before [search] runs; null runs it at
  /// once.
  final Duration? debounceDuration;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while there are no tags.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also uses `iconColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = displayStringForOption ?? _words;
    final pad = 14 + theme.density.paddingDelta / 2;
    final input = RawTagInput<T>(
      values: values,
      onChanged: enabled ? onChanged : (_) {},
      options: options,
      search: search,
      onCreate: onCreate,
      displayStringForOption: words,
      isOptionEnabled: isOptionEnabled,
      maxTags: maxTags,
      controller: controller,
      focusNode: focusNode,
      debounceDuration: debounceDuration,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      semanticLabel: semanticLabel ?? labelText,
      // The line: its whole slot takes a tap; alone in the well its words
      // stand where every field's do, beside tags it follows the last.
      fieldBuilder: (context, field) => ConstrainedBox(
        constraints: values.isEmpty
            ? const BoxConstraints(minWidth: 96)
            : const BoxConstraints(minWidth: 96, maxWidth: 168),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? field.focusNode.requestFocus : null,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: values.isEmpty
                  ? pad - LacquerSpacing.tight
                  : LacquerSpacing.small,
            ),
            child: SizedBox(
              height: lacquerGrownHeight(context, _tagSlot(theme)),
              child: RawCapCenter(
                capHeightFactor: lacquerCapHeightFactor,
                child: LacquerEntryText(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  style: theme.textTheme.body.copyWith(
                    color: enabled ? c.text : c.textDisabled,
                  ),
                  minHeight: lacquerGrownHeight(context, _tagSlot(theme)),
                  hintText: values.isEmpty ? hintText : null,
                  semanticLabel: semanticLabel,
                  expanded: field.isOpen,
                  enabled: enabled,
                  onEditingComplete: field.submit,
                ),
              ),
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) =>
          _option(words(option), states),
      tagBuilder: (context, value, tag) {
        final drawn = _Tag(label: words(value), tag: tag, enabled: enabled);
        return enabled ? tag.withRemoveTarget(drawn) : drawn;
      },
      motion: _listMotion(context),
      surfaceBuilder: _optionPanel,
      loadingBuilder: lacquerSearching,
      errorBuilder: lacquerSearchFailed,
      layoutBuilder: (context, tags, field) => _TagWell(
        enabled: enabled,
        error: errorText != null || RawInputDecorator.isErrorOf(context),
        style: style,
        tags: tags,
        field: field,
      ),
    );
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: input,
    );
  }
}

// A tag's slot, its plate in the middle: what a control's height leaves inside
// the well.
double _tagSlot(LacquerThemeData theme) => math.max(
  theme.metrics.chipHeight,
  theme.metrics.controlHeight - 2 * LacquerSpacing.tight,
);

class _TagWell extends StatefulWidget {
  const _TagWell({
    required this.enabled,
    required this.error,
    required this.style,
    required this.tags,
    required this.field,
  });

  final bool enabled;
  final bool error;
  final LacquerStyle? style;
  final List<Widget> tags;
  final Widget field;

  @override
  State<_TagWell> createState() => _TagWellState();
}

class _TagWellState extends State<_TagWell> {
  bool _focused = false;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final enabled = widget.enabled;
    final states = {
      if (!enabled) WidgetState.disabled,
      if (_focused) WidgetState.focused,
      if (widget.error) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: LacquerSpringValue(
          value: _focused && enabled ? 1 : 0,
          spring: LacquerMotion.of(context).focusSpring,
          spatial: false,
          builder: (context, focus, _) => LacquerSpringValue(
            value: _hover && enabled && !_focused ? 1 : 0,
            spring: LacquerMotion.of(context).hoverSpring,
            spatial: false,
            builder: (context, hover, _) => LacquerWell(
              focus: focus,
              hover: hover,
              error: widget.error,
              enabled: enabled,
              fill: layered.backgroundColor,
              corners: layered.corners,
              shape: layered.shape,
              borderRadius: layered.borderRadius,
              side: lacquerStateSide(layered, theme),
              minHeight: lacquerGrownHeight(
                context,
                theme.metrics.controlHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(LacquerSpacing.tight),
                child: RawChipGroup(
                  spacing: LacquerSpacing.tight,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [...widget.tags, widget.field],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A tag: a small lacquer plate strung with brass, its words and a key that
// removes it; the keys' focus raises two brass lines inside it.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.tag, required this.enabled});

  final String label;
  final RawTagDetails tag;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final style = theme.textTheme.secondary.copyWith(
      color: enabled ? c.text : c.textDisabled,
    );
    // The plate is a chip's height, taller with large text so its words
    // keep 4 clear above and below, never cut.
    final line = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = math.max(
      theme.metrics.chipHeight,
      line.height + 2 * LacquerSpacing.tight,
    );
    line.dispose();
    final look = lacquerButtonLook(
      theme,
      LacquerButtonKind.lacquer,
      off: !enabled,
    );
    final slot = _tagSlot(theme);
    return SizedBox(
      height: math.max(slot, height + slot - theme.metrics.chipHeight),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          SizedBox(
            height: height,
            child: LacquerSpringValue(
              value: tag.focused ? 1 : 0,
              spring: LacquerMotion.of(context).focusSpring,
              spatial: false,
              builder: (context, focus, child) => CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: lacquerShape(theme, RawCorner.extraSmall),
                    colors: c,
                    fill: look.fill,
                    edge: look.edge,
                    lines: c.accent,
                    linesT: focus,
                    linesInset: 4,
                    stroke: theme.stroke,
                  ),
                  Directionality.of(context),
                ),
                child: child,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: LacquerSpacing.medium,
                  end: slot - LacquerSpacing.tight,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  child: RawCapCenter(
                    capHeightFactor: lacquerCapHeightFactor,
                    child: Text(label, maxLines: 1, style: style),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            width: slot,
            child: RawButton(
              onPressed: enabled ? tag.onDeleted : null,
              semanticLabel: '${words.tagInputDeleteLabel} $label',
              excludeSemantics: true,
              builder: (context, states, _) => LacquerStateSprings(
                states: states,
                builder: (context, v, _) => Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: CustomPaint(
                      painter: LacquerPlatePainter(
                        LacquerPlate(
                          shape: lacquerShape(theme, RawCorner.extraSmall),
                          colors: c,
                          overlay: lacquerPlateOverlay(
                            v,
                            c.text,
                            metal: c.metal,
                            sheen: theme.ornament.polish,
                          ),
                          lines: c.accent,
                          linesT: v.focus,
                          linesInset: 2,
                          stroke: theme.stroke,
                        ),
                        Directionality.of(context),
                      ),
                      child: lacquerGlyph(
                        context,
                        RawGlyph.close,
                        size: 14,
                        color: enabled ? c.textMuted : c.textDisabled,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An area for adding files, with the chosen ones listed below.
///
/// Your app opens the file picker in [onChoose]. If it also accepts dropped
/// files, set [dragging] while one is over the area.
///
/// ```dart
/// LacquerFileDrop(labelText: 'Cover', hintText: 'A JPEG or PNG, up to 5 MB', chooseLabel: const Text('Choose a file'), onChoose: pickCover)
/// ```
class LacquerFileDrop extends StatelessWidget {
  /// A file drop.
  const LacquerFileDrop({
    super.key,
    required this.onChoose,
    required this.chooseLabel,
    this.files = const [],
    this.onRemove,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.icon,
    this.dragging = false,
    this.style,
  });

  /// Called when the button is pressed, to open your app's file picker; null
  /// disables it.
  final VoidCallback? onChoose;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of a file to remove; null leaves out the button.
  final ValueChanged<int>? onRemove;

  /// The label above it.
  final String? labelText;

  /// What it says inside, such as the kinds of files it takes.
  final String? hintText;

  /// The label of the button.
  final Widget chooseLabel;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The icon; one for uploading when null.
  final Widget? icon;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// Its style. Of the theme it takes only `side` of
  /// [LacquerThemeData.textFieldStyle].
  ///
  /// Doesn't use `shape`, `borderRadius` and `corners`. Also uses `iconColor`
  /// and `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final enabled = onChoose != null;
    // Its own error, or the error of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final look = RawStyleOf(
      [style],
      {if (!enabled) WidgetState.disabled, if (wrong) WidgetState.error},
    );
    final side = lacquerStateSide(
      RawStyleOf([style, theme.textFieldStyle], look.states),
      theme,
    );
    // Its own sideColor goes before the theme's side.
    final own = enabled && !wrong && look.side == null ? look.sideColor : null;
    final words = RawWidgetsLocalizations.of(context);
    final lit = dragging && enabled && !wrong;
    return LacquerField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      mergeSemantics: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          lacquerSized(
            look,
            CustomPaint(
              painter: _DashedRim(
                color:
                    own ??
                    side?.color ??
                    look.sideColor ??
                    // In error the dashes take the danger lacquer, as a
                    // field's border does.
                    (!enabled
                        ? c.line
                        : wrong
                        ? c.danger
                        : c.metal.withValues(alpha: lit ? 1 : 0.7)),
                fill: look.backgroundColor ?? (enabled ? c.sunk : c.disabled),
                stroke: side?.style == BorderStyle.none
                    ? 0
                    : (side?.width ?? theme.stroke) * (lit ? 1.5 : 1),
                radius: theme.shapeScheme.corners.small,
              ),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(LacquerSpacing.large),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: look.iconSize ?? 24,
                        color:
                            look.iconColor ??
                            (enabled ? c.accent : c.textDisabled),
                      ),
                      child: icon ?? lacquerGlyph(context, RawGlyph.upload),
                    ),
                    if (hintText != null) ...[
                      const SizedBox(height: LacquerSpacing.small),
                      Text(
                        hintText!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.secondary
                            .copyWith(
                              color:
                                  look.foregroundColor ??
                                  (enabled ? c.textMuted : c.textDisabled),
                            )
                            .merge(look.textStyle),
                      ),
                    ],
                    const SizedBox(height: LacquerSpacing.medium),
                    LacquerButton(
                      onPressed: onChoose,
                      icon: lacquerGlyph(context, LacquerGlyph.browse),
                      child: chooseLabel,
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (final (i, name) in files.indexed)
            Padding(
              padding: const EdgeInsets.only(top: LacquerSpacing.small),
              child: Row(
                children: [
                  lacquerGlyph(
                    context,
                    LacquerGlyph.file,
                    size: look.iconSize ?? 18,
                    color: c.textMuted,
                  ),
                  const SizedBox(width: LacquerSpacing.small),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body,
                    ),
                  ),
                  if (onRemove != null)
                    LacquerIconButton(
                      icon: lacquerGlyph(context, RawGlyph.close),
                      semanticLabel: '${words.tagInputDeleteLabel} $name',
                      onPressed: () => onRemove!(i),
                      style: const LacquerStyle(
                        iconSize: WidgetStatePropertyAll(16),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('files', files.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _DashedRim extends CustomPainter {
  const _DashedRim({
    required this.color,
    required this.fill,
    required this.stroke,
    required this.radius,
  });

  final Color color;
  final Color fill;
  final double stroke;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(stroke / 2),
      Radius.circular(radius),
    );
    canvas.drawRRect(r, Paint()..color = fill);
    if (stroke <= 0) return;
    final rim = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    for (final metric in (Path()..addRRect(r)).computeMetrics()) {
      const dash = 6.0, gap = 4.0;
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), rim);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRim old) =>
      old.color != color ||
      old.fill != fill ||
      old.stroke != stroke ||
      old.radius != radius;
}
