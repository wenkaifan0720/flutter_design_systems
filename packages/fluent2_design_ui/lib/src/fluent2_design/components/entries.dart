import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/relief.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/key_focus.dart';
import '../parts/own_words.dart';
import '../parts/well.dart';
import '../theme.dart';
import 'button/button.dart';
import 'date/date_picker.dart';
import 'dialog/dialog.dart';
import 'dropdown/dropdown.dart';
import 'input/field_core.dart';
import 'input/input.dart';
import 'pressable/pressable.dart';
import 'raised.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';
import '../parts/subtle.dart';

/// A password field with a button to show or hide the entered text.
///
/// Tab moves from the field to the button. Space or Enter toggles visibility.
///
/// ```dart
/// Fluent2PasswordField(semanticLabel: 'Password', onChanged: (v) => setState(() => password = v))
/// ```
class Fluent2PasswordField extends StatelessWidget {
  /// A password field.
  const Fluent2PasswordField({
    this.style,
    super.key,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.value,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
    this.validationMessage,
    this.validation,
    this.invalid = false,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
  });

  /// The field's name.
  final String? semanticLabel;

  /// Placeholder text shown when the field is empty.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in its place in the
  /// placeholder's type and text colour; [hintText] (or a [Text]'s words) still names
  /// the field to a screen reader.
  final Widget? hint;

  /// The text, when the page holds it with [onChanged].
  final String? value;

  /// The text, when a controller holds it.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Called when the user edits the password.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the password.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What is wrong, under the field in the error stroke.
  final String? validationMessage;

  /// [validationMessage] as a widget of the app's own, drawn in its place
  /// in the message's type and text colour; a [Text]'s words are what a screen
  /// reader hears.
  final Widget? validation;

  /// Draw the error stroke with no words.
  final bool invalid;

  /// Fluent's `appearance`.
  final Fluent2InputAppearance appearance;

