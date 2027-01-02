// The parts every Fluent 2 text control and picker shares: the controller
// and focus a field stands on, Fluent's field frame (the stroke, the
// accessible bottom stroke and the brand underline that grows on focus),
// the scope a Fluent2FormField publishes to the control it labels, the popover
// a picker opens under its field, and the listbox it holds. Plumbing of
// the inputs; never exported from the barrel, never placed by a page.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../icons.dart';
import '../../parts/cap_label.dart';
import '../../parts/chosen.dart';
import '../../parts/corners.dart';
import '../../parts/field_text.dart';
import '../../parts/in_row.dart';
import '../../parts/measure.dart';
import '../../parts/mobile.dart';
import '../../parts/relief.dart';
import '../../parts/signal.dart';
import '../../parts/sizes.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon/icon.dart';
import '../pressable/pressable.dart';
import 'context_menu.dart';
import 'editor_reach.dart';
import 'text_selection.dart';

/// The least height of a one-line field's text on a touch platform.
double fluent2TouchTextLine(BuildContext context, TextStyle? style) =>
    MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 14) *
        (style?.height ?? 1) +
    2 * Fluent2ChromeMetrics.hairline;

/// How a field's box is drawn. Each one gets a line in the brand colour at the
/// bottom while it is focused.
enum Fluent2InputAppearance {
  /// A border with a stronger bottom line, the default.
  outline,

  /// Only a line at the bottom.
  underline,

  /// A grey background, for a field on a white surface.
  filledDarker,

  /// A white background, for a field on a grey surface.
  filledLighter,
}

/// A field's height and text size.
enum Fluent2InputSize {
  /// 24 tall.
  small,

  /// 32 tall.
  medium,

  /// 40 tall.
  large,
}

/// Gives a field its controller and its focus node: the given ones, or its own.
/// When the `value` from outside changes, it replaces the text.
mixin Fluent2FieldOwner<T extends StatefulWidget> on State<T> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  /// The given controller, if any.
  TextEditingController? controllerOf(T widget);

  /// The given value, if any.
  String? valueOf(T widget);

  /// The given focus node, if any.
  FocusNode? focusNodeOf(T widget);

  /// The controller in use.
  TextEditingController get fieldController =>
      controllerOf(widget) ??
      (_ownController ??= TextEditingController(text: valueOf(widget) ?? ''));

  /// The focus node in use.
  FocusNode get fieldFocus =>
      focusNodeOf(widget) ?? (_ownFocus ??= FocusNode());

  void _onFocus() {
    if (mounted) setState(() {});
    onFieldFocus(fieldFocus.hasFocus);
  }

  /// Called when the field gets or loses the focus.
  void onFieldFocus(bool focused) {}

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fieldFocus.addListener(_onFocus);
    fieldController.addListener(_onText);
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (focusNodeOf(oldWidget) != focusNodeOf(widget)) {
      (focusNodeOf(oldWidget) ?? _ownFocus)?.removeListener(_onFocus);
      fieldFocus.addListener(_onFocus);
    }
    if (controllerOf(oldWidget) != controllerOf(widget)) {
      (controllerOf(oldWidget) ?? _ownController)?.removeListener(_onText);
      fieldController.addListener(_onText);
    }
    final value = valueOf(widget);
    if (controllerOf(widget) == null &&
        value != null &&
        value != valueOf(oldWidget) &&
        value != fieldController.text) {
      fieldController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    fieldFocus.removeListener(_onFocus);
    fieldController.removeListener(_onText);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }
}

/// Tells a control about the `Fluent2FormField` around it.
class Fluent2FieldScope extends InheritedWidget {
  /// Hands these down to [child].
  const Fluent2FieldScope({
    required this.label,
    required this.required,
    required this.invalid,
    required super.child,
    super.key,
  });

  /// The field's label, which names the control when it has no name of its own.
  final String? label;

  /// Whether the field is required.
  final bool required;

  /// Whether the field shows an error.
  final bool invalid;

  /// The nearest one, or null outside a form field.
  static Fluent2FieldScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2FieldScope>();

  @override
  bool updateShouldNotify(Fluent2FieldScope oldWidget) =>
      label != oldWidget.label ||
      required != oldWidget.required ||
      invalid != oldWidget.invalid;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('required', required))
      ..add(DiagnosticsProperty<bool>('invalid', invalid));
  }
}

/// The measures of a field size.
@immutable
final class Fluent2FieldMetrics {
  const Fluent2FieldMetrics._(
    this.height,
    this.combined,
    this.root,
    this.inner,
    this.glyph,
    this.gap,
  );

  /// The height.
  final double height;

  /// The space at a side without an icon.
  final double combined;

  /// The space before an icon.
  final double root;

  /// The space between an icon and the text.
  final double inner;

  /// The size of an icon.
  final double glyph;

  /// The gap between an icon and the text.
  final double gap;

  /// The measures of [size], for a field with [appearance] in [theme]; the
  /// web's when that is null.
  static Fluent2FieldMetrics of(
    Fluent2InputSize size, [
    Fluent2ThemeData? theme,
    Fluent2InputAppearance appearance = Fluent2InputAppearance.outline,
  ]) {
    if (theme != null && fluent2OnMobile(theme)) {
      if (!fluent2FieldIsLine(theme, appearance)) {
        // The kits' search field, the one field of theirs with a background:
        // SearchBarTokenSet.swift and SearchBarTokens.kt.
        final height = Fluent2Mobile.pick(theme, 36.0, 40.0);
        final side = Fluent2Mobile.pick(theme, 10.0, 8.0);
        return Fluent2FieldMetrics._(
          switch (size) {
            Fluent2InputSize.small => 32,
            Fluent2InputSize.medium => height,
            Fluent2InputSize.large => 48,
          },
          side,
          side,
          0,
          20,
          side,
        );
      }
      // TextFieldTokenSet.swift and TextFieldTokens.kt: 12 over and under a
      // line of text, the icon 24 and 16 before it. Their 16 at the sides is
      // the page's margin. They have one size; the other two are ours.
      final line = Fluent2Mobile.pick(theme, 22.0, 24.0);
      return Fluent2FieldMetrics._(
        switch (size) {
          Fluent2InputSize.small => 36,
          Fluent2InputSize.medium => line + 2 * Fluent2Spacing.m,
          Fluent2InputSize.large => line + 2 * Fluent2Spacing.l,
        },
        0,
        0,
        Fluent2Spacing.s,
        size == Fluent2InputSize.small ? 20 : 24,
        Fluent2Spacing.s,
      );
    }
    return switch (size) {
      Fluent2InputSize.small => const Fluent2FieldMetrics._(24, 8, 6, 2, 16, 2),
      Fluent2InputSize.medium => const Fluent2FieldMetrics._(
        32,
        12,
        10,
        2,
        20,
        2,
      ),
      Fluent2InputSize.large => const Fluent2FieldMetrics._(
        40,
        18,
        12,
        6,
        24,
        6,
      ),
    };
  }

  /// The text style at [size].
  static TextStyle typeOf(Fluent2ThemeData t, Fluent2InputSize size) =>
      switch (size) {
        Fluent2InputSize.small when fluent2OnMobile(t) => Fluent2Mobile.body2(
          t,
        ),
        Fluent2InputSize.small => t.caption1,
        Fluent2InputSize.medium => t.body1,
        Fluent2InputSize.large => t.body2,
      };
}

