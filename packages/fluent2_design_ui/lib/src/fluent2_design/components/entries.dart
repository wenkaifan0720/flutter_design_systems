import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../parts/calendar.dart';
import '../parts/relief.dart';
import '../parts/time_text.dart';
import '../parts/windows.dart';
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
import 'field/field.dart';
import 'input/field_core.dart';
import 'input/input.dart';
import 'pressable/pressable.dart';
import 'raised.dart';
import 'spin_button/spin_button.dart';
import 'tag/tag.dart';

import '../styled.dart';
import '../parts/words.dart';
import '../parts/subtle.dart';

/// A password field with a button to show the text.
///
/// On Windows the text shows while the button is held, or Alt+F8. The button is
/// there only while a new password is typed, as in Windows 11.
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// The text. A new value replaces what is in the field; not used with a [controller].
  final String? value;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the new value; null disables it. With a [controller] it can be null.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user submits it with the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action of the keyboard's enter key; the platform's choice when null.
  final TextInputAction? textInputAction;

  /// An error text below the field, which also makes the border red. Not used in a [Fluent2FormField], which has its
  /// own.
  final String? validationMessage;

  /// Shown instead of [validationMessage].
  final Widget? validation;

  /// Whether it has a red border for an error. A [validationMessage] or a form field with an error sets it too.
  final bool invalid;

  /// How its box is drawn.
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, around the whole component; see [Fluent2Styled]. The components inside use
  /// [Fluent2ComponentThemes.textField].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) => Fluent2TextField(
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
    password: true,
  );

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

/// A text field with a fixed text before or after what is typed, such as "https://" or "kg".
///
/// For a web address, put it in a left-to-right [Directionality], so that it is also readable in Arabic or Hebrew.
///
/// ```dart
/// Fluent2InputGroup(semanticLabel: 'Website', prefix: Text('https://'), suffix: Text('.com'), onChanged: setSite)
/// ```
class Fluent2InputGroup extends StatefulWidget {
  /// A text field with [prefix], [suffix] or both.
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

  /// The name for a screen reader.
  final String? semanticLabel;

  /// A fixed text before the typed text.
  final Widget? prefix;

  /// A fixed text after the typed text.
  final Widget? suffix;

  /// An icon or a small button before [prefix].
  final Widget? leading;