  /// Fluent's `size`.
  final Fluent2InputSize size;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    return RawPasswordReveal(
      focusNode: focusNode,
      showLabel: RawWidgetsLocalizations.of(context).showPasswordLabel,
      hideLabel: RawWidgetsLocalizations.of(context).hidePasswordLabel,
      builder: (context, s) => Fluent2TextField(
        semanticLabel: semanticLabel,
        hintText: hintText,
        hint: hint,
        value: value,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        autofocus: autofocus,
        textInputAction: textInputAction,
        validationMessage: validationMessage,
        validation: validation,
        invalid: invalid,
        appearance: appearance,
        size: size,
        obscureText: s.obscured,
        trailing: Fluent2IconButton(
          Fluent2Icon(s.obscured ? Fluent2Icons.eye : Fluent2Icons.eyeOff),
          semanticLabel: s.toggleLabel,
          size: Fluent2ButtonSize.small,
          appearance: Fluent2ButtonAppearance.transparent,
          onPressed: onChanged != null || controller != null ? s.toggle : null,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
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
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'validationMessage',
          validationMessage,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('validation', validation, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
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

/// A text field with fixed [prefix] and [suffix] text or custom [leading]
/// and [trailing] widgets. The contents follow the enclosing [Directionality].
/// For a URL, wrap the group in a left-to-right [Directionality] so the
/// scheme, hostname, and suffix stay in address order.
///
/// ```dart
/// Fluent2InputGroup(semanticLabel: 'Website', prefix: Text('https://'), suffix: Text('.com'), onChanged: setSite)
/// ```
class Fluent2InputGroup extends StatefulWidget {
  /// A field grouped with its add-ons.
  const Fluent2InputGroup({
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.leading,
    this.trailing,
    this.hintText,
    this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.invalid = false,
    this.appearance = Fluent2InputAppearance.outline,
  });

  /// The field's name.
  final String? semanticLabel;

  /// Fixed words before the text.
  final Widget? prefix;

  /// Fixed words after the text.
  final Widget? suffix;

  /// A control or glyph before [prefix].
  final Widget? leading;

  /// A control or glyph after [suffix].
  final Widget? trailing;

  /// Its empty words.
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in its place in the
  /// placeholder's type and text colour; [hintText] (or a [Text]'s words) still names
  /// the field to a screen reader.
  final Widget? hint;

  /// The text; null keeps its own.
  final TextEditingController? controller;

  /// Told each edit.
  final ValueChanged<String>? onChanged;

  /// Told the text on the keyboard's action.
  final ValueChanged<String>? onSubmitted;

  /// False draws it out of use.
  final bool enabled;

  /// Draw the error stroke.
  final bool invalid;

  /// Fluent's `appearance`.
  final Fluent2InputAppearance appearance;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.textField].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  State<Fluent2InputGroup> createState() => _Fluent2InputGroupState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(fluent2WidgetProperty('prefix', prefix, defaultValue: null))
      ..add(fluent2WidgetProperty('suffix', suffix, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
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

class _Fluent2InputGroupState extends State<Fluent2InputGroup> {
  FocusNode? _ownFocus;
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'input group'));
  TextEditingController? _own;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _ownFocus?.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [widget.style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = widget.enabled;
    final ink = live ? c.neutralForeground3 : c.neutralForegroundDisabled;
    Widget words(Widget w) =>
        fluent2Text(w, maxLines: 1, style: t.body1.c(ink));
    return RawInputGroup(
      focusNode: _focus,
      enabled: live,
      isError: widget.invalid,
      builder: (context, states, field) => Fluent2FieldFrame(
        appearance: widget.appearance,
        focused: states.focused,
        enabled: live,
        invalid: states.error,
        textNode: true,
        padding: EdgeInsets.symmetric(horizontal: t.spacing.mNudge),
        child: Row(
          spacing: t.spacing.xs,
          children: [
            ?widget.leading,
            if (widget.prefix != null) words(widget.prefix!),
            Expanded(child: field),
            if (widget.suffix != null) words(widget.suffix!),
            ?widget.trailing,
          ],
        ),
      ),
      child: Semantics(
        label: widget.semanticLabel,
        child: Fluent2FieldEditor(
          isError: widget.invalid,
          autofocus: widget.autofocus,
          controller: _text,
          focusNode: _focus,
          enabled: live,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: t.body1.c(
            live ? c.neutralForeground1 : c.neutralForegroundDisabled,
          ),
          hint: widget.hintText,
          hintWidget: widget.hint,
          hintStyle: t.body1.c(
            live
                ? fluent2PlaceholderColor(t, widget.appearance)
                : c.neutralForegroundDisabled,
          ),
        ),
      ),
    );
  }
}

/// Fluent's slider with two thumbs: a span between [min] and [max], the rail
/// filled in the brand between them. Each thumb takes the arrows. Null
/// [onChanged] draws it out of use.
///
/// ```dart
/// Fluent2RangeSlider(semanticLabel: 'Price', values: const RawRangeValues(20, 80), onChanged: setPrice)
/// ```
class Fluent2RangeSlider extends StatelessWidget {
  /// A slider over [values].
  const Fluent2RangeSlider({
    this.style,
    super.key,
    required this.values,
    required this.onChanged,
    this.semanticLabel,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.minGap = 0,
    this.onChangeEnd,
    this.valueLabel,
  });

  /// The span.
  final RawRangeValues values;

  /// Told each span as it moves; null draws it out of use.
  final ValueChanged<RawRangeValues>? onChanged;

  /// Told the span let go at.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// Its name; each thumb's is this with its end.
  final String? semanticLabel;

  /// The low end of the rail.
  final double min;

  /// The high end of the rail.
  final double max;

  /// How many steps the rail has; null is continuous.
  final int? divisions;

  /// The least the two may stand apart.
  final double minGap;

  /// A value's words; null says the number.
  final String Function(double value)? valueLabel;

  static const _thumb = 20.0;

  /// How it looks, round the whole part: a plate, border, outline, padding and
  /// least size, and the text colour of the text and icons it leaves unstyled
  /// ([Fluent2Styled]). The parts inside read
  /// [Fluent2ComponentThemes.slider].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final live = onChanged != null;
    String say(double v) =>
        valueLabel?.call(v) ??
        (v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1));
    return RawRangeSlider(
      values: values,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      semanticFormatterCallback: say,
      startLabel: semanticLabel == null
          ? RawWidgetsLocalizations.of(context).rangeSliderStartLabel
          : '$semanticLabel, ${RawWidgetsLocalizations.of(context).rangeSliderStartLabel}',
      endLabel: semanticLabel == null
          ? RawWidgetsLocalizations.of(context).rangeSliderEndLabel
          : '$semanticLabel, ${RawWidgetsLocalizations.of(context).rangeSliderEndLabel}',
      trackBuilder: (context, track) => SizedBox(
        height: 32,
        child: CustomPaint(
          painter: _RailPainter(
            start: track.start,
            end: track.end,
            inset: _thumb / 2,
            rail: live
                ? c.neutralStrokeAccessible
                : fluent2Step(t, c.neutralStrokeDisabled),
            fill: live
                ? c.compoundBrandBackground
                : c.neutralForegroundDisabled,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
      thumbBuilder: (context, index, states) {
        final fill = !live
            ? c.neutralForegroundDisabled
            : states.press.pick(
                c.compoundBrandBackground,
                c.compoundBrandBackgroundHover,
                c.compoundBrandBackgroundPressed,
              );
        return Center(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: _thumb,
                height: _thumb,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.neutralBackground1,
                  border: Border.all(
                    color: live
                        ? c.neutralStroke1
                        : c.neutralForegroundDisabled,
                  ),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                  ),
                ),
              ),
              if (states.focused)
                const SizedBox(
                  width: _thumb + 4,
                  height: _thumb + 4,
                  child: IgnorePointer(child: Fluent2FocusRing(radius: 12)),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: 0))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'valueLabel',
          valueLabel,
        ),
      );
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter({
    required this.start,
    required this.end,
    required this.inset,
    required this.rail,
    required this.fill,
    required this.rtl,
  });

  final double start;
  final double end;
  final double inset;
  final Color rail;
  final Color fill;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final width = math.max(0.0, size.width - inset * 2);
    final cy = size.height / 2;
    // The rail's round ends.
    const r = Radius.circular(2);
    final whole = Rect.fromLTWH(inset, cy - 2, width, 4);
    canvas.drawRRect(RRect.fromRectAndRadius(whole, r), Paint()..color = rail);
    final a = rtl ? 1 - end : start;
    final b = rtl ? 1 - start : end;
    canvas.drawRect(
      Rect.fromLTRB(inset + width * a, cy - 2, inset + width * b, cy + 2),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.start != start ||
      old.end != end ||
      old.rail != rail ||
      old.fill != fill ||
      old.inset != inset ||
      old.rtl != rtl;
}

/// A place to drop or browse for files: a subtle plane (Fluent's second
/// background, a shade darker under the pointer and pressed) met by its solid
/// 1 hairline, its corners 8, the upload glyph over [label] in body1 strong
/// and the [hint] in caption1, with the browse link at its foot. A press anywhere on it calls [onPressed]; null
/// draws it out of use. The app reads the files; the zone is only the place, and an app that takes drops sets
/// [dragging] while one is over it: the plane takes its hover shade and the hairline the brand stroke.
///
/// ```dart
/// Fluent2FileUpload(label: Text('Upload the contract'), hint: Text('PDF or DOCX, up to 10 MB'), onPressed: pick)
/// ```
class Fluent2FileUpload extends StatelessWidget {
  /// A drop zone.
  const Fluent2FileUpload({
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
    required this.onPressed,
    this.label,
    this.hint,
    this.browseLabel,
    this.invalid = false,
    this.dragging = false,
  });

  /// What a press does: open the platform's file chooser.
  final VoidCallback? onPressed;

  /// What to put here; null is [Fluent2Localizations.dropFiles].
  final Widget? label;

  /// What it takes.
  final Widget? hint;

  /// The link's words; null is [Fluent2Localizations.browseFiles].
  final Widget? browseLabel;

  /// The last file was refused: the danger stroke.
  final bool invalid;

  /// Whether a dragged file is over it: the plane takes its hover shade and
  /// the hairline Fluent's brand stroke, until the file leaves or is let go.
  /// A zone out of use stays as it is.
  final bool dragging;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.pickers]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final words = Fluent2Localizations.of(context);
    final title = label ?? Text(words.dropFiles);
    return Fluent2Pressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: fluent2PlainText(title),
      hint: fluent2PlainText(hint),
      // Its own, or that of a field round it.
      isError: invalid || RawInputDecorator.isErrorOf(context),
      radius: t.radiusXLarge,
      builder: (context, states) {
        final live = states.enabled;
        final press = states.press;
        final over = live && dragging && !states.error;
        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 120),
          padding: EdgeInsets.all(t.spacing.l),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radiusXLarge),
            border: Border.all(
              color: !live
                  ? fluent2Step(t, c.neutralStrokeDisabled)
                  : states.error
                  ? c.statusDangerBorder2
                  : over
                  ? c.brandStroke1
                  : press.pick(
                      c.neutralStroke1,
                      c.neutralStroke1Hover,
                      c.neutralStroke1Pressed,
                    ),
            ),
            color: !live
                ? fluent2WellDisabled(t)
                : over
                ? c.neutralBackground2Hover
                : press.pick(
                    c.neutralBackground2,
                    c.neutralBackground2Hover,
                    c.neutralBackground2Pressed,
                  ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: t.spacing.xs,
            children: [
              Icon(
                Fluent2Icons.arrowUpload,
                size: 24,
                color: live
                    ? c.neutralForeground3
                    : c.neutralForegroundDisabled,
              ),
              fluent2Text(
                title,
                textAlign: TextAlign.center,
                style: t.body1Strong.c(
                  live ? c.neutralForeground1 : c.neutralForegroundDisabled,
                ),
              ),
              if (hint != null)
                fluent2Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: t.caption1.c(
                    live ? t.textTertiary : c.neutralForegroundDisabled,
                  ),
                ),
              fluent2Text(
                browseLabel ?? Text(words.browseFiles),
                style: t.body1.c(
                  live ? c.brandForegroundLink : c.neutralForegroundDisabled,
                ),
              ),
            ],
          ),
        );
      },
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
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(
        fluent2WidgetProperty('browseLabel', browseLabel, defaultValue: null),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'))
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

/// A span of days on Fluent's calendar: two months side by side where there's
/// space and one where there's not, the ends on the brand disc and the days
/// between on its tint. Holds its range in [controller], the caller's own
/// (made in range mode, `RawCalendarController(firstDate: start,
/// lastDate: end, mode: RawCalendarMode.range)`, and disposed by the
/// caller). [showFluent2DateRangePicker] raises one in a dialog.
///
/// ```dart
/// Fluent2DateRangePicker(controller: stay)
/// ```
class Fluent2DateRangePicker extends StatelessWidget {
  /// A range picker over [controller].
  const Fluent2DateRangePicker({
    this.style,
    super.key,
    required this.controller,
    this.onChanged,
    this.months,
    this.firstDayOfWeek,
    this.invalid = false,
  });

  /// The days and the range.
  final RawCalendarController controller;

  /// Told the range as it changes.
  final ValueChanged<RawDateRange?>? onChanged;

  /// How many months show; null fits the space.
  final int? months;

  /// The week's first day ([DateTime.monday] … [DateTime.sunday]); null is
  /// the app's localizations' (RawWidgetsLocalizations.firstDayOfWeek; English is
  /// Sunday). Pass it only to override the locale.
  final int? firstDayOfWeek;

  /// Whether the chosen range is wrong: a red stroke (`paletteRedBorder2`)
  /// rounds the months, as an invalid input's stroke rounds it. A
  /// `Fluent2FormField` whose validation is an error does the same; the
  /// field says it, as a calendar's days are never marked invalid.
  final bool invalid;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.pickers]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final words = Fluent2Localizations.of(context);
    // The month buttons come before the grid, as they stand over it.
    Widget first(Widget button) =>
        FocusTraversalOrder(order: const NumericFocusOrder(0), child: button);
    final wrong = invalid || RawInputDecorator.isErrorOf(context);
    final picker = LayoutBuilder(
      builder: (context, box) {
        final room = box.hasBoundedWidth ? box.maxWidth : 640.0;
        final count = months ?? (room >= 640 ? 2 : 1);
        // A day is 32 square; under a finger at least the floor where an app
        // raises it past that, so a day never reaches into its neighbour's,
        // the grid scrolling where the months do not fit; a whole even
        // number of pixels, so its disc and number sit on whole pixels in it.
        final cell =
            (Fluent2Layout.controlExtent(context, 32) / 2).ceilToDouble() * 2;
        final least = 7 * cell * count + t.spacing.xxl * (count - 1);
        final grid = RawCalendarDatePicker(
          controller: controller,
          months: count,
          firstWeekday: firstDayOfWeek,
          minDayWidth: cell,
          onChanged: (_) => onChanged?.call(controller.selectedRange),
          monthLabel: words.monthYear,
          dayLabel: words.fullDate,
          monthsBuilder: (context, list) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: t.spacing.xxl,
            children: [for (final m in list) Expanded(child: m)],
          ),
          weekdayBuilder: (context, weekday, label) => Center(
            child: ExcludeSemantics(
              child: Text(
                words.weekdaysShort[weekday - 1],
                style: t.caption1Strong.c(c.neutralForeground2),
              ),
            ),
          ),
          headerBuilder: (context, h) => Padding(
            padding: EdgeInsets.only(bottom: t.spacing.s),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: t.spacing.xs),
                    child: Text(
                      h.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.body1Strong,
                    ),
                  ),
                ),
                first(
                  Fluent2IconButton(
                    const Fluent2Icon(Fluent2Icons.chevronLeft),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .previousMonthTooltip,
                    size: Fluent2ButtonSize.small,
                    onPressed: h.previous,
                  ),
                ),
                first(
                  Fluent2IconButton(
                    const Fluent2Icon(Fluent2Icons.chevronRight),
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .nextMonthTooltip,
                    size: Fluent2ButtonSize.small,
                    onPressed: h.next,
                  ),
                ),
              ],
            ),
          ),
          // The band runs from the start to the end, or to the day the
          // pointer or the keyboard rests on after the first press
          // (isPreviewEnd), which stands as the end it would be. A start
          // leads the band only when the range or its preview runs past it.
          dayBuilder: (context, day, states) => _RangeDay(
            day,
            states,
            cell,
            first:
                firstDayOfWeek ??
                RawWidgetsLocalizations.of(context).firstDayOfWeek,
            lead:
                day.isRangeStart &&
                ((day.inRange && !day.isRangeEnd) ||
                    (day.inPreview && !day.isPreviewEnd)),
            tail: !day.isRangeStart && (day.isRangeEnd || day.isPreviewEnd),
          ),
        );
        final calendar = FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: grid,
          ),
        );
        return !box.hasBoundedWidth || room >= least
            ? calendar
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: least, child: calendar),
              );
      },
    );
    // The stroke stands just outside the months, so it never crosses a day.
    return CustomPaint(
      foregroundPainter: wrong
          ? _InvalidStroke(
              color: t.sharedColors.paletteRedBorder2,
              radius: t.radiusMedium,
              width: t.strokes.thin,
              outset: t.spacing.xs,
            )
          : null,
      child: picker,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: null))
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _RangeDay extends StatelessWidget {
  const _RangeDay(
    this.day,
    this.states,
    this.cell, {
    required this.first,
    required this.lead,
    required this.tail,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;

  /// The day's width: 32, or under a finger the minimum touch target where an app
  /// raises it past that (its disc and band 28, or 4 short of the cell). Its
  /// height is the same, or the look's minimum tap target where that is taller.
  final double cell;

  /// The week's first day ([DateTime.monday] … [DateTime.sunday]): a day
  /// there starts its row.
  final int first;

  /// The band starts here, at the disc's centre, and runs on.
  final bool lead;

  /// The band ends here, at the disc's centre.
  final bool tail;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final end =
        day.isRangeStart || day.isRangeEnd || day.selected || day.isPreviewEnd;
    final half = lead || tail;
    final band = half || ((day.inRange || day.inPreview) && !end);
    final live = day.enabled;
    final press = states.press;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The band reaches half a device pixel into a neighbour only where the
    // neighbour carries it on: not past its row's ends, nor its month's.
    final date = day.date;
    final reach = 1 / MediaQuery.devicePixelRatioOf(context) / 2;
    final opens = date.weekday == first || date.day == 1;
    final last = first == DateTime.monday ? DateTime.sunday : first - 1;
    final closes =
        date.weekday == last ||
        DateTime(date.year, date.month, date.day + 1).month != date.month;
    final toStart = opens ? 0.0 : reach;
    final toEnd = closes ? 0.0 : reach;
    // The disc and the band: 28 on a 32 day; 4 short of a larger cell (a
    // raised floor's), as the date picker's phone disc, so the chosen ground
    // fills its cell and two weeks' bands never touch.
    final disc = cell > 32 ? cell - 4 : 28.0;
    final height = math.max(cell, RawTapTargets.of(context).sizeOn().height);
    // A day outside the band under the pointer or a press: Fluent's
    // calendar tints and its static ink, as the date picker's day.
    final tinted = fluent2OnTintedBackground(t);
    final lit =
        live &&
        !end &&
        !band &&
        !tinted &&
        (press == Fluent2Press.hover || press == Fluent2Press.pressed);
    final ink = !live
        ? c.neutralForegroundDisabled
        : end
        ? c.neutralForegroundOnBrand
        : lit
        ? c.neutralForeground1Static
        : !day.inMonth
        ? c.neutralForeground3
        : band
        ? c.brandForeground2
        : c.neutralForeground1;
    final Widget face = Stack(
      alignment: Alignment.center,
      children: [
        if (band && day.inMonth)
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: !half
                  ? Alignment.center
                  : lead != rtl
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              widthFactor: half ? 0.5 : 1,
              heightFactor: disc / height,
              child: CustomPaint(
                painter: _Band(
                  fluent2BrandWell(t),
                  rtl ? toEnd : toStart,
                  rtl ? toStart : toEnd,
                ),
              ),
            ),
          ),
        Container(
          width: disc,
          height: disc,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: end && live
                ? press.pick(
                    c.brandBackground,
                    c.brandBackgroundHover,
                    c.brandBackgroundPressed,
                  )
                : band
                ? null
                : live
                ? press.pick(
                    c.transparentBackground,
                    tinted
                        ? fluent2SubtleStep(t, c.subtleBackgroundHover)
                        : fluent2SubtleStep(t, c.brandBackgroundInvertedHover),
                    tinted
                        ? fluent2SubtleStep(t, c.subtleBackgroundPressed)
                        : fluent2SubtleStep(
                            t,
                            c.brandBackgroundInvertedPressed,
                          ),
                  )
                : null,
            border: day.isToday && !end
                ? Border.all(color: c.compoundBrandStroke)
                : null,
          ),
          child: Text(
            day.label,
            textScaler: TextScaler.noScaling,
            style: (end ? t.body1Strong : t.body1).figuresIn(t).c(ink),
          ),
        ),
        if (states.focused)
          SizedBox(
            width: disc + 4,
            height: disc + 4,
            child: IgnorePointer(child: Fluent2FocusRing(radius: disc / 2 + 2)),
          ),
      ],
    );
    return SizedBox(height: height, child: face);
  }
}

