import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap.dart';
import '../../chrome_metrics.dart';
import '../../editing.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/field_words.dart';
import '../../parts/bare_field.dart';
import '../../parts/face.dart';
import '../../internal/in_field.dart';
import '../pressable/pressable.dart';
import '../../parts/field_owner.dart';
import '../../parts/hit_slop.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../actions/actions.dart' show FrostedButtonGroup;
import '../forms/forms.dart';
import '../icon-button/round_button.dart';
import '../choices/choices.dart'
    show FrostedCheckboxGroup, FrostedChoices, FrostedRadioGroup, FrostedRating;
import '../color_picker/color_picker.dart' show FrostedColorPicker;
import '../controls/controls.dart'
    show
        FrostedFilterChipGroup,
        FrostedIconPicker,
        FrostedSegmentedButton,
        FrostedSwitch;
import '../../parts/dim.dart';
import '../slider/slider.dart' show FrostedSlider;
import '../toggle/toggle.dart' show FrostedToggleGroup;
import '../../parts/styled.dart';
import '../../parts/words.dart';

// ---------------------------------------------------------------------------
// Password field
// ---------------------------------------------------------------------------

/// A [FrostedTextField] for a password, with a button at the end that shows and hides it. With [newPassword] the
/// platform can suggest a new one.
///
/// ```dart
/// FrostedPasswordField(labelText: 'Password', value: password, onChanged: (v) => setState(() => password = v))
/// ```
class FrostedPasswordField extends StatelessWidget {
  /// A field for a password.
  const FrostedPasswordField({
    this.labelText,
    this.label,
    this.value,
    this.onChanged,
    this.onSubmitted,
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
    this.newPassword = false,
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

  /// The password, when your app keeps it.
  final String? value;

  /// Called when the password changes.
  final ValueChanged<String>? onChanged;

  /// Called at Enter.
  final ValueChanged<String>? onSubmitted;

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

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// Whether it is for a new password.
  final bool newPassword;

  /// Its style, over [FrostedComponentThemes.textField].
  ///
  /// Doesn't use `iconColor`, `shadows` and `depth`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    return RawPasswordReveal(
      focusNode: focusNode,
      showLabel: RawWidgetsLocalizations.of(context).showPasswordLabel,
      hideLabel: RawWidgetsLocalizations.of(context).hidePasswordLabel,
      builder: (context, password) => FrostedTextField(
        style: style,
        labelText: labelText,
        label: label,
        value: value,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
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
        obscureText: password.obscured,
        keyboardType: TextInputType.visiblePassword,
        autofillHints: [
          newPassword ? AutofillHints.newPassword : AutofillHints.password,
        ],
        trailing: FrostedIconButton(
          FrostedGlyph(password.obscured ? RawGlyph.reveal : RawGlyph.conceal),
          semanticLabel: password.toggleLabel,
          size: FrostedIconButtonSize.small,
          onPressed: enabled ? password.toggle : null,
        ),
      ),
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
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        FlagProperty('newPassword', value: newPassword, ifTrue: 'newPassword'),
      );
  }
}

// ---------------------------------------------------------------------------
// Input group
// ---------------------------------------------------------------------------

/// A text field with a [prefix] and a [suffix] inside it, as "https://" or a unit. A press on them puts the cursor into
/// the text.
///
/// The field and what is in it are always written from left to right.
///
/// ```dart
/// FrostedInputGroup(labelText: 'Website', prefix: Text('https://'), suffix: Text('.com'), value: site, onChanged: (v) => setState(() => site = v))
/// ```
class FrostedInputGroup extends StatefulWidget {
  /// A field with a [prefix] and a [suffix].
  const FrostedInputGroup({
    this.labelText,
    this.label,
    this.prefix,
    this.suffix,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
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

  /// What is at the start of the field.
  final Widget? prefix;

  /// What is at the end of the field.
  final Widget? suffix;

  /// The text, when your app keeps it.
  final String? value;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Called at Enter.
  final ValueChanged<String>? onSubmitted;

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

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The type of the on-screen keyboard.
  final TextInputType? keyboardType;

  /// Change or refuse what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Its style, over [FrostedComponentThemes.form], for its surface, its size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedInputGroup> createState() => _FrostedInputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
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
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      );
  }
}