/// The text editor inside all Fluent fields, without a box around it.
class Fluent2FieldEditor extends StatelessWidget {
  /// An editor for the text of [controller].
  const Fluent2FieldEditor({
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.enabled,
    this.hint,
    this.hintWidget,
    this.hintStyle,
    this.hintMaxLines,
    this.suggestion,
    this.groupId,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.capCentred = false,
    this.isError = false,
    super.key,
  }) : assert(
         onSubmitted == null || onEditingComplete == null,
         'An editor takes Enter in onSubmitted (it gives up the focus) or in '
         'onEditingComplete (it keeps it), never both.',
       );

  /// The controller of the text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// The text style, with its colour.
  final TextStyle style;

  /// Whether it can be used.
  final bool enabled;

  /// Shown while it is empty.
  final String? hint;

  /// Shown instead of [hint].
  final Widget? hintWidget;

  /// The text style of [hint].
  final TextStyle? hintStyle;

  /// The most lines of [hint]; no limit when null.
  final int? hintMaxLines;

  /// How the text could go on; see [Fluent2TextField.suggestion].
  final String? suggestion;

  /// The tap region that the field shares with its popover; the text field's
  /// own when null.
  final Object? groupId;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when it is tapped.
  final VoidCallback? onTap;

  /// Called with the text whenever the user changes it.
  final ValueChanged<String>? onChanged;

  /// {@template fluent2.onSubmitted}
  /// Called with the text when the user submits it with the keyboard.
  /// {@endtemplate}
  final ValueChanged<String>? onSubmitted;

  /// Called when the user submits with the keyboard; the field then keeps the
  /// focus. Give this or [onSubmitted], not both.
  final VoidCallback? onEditingComplete;

  /// The keyboard to show; the normal one when null.
  final TextInputType? keyboardType;

  /// The action of the keyboard's enter key; the platform's choice when null.
  final TextInputAction? textInputAction;

  /// Limits or changes what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What the system can fill in, such as [AutofillHints.telephoneNumber].
  final Iterable<String>? autofillHints;

  /// The least lines; one when null.
  final int? minLines;

  /// The most lines; when null it grows with the text.
  final int? maxLines;

  /// Whether the first of several lines is centred as in a one-line field, for
  /// a field that starts with one line.
  final bool capCentred;