/// A day's share of a range's band, reaching [left] and [right] (half a
/// device pixel, where a neighbour's band carries on) past its own edges, so
/// where the month's columns fall on a fraction of a pixel the days' bands
/// still meet: each pixel between two is wholly under one of them, no lighter
/// seam of the page between.
class _Band extends CustomPainter {
  _Band(this.color, this.left, this.right);

  final Color color;
  final double left;
  final double right;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(-left, 0, size.width + right, size.height),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color || old.left != left || old.right != right;
}

/// Raises a [Fluent2DateRangePicker] in Fluent's dialog; answers the range on
/// OK, or null.
///
/// ```dart
/// final stay = await showFluent2DateRangePicker(context, firstDate: today, lastDate: nextYear);
/// ```
Future<RawDateRange?> showFluent2DateRangePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  RawDateRange? initial,
  String? title,
}) => showFluent2Dialog<RawDateRange>(
  context,
  builder: (dialogContext) => _RangeDialog(
    firstDate: firstDate,
    lastDate: lastDate,
    initial: initial,
    title: title,
  ),
);

/// showFluent2DateRangePicker's dialog: it holds the range's controller for
/// as long as it stands, and lets it go with it.
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({
    required this.firstDate,
    required this.lastDate,
    required this.initial,
    required this.title,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final RawDateRange? initial;
  final String? title;

  @override
  State<_RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<_RangeDialog> {
  late final RawCalendarController _controller = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: RawCalendarMode.range,
    selectedRange: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return Fluent2Dialog(
      // In a language with neither the app's word nor ui_core's, no title
      // rather than Fluent 2's English, and the dialog is named by ui_core's
      // word for one.
      title: Text(
        widget.title ??
            fluent2LocalizedString(context, (w) => w.chooseDates) ??
            '',
      ),
      content: Fluent2DateRangePicker(controller: _controller),
      actions: [
        Fluent2Button(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.cancelButtonLabel),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: _controller.selectedRange?.isComplete ?? false
                ? () => Navigator.of(context).pop(_controller.selectedRange)
                : null,
            child: Text(words.okButtonLabel),
          ),
        ),
      ],
    );
  }
}