  /// An icon or a small button after [suffix].
  final Widget? trailing;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown instead of [hintText], which still names the field for a screen reader.
  final Widget? hint;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user submits it with the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// How its box is drawn.
  final Fluent2InputAppearance appearance;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, around the whole component; see [Fluent2Styled]. The components inside use
  /// [Fluent2ComponentThemes.textField].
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
    final metrics = Fluent2FieldMetrics.of(
      Fluent2InputSize.medium,
      t,
      widget.appearance,
    );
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
        minHeight: metrics.height,
        // Text at the edge of the field is where a text field's is.
        padding: EdgeInsetsDirectional.only(
          start: widget.leading == null && widget.prefix == null
              ? metrics.combined
              : metrics.root,
          end: widget.trailing == null && widget.suffix == null
              ? metrics.combined
              : metrics.root,
        ),
        child: Row(
          spacing: t.spacing.xs,
          children: [
            if (widget.leading case final own?)
              fluent2InField(context, own, metrics.height),
            if (widget.prefix != null) words(widget.prefix!),
            Expanded(child: field),
            if (widget.suffix != null) words(widget.suffix!),
            if (widget.trailing case final own?)
              fluent2InField(context, own, metrics.height),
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

/// A slider with two handles, for a range such as a price from 20 to 80.
///
/// ```dart
/// Fluent2RangeSlider(semanticLabel: 'Price', values: const RawRangeValues(20, 80), onChanged: setPrice)
/// ```
class Fluent2RangeSlider extends StatelessWidget {
  /// A slider with [values].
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

  /// The start and the end of the range.
  final RawRangeValues values;

  /// Called with the new range while it changes; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// Called with the range when the user is done.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The name for a screen reader, which adds which end each handle is.
  final String? semanticLabel;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; any value when null.
  final int? divisions;

  /// The least distance between the two handles, in the slider's values.
  final double minGap;

  /// Writes a value for a screen reader; the number when null.
  final String Function(double value)? valueLabel;

  static const _thumb = 20.0;

  /// Its style, around the whole component; see [Fluent2Styled]. The components inside use
  /// [Fluent2ComponentThemes.slider].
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
        RawWidgetsLocalizations.of(context)
            .formatDecimal((v * 10).roundToDouble() / 10);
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

/// An area to choose files. Open the system's file window in [onPressed].
///
/// It doesn't take dropped files by itself: use a package for that, and set [dragging] while a file is over it.
///
/// ```dart
/// Fluent2FileUpload(label: Text('Upload the contract'), hint: Text('PDF or DOCX, up to 10 MB'), onPressed: pick)
/// ```
class Fluent2FileUpload extends StatelessWidget {
  /// An area to choose files.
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

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The title; "Drag files here" in the app's language when null.
  final Widget? label;

  /// A second text, such as "PDF, up to 10 MB".
  final Widget? hint;

  /// The text of the link; "Browse files" in the app's language when null.
  final Widget? browseLabel;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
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

/// A calendar for a range of days, with one or two months. For a dialog, use [showFluent2DateRangePicker].
///
/// Make a [RawCalendarController] with the mode [RawCalendarMode.range], and dispose it yourself.
///
/// ```dart
/// Fluent2DateRangePicker(controller: stay)
/// ```
class Fluent2DateRangePicker extends StatelessWidget {
  /// A range calendar with [controller].
  const Fluent2DateRangePicker({
    this.style,
    super.key,
    required this.controller,
    this.onChanged,
    this.months,
    this.namedRanges = const [],
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.invalid = false,
  });

  /// The selected range, and the days that can be selected. With another [RawCalendarController.unit] the user selects
  /// whole weeks, months, quarters or years.
  final RawCalendarController controller;

  /// Called with the new range; its end is missing until the user picks it.
  final ValueChanged<RawDateRange?>? onChanged;

  /// How many months are shown; when null, two where there is space for them, else one.
  final int? months;

  /// Ranges with a name, such as "Last 7 days", that the user selects with one press.
  final List<RawNamedDateRange> namedRanges;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday]; the one of the app's language when null.
  final int? firstDayOfWeek;

  /// Whether the number of each week stands beside it. When null, it does where the user selects weeks that begin on
  /// Monday.
  final bool? showWeekNumbers;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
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
    final numbers = fluent2NumbersWeeks(
      context,
      show: showWeekNumbers,
      unit: controller.unit,
      firstDayOfWeek: firstDayOfWeek,
    );
    final wrong = invalid || RawInputDecorator.isErrorOf(context);
    final picker = LayoutBuilder(
      builder: (context, box) {
        final room = box.hasBoundedWidth ? box.maxWidth : 640.0;
        // A day is 32 square; under a finger at least the floor where an app
        // raises it past that, so a day never reaches into its neighbour's,
        // the grid scrolling where the months do not fit; a whole even
        // number of pixels, so its disc and number sit on whole pixels in it.
        final cell =
            (Fluent2Layout.controlExtent(context, 32) / 2).ceilToDouble() * 2;
        final list = namedRanges.isEmpty ? 0.0 : _namedWidth + t.spacing.xxl;
        final count = months ?? (room - list >= 640 ? 2 : 1);
        final least =
            (numbers ? 8 : 7) * cell * count + t.spacing.xxl * (count - 1);
        final row = math.max(cell, RawTapTargets.of(context).sizeOn().height);
        final beside = namedRanges.isNotEmpty && room >= least + list;
        final grid = RawCalendarDatePicker(
          controller: controller,
          months: count,
          firstWeekday: firstDayOfWeek,
          showWeekNumbers: numbers,
          periodColumns: 4,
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
          // Months side by side share a pair of arrows: back over the first, on
          // over the last.
          headerBuilder: (context, header) => Fluent2CalendarHeading(
            header,
            sideways: true,
            previous: header.index == 0,
            next: header.index == count - 1,
          ),
          weekBuilder: (context, week, states, days) => Fluent2CalendarWeek(
            states.difference(const {WidgetState.selected}),
            height: _RangeDay.discOf(cell),
            days: days,
          ),
          weekNumberBuilder: (context, week, label) =>
              Fluent2WeekNumber(label, height: row),
          // The band runs from the start to the end, or to the day the
          // pointer or the keyboard rests on after the first press
          // (isPreviewEnd), which stands as the end it would be. A start
          // leads the band only when the range or its preview runs past it.
          dayBuilder: (context, day, states) => switch (day.unit) {
            RawCalendarUnit.day || RawCalendarUnit.week => _RangeDay(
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
            _ => Fluent2CalendarPeriod(
              day,
              states,
              live: day.enabled,
              inRangePicker: true,
            ),
          },
        );
        final calendar = FocusTraversalGroup(
          policy: OrderedTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: grid,
          ),
        );
        final days = !box.hasBoundedWidth || room >= least
            ? calendar
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: least, child: calendar),
              );
        if (namedRanges.isEmpty) return days;
        final ranges = RawNamedDateRanges(
          controller: controller,
          months: count,
          ranges: namedRanges,
          firstWeekday: firstDayOfWeek,
          dayLabel: words.fullDate,
          onChanged: (range) => onChanged?.call(range),
          direction: beside ? Axis.vertical : Axis.horizontal,
          spacing: beside ? 0 : t.spacing.s,
          rangeBuilder: (context, range) => beside
              ? Fluent2OptionRow(
                  label: range.label,
                  selected: range.selected,
                  onPressed: range.onPressed,
                  focusNode: range.focusNode,
                )
              : Fluent2InteractionTag(
                  Text(range.label),
                  selected: range.selected,
                  onPressed: range.onPressed,
                  focusNode: range.focusNode,
                ),
        );
        return beside
            ? Row(
                // The first name on the line of the month's.
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: t.spacing.xxl,
                children: [
                  // Long names, or large ones, take some of the months' room.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: _namedWidth,
                      maxWidth: 1.5 * _namedWidth,
                    ),
                    child: ranges,
                  ),
                  Expanded(child: days),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: t.spacing.m,
                children: [ranges, days],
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
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

// The named ranges' list beside the months.
const double _namedWidth = 168;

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

  /// The width of a day.
  final double cell;

  /// The first day of the week.
  final int first;

  /// Whether the range starts on this day.
  final bool lead;

  /// Whether the range ends on this day.
  final bool tail;

  /// The height of the disc and the band in a day that is [cell] wide: 28 on a 32
  /// day; 4 short of a larger cell (a raised floor's), as the date picker's phone
  /// disc, so the chosen ground fills its cell and two weeks' bands never touch.
  static double discOf(double cell) => cell > 32 ? cell - 4 : 28;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final win = fluent2OnWindows(t) ? Fluent2WinColors.of(t) : null;
    final accent = win == null ? null : Fluent2WinAccent.of(t);
    final end =
        day.isRangeStart || day.isRangeEnd || day.selected || day.isPreviewEnd;
    final half = lead || tail;
    final band = half || ((day.inRange || day.inPreview) && !end);
    final live = day.enabled;
    final press = states.press;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // A whole week runs on into the month beside it.
    final week = Fluent2CalendarWeek.statesOf(context);
    // The band reaches half a device pixel into a neighbour only where the
    // neighbour carries it on: not past its row's ends, nor its month's.
    final date = day.date;
    final reach = 1 / MediaQuery.devicePixelRatioOf(context) / 2;
    final opens = date.weekday == first || (week == null && date.day == 1);
    final last = first == DateTime.monday ? DateTime.sunday : first - 1;
    final closes =
        date.weekday == last ||
        (week == null &&
            DateTime(date.year, date.month, date.day + 1).month != date.month);
    final toStart = opens ? 0.0 : reach;
    final toEnd = closes ? 0.0 : reach;
    final disc = discOf(cell);
    final height = math.max(cell, RawTapTargets.of(context).sizeOn().height);
    // A day outside the band under the pointer or a press: Fluent's
    // calendar tints and its static ink, as the date picker's day.
    final tinted = fluent2OnTintedBackground(t);
    final lit =
        live &&
        !end &&
        !band &&
        !tinted &&
        win == null &&
        const {
          Fluent2Press.hover,
          Fluent2Press.pressed,
        }.contains((week ?? states).press);
    final ink = !live
        ? win?.textFillColorDisabled ?? c.neutralForegroundDisabled
        : end
        ? win?.textOnAccentFillColorPrimary ?? c.neutralForegroundOnBrand
        : lit
        ? c.neutralForeground1Static
        : !day.inMonth
        ? win?.textFillColorSecondary ?? c.neutralForeground3
        : band
        ? accent?.text ?? c.brandForeground2
        : win?.textFillColorPrimary ?? c.neutralForeground1;
    final Widget face = Stack(
      alignment: Alignment.center,
      children: [
        if (band && (day.inMonth || week != null))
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
                    accent?.fill ?? c.brandBackground,
                    accent?.fillSecondary ?? c.brandBackgroundHover,
                    accent?.fillTertiary ?? c.brandBackgroundPressed,
                  )
                : band
                ? null
                : live
                ? press.pick(
                    c.transparentBackground,
                    win?.subtleFillColorSecondary ??
                        fluent2SubtleStep(
                          t,
                          tinted
                              ? c.subtleBackgroundHover
                              : c.brandBackgroundInvertedHover,
                        ),
                    win?.subtleFillColorTertiary ??
                        fluent2SubtleStep(
                          t,
                          tinted
                              ? c.subtleBackgroundPressed
                              : c.brandBackgroundInvertedPressed,
                        ),
                  )
                : null,
            border: day.isToday && !end
                ? Border.all(color: accent?.fill ?? c.compoundBrandStroke)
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

/// The coloured band between the first and the last day.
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

/// Asks for a range of days in a dialog. Returns null when the user cancels.
///
/// The user can choose from [firstDate] to [lastDate], or press one of [namedRanges]. [currentDate] is the day marked
/// as today, the device's when null.
///
/// ```dart
/// final stay = await showFluent2DateRangePicker(context, firstDate: today, lastDate: nextYear);
/// ```
Future<RawDateRange?> showFluent2DateRangePicker(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  RawDateRange? initial,
  DateTime? currentDate,
  List<RawNamedDateRange> namedRanges = const [],
  String? title,
}) => showFluent2Dialog<RawDateRange>(
  context,
  builder: (dialogContext) => _RangeDialog(
    firstDate: firstDate,
    lastDate: lastDate,
    initial: initial,
    currentDate: currentDate,
    namedRanges: namedRanges,
    title: title,
  ),
);

/// The dialog of [showFluent2DateRangePicker].
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({
    required this.firstDate,
    required this.lastDate,
    required this.initial,
    required this.currentDate,
    required this.namedRanges,
    required this.title,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final RawDateRange? initial;
  final DateTime? currentDate;
  final List<RawNamedDateRange> namedRanges;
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
    currentDate: widget.currentDate,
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
      content: Fluent2DateRangePicker(
        controller: _controller,
        namedRanges: widget.namedRanges,
      ),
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

/// Asks for a day in a dialog, and closes it when a day is pressed. Returns null when the user cancels.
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

/// A time of the day.
///
/// ```dart
/// const Fluent2Time(14, 30)
/// ```
@immutable
class Fluent2Time {
  /// The time [hour]:[minute].
  const Fluent2Time(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is Fluent2Time && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// A field to choose a time from a list. For any minute, use [showFluent2TimePicker].
///
/// ```dart
/// Fluent2TimePicker(semanticLabel: 'Starts', value: const Fluent2Time(9, 30), onChanged: setStart)
/// ```
class Fluent2TimePicker extends StatelessWidget {
  /// A time field.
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

  /// The selected time. It is in the list even when [minuteStep] would leave it out.
  final Fluent2Time? value;

  /// Called with the new value; null disables it.
  final ValueChanged<Fluent2Time>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The minutes from one time in the list to the next.
  final int minuteStep;

  /// Whether times are written as 14:30 instead of 2:30 PM; the device's setting when null.
  final bool? use24Hour;

  /// How its box is drawn.
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.pickers],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final textOf = fluent2TimeText(context, use24Hour: use24Hour);
    final times = <Fluent2Time>[
      for (var m = 0; m < 24 * 60; m += minuteStep)
        Fluent2Time(m ~/ 60, m % 60),
      if (value != null && value!.minute % minuteStep != 0) value!,
    ]..sort((a, b) => (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute));
    return Fluent2Select<Fluent2Time>(
      options: [
        for (final time in times)
          Fluent2Option(
            time,
            textOf(RawTimeOfDay(hour: time.hour, minute: time.minute)),
          ),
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

/// Asks for a time in a dialog, with a wheel for the hours from 0 to 23 and one for the minutes. Returns null when the
/// user cancels.
///
/// It starts at [value], or at 9:00 when null.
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

/// A wheel that the user turns to choose an option.
///
/// ```dart
/// Fluent2WheelPicker<int>(semanticLabel: 'Guests', items: const [1, 2, 3, 4], value: guests, onChanged: setGuests)
/// ```
class Fluent2WheelPicker<T> extends StatefulWidget {
  /// A wheel with [items].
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

  /// The options, in order.
  final List<T> items;

  /// The selected option.
  final T value;

  /// Called with the option the wheel stops at; null disables it.
  final ValueChanged<T>? onChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Returns the text of an option; its `toString` when null.
  final String Function(T item)? itemLabel;

  /// How many options are visible; an odd number, 3 or more.
  final int rows;

  /// Whether the first option follows the last.
  final bool looping;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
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

/// Lets the user choose any colour, by eye or as a hex number.
///
/// ```dart
/// Fluent2ColorPicker(controller: brand)
/// ```
///
/// With [showRgb] also by the numbers of red, green and blue, as on Windows.
class Fluent2ColorPicker extends StatelessWidget {
  /// A colour picker with [controller].
  const Fluent2ColorPicker({
    this.style,
    super.key,
    required this.controller,
    this.showAlpha = false,
    this.showRgb = false,
  });

  /// The selected colour. Dispose it yourself.
  final RawColorController controller;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Whether red, green and blue have fields too, from 0 to 255. With
  /// [showAlpha] the opacity has one, in percent.
  final bool showRgb;

  /// Its style, over [Fluent2ComponentThemes.pickers], around the whole component; see [Fluent2Styled].
  ///
  /// Also uses `depth` and `shadows`.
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
            decoration: RawBoxDecoration(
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
          if (showRgb)
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) =>
                  _ChannelFields(controller: controller, showAlpha: showAlpha),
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
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'showAlpha'))
      ..add(FlagProperty('showRgb', value: showRgb, ifTrue: 'showRgb'));
  }
}

/// Red, green and blue as numbers: side by side with their names above
/// them, or below each other on Windows and where there is no room.
class _ChannelFields extends StatelessWidget {
  const _ChannelFields({required this.controller, required this.showAlpha});

  final RawColorController controller;
  final bool showAlpha;

  // The least widths of a field, with "100%" and its buttons, and of a name.
  static const double _least = 88, _leastName = 80;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final t = context.fluent2Theme;
      final texts = Fluent2Localizations.of(context);
      final shared = RawWidgetsLocalizations.of(context);
      final color = controller.color;
      final onWindows = fluent2OnWindows(t);
      final scale = MediaQuery.textScalerOf(context).scale(_least) / _least;
      final isRow =
          !onWindows &&
          !Fluent2Layout.padded(context) &&
          constraints.maxWidth >=
              (showAlpha ? 4 : 3) * (_least * scale + t.spacing.s);
      final width = onWindows ? 120.0 : _least;
      final room =
          constraints.maxWidth -
          width * scale -
          // Under a finger the two buttons stand side by side.
          (Fluent2Layout.padded(context) ? 72 : 0) -
          t.spacing.s;
      final isBeside = !isRow && room >= _leastName * scale;

      Widget channel(
        String name,
        double part,
        Color Function(double part) withPart, {
        bool isPercent = false,
      }) {
        final max = isPercent ? 100 : 255;
        final field = Fluent2SpinButton(
          semanticLabel: isBeside ? name : null,
          value: (part * max).round(),
          min: 0,
          max: max,
          format: isPercent
              ? (value) => shared.formatPercent(value / 100)
              : null,
          width: isBeside ? width : double.infinity,
          onChanged: (value) => controller.color = withPart(value / max),
        );
        if (!isBeside) return Fluent2FormField(labelText: name, child: field);
        final label = Expanded(
          child: ExcludeSemantics(
            child: Text(name, style: t.body1.c(t.colors.neutralForeground1)),
          ),
        );
        return Row(
          spacing: t.spacing.s,
          children: onWindows ? [field, label] : [label, field],
        );
      }

      final channels = [
        channel(texts.red, color.r, (red) => color.withValues(red: red)),
        channel(
          texts.green,
          color.g,
          (green) => color.withValues(green: green),
        ),
        channel(texts.blue, color.b, (blue) => color.withValues(blue: blue)),
        if (showAlpha)
          channel(
            shared.colorChannelLabel(RawColorChannel.alpha),
            color.a,
            (alpha) => color.withValues(alpha: alpha),
            isPercent: true,
          ),
      ];
      return isRow
          ? Row(
              spacing: t.spacing.s,
              children: [for (final it in channels) Expanded(child: it)],
            )
          : Padding(
              // On Windows 12 above each, the first too.
              padding: EdgeInsets.only(
                top: onWindows ? t.spacing.m - t.spacing.s : 0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: onWindows ? t.spacing.m : t.spacing.s,
                children: channels,
              ),
            );
    },
  );
}

class _HexField extends StatefulWidget {
  const _HexField({required this.controller});

  final RawColorController controller;

  @override
  State<_HexField> createState() => _HexFieldState();
}

class _HexFieldState extends State<_HexField> {
  late final _text = TextEditingController(text: widget.controller.hex);
  late final _focus = FocusNode(debugLabel: 'hex')..addListener(_onFocus);

  // What was typed may be no colour, or a short form of one.
  void _onFocus() {
    if (!_focus.hasFocus) _text.text = widget.controller.hex;
  }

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