  /// Whether the text is wrong, for a screen reader.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final words = fluent2FieldBaseStyle(t).merge(style);
    final field = DefaultTextStyle(
      style: fluent2MaterialBodyStyle(t),
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        groupId: groupId ?? EditableText,
        enabled: enabled,
        isError: isError,
        // Fluent's not-allowed sign over an input out of use.
        mouseCursor: enabled ? null : SystemMouseCursors.forbidden,
        readOnly: readOnly,
        obscureText: obscureText,
        autofocus: autofocus,
        onTap: onTap,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        keyboardType: keyboardType,
        // An address reads left to right in any page: a right-to-left
        // paragraph would carry its scheme and dots to the far end.
        textDirection:
            keyboardType == TextInputType.url ||
                keyboardType == TextInputType.emailAddress
            ? TextDirection.ltr
            : null,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        autofillHints: autofillHints,
        minLines: minLines,
        maxLines: maxLines,
        style: words,
        cursorColor: t.textPrimary,
        cursorWidth: 1,
        selectionColor: t.colors.brandBackground2Pressed.withValues(alpha: 0.6),
        keyboardAppearance: t.brightness,
        contextMenuBuilder: Fluent2FieldContextMenu.editable,
        selectionControls: Fluent2TextSelectionControls.forPlatform(
          RawPlatformScope.of(context),
        ),
        magnifierConfiguration: Fluent2TextMagnifier.configuration,
        hintText: hintWidget == null ? hint : fluent2PlainText(hintWidget),
        suggestion: suggestion,
        // The placeholder's colour.
        suggestionStyle: TextStyle(color: t.colors.neutralForeground4),
        suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
        builder: hintWidget == null && hint == null
            ? null
            : (context, field) => RawTextFieldHint(
                field: field,
                hint: _hint(
                  words.merge(
                    TextStyle(
                      color: enabled
                          ? t.textPrimary
                          : t.textPrimary.withValues(alpha: 0.38),
                    ),
                  ),
                ),
              ),
      ),
    );
    // One line: its capitals on the line's middle, the hint's too, the
    // caret, selection and taps moving with them (ui_core's RawCapCenter
    // around the bare TextField). A text area keeps the browser's line box.
    if (maxLines != 1) {
      return capCentred
          ? fluent2CapCentred(field)
          : Fluent2WebBaseline(style: style, child: field);
    }
    // Under a finger the frame's line is the target, its strokes drawn over
    // its edges; where the words fill it (large text), they keep a hairline
    // over and under, as the strokes' own room gives them on a desk, so the
    // capitals' centring never lifts their line past the frame.
    if (!Fluent2Layout.padded(context)) return fluent2CapCentred(field);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: fluent2TouchTextLine(context, style),
      ),
      // On the middle of that room, so the hairline stands over the words
      // as under them.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: fluent2CapCentred(field),
      ),
    );
  }

  // The hint, as Flutter's field laid it: the app's own widget in
  // [hintStyle], or [hint]'s words in [base] under [hintStyle].
  Widget _hint(TextStyle base) {
    if (hintWidget case final own?) {
      return fluent2Text(
        own,
        style: hintStyle,
        maxLines: hintMaxLines,
        overflow: hintMaxLines == null ? null : TextOverflow.ellipsis,
      );
    }
    final shown = base.merge(hintStyle);
    return Text(
      hint!,
      style: shown,
      overflow:
          shown.overflow ??
          (hintMaxLines == null ? null : TextOverflow.ellipsis),
      maxLines: hintMaxLines,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(fluent2WidgetProperty('hintWidget', hintWidget, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'hintStyle',
          hintStyle,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('hintMaxLines', hintMaxLines, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(DiagnosticsProperty<Object>('groupId', groupId, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onTap', onTap))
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
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(
        FlagProperty('capCentred', value: capCentred, ifTrue: 'capCentred'),
      );
  }
}

/// How far text in [style] is lower in Flutter than in a browser, in logical
/// pixels.
double fluent2WebBaselineDrop(TextStyle style) {
  if (style.height == null || style.fontSize == null) return 0;
  if (_dropsHeard == null) {
    // A face that loads later measures anew.
    _dropsHeard = _drops.clear;
    PaintingBinding.instance.systemFonts.addListener(_dropsHeard!);
  }
  return _drops[style] ??= () {
    final face = TextStyle(
      fontFamily: style.fontFamily,
      fontFamilyFallback: style.fontFamilyFallback,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      fontStyle: style.fontStyle,
      fontVariations: style.fontVariations,
      fontFeatures: style.fontFeatures,
    );
    final bare = TextPainter(
      text: TextSpan(text: 'x', style: face),
      textDirection: TextDirection.ltr,
    )..layout();
    final f = bare.computeLineMetrics().first;
    bare.dispose();
    final led = TextPainter(
      text: TextSpan(text: 'x', style: face.merge(_leadOf(style))),
      textDirection: TextDirection.ltr,
    )..layout();
    final line = led.computeLineMetrics().first;
    led.dispose();
    // Blink keeps a line height to 1/64 of a pixel.
    final height = (line.height * 64).roundToDouble() / 64;
    final ascent = f.ascent.roundToDouble();
    final descent = f.descent.roundToDouble();
    final blink = (ascent + (height - ascent - descent) / 2).floorToDouble();
    return line.baseline - blink;
  }();
}

TextStyle _leadOf(TextStyle style) => TextStyle(
  height: style.height,
  leadingDistribution: style.leadingDistribution,
);

final Map<TextStyle, double> _drops = {};
VoidCallback? _dropsHeard;

/// Moves [child] to where a browser would draw text in [style].
class Fluent2WebBaseline extends StatelessWidget {
  /// Moves [child] for text in [style].
  const Fluent2WebBaseline({
    required this.style,
    required this.child,
    super.key,
  });

  /// The text style.
  final TextStyle style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final drop = fluent2WebBaselineDrop(style);
    if (drop == 0) return child;
    return Transform.translate(offset: Offset(0, -drop), child: child);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<TextStyle>('style', style));
  }
}

/// The colours of a field: its background, its sides and its bottom line.
typedef Fluent2FieldColors = ({Color fill, Color side, Color bottom});

/// Whether a field with [appearance] is a line under its text and no box: on a
/// phone one with a border is that too.
bool fluent2FieldIsLine(
  Fluent2ThemeData t,
  Fluent2InputAppearance appearance,
) =>
    appearance == Fluent2InputAppearance.underline ||
    (fluent2OnMobile(t) && appearance == Fluent2InputAppearance.outline);

/// [appearance] for a field that is a box on a phone too, such as a search
/// field: there the one with a border is the kits' grey.
Fluent2InputAppearance fluent2BoxAppearance(
  Fluent2ThemeData t, [
  Fluent2InputAppearance appearance = Fluent2InputAppearance.outline,
]) => fluent2OnMobile(t) && appearance == Fluent2InputAppearance.outline
    ? Fluent2InputAppearance.filledDarker
    : appearance;

/// The colour of a field's hint text for [appearance].
Color fluent2PlaceholderColor(
  Fluent2ThemeData t,
  Fluent2InputAppearance appearance,
) => fluent2OnMobile(t)
    // The kits' placeholder is their `foreground2`.
    ? t.colors.neutralForeground2
    // On Windows a text box's placeholder is `TextFillColorSecondary`
    // (`TextControlPlaceholderForeground`).
    : fluent2OnWindows(t) && appearance == Fluent2InputAppearance.outline
    ? Fluent2WinColors.of(t).textFillColorSecondary
    : appearance == Fluent2InputAppearance.underline ||
          appearance == Fluent2InputAppearance.filledDarker
    ? t.colors.neutralForeground3
    : t.colors.neutralForeground4;

/// The colours of a field with [appearance]. [hover], [active] (focused or
/// pressed) and [invalid] are its states.
Fluent2FieldColors fluent2FieldColors(
  Fluent2ThemeData t,
  Fluent2InputAppearance appearance, {
  required bool enabled,
  bool hover = false,
  bool active = false,
  bool invalid = false,
}) {
  final c = t.colors;
  final underline = fluent2FieldIsLine(t, appearance);
  if (fluent2OnMobile(t) && (enabled || !underline)) {
    final red = t.sharedColors.paletteRedBorder2;
    if (!underline) {
      // A search field is its grey alone: `background5`.
      final side = invalid && enabled ? red : c.transparentStroke;
      return (
        fill: appearance == Fluent2InputAppearance.filledDarker
            ? Fluent2Mobile.well(t)
            : c.neutralBackground1,
        side: side,
        bottom: side,
      );
    }
    return (
      fill: c.transparentBackground,
      side: c.transparentStroke,
      bottom: invalid
          ? red
          : Fluent2Mobile.pick(t, c.neutralStroke1, c.neutralStroke2),
    );
  }
  if (fluent2OnWindows(t) &&
      appearance == Fluent2InputAppearance.outline &&
      !(invalid && enabled)) {
    // WinUI's TextBox (`TextBox_themeresources.xaml`): `TextControlBackground*`
    // (`ControlFillColorDefault`, `Secondary` under the pointer,
    // `InputActive` focused, `Disabled`) in its elevation border, the sides
    // `ControlStrokeColorDefault` and the bottom
    // `ControlStrongStrokeColorDefault`.
    final w = Fluent2WinColors.of(t);
    return (
      fill: !enabled
          ? w.controlFillColorDisabled
          : active
          ? w.controlFillColorInputActive
          : hover
          ? w.controlFillColorSecondary
          : w.controlFillColorDefault,
      side: w.controlStrokeColorDefault,
      bottom: enabled
          ? w.controlStrongStrokeColorDefault
          : w.controlStrokeColorDefault,
    );
  }
  if (!enabled) {
    return (
      fill: c.transparentBackground,
      side: underline
          ? c.transparentStroke
          : fluent2Step(t, c.neutralStrokeDisabled),
      bottom: fluent2Step(t, c.neutralStrokeDisabled),
    );
  }
  final red = t.sharedColors.paletteRedBorder2;
  switch (appearance) {
    case Fluent2InputAppearance.outline:
      if (invalid) {
        return (fill: c.neutralBackground1, side: red, bottom: red);
      }
      return (
        fill: c.neutralBackground1,
        side: active
            ? c.neutralStroke1Pressed
            : hover
            ? c.neutralStroke1Hover
            : c.neutralStroke1,
        bottom: active
            ? c.neutralStrokeAccessiblePressed
            : hover
            ? c.neutralStrokeAccessibleHover
            : c.neutralStrokeAccessible,
      );
    case Fluent2InputAppearance.underline:
      return (
        fill: c.transparentBackground,
        side: c.transparentStroke,
        bottom: invalid
            ? red
            : active
            ? c.neutralStrokeAccessiblePressed
            : hover
            ? c.neutralStrokeAccessibleHover
            : c.neutralStrokeAccessible,
      );
    case Fluent2InputAppearance.filledDarker:
    case Fluent2InputAppearance.filledLighter:
      // Filled darker: Fluent's grey laid over the ground the field stands
      // on, so it shows on the tinted page as on a card.
      final fill = appearance == Fluent2InputAppearance.filledDarker
          ? fluent2FieldWell(t)
          : c.neutralBackground1;
      if (invalid) return (fill: fill, side: red, bottom: red);
      final stroke = hover || active
          ? c.transparentStrokeInteractive
          : c.transparentStroke;
      return (fill: fill, side: stroke, bottom: stroke);
  }
}

/// A button with [icon] at the end of a text field of [size].
Fluent2IconButton fluent2FieldButton(
  Fluent2ThemeData t,
  Widget icon, {
  required String semanticLabel,
  required Fluent2InputSize size,
  required VoidCallback? onPressed,
}) => Fluent2IconButton(
  icon,
  semanticLabel: semanticLabel,
  appearance: fluent2OnWindows(t)
      ? Fluent2ButtonAppearance.subtle
      : Fluent2ButtonAppearance.transparent,
  // `TextControlButtonForeground*`.
  style: fluent2OnWindows(t)
      ? Fluent2Style(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.pressed)
                ? Fluent2WinColors.of(t).textFillColorTertiary
                : Fluent2WinColors.of(t).textFillColorSecondary,
          ),
        )
      : null,
  size: size == Fluent2InputSize.large
      ? Fluent2ButtonSize.medium
      : Fluent2ButtonSize.small,
  onPressed: onPressed,
);

/// [child] inside a field of [height], such as an icon button, made low enough
/// to fit.
Widget fluent2InField(BuildContext context, Widget child, double height) {
  // A roomier density adds its room round what is in the field, and large
  // letters make a line higher than it.
  final inside = math.max(
    math.min(height, context.fluent2Theme.density.height(height, least: 20)) -
        2 * Fluent2ChromeMetrics.hairline,
    MediaQuery.textScalerOf(context).scale(20),
  );
  return ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: child is Fluent2IconButton ? inside : double.infinity,
      maxHeight: inside,
    ),
    child: child,
  );
}