/// Raises a [Fluent2Calendar] in Fluent's dialog; answers the day pressed, or
/// null.
///
/// ```dart
/// final due = await showFluent2DatePicker(context, value: DateTime(2026, 11, 12));
/// ```
Future<DateTime?> showFluent2DatePicker(
  BuildContext context, {
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTime? today,
  String? title,
}) => showFluent2Dialog<DateTime>(
  context,
  builder: (dialogContext) {
    return Fluent2Dialog(
      title: Text(
        title ??
            fluent2LocalizedString(dialogContext, (w) => w.chooseDate) ??
            RawWidgetsLocalizations.of(dialogContext).datePickerHelpText,
      ),
      content: Center(
        child: Fluent2Calendar(
          value: value,
          firstDate: firstDate,
          lastDate: lastDate,
          today: today,
          onChanged: (d) => Navigator.of(dialogContext).pop(d),
        ),
      ),
      actions: [
        Fluent2Button(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(
            RawWidgetsLocalizations.of(dialogContext).cancelButtonLabel,
          ),
        ),
      ],
    );
  },
);

/// A time of day, neutral of any toolkit: [hour] 0 to 23, [minute] 0 to 59.
///
/// ```dart
/// const Fluent2Time(14, 30)
/// ```
@immutable
class Fluent2Time {
  /// [hour] and [minute] of a day.
  const Fluent2Time(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// 0 to 23.
  final int hour;

  /// 0 to 59.
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is Fluent2Time && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  /// The time as a list writes it, in the app's digits: `09:30`, or
  /// `9:30 AM` on the 12-hour clock (Arabic's ٩:٣٠ م), its figures
  /// [RawTimeFormatting.formatHour]'s and [RawTimeFormatting.formatMinute]'s.
  /// The 12-hour clock's hour is 1 to 12 whatever the language's own clock.
  String _say(
    Fluent2Localizations words,
    RawWidgetsLocalizations figures,
    bool use24Hour,
  ) {
    final time = RawTimeOfDay(hour: hour, minute: minute);
    final mm = figures.formatMinute(time);
    if (use24Hour) {
      return '${figures.formatHour(time, alwaysUse24HourFormat: true)}:$mm';
    }
    final h = figures.formatDecimal(time.hourOfPeriod);
    return '$h:$mm ${hour < 12 ? words.am : words.pm}';
  }
}

/// Fluent's TimePicker: a select of the day's times every [minuteStep]
/// minutes, in the field's own dropdown. Null [onChanged] draws it out of
/// use. [showFluent2TimePicker] asks with two wheels instead.
///
/// ```dart
/// Fluent2TimePicker(semanticLabel: 'Starts', value: const Fluent2Time(9, 30), onChanged: setStart)
/// ```
class Fluent2TimePicker extends StatelessWidget {
  /// A time picker.
  const Fluent2TimePicker({
    this.style,
    super.key,
    required this.onChanged,
    this.value,
    this.semanticLabel,
    this.minuteStep = 30,
    this.use24Hour,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.invalid = false,
  }) : assert(minuteStep > 0 && minuteStep <= 60);