class _FrostedInputGroupState extends State<FrostedInputGroup>
    with FrostedFieldOwner<FrostedInputGroup> {
  @override
  TextEditingController? controllerOf(FrostedInputGroup w) => w.controller;

  @override
  String? valueOf(FrostedInputGroup w) => w.value;

  @override
  FocusNode? focusNodeOf(FrostedInputGroup w) => w.focusNode;

  // The style of the text field, which has the same height as this field.
  FrostedStyleLayers _well(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedStyleLayers(
      null,
      t.components.textField,
      const <WidgetState>{},
      t,
    );
  }

  Widget _addOn(BuildContext context, Widget child, {required bool start}) {
    final t = context.frostedTheme;
    final hairline = BorderSide(color: t.colorScheme.border);
    final well = _well(context);
    final high = math.max(
      well.constraintsOr(frostedFieldHeight(context)).minHeight,
      FrostedBreakpoints.hitTargetOf(context),
    );
    // The same space beside a button with a surface as above it, however large
    // the area is that can be pressed and however wide the field's border.
    final button = frostedFieldEnd(context, child, high);
    final outer = button == null
        ? FrostedChromeMetrics.fieldInset
        : math.max(0.0, button.end - (well.at(const {}).side?.width ?? 0));
    final inner = button == null
        ? FrostedChromeMetrics.fieldInset
        : math.max(0.0, button.end - button.air);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.glass.tint,
        border: BorderDirectional(
          end: start ? hairline : BorderSide.none,
          start: start ? BorderSide.none : hairline,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: start ? outer : inner,
          end: start ? inner : outer,
        ),
        child: Center(
          widthFactor: 1,
          child: DefaultTextStyle.merge(
            style: t.textTheme.bodyLarge
                .line(19.2)
                .c(t.colorScheme.textSecondary),
            child: IconTheme.merge(
              data: IconThemeData(
                size: FrostedIconSize.i18,
                color: t.colorScheme.textTertiary,
              ),
              child: FrostedInField(
                most: high - 8,
                child: FrostedTargetSide(
                  alignment: start
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [widget.style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final fw = FrostedFieldLabels(
      label: widget.label,
      labelText: widget.labelText,
      helper: widget.helper,
      helperText: widget.helperText,
      error: widget.error,
      errorText: widget.errorText,
    );
    return RawInputDecorator(
      labelText: fw.labelPlainText,
      helperText: fw.helperPlainText,
      errorText: fw.errorPlainText,
      isError: fw.hasError,
      enabled: widget.enabled,
      focusNode: fieldFocus,
      builder: fw.builder(frostedFieldColumn),
      child: RawInputGroup(
        focusNode: fieldFocus,
        enabled: widget.enabled,
        isError: fw.hasError,
        // At least the field's height, growing with larger text; the
        // add-ons stand as tall as the well, the line on its centre.
        builder: (context, states, child) => frostedFieldFloor(
          context,
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: _well(context)
                  .constraintsOr(frostedFieldHeight(context))
                  .minHeight,
            ),
            child: FrostedWell(
              focused: states.contains(WidgetState.focused),
              error: states.contains(WidgetState.error),
              enabled: widget.enabled,
              child: child,
            ),
          ),
        ),
        child: RawClipRRect(
          borderRadius: BorderRadius.circular(
            t.corner(RawCorner.medium, FrostedCorners.r12),
          ),
          // The well reads left to right in any language, as the amount
          // well does: its add-ons are a value's parts (https:// and .com,
          // a currency, a unit). Under a right-to-left page the website
          // would read "com. | example | //:https".
          child: Directionality(
            textDirection: TextDirection.ltr,
            // The line answers taps from the well's top to its bottom.
            child: IntrinsicHeight(
              child: FrostedFieldLineBox(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.prefix case final prefix?)
                      _addOn(context, prefix, start: true),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: FrostedChromeMetrics.fieldInset,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FrostedBareField(
                            autofocus: widget.autofocus,
                            controller: fieldController,
                            focusNode: fieldFocus,
                            labelText: fw.labelPlainText,
                            ownNode: false,
                            hintText: widget.hintText,
                            hint: widget.hint,
                            enabled: widget.enabled,
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                            keyboardType: widget.keyboardType,
                            inputFormatters: widget.inputFormatters,
                          ),
                        ),
                      ),
                    ),
                    if (widget.suffix case final suffix?)
                      _addOn(context, suffix, start: false),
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

// ---------------------------------------------------------------------------
// One-time code
// ---------------------------------------------------------------------------

/// A field for a one-time code, with a box for each of its [length] characters. A paste, the code from a message and
/// Backspace work as in one field.
///
/// [onCompleted] is called when all boxes are full.
///
/// ```dart
/// FrostedInputOtp(labelText: 'Code from your text', onCompleted: verify)
/// ```
class FrostedInputOtp extends StatelessWidget {
  /// A field for a code of [length] characters.
  const FrostedInputOtp({
    this.length = 6,
    this.labelText,
    this.label,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.controller,
    this.focusNode,
    this.errorText,
    this.error,
    this.helperText,
    this.helper,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.keyboardType = TextInputType.number,
    this.inputFormatters = const [],
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.style,
    super.key,
  }) : assert(length > 0, 'A code has at least one digit.');

  /// How many characters the code has.
  final int length;

  /// The label above the boxes. Without one a screen reader reads "One-time code".
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when all boxes are full.
  final ValueChanged<String>? onCompleted;

  /// Called with the code at the action button of the on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Change or refuse what is typed or pasted, before the code gets it.
  final List<TextInputFormatter> inputFormatters;

  /// What the platform can fill in, as the code from a message.
  final Iterable<String> autofillHints;

  /// The controller of the code; null uses its own.
  final RawOtpController? controller;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// The error message below it; null for none.
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// The help text below it.
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// Whether the characters are shown as dots.
  final bool obscureText;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// The type of the on-screen keyboard: digits, or [TextInputType.text] for letters too.
  final TextInputType keyboardType;

  /// Its style, for the boxes, also in the state `focused` for the next one.
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final shownError = error ?? (errorText == null ? null : Text(errorText!));
    final shownHelper =
        helper ?? (helperText == null ? null : Text(helperText!));
    final shownLabel = label ?? (labelText == null ? null : Text(labelText!));
    // Off, the code's label, boxes and words dim once, as one thing.
    return RawErrorAnnouncer(
      errorText: errorText ?? frostedPlainText(error),
      child: FrostedDim(
        off: !enabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedChromeMetrics.fieldLabelGap,
              children: [
                if (shownLabel != null) FrostedFieldLabel(shownLabel),
                FrostedPointerHover(
                  builder: (context, pointed) => RawOtpField(
                    length: length,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    onCompleted: onCompleted,
                    onSubmitted: onSubmitted,
                    autofocus: autofocus,
                    enabled: enabled,
                    isError: shownError != null,
                    obscureText: obscureText,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    autofillHints: autofillHints,
                    textDirection: Directionality.of(context),
                    semanticLabel:
                        labelText ??
                        frostedPlainText(label) ??
                        words.oneTimeCode,
                    contextMenuBuilder: (context, anchors, items) =>
                        FrostedTextContextMenu(
                          anchors: anchors,
                          buttonItems: items,
                        ),
                    // The boxes keep their size while they fit; a column narrower
                    // than the code shrinks the row whole.
                    layoutBuilder: (context, slots) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: FrostedSpacing.s8,
                        children: slots,
                      ),
                    ),
                    slotBuilder: (context, slot) {
                      final lit = slot.active && slot.focused;
                      final s = FrostedStyleLayers(
                        style,
                        const FrostedStyle(),
                        {if (lit) WidgetState.focused},
                        t,
                      );
                      final r = t.corner(RawCorner.medium, FrostedCorners.r12);
                      final cut = s.given(FrostedCorners.small, own: r);
                      // 48 wide, at least 56 tall (larger text grows it), the figure
                      // on its centre by alignment.
                      // A style's size: its width and height, else 48 wide.
                      final room = s.constraintsOr(56);
                      final box = ConstrainedBox(
                        constraints: room.minWidth > 0 || room.hasBoundedWidth
                            ? room
                            : room.copyWith(minWidth: 48, maxWidth: 48),
                        // Each box is a well, as every field is (FrostedWell): recessed
                        // glass a step darker than what holds it, its rim the well's
                        // light one. The next box clears as a focused field does; a
                        // wrong one says so in the message under the boxes.
                        // Under a resting pointer the boxes clear a little and take
                        // the pointer's step, as a well does: one field, so all of
                        // them but the one already lit.
                        child: FrostedCleared(
                          level: lit
                              ? 1
                              : pointed && enabled
                              ? FrostedClearing.hover
                              : 0,
                          lit: lit
                              ? 1
                              : pointed && enabled
                              ? .5
                              : 0,
                          outline:
                              cut ??
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(r),
                                ),
                              ),
                          child: FrostedGlass(
                            material: FrostedMaterial.well,
                            radius: BorderRadius.circular(r),
                            shape: cut,
                            color: s.fill,
                            ring: s.side != null
                                ? null
                                : s.edge ?? frostedLitEdge(t, t.controlEdge),
                            edge: s.side?.color,
                            edges: s.side != null
                                ? EdgeInsets.all(s.side!.width)
                                : const EdgeInsets.all(FrostedStrokes.heavy),
                            shadows: s.lift(const <BoxShadow>[]),
                            padding:
                                s.paddingIn(Directionality.of(context)) ??
                                EdgeInsets.zero,
                            child: Center(
                              child: slot.character.isEmpty
                                  ? (lit
                                        ? Container(
                                            width: FrostedStrokes.heavy,
                                            height: 24,
                                            color: t.colorScheme.accent,
                                          )
                                        : null)
                                  : Text(
                                      slot.obscured ? '•' : slot.character,
                                      style: s.resolveTextStyle(
                                        t.textTheme.amount.c(
                                          t.colorScheme.textPrimary,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                      return FrostedDim(off: !slot.enabled, child: box);
                    },
                  ),
                ),
              ],
            ),
            // The help or what is wrong eases in under the boxes.
            FrostedHintSlot(
              gap: FrostedChromeMetrics.fieldLabelGap,
              child: switch ((shownError, shownHelper)) {
                (final error?, _) => FrostedErrorText(
                  key: const ValueKey<bool>(true),
                  child: frostedText(context, error, const TextStyle()),
                ),
                (null, final helper?) => FrostedFieldHint(
                  helper,
                  key: const ValueKey<bool>(false),
                ),
                (null, null) => null,
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onCompleted',
          onCompleted,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: const [AutofillHints.oneTimeCode],
        ),
      )
      ..add(
        DiagnosticsProperty<RawOtpController>(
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
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscure'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: TextInputType.number,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Form field
// ---------------------------------------------------------------------------

/// A label, a help text and an error message for a control that has none of its own, such as a slider, a switch or a
/// row of chips. [FrostedTextField] and the other fields have theirs.
///
/// A screen reader reads the control with the label, "required" when it is [required], and the help text or the error
/// message. An error is read when it appears.
///
/// ```dart
/// FrostedFormField(labelText: 'Notify me', helperText: 'Pick at least one', child: Row(children: [chipA, chipB]))
/// ```
class FrostedFormField extends StatelessWidget {
  /// A label and a help text for [child].
  const FrostedFormField({
    required this.child,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    this.style,
    super.key,
  });

  /// The control.
  final Widget child;

  /// Whether [child] is one control, to which a screen reader gives the name of the field, or a group whose controls
  /// keep names of their own.
  ///
  /// Null decides by [child]: Frosted's groups are a group, and so are several controls in a row, a column or a wrap. A
  /// group that already has the name of the label is read once.
  final bool? mergeSemantics;

  static bool _isGroup(Widget w) => switch (w) {
    FrostedSegmentedButton() ||
    FrostedRadioGroup() ||
    FrostedCheckboxGroup() ||
    FrostedChoices() ||
    FrostedToggleGroup() ||
    FrostedButtonGroup() ||
    FrostedFilterChipGroup() ||
    FrostedNumberField() ||
    FrostedColorPicker() ||
    FrostedIconPicker() ||
    Flex() ||
    Wrap() => true,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _isGroup(child),
    _ => false,
  };

  // The name a control or a group gives its own node, seen through the same
  // wrappers.
  static String? _ownName(Widget w) => switch (w) {
    FrostedSlider(:final semanticLabel) => semanticLabel,
    FrostedSwitch(:final semanticLabel) => semanticLabel,
    FrostedRating(:final semanticLabel) => semanticLabel,
    FrostedSegmentedButton(:final label) => label,
    FrostedRadioGroup(labelText: final label) => label,
    FrostedCheckboxGroup(labelText: final label) => label,
    FrostedNumberField(labelText: final label) => label,
    FrostedChoices(:final semanticLabel) => semanticLabel,
    FrostedToggleGroup(:final semanticLabel) => semanticLabel,
    FrostedButtonGroup(:final semanticLabel) => semanticLabel,
    FrostedFilterChipGroup(:final semanticLabel) => semanticLabel,
    FrostedIconPicker(:final label) => label,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  /// The label above the control.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads [labelText], or the text of a [Text].
  final Widget? label;

  /// The help text below the control.
  final String? helperText;

  /// The help text as a widget, instead of [helperText]. A screen reader reads [helperText], or the text of a [Text].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Whether an answer is needed, which adds a mark to the label.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control, so that the label can follow it.
  final FocusNode? focusNode;

  /// Its style, over [FrostedComponentThemes.form], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.form],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final merge = mergeSemantics ?? !_isGroup(child);
    // A control or a group that already says the label's words on its own
    // node: the field draws the label but does not say it, so it is read
    // once, not "Text size, Text size".
    final fw = FrostedFieldLabels(
      label: label,
      labelText: labelText,
      helper: helper,
      helperText: helperText,
      error: error,
      errorText: errorText,
    );
    final named = fw.labelPlainText;
    final own = _ownName(child)?.trim().toLowerCase();
    final heard = own != null && own == named?.trim().toLowerCase();
    return RawInputDecorator(
      labelText: heard ? null : named,
      helperText: fw.helperPlainText,
      errorText: fw.errorPlainText,
      isError: fw.hasError,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: merge,
      requiredHint: RawWidgetsLocalizations.of(context).requiredHint,
      builder: (context, drawn) {
        final parts = fw.drawn(drawn);
        final head =
            parts.label ??
            (heard ? ExcludeSemantics(child: label ?? Text(labelText!)) : null);
        final hint = parts.error ?? parts.helper;
        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedChromeMetrics.fieldLabelGap,
              children: [
                if (head != null)
                  DefaultTextStyle.merge(
                    style: t.textTheme.labelSmall.line(15.6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: head),
                        if (parts.required)
                          ExcludeSemantics(
                            child: Text(
                              ' *',
                              style: TextStyle(color: t.colorScheme.over),
                            ),
                          ),
                      ],
                    ),
                  ),
                parts.control,
              ],
            ),
            // The help or what is wrong eases in under the control.
            FrostedHintSlot(
              gap: FrostedChromeMetrics.fieldLabelGap,
              child: hint == null
                  ? null
                  : KeyedSubtree(
                      key: ValueKey<bool>(parts.error != null),
                      child: parts.error != null
                          ? FrostedErrorText(child: hint)
                          : DefaultTextStyle.merge(
                              style: t.textTheme.bodySmall.line(15.6),
                              child: hint,
                            ),
                    ),
            ),
          ],
        );
        return FrostedDim(off: !parts.enabled, child: column);
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifTrue: 'mergeSemantics: true',
          ifFalse: 'mergeSemantics: false',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}