/// The box of a field: its background and border, and the line in the brand
/// colour while it is [focused]. The text fields use it; take it for a field of
/// your own.
class Fluent2FieldFrame extends StatefulWidget {
  /// A box around [child].
  const Fluent2FieldFrame({
    required this.appearance,
    required this.focused,
    required this.enabled,
    required this.child,
    this.invalid = false,
    this.pressed = false,
    this.minHeight = 32,
    this.padding = EdgeInsets.zero,
    this.cursor = SystemMouseCursors.text,
    this.radius,
    this.style,
    this.textNode = false,
    this.editable = false,
    this.touchTarget = true,
    super.key,
  });

  /// How the box is drawn.
  final Fluent2InputAppearance appearance;

  /// Whether the field has the focus.
  final bool focused;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the field has an error, which makes the border red.
  final bool invalid;

  /// Whether the field is pressed.
  final bool pressed;

  /// The least height at normal density; 0 for none. On a touch platform it
  /// isn't lower than the minimum tap target.
  final double minHeight;

  /// Whether it is a tap target of its own; false for a box that is only one
  /// part of a control.
  final bool touchTarget;

  /// Whether a screen reader gets the box as the text field.
  final bool textNode;

  /// Whether there is a text editor inside, so that a tap anywhere in the box
  /// focuses it. Always so with [textNode].
  final bool editable;

  /// The space between the border and [child].
  final EdgeInsetsGeometry padding;

  /// The mouse cursor.
  final MouseCursor cursor;

  /// The corner radius; when null, the style's, or else
  /// [Fluent2ThemeData.radiusMedium].
  final double? radius;

  /// The field's style, over the theme's.
  ///
  /// Doesn't use `foreground`, `textStyle`, `iconSize` and `tapTargetSize`.
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The content.
  final Widget child;

  /// The space that the border takes for [appearance] in [theme]; the web's
  /// when that is null.
  static EdgeInsets strokesOf(
    Fluent2InputAppearance appearance, [
    Fluent2ThemeData? theme,
  ]) =>
      appearance == Fluent2InputAppearance.underline ||
          (theme != null && fluent2FieldIsLine(theme, appearance))
      ? const EdgeInsets.only(bottom: Fluent2ChromeMetrics.hairline)
      : const EdgeInsets.all(Fluent2ChromeMetrics.hairline);

  @override
  State<Fluent2FieldFrame> createState() => _Fluent2FieldFrameState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Fluent2InputAppearance>('appearance', appearance))
      ..add(DiagnosticsProperty<bool>('focused', focused))
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(DoubleProperty('minHeight', minHeight, defaultValue: 32))
      ..add(
        FlagProperty(
          'touchTarget',
          value: touchTarget,
          ifFalse: 'touchTarget: false',
        ),
      )
      ..add(FlagProperty('textNode', value: textNode, ifTrue: 'textNode'))
      ..add(FlagProperty('editable', value: editable, ifTrue: 'editable'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'cursor',
          cursor,
          defaultValue: SystemMouseCursors.text,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _Fluent2FieldFrameState extends State<Fluent2FieldFrame> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final enabled = widget.enabled;
    final face = fluent2FieldColors(
      t,
      widget.appearance,
      enabled: enabled,
      hover: _hover,
      active: widget.focused || widget.pressed,
      invalid: widget.invalid,
    );
    final layers = [widget.style, t.textFieldTheme];
    final states = fluent2States(
      enabled: enabled,
      hovered: _hover,
      focused: widget.focused,
      pressed: widget.pressed,
      error: widget.invalid,
    );
    final look = Fluent2StyleOf(layers, states);
    final square = fluent2FieldIsLine(t, widget.appearance);
    final phone = fluent2OnMobile(t);
    final radius = square
        ? 0.0
        : widget.radius ??
              fluent2CornerOf(
                look.shape,
                double.infinity,
                // The kits' search field: 10 on iOS, 8 on Android.
                phone
                    ? t.shapeScheme.corners.radius(RawCorner.large) *
                          Fluent2Mobile.pick(t, 1.25, 1)
                    : t.radiusMedium,
              );
    // A style's corners, held over the control corner: Fluent's accessible
    // bottom and underline follow them, each end as its own corner rounds.
    final held = square || widget.radius != null
        ? null
        : look.partCorners(t, phone ? RawCorner.large : RawCorner.small);
    final corners = held == null
        ? BorderRadius.circular(radius)
        : fluent2CornerRadii(
            t,
            held,
            double.infinity,
          ).resolve(Directionality.of(context));
    final rim = look.side;
    // An invalid or a disabled field keeps its own colour on an app's plain
    // rim, drawn at that rim's width.
    final edge =
        fluent2KeepsSignal(layers, states, (s) => (s.side?.color, s.sideColor))
        ? null
        : rim?.color ?? look.sideColor;
    final fill = look.backgroundColor ?? face.fill;
    final shadows = fluent2Shadows(look, null);
    return fluent2EasedColors([fill, edge ?? face.side, edge ?? face.bottom], (
      context,
      inks,
    ) {
      final [fill, sideInk, bottomInk] = inks;
      final strokes = Fluent2FieldFrame.strokesOf(widget.appearance, t);
      final set =
          look.minimumSize?.height ??
          (widget.minHeight == 0
              ? 0.0
              // 20 at the tightest density, Fluent's smallest control, as a
              // button; a style's least height is drawn as given.
              : t.density.height(widget.minHeight, least: 20));
      // Taller as its words grow with the reader's text size.
      final tall = set == 0 ? set : fluent2GrownHeight(context, set);
      // Under a finger the frame stands a whole target tall overall, as a
      // button's and a strip's faces do, so a row shows one height; its line
      // is the whole 48 (the strokes are drawn over its top and bottom edge),
      // so a control inside it (the reveal, the clear, a stepper) takes its
      // 48 too, whatever the size, the density or the style.
      final touchLine =
          widget.minHeight > 0 &&
          widget.touchTarget &&
          Fluent2Layout.padded(context);
      final least = touchLine
          ? math.max(tall, Fluent2Layout.hitTargetOf(context))
          : tall;
      final rims = touchLine
          ? EdgeInsets.only(left: strokes.left, right: strokes.right)
          : strokes;
      // A style's sizes, as a Material button's; under a finger never
      // shorter than the line.
      var box = fluent2Constraints(look, minHeight: least);
      if (touchLine && box.minHeight < least) {
        box = BoxConstraints(
          minWidth: box.minWidth,
          maxWidth: box.maxWidth,
          minHeight: least,
          maxHeight: math.max(box.maxHeight, least),
        );
      }
      final room =
          look.padding(Directionality.of(context)) ??
          t.density.padding(widget.padding.resolve(Directionality.of(context)));
      // A phone's search field shows its focus by the caret alone.
      final grow = enabled && widget.focused && (square || !phone) ? 1.0 : 0.0;
      // On Windows the focused text box's 2 accent bottom
      // (`TextControlElevationBorderFocusedBrush`) comes at once.
      final windows =
          fluent2OnWindows(t) &&
          widget.appearance == Fluent2InputAppearance.outline;
      final duration = !Fluent2Motion.on(context) || windows
          ? Duration.zero
          : widget.focused
          ? t.motion.normal
          : t.motion.ultraFast;
      final frame = MouseRegion(
        // Fluent's not-allowed sign over a field out of use (Input's,
        // Textarea's, Dropdown's and SpinButton's disabled styles).
        cursor: enabled ? widget.cursor : SystemMouseCursors.forbidden,
        onEnter: enabled ? (_) => setState(() => _hover = true) : null,
        onExit: enabled ? (_) => setState(() => _hover = false) : null,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: grow),
          duration: duration,
          curve: widget.focused
              ? t.motion.decelerateMid
              : t.motion.accelerateMid,
          builder: (context, g, child) => fluent2Cast(
            shadows,
            corners,
            CustomPaint(
              painter: _FrameGround(fill, corners),
              foregroundPainter: _FrameStrokes(
                side: sideInk,
                bottom: bottomInk,
                // A phone's line is .5, and in use 1 on iOS.
                width:
                    rim?.width ??
                    (phone && square ? .5 : Fluent2ChromeMetrics.hairline),
                thick: phone ? Fluent2Mobile.pick(t, 1, .5) : t.strokes.thick,
                corners: corners,
                underlineOnly: square,
                grow: g,
                brand: windows
                    ? Fluent2WinAccent.of(t).fill
                    : widget.pressed
                    ? t.colors.compoundBrandStrokePressed
                    : t.colors.compoundBrandStroke,
              ),
              child: child,
            ),
          ),
          child: ConstrainedBox(
            constraints: box,
            child: Padding(padding: rims.add(room), child: widget.child),
          ),
        ),
      );
      final takesTaps = enabled && (widget.textNode || widget.editable);
      // A press on the frame of a focused field keeps its focus: the frame is
      // the text field's, as Flutter's decoration is.
      final tappable = takesTaps
          ? TextFieldTapRegion(child: Fluent2EditorTaps(child: frame))
          : frame;
      // A text field's words, flags and actions gather in one node the
      // frame's size (Material's field is its decorator's), not the line's;
      // under a Fluent2FormField the field's own node is already the frame.
      if (!widget.textNode || Fluent2FieldScope.maybeOf(context) != null) {
        return tappable;
      }
      return RawInputDecorator(
        builder: (context, parts) => parts.control,
        child: tappable,
      );
    });
  }
}

