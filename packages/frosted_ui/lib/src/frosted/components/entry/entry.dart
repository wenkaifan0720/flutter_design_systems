import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../editing.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/field_words.dart';
import '../../parts/bare_field.dart';
import '../../parts/face.dart';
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

/// A password in a [FrostedTextField]'s well, its eye at the end showing or
/// hiding it (shadcn's password input): the text hidden at first, the eye
/// saying what it will do ("Show password"), the caret and focus kept as it
/// flips. Autofill fills it as a password ([newPassword] for a new one).
/// ui_core's [RawPasswordReveal] is the behaviour.
///
/// ```dart
/// FrostedPasswordField(labelText: 'Password', value: password, onChanged: (v) => setState(() => password = v))
/// ```
class FrostedPasswordField extends StatelessWidget {
  /// A password field named [labelText].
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

  /// The field's name, over its well.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// The password, when the page owns it.
  final String? value;

  /// Called as the password changes.
  final ValueChanged<String>? onChanged;

  /// Called on Return.
  final ValueChanged<String>? onSubmitted;

  /// The text's controller, when the caller holds it.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// The placeholder.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in the empty field in
  /// its place.
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus on its first frame.
  final bool autofocus;

  /// Whether it is a new password (autofill offers to make one).
  final bool newPassword;

  /// This field's own style, over `FrostedThemeData.components.textField`: the well's fill, the text's colour and style, the ring's colour or a whole side, an overlay, its shape, padding and least size, each per state.
  /// `shadows` and `depth` don't apply: the well is recessed glass with no
  /// lift of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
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

/// A field and its add-ons in one well (shadcn's InputGroup): [prefix] and
/// [suffix] (a unit, `https://`, a glyph, a small button) stand in the
/// well's ends, each on the tint past a hairline, the text between, read
/// left to right in any language (a value's parts, as an amount's). The
/// whole well lights as one while anything in it has focus, and a press on
/// it or on a plain add-on puts the caret in the text. ui_core's
/// [RawInputGroup] is the behaviour.
///
/// ```dart
/// FrostedInputGroup(labelText: 'Website', prefix: Text('https://'), suffix: Text('.com'), value: site, onChanged: (v) => setState(() => site = v))
/// ```
class FrostedInputGroup extends StatefulWidget {
  /// A field named [labelText] between [prefix] and [suffix].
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

  /// The field's name, over its well.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// The add-on at the well's start.
  final Widget? prefix;

  /// The add-on at the well's end.
  final Widget? suffix;

  /// The text, when the page owns it.
  final String? value;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Called on Return.
  final ValueChanged<String>? onSubmitted;

  /// The text's controller, when the caller holds it.
  final TextEditingController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// The placeholder.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in the empty field in
  /// its place.
  final Widget? hint;

  /// {@macro frosted.helper}
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// Whether it takes input.
  final bool enabled;

  /// The keyboard to raise.
  final TextInputType? keyboardType;

  /// Rules the text is held to.
  final List<TextInputFormatter>? inputFormatters;

  /// This part's style, over the theme's `components.form`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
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