  /// The time chosen.
  final Fluent2Time? value;

  /// Told the time pressed; null draws it out of use.
  final ValueChanged<Fluent2Time>? onChanged;

  /// Its name.
  final String? semanticLabel;

  /// The minutes between the times it lists.
  final int minuteStep;

  /// `14:30` rather than `2:30 PM`; null follows the platform's setting
  /// (`MediaQuery.alwaysUse24HourFormatOf`).
  final bool? use24Hour;

  /// Fluent's `appearance`.
  final Fluent2InputAppearance appearance;

  /// Fluent's `size`.
  final Fluent2InputSize size;

  /// Draw the error stroke.
  final bool invalid;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.pickers]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final words = Fluent2Localizations.of(context);
    final figures = RawWidgetsLocalizations.of(context);
    final clock24 = use24Hour ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final times = <Fluent2Time>[
      for (var m = 0; m < 24 * 60; m += minuteStep)
        Fluent2Time(m ~/ 60, m % 60),
      if (value != null && value!.minute % minuteStep != 0) value!,
    ]..sort((a, b) => (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute));
    return Fluent2Select<Fluent2Time>(
      options: [
        for (final time in times)
          Fluent2Option(time, time._say(words, figures, clock24)),
      ],
      value: value,
      onChanged: onChanged,
      semanticLabel: semanticLabel,
      // Fluent 2's "Choose a time" in English or the app's own words; else
      // ui_core's "Select time" in the app's language.
      prompt:
          fluent2LocalizedString(context, (w) => w.chooseTime) ??
          RawWidgetsLocalizations.of(context).timePickerDialHelpText,
      appearance: appearance,
      size: size,
      invalid: invalid,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<Fluent2Time>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Fluent2Time>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('minuteStep', minuteStep, defaultValue: 30))
      ..add(
        DiagnosticsProperty<bool>('use24Hour', use24Hour, defaultValue: null),
      )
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
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

/// Asks for a time with an hour wheel and a minute wheel in Fluent's dialog;
/// answers it on OK, or null.
///
/// ```dart
/// final at = await showFluent2TimePicker(context, value: const Fluent2Time(9, 30));
/// ```
Future<Fluent2Time?> showFluent2TimePicker(
  BuildContext context, {
  Fluent2Time? value,
  String? title,
}) {
  var hour = value?.hour ?? 9;
  var minute = value?.minute ?? 0;
  final words = Fluent2Localizations.of(context);
  // The wheels' figures in the app's digits (Arabic's ٠٩ and ٣٠).
  final figures = RawWidgetsLocalizations.of(context);
  return showFluent2Dialog<Fluent2Time>(
    context,
    builder: (dialogContext) => Fluent2Dialog(
      // Not Fluent 2's English in another language: ui_core's "Select time"
      // in the app's language.
      title: Text(
        title ??
            fluent2LocalizedString(context, (w) => w.chooseTime) ??
            RawWidgetsLocalizations.of(context).timePickerDialHelpText,
      ),
      // Hour on the left, then minutes, in a right-to-left app too, as a time
      // is written (٢١:٠٥) and as Material's time picker keeps them.
      content: Row(
        textDirection: TextDirection.ltr,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Fluent2Spacing.l,
        children: [
          SizedBox(
            width: 88,
            child: Fluent2WheelPicker<int>(
              semanticLabel: words.hour,
              items: [for (var h = 0; h < 24; h++) h],
              value: hour,
              looping: true,
              itemLabel: (h) => figures.formatHour(
                RawTimeOfDay(hour: h, minute: 0),
                alwaysUse24HourFormat: true,
              ),
              onChanged: (h) => hour = h,
            ),
          ),
          SizedBox(
            width: 88,
            child: Fluent2WheelPicker<int>(
              semanticLabel: words.minute,
              items: [for (var m = 0; m < 60; m++) m],
              value: minute,
              looping: true,
              itemLabel: (m) =>
                  figures.formatMinute(RawTimeOfDay(hour: 0, minute: m)),
              onChanged: (m) => minute = m,
            ),
          ),
        ],
      ),
      actions: [
        Fluent2Button(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
        ),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          onPressed: () =>
              Navigator.of(dialogContext).pop(Fluent2Time(hour, minute)),
          child: Text(RawWidgetsLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
}

/// A turning drum of choices: the chosen line on the subtle selected fill, its
/// words strong, the lines above and below in the third text colour, drawn smaller
/// round the drum. Drag or fling it, or tap a line; the arrows step it (Page
/// Up and Down by five, Home and End to the ends), typing a choice's first
/// letters finds it, and a screen reader steps it as an adjustable. It is
/// ui_core's `RawPicker`, one column, in Fluent's lines and band.
///
/// ```dart
/// Fluent2WheelPicker<int>(semanticLabel: 'Guests', items: const [1, 2, 3, 4], value: guests, onChanged: setGuests)
/// ```
class Fluent2WheelPicker<T> extends StatefulWidget {
  /// A wheel of [items].
  const Fluent2WheelPicker({
    this.style,
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.itemLabel,
    this.rows = 5,
    this.looping = false,
  }) : assert(rows % 2 == 1 && rows >= 3);

  /// The choices, in order.
  final List<T> items;

  /// The one chosen.
  final T value;

  /// Told each choice it settles on; null draws it out of use.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// A choice's words; null is its `toString`.
  final String Function(T item)? itemLabel;

  /// How many lines show; odd, so one stands in the middle.
  final int rows;

  /// Whether it turns past its ends.
  final bool looping;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.pickers]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  State<Fluent2WheelPicker<T>> createState() => _Fluent2WheelPickerState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        ObjectFlagProperty<String Function(T item)?>.has(
          'itemLabel',
          itemLabel,
        ),
      )
      ..add(IntProperty('rows', rows, defaultValue: 5))
      ..add(FlagProperty('looping', value: looping, ifTrue: 'looping'));
  }
}

class _Fluent2WheelPickerState<T> extends State<Fluent2WheelPicker<T>> {
  static const _line = 36.0;

  String _say(T item) => widget.itemLabel?.call(item) ?? '$item';

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final change = widget.onChanged;
    final live = change != null;
    final items = widget.items;
    return RawPicker(
      motion: const RawMotion.spring(
        dampingRatio: Fluent2Motion.springDamping,
        stiffness: 1600,
      ),
      columns: (_) => [
        RawPickerColumn(
          itemCount: items.length,
          itemLabel: (i) => _say(items[i]),
          semanticLabel: widget.semanticLabel,
          looping: widget.looping,
        ),
      ],
      selection: [math.max(0, items.indexOf(widget.value))],
      onChanged: change == null ? null : (picked) => change(items[picked[0]]),
      itemExtent: _line,
      visibleItemCount: widget.rows,
      // Fluent's drum: a gentle curve, its rows evenly spaced (no squeeze:
      // ui_core's 1.45 is iOS's).
      diameterRatio: 2.2,
      squeeze: 1,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: (item.selected ? t.body1Strong : t.body1)
              .figuresIn(t)
              .c(
                !live || !item.enabled
                    ? c.neutralForegroundDisabled
                    : item.selected
                    ? c.neutralForeground1
                    : t.textTertiary,
              ),
        ),
      ),
      columnBuilder: (context, column, wheel) => Fluent2KeyRing(
        focused: column.states.contains(WidgetState.focused),
        radius: t.radiusMedium,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: _line,
              decoration: BoxDecoration(
                // iOS's selection band in Fluent's grey step, laid over
                // the ground so it shows on the tinted page.
                color: live ? fluent2Well(t) : fluent2WellDisabled(t),
                borderRadius: BorderRadius.circular(t.radiusMedium),
              ),
            ),
            wheel,
          ],
        ),
      ),
    );
  }
}