// [corners] each no more than half [size]'s shorter side.
BorderRadius _heldTo(BorderRadius corners, Size size) {
  final most = size.shortestSide / 2;
  Radius at(Radius r) => Radius.circular(math.min(r.x, most));
  return BorderRadius.only(
    topLeft: at(corners.topLeft),
    topRight: at(corners.topRight),
    bottomLeft: at(corners.bottomLeft),
    bottomRight: at(corners.bottomRight),
  );
}

class _FrameGround extends CustomPainter {
  const _FrameGround(this.fill, this.corners);

  final Color fill;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    if (fill.a == 0) return;
    canvas.drawRRect(
      _heldTo(corners, size).toRRect(Offset.zero & size),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_FrameGround old) =>
      old.fill != fill || old.corners != corners;
}

class _FrameStrokes extends CustomPainter {
  const _FrameStrokes({
    required this.side,
    required this.bottom,
    required this.width,
    required this.thick,
    required this.corners,
    required this.underlineOnly,
    required this.grow,
    required this.brand,
  });

  final Color side;
  final Color bottom;
  final double width;
  final double thick;
  final BorderRadius corners;
  final bool underlineOnly;
  final double grow;
  final Color brand;

  @override
  void paint(Canvas canvas, Size size) {
    final w = width;
    final c = _heldTo(corners, size);
    // The bottom corners' depth: the accessible bottom and the underline
    // round within it.
    final low = math.max(c.bottomLeft.x, c.bottomRight.x);
    Radius less(Radius r) => Radius.circular(math.max(0, r.x - w / 2));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    if (underlineOnly) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - w, size.width, w),
        Paint()..color = bottom,
      );
    } else {
      final edge = RRect.fromRectAndCorners(
        (Offset.zero & size).deflate(w / 2),
        topLeft: less(c.topLeft),
        topRight: less(c.topRight),
        bottomLeft: less(c.bottomLeft),
        bottomRight: less(c.bottomRight),
      );
      if (side.a > 0) canvas.drawRRect(edge, stroke..color = side);
      if (bottom != side && bottom.a > 0) {
        canvas.save();
        canvas.clipRect(
          Rect.fromLTRB(
            0,
            size.height - math.max(low, w),
            size.width,
            size.height,
          ),
        );
        canvas.drawRRect(edge, stroke..color = bottom);
        canvas.restore();
      }
    }
    if (grow <= 0) return;
    // The underline: 2 flat across, its ends rounded as the field's
    // bottom corners are, scaled from the middle.
    canvas.save();
    canvas.clipRRect(
      RRect.fromLTRBAndCorners(
        0,
        size.height - math.max(thick, low),
        size.width,
        size.height,
        bottomLeft: c.bottomLeft,
        bottomRight: c.bottomRight,
      ),
    );
    final run = size.width * grow;
    canvas.drawRect(
      Rect.fromLTWH((size.width - run) / 2, size.height - thick, run, thick),
      Paint()..color = brand,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FrameStrokes old) =>
      old.side != side ||
      old.bottom != bottom ||
      old.width != width ||
      old.thick != thick ||
      old.corners != corners ||
      old.underlineOnly != underlineOnly ||
      old.grow != grow ||
      old.brand != brand;
}

/// A button that looks like a field and opens something, as for a select or a
/// date picker. The down arrow key opens it too.
class Fluent2FieldButton extends StatefulWidget {
  /// A button that calls [onOpen].
  const Fluent2FieldButton({
    required this.onOpen,
    required this.builder,
    required this.semanticLabel,
    this.value,
    this.hint,
    this.expanded,
    this.focusNode,
    this.autofocus = false,
    this.isError = false,
    super.key,
  });

  /// Called to open it; null disables it.
  final VoidCallback? onOpen;

  /// Builds the content, with whether it is focused and pressed.
  final Widget Function(BuildContext context, bool focused, bool pressed)
  builder;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The chosen value, for a screen reader.
  final String? value;

  /// The hint for a screen reader.
  final String? hint;

  /// Whether what it opens is open; null when it doesn't tell.
  final bool? expanded;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether its value is wrong.
  final bool isError;

  @override
  State<Fluent2FieldButton> createState() => _Fluent2FieldButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onOpen', onOpen))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'));
  }
}

class _Fluent2FieldButtonState extends State<Fluent2FieldButton> {
  FocusNode? _own;
  bool _focused = false;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.onOpen;
    final live = open != null;
    // A field shows its focus (the brand underline) however it came, a tap
    // or the keyboard: the focus is read here, not from the press's states.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (f) => setState(() => _focused = f),
      child: RawButton(
        onPressed: live
            ? () {
                _node.requestFocus();
                open();
              }
            : null,
        focusNode: _node,
        autofocus: widget.autofocus,
        onKeyEvent: live
            ? (node, event) {
                if (event is! KeyDownEvent ||
                    event.logicalKey != LogicalKeyboardKey.arrowDown) {
                  return KeyEventResult.ignored;
                }
                open();
                return KeyEventResult.handled;
              }
            : null,
        semanticLabel: widget.semanticLabel,
        semanticValue: widget.value,
        semanticHint: widget.hint,
        expanded: widget.expanded,
        isError: widget.isError,
        excludeSemantics: true,
        enableFeedback: false,
        builder: (context, states, _) =>
            widget.builder(context, _focused, states.pressed),
      ),
    );
  }
}

