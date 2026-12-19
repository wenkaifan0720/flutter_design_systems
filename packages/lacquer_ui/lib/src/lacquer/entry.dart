/// Lacquer's other fields: a text area, a search, a password, a field with
/// add-ons, a one-time code, a number between two plates, a combobox, tags
/// in a well and a place to drop a file.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart';
import 'fonts.dart';
import 'button_look.dart';
import 'corners.dart';
import 'entry_well.dart';
import 'plate.dart';
import 'spring_value.dart';
import 'states.dart';
import 'ornaments.dart';
import 'text_field.dart';
import 'theme.dart';

String _words(Object option) => option.toString();

/// Owns a controller and a focus node when the caller gives none.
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

/// A field for a few lines of text: the text field's well, growing from
/// [minLines] as the text runs on.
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
    this.style,
  }) : assert(minLines > 0);

  /// Its text; the area makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it; the seal stands at its end.
  final String? errorText;

  /// Called as its text changes.
  final ValueChanged<String>? onChanged;

  /// In a `RawForm`: what is wrong with its text, or null.
  final FormFieldValidator<String>? validator;

  /// In a `RawForm`: called with its text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be read and copied but not changed.
  final bool readOnly;

  /// The lines it shows while empty.
  final int minLines;

  /// The most lines it grows to before it scrolls; null: any.
  final int? maxLines;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// A search: the text field's well with a lens at its start and a key at
/// its end that clears it once it holds text.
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

  /// Its text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What the empty field says; null: "Search".
  final String? hintText;

  /// Called as the query changes, and with '' when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its name to a screen reader; null: [hintText].
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
    return LacquerTextField(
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
                style: const LacquerStyle(iconSize: WidgetStatePropertyAll(18)),
              ),
      ),
    );
  }
}

/// A password: the text field's well with a key at its end that shows and
/// hides the text, the caret staying where it was.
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

  /// Its text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Called as the password changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// In a `RawForm`: what is wrong with the password, or null.
  final FormFieldValidator<String>? validator;

  /// In a `RawForm`: called with the password when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// Whether it takes input.
  final bool enabled;

  /// What autofill may offer: a password by default; give
  /// [AutofillHints.newPassword] where one is made.
  final Iterable<String> autofillHints;

  /// Whether a shown password hides again when the focus leaves it.
  final bool hideOnBlur;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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

/// A field with its add-ons, one control: text at the well's start or end
/// behind a brass hairline (https://, pages, min), or a glyph or a key.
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

  /// Its text; the field makes its own when null.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Text at the well's start, behind a hairline (https://).
  final String? prefixText;

  /// Text at the well's end, behind a hairline (pages, min).
  final String? suffixText;

  /// A widget at the well's start, behind a hairline, in the add-on's
  /// text; wins over [prefixText].
  final Widget? prefix;

  /// A widget at the well's end, behind a hairline, in the add-on's text;
  /// wins over [suffixText].
  final Widget? suffix;

  /// A glyph at the start, inside the well.
  final Widget? leading;

  /// A glyph or a key at the end, inside the well.
  final Widget? trailing;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// What its input passes through.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as its text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// In a `RawForm`: what is wrong with its text, or null.
  final FormFieldValidator<String>? validator;

  /// In a `RawForm`: called with its text when the form saves.
  final FormFieldSetter<String>? onSaved;

  /// Whether it takes input.
  final bool enabled;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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

/// A one-time code: a sunk well for each character, the brass band of
/// focus in the next one to fill. Paste fills them all; a wrong code sets
/// the vermilion seal after the last.
///
/// ```dart
/// LacquerOtpField(length: 6, onCompleted: (code) {})
/// ```
class LacquerOtpField extends StatelessWidget {
  /// A code of [length] characters.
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

  /// How many characters.
  final int length;

  /// The code, for a caller that reads or sets it.
  final RawOtpController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the whole code once every well is filled.
  final ValueChanged<String>? onCompleted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the code was wrong: the seal stands after the last well.
  final bool error;

  /// Whether the characters are hidden.
  final bool obscureText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its name to a screen reader; null reads
  /// [RawWidgetsLocalizations.oneTimeCodeLabel], "One-time code" in English,
  /// in the app's language.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` the wells,
  /// `textStyle` the characters.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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

/// A number between two lacquer plates: − and + stand either side of the
/// well it is typed in. Up and Down step it from the keyboard; a plate held
/// repeats.
///
/// ```dart
/// LacquerNumberField(value: 20, min: 1, max: 200, onChanged: (value) {}, semanticLabel: 'Pages a day')
/// ```
class LacquerNumberField extends StatelessWidget {
  /// A number field at [value].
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

  /// The number; null for none yet.
  final double? value;

  /// Called with the new number; null turns the field off.
  final ValueChanged<double?>? onChanged;