/// Fluent's colour picker: the saturation and brightness area, the hue strip
/// and with [showAlpha] the opacity strip, each thumb a white ring round its
/// colour, then a swatch and the hex field. Holds its colour in
/// [controller], the caller's own (`RawColorController(const
/// Color(0xFF0F6CBD))`, disposed by the caller).
///
/// ```dart
/// Fluent2ColorPicker(controller: brand)
/// ```
class Fluent2ColorPicker extends StatelessWidget {
  /// A picker over [controller].
  const Fluent2ColorPicker({
    this.style,
    super.key,
    required this.controller,
    this.showAlpha = false,
  });

  /// The colour.
  final RawColorController controller;

  /// Show the opacity strip.
  final bool showAlpha;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.pickers]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final r = BorderRadius.circular(t.radiusMedium);
    final edge = Border.all(color: c.neutralStroke1);
    Widget knob(Set<WidgetState> states, Color fill, double size) => Center(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
              boxShadow: fluent2Shadows(
                Fluent2StyleOf([style, t.components.pickers], states),
                t.shadows.shadow2,
              ),
            ),
          ),
          if (states.focused)
            SizedBox(
              width: size + 6,
              height: size + 6,
              child: IgnorePointer(
                child: Fluent2FocusRing(radius: (size + 6) / 2),
              ),
            ),
        ],
      ),
    );
    return RawColorPicker(
      controller: controller,
      showAlpha: showAlpha,
      areaHeight: 160,
      areaBuilder: (context, a) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFFFFF),
              HSVColor.fromAHSV(1, a.color.hue, 1, 1).toColor(),
            ],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: r,
            border: edge,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
            ),
          ),
        ),
      ),
      areaThumbBuilder: (context, a) =>
          knob(a.states, a.color.withAlpha(1).toColor(), 16),
      trackBuilder: (context, channel, colour) => SizedBox(
        height: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: r,
            border: edge,
            // From the reading start, as the slider's thumb runs: right to
            // left the rainbow mirrors with it, so the thumb stands on the
            // value's own hue.
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: channel == RawColorChannel.alpha
                  ? [
                      colour.withAlpha(0).toColor(),
                      colour.withAlpha(1).toColor(),
                    ]
                  : [
                      for (var h = 0; h <= 360; h += 60)
                        HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
                    ],
            ),
          ),
        ),
      ),
      thumbBuilder: (context, states) => knob(states, c.neutralBackground1, 16),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: t.spacing.s,
        children: [
          ...parts,
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Row(
              spacing: t.spacing.s,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: controller.color,
                    borderRadius: r,
                    border: edge,
                  ),
                ),
                Expanded(child: _HexField(controller: controller)),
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
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<RawColorController>('controller', controller))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'));
  }
}

class _HexField extends StatefulWidget {
  const _HexField({required this.controller});

  final RawColorController controller;

  @override
  State<_HexField> createState() => _HexFieldState();
}

class _HexFieldState extends State<_HexField> {
  late final _text = TextEditingController(text: widget.controller.hex);
  final _focus = FocusNode(debugLabel: 'hex');

  @override
  void didUpdateWidget(_HexField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _text.text != widget.controller.hex) {
      _text.text = widget.controller.hex;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  // A hex code reads left to right in any page, `#` first.
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Fluent2TextField(
      semanticLabel: Fluent2Localizations.of(context).hexColor,
      controller: _text,
      focusNode: _focus,
      onChanged: widget.controller.setHex,
      onSubmitted: widget.controller.setHex,
    ),
  );
}

// A rounded stroke [outset] outside the box it paints over.
class _InvalidStroke extends CustomPainter {
  const _InvalidStroke({
    required this.color,
    required this.radius,
    required this.width,
    required this.outset,
  });

  final Color color;
  final double radius;
  final double width;
  final double outset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(outset - width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_InvalidStroke old) =>
      old.color != color ||
      old.radius != radius ||
      old.width != width ||
      old.outset != outset;
}