/// A popover that opens below a field, or above it when there is more room
/// there. It is as wide as the field unless [width] is set. A tap outside,
/// Escape, the system's back and a new route close it.
class Fluent2FieldPopover extends StatefulWidget {
  /// A popover for the field [child], shown by [controller].
  const Fluent2FieldPopover({
    required this.controller,
    required this.popover,
    required this.child,
    this.onDismiss,
    this.opener,
    this.width,
    this.minWidth = 160,
    this.maxHeight = 360,
    this.isWhole = false,
    this.groupId,
    super.key,
  });

  /// Shows and hides the popover.
  final OverlayPortalController controller;

  /// The tap region that the field and the popover share; one of its own when
  /// null.
  final Object? groupId;

  /// Builds the content.
  final Widget Function(BuildContext context) popover;

  /// The field.
  final Widget child;

  /// Called when it should close; when null, a new route or the system's back
  /// closes it through [controller], and a tap outside does nothing.
  final VoidCallback? onDismiss;

  /// What opens it, and gets the focus when Escape closes it; when null, the
  /// focus stays where it is.
  final FocusNode? opener;

  /// The width; when null the field's, but at least [minWidth].
  final double? width;

  /// The least width.
  final double minWidth;

  /// The largest height; the content scrolls beyond it.
  final double maxHeight;

  /// Whether it may cover the field when there isn't enough room above or
  /// below.
  final bool isWhole;

  @override
  State<Fluent2FieldPopover> createState() => _Fluent2PopoverState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<OverlayPortalController>('controller', controller),
      )
      ..add(DiagnosticsProperty<Object>('groupId', groupId, defaultValue: null))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context)>.has(
          'popover',
          popover,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDismiss', onDismiss))
      ..add(
        DiagnosticsProperty<FocusNode>('opener', opener, defaultValue: null),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: 160))
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 360))
      ..add(FlagProperty('isWhole', value: isWhole, ifTrue: 'whole'));
  }
}