  /// The least it may be.
  final double? min;

  /// The most it may be.
  final double? max;

  /// How far a plate or an arrow moves it.
  final double step;

  /// The places after the point it keeps.
  final int fractionDigits;

  /// The well's width between the plates.
  final double width;

  /// Its text, when the caller reads or sets them.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its name to a screen reader.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` the well,
  /// `foreground` the plates' glyphs.
  ///
  /// Also `padding` the space inside it; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  /// What is wrong, under the field after the seal glyph, as a [LacquerField]
  /// writes it: the seal is set at the well's end, as a text field's, and the
  /// number is heard as invalid. Inside a [LacquerField], leave it null and
  /// give the field the error.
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
    const side = 48.0;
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
        // The well: [width] by 48, taller as its figures grow, or the style's
        // size.
        final box = lacquerSizeOf(layered, Size(width, height));
        // The field's node takes its value from here; the entry's own node is
        // merged into the well, so it stands as tall as the well under a
        // screen reader's finger as under a pointer.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: LacquerSpacing.small),
          child: ListenableBuilder(
            listenable: field.controller,
            builder: (context, child) =>
                Semantics(value: field.controller.text, child: child),
            child: MouseRegion(
              cursor: enabled
                  ? SystemMouseCursors.text
                  : SystemMouseCursors.basic,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: enabled ? field.focusNode.requestFocus : null,
                child: lacquerTarget(
                  layered,
                  SizedBox(
                    width: box.width,
                    child: MergeSemantics(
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
                                        color: enabled
                                            ? c.text
                                            : c.textDisabled,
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
          // A key as tall as the well beside it (48, taller as its figures
          // grow): a control-height key stood 4 short of it.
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
Widget _optionPanel(BuildContext context, Widget list) =>
    LacquerMenuPanel(child: list);

// Nothing matches.
Widget _nothing(BuildContext context) {
  final theme = LacquerTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(LacquerSpacing.medium),
    child: Text(
      RawWidgetsLocalizations.of(context).noResultsLabel,
      style: theme.textTheme.secondary,
    ),
  );
}

// A search on its way: the spinner and its word.
Widget _searching(BuildContext context) {
  final theme = LacquerTheme.of(context);
  return Padding(
    padding: const EdgeInsets.all(LacquerSpacing.medium),
    child: Row(
      children: [
        const ExcludeSemantics(child: LacquerSpinner(size: 16)),
        const SizedBox(width: LacquerSpacing.small),
        Flexible(
          child: Text(
            RawWidgetsLocalizations.of(context).loadingLabel,
            style: theme.textTheme.secondary,
          ),
        ),
      ],
    ),
  );
}

// A search that failed: what happened, and Try again as an option row, lit
// while the keys are on it (the focus stays in the field).
Widget _failed(BuildContext context, RawSearchError error) {
  final theme = LacquerTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          LacquerSpacing.medium,
          LacquerSpacing.medium,
          LacquerSpacing.medium,
          LacquerSpacing.small,
        ),
        child: Text(
          words.searchFailedMessage,
          style: theme.textTheme.secondary,
        ),
      ),
      Semantics(
        button: true,
        label: words.retryButtonLabel,
        onTap: error.retry,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: error.retry,
            child: LacquerMenuRow(
              label: Text(words.retryButtonLabel),
              highlighted: error.focused,
            ),
          ),
        ),
      ),
    ],
  );
}

LacquerMenuRow _option(String label, Set<WidgetState> states) => LacquerMenuRow(
  label: Text(label),
  chosen: states.contains(WidgetState.selected),
  enabled: !states.contains(WidgetState.disabled),
  highlighted:
      states.contains(WidgetState.focused) ||
      states.contains(WidgetState.pressed),
);

/// A field that suggests as you type: the text field's well with the
/// options in a lacquer panel under it, as wide as the field. The pointer
/// and the keys light one row; Enter takes it and keeps the focus in the
/// field.
///
/// ```dart
/// const LacquerCombobox<String>(labelText: 'Genre', options: ['Essay', 'Fiction', 'Poetry'])
/// ```
class LacquerCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options] or [search].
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

  /// The options, filtered by the text typed.
  final Iterable<T> options;

  /// Finds the options for a query itself (a server's search), in place of
  /// filtering [options].
  final RawOptionSearch<T>? search;

  /// The option taken.
  final T? value;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// An option's text; null: its `toString`.
  final String Function(T option)? displayStringForOption;

  /// Whether an option can be taken; null: all can.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the field must hold an option's text when it loses the focus.
  final bool requireSelection;

  /// How long the typing rests before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// Its text, when the caller reads or sets them.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it is empty.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Its name to a screen reader; null: [labelText].
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.textFieldStyle].
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`
  /// or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
          trailing: AnimatedRotation(
            turns: field.isOpen ? 0.5 : 0,
            duration: const Duration(milliseconds: 180),
            child: lacquerGlyph(
              context,
              RawGlyph.dropdown,
              size: 18,
              color: enabled ? c.textMuted : c.textDisabled,
            ),
          ),
        ),
        optionBuilder: (context, option, states) =>
            _option(words(option), states),
        surfaceBuilder: _optionPanel,
        emptyBuilder: _nothing,
        loadingBuilder: _searching,
        errorBuilder: _failed,
      ),
    );
  }
}

/// Values chosen as tags in one well: each a small lacquer plate with a key
/// that removes it, and a line after them that suggests and makes more.
/// Backspace on an empty line takes the last tag.
///
/// ```dart
/// LacquerTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Essays', 'Poetry'], onChanged: setShelves)
/// ```
class LacquerTagInput<T extends Object> extends StatelessWidget {
  /// A tag input over [values].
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