  Widget _addOn(BuildContext context, Widget child, {required bool start}) {
    final t = context.frostedTheme;
    final hairline = BorderSide(color: t.colorScheme.border);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.glass.tint,
        border: BorderDirectional(
          end: start ? hairline : BorderSide.none,
          start: start ? BorderSide.none : hairline,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedChromeMetrics.fieldInset,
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
              child: child,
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
              minHeight: t.controlHeights.atDensity(t.density).medium,
            ),
            child: FrostedWell(
              focused: states.contains(WidgetState.focused),
              error: states.contains(WidgetState.error),
              enabled: widget.enabled,
              child: child,
            ),
          ),
        ),
        child: ClipRRect(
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

/// A one-time code in a row of boxes (shadcn's InputOTP): [length] wells
/// 48 wide and 56 tall, 8 apart, each holding one figure; the box the next
/// figure goes in rings in the accent while the field has focus, every box
/// takes the over text colour when [errorText] says what is wrong. One real input
/// stands under the boxes, so a paste, the code from a message and
/// Backspace all just work. [onCompleted] hears the code once every box
/// is full. ui_core's [RawOtpField] is the behaviour.
///
/// ```dart
/// FrostedInputOtp(labelText: 'Code from your text', onCompleted: verify)
/// ```
class FrostedInputOtp extends StatelessWidget {
  /// A code of [length] figures.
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

  /// How many figures the code has.
  final int length;

  /// The label over the boxes; a screen reader hears it as the field's
  /// name (the look's "One-time code" when null).
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// Called as the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once every box is full.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when the keyboard's action key sends it.
  final ValueChanged<String>? onSubmitted;

  /// Run over what is typed or pasted, before the code keeps its figures.
  final List<TextInputFormatter> inputFormatters;

  /// What the platform may fill the boxes with (the code from a message).
  final Iterable<String> autofillHints;

  /// The code's controller, when the caller holds it.
  final RawOtpController? controller;

  /// The field's focus.
  final FocusNode? focusNode;

  /// What is wrong, under the boxes.
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// The help line under the boxes.
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// Whether each figure shows as a dot.
  final bool obscureText;

  /// Whether it takes focus on its first frame.
  final bool autofocus;

  /// Whether it takes input.
  final bool enabled;

  /// The keyboard to raise: figures, or [TextInputType.text] for letters too.
  final TextInputType keyboardType;

  /// This field's own style: each box's fill, edge or side, shape, size
  /// (48 wide and at least 56 tall by default), padding, shadows and its
  /// figure's text colour and type, each per state (focused for the box taking the
  /// next figure).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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
    return FrostedDim(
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
                      labelText ?? frostedPlainText(label) ?? words.oneTimeCode,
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
                    final s = FrostedStyleLayers(style, const FrostedStyle(), {
                      if (lit) WidgetState.focused,
                    }, t);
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
              (final error?, _) => FrostedFieldHint(
                error,
                error: true,
                key: const ValueKey<bool>(true),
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

/// A control with its label over it and its help or error under it, wired
/// as one (shadcn's Field, Material's FormField frame): a screen reader
/// hears the control named by [labelText], "required" when [required], then
/// the help or the error, and the error is announced as it appears. Use
/// it round a control that has no label of its own (a slider, a switch, a
/// set of chips, a segmented button, a switch row's group);
/// [FrostedTextField] and its kin carry theirs. A single control takes the
/// field's name as its own; a group keeps each control's node under the
/// field's name, so a tap reaches the control it lands on.
/// ui_core's [RawInputDecorator] is the behaviour.
///
/// ```dart
/// FrostedFormField(labelText: 'Notify me', helperText: 'Pick at least one', child: Row(children: [chipA, chipB]))
/// ```
class FrostedFormField extends StatelessWidget {
  /// [child] labelled [labelText].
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

  /// Whether [child] is one control whose node takes the field's name and
  /// hint (a slider, a switch), or a group of controls (a set of chips, a
  /// segmented button, radios, a stepper, a switch row's group), each keeping
  /// its own node with the field's name and hint on the group round them.
  /// Null decides by [child]: one of the look's groups, or a row, column or
  /// wrap of controls (through an [Align], [Padding], [SizedBox] or
  /// [ConstrainedBox]), is a group. Merged into one node, a group's controls
  /// gave every tap through semantics (a screen reader's, a browser's with
  /// semantics on) to the first of them. A group that names itself in the
  /// label's words (a segmented button labelled as its field) is heard once:
  /// the field adds no name of its own.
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

  /// The control's name, over it.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// The help line under it.
  final String? helperText;

  /// [helperText] as a widget of the app's own, drawn in its place in the
  /// help's type and text colour; [helperText] (or a [Text]'s words) is what a screen
  /// reader hears.
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// Whether the control must be filled: a mark after the label.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// The control's focus, so the label can follow it.
  final FocusNode? focusNode;

  /// This part's style, over the theme's `components.form`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