class _Fluent2PopoverState extends State<Fluent2FieldPopover>
    with SingleTickerProviderStateMixin {
  final _link = LayerLink();
  final _anchor = GlobalKey();
  // The portal the popover stands on: it follows the owner's controller,
  // and stays up while the popover fades out, so it closes as it opened,
  // over Fluent's durations, never in one frame. Each opening takes a fresh
  // one, shown before it is attached, as a portal cannot be shown during
  // a build.
  var _portal = OverlayPortalController();
  late final AnimationController _shown = AnimationController(vsync: this)
    ..addStatusListener(_settled);

  void _settled(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    void hide() {
      if (mounted && _shown.isDismissed && _portal.isShowing) _portal.hide();
    }

    // A cut (motion off) settles inside the owner's build: the popover is
    // already clear, and the portal goes once the frame is built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => hide());
    } else {
      hide();
    }
  }

  // The side the open popover stands on, and the room it was chosen for.
  final _side = _PopoverSide();

  // Escape while it shows. With the focus elsewhere on the page, where a
  // finger's or a mouse's press left it, it comes first: a text field there
  // keeps every Escape. With the focus in the field or in the popover, what
  // has it comes first.
  KeyEventResult _earlyKey(KeyEvent event) =>
      _hasFocus ? KeyEventResult.ignored : _escape(event);

  bool get _hasFocus =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<_Fluent2PopoverState>() ==
      this;

  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        widget.onDismiss == null ||
        !widget.controller.isShowing ||
        !_routeCurrent ||
        _focusLeftRoute) {
      return KeyEventResult.ignored;
    }
    _dismiss();
    final opener = widget.opener;
    if (opener != null && opener.canRequestFocus) opener.requestFocus();
    return KeyEventResult.handled;
  }

  void _hearEscape(bool on) {
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_earlyKey)
      ..removeLateKeyEventHandler(_escape);
    if (!on) return;
    FocusManager.instance
      ..addEarlyKeyEventHandler(_earlyKey)
      ..addLateKeyEventHandler(_escape);
  }

  void _follow() {
    _hearEscape(widget.controller.isShowing);
    if (widget.controller.isShowing) {
      if (!_portal.isShowing) {
        _portal = OverlayPortalController()..show();
        _side.forget();
      }
      _shown.duration = Fluent2Motion.of(
        context,
        Fluent2Theme.of(context).motion.normal,
      );
      if (!_shown.isForwardOrCompleted) _shown.forward();
    } else if (_portal.isShowing && _shown.isForwardOrCompleted) {
      _shown.reverseDuration = Fluent2Motion.of(
        context,
        Fluent2Theme.of(context).motion.faster,
      );
      _shown.reverse();
    }
  }

  // Whether the anchor's route is its navigator's top one.
  bool _routeCurrent = true;

  Object get _group => widget.groupId ?? this;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _hearEscape(false);
    _shown.dispose();
    super.dispose();
  }

  // A route pushed over the anchor's on its own navigator.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final pushedOver = _routeCurrent && !current;
    _routeCurrent = current;
    if (pushedOver) _closeCovered();
  }

  // A route pushed on another navigator (an alert on the root navigator over
  // a page in a nested one) leaves the anchor's route current in its own,
  // but takes the focus out of the scope the anchor's navigator holds round
  // its page. Focus parked on the root scope (the app in the background)
  // and focus moving about the page leave it open.
  void _focusMoved() {
    if (widget.controller.isShowing && _focusLeftRoute) _closeCovered();
  }

  bool get _focusLeftRoute {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null || primary == FocusManager.instance.rootScope) {
      return false;
    }
    final navigator = Navigator.maybeOf(context)?.focusNode;
    final here = Focus.maybeOf(context, scopeOk: true, createDependency: false);
    if (navigator == null || here == null) return false;
    FocusNode? scope;
    for (final node in [here, ...here.ancestors]) {
      if (identical(node.parent, navigator)) {
        scope = node;
        break;
      }
    }
    if (scope == null) return false;
    return primary != scope && !primary.ancestors.contains(scope);
  }

  // Closed once this frame is built, through the owner's own dismissal.
  void _closeCovered() {
    if (!widget.controller.isShowing) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !widget.controller.isShowing) return;
        if (_routeCurrent && !_focusLeftRoute) return;
        _dismiss();
      })
      ..ensureVisualUpdate();
  }

  void _dismiss() {
    final dismiss = widget.onDismiss;
    if (dismiss != null) {
      dismiss();
    } else {
      widget.controller.hide();
    }
  }

  // The owners show and hide the popover inside setState, so this builds
  // again each time it opens or closes, and the back and the portal follow
  // it.
  @override
  Widget build(BuildContext context) {
    _follow();
    return PopScope<Object?>(
      canPop: !widget.controller.isShowing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.controller.isShowing) _dismiss();
      },
      child: TapRegion(
        groupId: _group,
        child: CompositedTransformTarget(
          link: _link,
          child: OverlayPortal(
            controller: _portal,
            overlayChildBuilder: _overlay,
            child: KeyedSubtree(key: _anchor, child: widget.child),
          ),
        ),
      ),
    );
  }

  Widget _overlay(BuildContext context) {
    final anchor = _anchor.currentContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(this.context).context.findRenderObject() as RenderBox?;
    if (anchor == null || overlay == null || !anchor.hasSize) {
      return const SizedBox.shrink();
    }
    final origin = anchor.localToGlobal(Offset.zero, ancestor: overlay);
    final rect = origin & anchor.size;
    final screen = overlay.size;
    final media = MediaQuery.of(context);
    final edge = Fluent2Spacing.s;
    final gap = Fluent2Spacing.xs;
    final below =
        screen.height -
        math.max(media.viewInsets.bottom, media.padding.bottom) -
        rect.bottom -
        gap -
        edge;
    final above = rect.top - media.padding.top - gap - edge;
    final width = (widget.width ?? rect.width)
        .clamp(
          math.min(widget.minWidth, screen.width - 2 * edge),
          screen.width - 2 * edge,
        )
        .toDouble();
    // From the field's start edge, moved as far as keeps it on the screen.
    final rtl = Directionality.of(this.context) == TextDirection.rtl;
    final left = (rtl ? rect.right - width : rect.left)
        .clamp(edge, math.max(edge, screen.width - edge - width))
        .toDouble();
    final dx = left - rect.left;
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.topLeft,
        followerAnchor: Alignment.topLeft,
        // The window's own column at the field, so the popover is hit on
        // either side of it.
        offset: Offset(dx, -rect.top),
        child: CustomSingleChildLayout(
          delegate: _PopoverLayout(
            field: rect,
            gap: gap,
            width: width,
            maxHeight: widget.maxHeight,
            isWhole: widget.isWhole && media.viewInsets.bottom == 0,
            above: above,
            below: below,
            side: _side,
          ),
          // In a popover's group too: a pick in it leaves a popover the field
          // is in open.
          child: RawPopoverTapRegion(
            child: TapRegion(
              groupId: _group,
              onTapOutside: (_) {
                if (widget.controller.isShowing) widget.onDismiss?.call();
              },
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): () {
                    if (!widget.controller.isShowing) return;
                    widget.onDismiss?.call();
                    widget.opener?.requestFocus();
                  },
                },
                // Painted on a layer of its own, as the field's page is: it
                // repaints alone as its rows light, and its pixels are read on
                // the same grid as the field's.
                child: RepaintBoundary(
                  // In, it fades and slides from the field; out, it fades,
                  // taking no taps, no focus and no reader while it goes.
                  child: IgnorePointer(
                    ignoring: !widget.controller.isShowing,
                    child: ExcludeFocus(
                      excluding: !widget.controller.isShowing,
                      child: ExcludeSemantics(
                        excluding: !widget.controller.isShowing,
                        child: AnimatedBuilder(
                          animation: _shown,
                          builder: (context, child) {
                            final t = _shown.value;
                            final eased =
                                _shown.status == AnimationStatus.reverse
                                ? Fluent2Theme.of(context).motion.accelerateMid
                                      .transform(t)
                                : Fluent2Theme.of(context).motion.decelerateMid
                                      .transform(t);
                            return Opacity(
                              opacity: eased,
                              child: Transform.translate(
                                offset: Offset(
                                  0,
                                  (1 - eased) *
                                      (_side.below
                                          ? -Fluent2Spacing.s
                                          : Fluent2Spacing.s),
                                ),
                                child: child,
                              ),
                            );
                          },
                          child: widget.popover(context),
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
  }
}

/// Which side of the field the popover is on. It stays there while it is open.
class _PopoverSide {
  bool? _below;
  (double, double)? _for;

  bool get below => _below ?? true;

  void forget() => _below = _for = null;

  /// The side chosen for this room, or null.
  bool? within(double above, double below) =>
      _for == (above, below) ? _below : null;

  void choose({required bool below, required (double, double) within}) {
    _below = below;
    _for = within;
  }
}

/// Places the popover.
class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout({
    required this.field,
    required this.gap,
    required this.width,
    required this.maxHeight,
    required this.isWhole,
    required this.above,
    required this.below,
    required this.side,
  });

  /// Where the field is.
  final Rect field;
  final double gap;
  final double width;
  final double maxHeight;
  final bool isWhole;

  /// The room above and below the field.
  final double above;
  final double below;
  final _PopoverSide side;

  double get _top => field.top - gap - above;
  double get _bottom => field.bottom + gap + below;

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(width, constraints.maxHeight);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = isWhole
        ? _bottom - _top
        : switch (side.within(above, below)) {
            true => below,
            false => above,
            null => math.max(above, below),
          };
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.min(maxHeight, math.max(48, room)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final under =
        side.within(above, below) ??
        (childSize.height <= below || below >= above);
    side.choose(below: under, within: (above, below));
    final top = under ? field.bottom + gap : field.top - gap - childSize.height;
    return Offset(
      0,
      isWhole ? math.max(_top, math.min(top, _bottom - childSize.height)) : top,
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      field != old.field ||
      gap != old.gap ||
      width != old.width ||
      maxHeight != old.maxHeight ||
      isWhole != old.isWhole ||
      above != old.above ||
      below != old.below ||
      side != old.side;
}

/// The surface of a popover or a list of options.
class Fluent2PopoverSurface extends StatelessWidget {
  /// A surface around [child].
  const Fluent2PopoverSurface({
    required this.child,
    this.padding = const EdgeInsets.all(Fluent2Spacing.xs),
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.menuTheme].
  ///
  /// Uses only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `depth` and `shadows`.
  final Fluent2Style? style;

  /// The content.
  final Widget child;

  /// The space around [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([style, t.menuTheme], const {});
    final shadows = fluent2Shadows(look, t.shadows.shadow16);
    return fluent2MenuPlate(
      t,
      look,
      fill: look.backgroundColor ?? t.colors.neutralBackground1,
      side: fluent2Border(t, look, fluent2FloatingLine(t, shadows)),
      radius: BorderRadius.circular(t.radiusMedium),
      shape: look.outline(t, RawCorner.small),
      shadows: shadows,
      padding: look.padding(Directionality.of(context)) ?? padding,
      clip: true,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsets.all(Fluent2Spacing.xs),
        ),
      );
  }
}

/// An option in an open list, with a check mark while it is [selected]. The
/// selects use it by themselves.
class Fluent2OptionRow extends StatelessWidget {
  /// An option with [label].
  const Fluent2OptionRow({
    this.content,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.secondary,
    this.multiselect = false,
    this.highlighted = false,
    this.focusNode,
    super.key,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? content;

  /// Whether it is selected.
  final bool selected;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before [label].
  final Widget? icon;

  /// A second, grey text at the end.
  final String? secondary;

  /// Whether several options can be selected, which shows check boxes.
  final bool multiselect;

  /// Whether the keyboard is on it.
  final bool highlighted;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => Fluent2Pressable(
    onPressed: onPressed,
    semanticLabel: label,
    value: secondary,
    selected: selected,
    focusNode: focusNode,
    // An option's ring is one line, as its list draws it.
    ring: false,
    builder: (context, states) => Fluent2OptionSurface(
      content: content,
      label: label,
      selected: selected,
      states: states,
      icon: icon,
      secondary: secondary,
      multiselect: multiselect,
      highlighted: highlighted || states.contains(WidgetState.focused),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('content', content, defaultValue: null),
    );
    properties
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('secondary', secondary, defaultValue: null))
      ..add(
        FlagProperty('multiselect', value: multiselect, ifTrue: 'multiselect'),
      )
      ..add(
        FlagProperty('highlighted', value: highlighted, ifTrue: 'highlighted'),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// The space above and below each option.
EdgeInsets fluent2OptionGap(Fluent2ThemeData t) =>
    EdgeInsets.symmetric(vertical: t.spacing.xxs / 2);

/// How an option in an open list looks.
class Fluent2OptionSurface extends StatelessWidget {
  /// An option with [label] in [states].
  const Fluent2OptionSurface({
    this.content,
    required this.label,
    required this.selected,
    required this.states,
    this.icon,
    this.secondary,
    this.multiselect = false,
    this.highlighted = false,
    this.columns,
    super.key,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? content;

  /// Whether it is selected.
  final bool selected;

  /// The current states.
  final Set<WidgetState> states;

  /// An icon before [label].
  final Widget? icon;

  /// A second, grey text at the end.
  final String? secondary;

  /// Whether several options can be selected, which shows check boxes.
  final bool multiselect;

  /// Whether the keyboard is on it.
  final bool highlighted;

  /// Where the icon and the label start, in a list whose options are never
  /// selected. Null leaves room for a check mark before them.
  final ({double icon, double label})? columns;

  // The share of [secondary] in the room for both texts: more than half only
  // where the label needs less.
  double _secondShare(BuildContext context, Fluent2ThemeData t) {
    final own = fluent2TextWidth(context, [secondary!], t.caption1);
    final first = fluent2TextWidth(context, [label], t.body1);
    return own > first ? own / (own + first) : .5;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final press = states.press;
    final ink = press.pick(
      c.neutralForeground1,
      c.neutralForeground1Hover,
      c.neutralForeground1Pressed,
      c.neutralForegroundDisabled,
    );
    final Widget check;
    if (multiselect) {
      final off = press == Fluent2Press.disabled;
      check = Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected && !off
              ? c.compoundBrandBackground
              : c.transparentBackground,
          borderRadius: BorderRadius.circular(t.radiusSmall),
          border: Border.all(
            color: off
                ? c.neutralForegroundDisabled
                : selected
                ? c.compoundBrandBackground
                : c.neutralStrokeAccessible,
          ),
        ),
        child: selected
            ? Icon(
                Fluent2Icons.checkmark12Filled,
                size: 12,
                color: off
                    ? c.neutralForegroundDisabled
                    : c.neutralForegroundInverted,
              )
            : null,
      );
    } else {
      check = SizedBox(
        width: 16,
        child: selected
            ? Icon(
                Fluent2Icons.checkmark16Filled,
                size: 16,
                // Fluent React's Option: the check in the row's own ink
                // (Windows keeps its accent).
                color: fluent2OnWindows(t) ? fluent2ChosenColor(c, press) : ink,
              )
            : null,
      );
    }
    final words = fluent2Text(
      content ?? Text(label),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: t.body1.c(ink),
    );
    final row = Container(
      constraints: BoxConstraints(
        minHeight: Fluent2Layout.controlExtent(
          context,
          Fluent2Mobile.menuRow(t),
        ),
      ),
      // The check stands 2 into the start room and 2 + 4 before the
      // words (Fluent's negative margin and column gap).
      padding: EdgeInsetsDirectional.fromSTEB(
        columns?.icon ?? t.spacing.sNudge,
        t.spacing.sNudge,
        // Clear of a long list's scroll bar.
        secondary == null ? t.spacing.s : t.spacing.m,
        t.spacing.sNudge,
      ),
      decoration: BoxDecoration(
        // Fluent React's Option marks the chosen option with its check
        // alone: the row steps the neutral fill as any other. Windows'
        // ComboBox item keeps its selection fill and pill.
        color:
            fluent2WinRowFill(t, press, chosen: selected) ??
            fluent2RowFill(
              c,
              press,
              chosen: selected && fluent2OnWindows(t),
              resting: c.transparentBackground,
            ),
        borderRadius: BorderRadius.circular(t.radiusMedium),
      ),
      child: Row(
        children: [
          if (columns case final columns?)
            Container(
              width: columns.label - columns.icon,
              alignment: AlignmentDirectional.centerStart,
              child: icon == null
                  ? null
                  : fluent2IconSlot(icon!, size: 20, color: ink),
            )
          else ...[
            Padding(
              padding: EdgeInsetsDirectional.only(end: t.spacing.sNudge),
              child: check,
            ),
            if (icon != null) ...[
              fluent2IconSlot(icon!, size: 20, color: ink),
              SizedBox(width: t.spacing.xs),
            ],
          ],
          // The second word at the row's end, as Fluent's secondary
          // content stands; it takes at most half the room when both run
          // long.
          Expanded(
            child: secondary == null
                ? words
                : Fluent2RowLine(
                    gap: t.spacing.s,
                    endShare: _secondShare(context, t),
                    title: words,
                    end: Text(
                      secondary!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption1.c(
                        press == Fluent2Press.disabled
                            ? c.neutralForegroundDisabled
                            : c.neutralForeground3,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
    final chosen = fluent2ChosenRow(
      row: row,
      chosen: selected && fluent2OnWindows(t),
      colors: c,
      press: press,
    );
    if (!highlighted) return chosen;
    // The keyboard's ring over the chosen pill, as a menu's: the ring is
    // the row's outermost line.
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radiusMedium),
        border: Border.all(color: c.strokeFocus2, width: t.strokes.thick),
      ),
      child: chosen,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('content', content, defaultValue: null),
    );
    properties
      ..add(StringProperty('label', label))
      ..add(DiagnosticsProperty<bool>('selected', selected))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('secondary', secondary, defaultValue: null))
      ..add(
        FlagProperty('multiselect', value: multiselect, ifTrue: 'multiselect'),
      )
      ..add(
        FlagProperty('highlighted', value: highlighted, ifTrue: 'highlighted'),
      )
      ..add(
        DiagnosticsProperty<({double icon, double label})>(
          'columns',
          columns,
          defaultValue: null,
        ),
      );
  }
}

/// The options of an open list in a column that scrolls.
class Fluent2ListboxColumn extends StatelessWidget {
  /// A column with [children].
  const Fluent2ListboxColumn({
    required this.children,
    this.empty,
    this.controller,
    super.key,
  });

  /// The options, in order.
  final List<Widget> children;

  /// Shown when there are no options; "No results" in the app's language when
  /// null.
  final String? empty;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    if (children.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: t.spacing.s,
          vertical: t.spacing.sNudge,
        ),
        child: Text(
          empty ?? RawWidgetsLocalizations.of(context).noResultsLabel,
          style: t.body1.c(t.textTertiary),
        ),
      );
    }
    return SingleChildScrollView(
      controller: controller,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.spacing.xxs,
        children: children,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('empty', empty, defaultValue: null))
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      );
  }
}

/// Lets a tap anywhere on [child] focus the text editor inside it.
class Fluent2EditorTaps extends StatelessWidget {
  /// Lets a tap on [child] focus its editor.
  const Fluent2EditorTaps({required this.child, super.key});

  /// The widget with the editor.
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    // No long press of its own, which would take one from a button in [child].
    onTapUp: (details) => fluent2ReachEditor(context, details.globalPosition),
    child: child,
  );
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final touch = Fluent2Layout.padded(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: take,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: t.spacing.s),
        child: Container(
          // No taller than a line of the text.
          height: 18,
          width: touch ? 32 : null,
          padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 5),
          decoration: BoxDecoration(
            color: t.colors.neutralBackground3,
            borderRadius: BorderRadius.circular(t.radiusSmall),
            border: Border.all(
              color: t.colors.neutralStroke1,
              width: t.strokes.thin,
            ),
          ),
          child: Center(
            widthFactor: touch ? null : 1,
            child: touch
                ? Icon(
                    Fluent2Icons.chevronRight12,
                    size: 12,
                    color: t.colors.neutralForeground1,
                  )
                : Text(
                    'Tab',
                    textScaler: TextScaler.noScaling,
                    style: t.caption2
                        .copyWith(height: 1)
                        .c(t.colors.neutralForeground3),
                  ),
          ),
        ),
      ),
    );
  }
}