  /// Suggestions, filtered by the text typed.
  final Iterable<T> options;

  /// Finds the suggestions for a query itself.
  final RawOptionSearch<T>? search;

  /// Makes a tag of typed text, or null to refuse them; null: only
  /// suggestions become tags.
  final T? Function(String text)? onCreate;

  /// A value's text; null: its `toString`.
  final String Function(T value)? displayStringForOption;

  /// Whether a suggestion can be taken; null: all can.
  final bool Function(T option)? isOptionEnabled;

  /// The most tags it holds; null: any.
  final int? maxTags;

  /// How long the typing rests before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// The line's text, when the caller reads or sets them.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// What it asks for, over it.
  final String? labelText;

  /// Text shown while it holds no tag.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Its name to a screen reader; null: [labelText].
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.textFieldStyle]: `fill` the well.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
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
              height: lacquerGrownHeight(context, _tagSlot),
              child: RawCapCenter(
                capHeightFactor: lacquerCapHeightFactor,
                child: LacquerEntryText(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  style: theme.textTheme.body.copyWith(
                    color: enabled ? c.text : c.textDisabled,
                  ),
                  minHeight: lacquerGrownHeight(context, _tagSlot),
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
      tagBuilder: (context, value, tag) =>
          _Tag(label: words(value), tag: tag, enabled: enabled),
      surfaceBuilder: _optionPanel,
      loadingBuilder: _searching,
      errorBuilder: _failed,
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

// A tag's slot: a finger's height, the plate in its middle.
const double _tagSlot = 40;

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
              minHeight: lacquerGrownHeight(context, 48),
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
      LacquerTheme.of(context).metrics.chipHeight,
      line.height + 2 * LacquerSpacing.tight,
    );
    line.dispose();
    final look = lacquerButtonLook(
      theme,
      LacquerButtonKind.lacquer,
      off: !enabled,
    );
    return SizedBox(
      height: math.max(
        _tagSlot,
        height + _tagSlot - LacquerTheme.of(context).metrics.chipHeight,
      ),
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
                padding: const EdgeInsetsDirectional.only(
                  start: LacquerSpacing.medium,
                  end: _tagSlot - LacquerSpacing.tight,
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
            width: _tagSlot,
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

/// A place to drop a file: a sunk well ruled with a dashed brass border, a
/// glyph, what it takes, and a plate that opens the app's own picker. The
/// files chosen stand under it, each with a key that removes it.
///
/// Picking a file is the app's (`file_selector` or its platform's): the
/// well calls [onChoose] and shows the names the app gives back. An app that
/// takes drops sets [dragging] while a file is over the well, and its brass
/// rule comes up whole and heavier.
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

  /// Called when the plate is pressed: open the picker. Null turns it off.
  final VoidCallback? onChoose;

  /// The names of the files chosen.
  final List<String> files;

  /// Called with a file's place in [files] when its key is pressed; null:
  /// the files show no key.
  final ValueChanged<int>? onRemove;

  /// What it asks for, over it.
  final String? labelText;

  /// What it takes (kinds, sizes), inside the well.
  final String? hintText;

  /// The plate's text (`Choose a file`): what the app's picker does, the
  /// app's own, as a button's are.
  final Widget chooseLabel;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// The glyph in the well: the theme's upload glyph when null.
  final Widget? icon;

  /// Whether a dragged file is over the well: its dashed brass rule comes
  /// up to full strength and half again as heavy, until the file leaves or
  /// is let go. A well that is off, or wrong, keeps its rule.
  final bool dragging;

  /// Overrides for the well at its states (disabled without [onChoose]): `fill`
  /// its background, `edge` its dashed border, `iconColor` its glyph, `foreground` and
  /// `textStyle` its hint.
  ///
  /// Also `padding` the space inside it; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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
    final side = !enabled || wrong
        ? lacquerStateSide(
            RawStyleOf([style, theme.textFieldStyle], look.states),
            theme,
          )
        : null;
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
