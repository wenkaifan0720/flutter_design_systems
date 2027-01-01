// Fields that take part in a Form, and a field for a day, as Material's TextFormField and date fields do.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'format.dart';
import 'helpers/cap_label.dart';
import 'helpers/eased_lines.dart';
import 'helpers/error_line.dart';
import 'helpers/moulded.dart' show neumorphicGivenSize, neumorphicStyleOf;
import 'helpers/out_of_use.dart';
import 'localizations.dart';
import 'pickers.dart';
import 'styled.dart';
import 'theme.dart';
import 'helpers/icon_slot.dart';

import 'package:ui_core/ui_core.dart';

/// A [NeumorphicTextField] for a [Form], as Flutter's `TextFormField`. Its [validator] checks the text and returns the
/// error text, and [onSaved] gets the text when the form is saved.
///
/// Set a [controller] or an [initialValue], not both. Resetting the form brings the first text back. To empty it, call
/// `reset` and then clear the controllers.
///
/// ```dart
/// NeumorphicTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null, onSaved: (v) => title = v!)
/// ```
class NeumorphicTextFormField extends FormField<String> {
  /// A text field that a [Form] checks.
  ///
  /// [labelText] is the label above it.
  NeumorphicTextFormField({
    required String labelText,
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    String? hintText,
    String? helperText,
    Widget? leading,
    Widget? trailing,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool autofocus = false,
    bool obscureText = false,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    int maxLines = 1,
    this.onChanged,
    ValueChanged<String>? onFieldSubmitted,
    VoidCallback? onEditingComplete,
    NeumorphicStyle? style,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'Start the text in the controller or at initialValue, not both.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (field) {
           final state = field as _NeumorphicTextFormFieldState;
           return NeumorphicTextField(
             labelText: labelText,
             controller: state._controller,
             focusNode: focusNode,
             hintText: hintText,
             helperText: helperText,
             errorText: field.errorText,
             leading: leading,
             trailing: trailing,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             autofocus: autofocus,
             obscureText: obscureText,
             autofillHints: autofillHints,
             inputFormatters: inputFormatters,
             maxLength: maxLength,
             maxLines: maxLines,
             enabled: field.widget.enabled,
             style: style,
             onChanged: (text) {
               field.didChange(text);
               onChanged?.call(text);
             },
             onSubmitted: onFieldSubmitted,
             onEditingComplete: onEditingComplete,
           );
         },
       );

  /// The text; null creates a controller with the initial value.
  final TextEditingController? controller;

  /// Called as the text changes, also when the form is reset.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _NeumorphicTextFormFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
  }
}

class _NeumorphicTextFormFieldState extends FormFieldState<String> {
  TextEditingController? _own;

  NeumorphicTextFormField get _field => widget as NeumorphicTextFormField;

  TextEditingController get _controller => _field.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (_field.controller == null) {
      _own = TextEditingController(text: widget.initialValue);
    }
    _controller.addListener(_fromController);
  }

  @override
  void didUpdateWidget(covariant NeumorphicTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_field.controller == oldWidget.controller) return;
    (oldWidget.controller ?? _own)?.removeListener(_fromController);
    if (_field.controller == null) {
      _own = TextEditingController.fromValue(oldWidget.controller?.value);
    } else {
      _own?.dispose();
      _own = null;
      setValue(_field.controller!.text);
    }
    _controller.addListener(_fromController);
  }

  @override
  void dispose() {
    _controller.removeListener(_fromController);
    _own?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    // The text goes back first, so the controller's listener finds nothing changed.
    _controller.text = widget.initialValue ?? '';
    super.reset();
    _field.onChanged?.call(_controller.text);
  }

  // Text set on the controller by the page counts as the field's value.
  void _fromController() {
    if (_controller.text != value) didChange(_controller.text);
  }
}

/// A field for a day. Pressing it opens a calendar.
///
/// ```dart
/// NeumorphicDateField(labelText: 'Started', value: started, lastDate: DateTime.now(), onChanged: (day) => setState(() => started = day))
/// ```
class NeumorphicDateField extends StatefulWidget {
  /// A field that shows [value].
  const NeumorphicDateField({
    required this.labelText,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The label above it.
  final String labelText;

  /// The chosen day; null shows [hintText].
  final DateTime? value;

  /// Called with the chosen day; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen; null is 1 January 1900.
  final DateTime? firstDate;

  /// The last day that can be chosen; null is 31 December 2100.
  final DateTime? lastDate;

  /// What is chosen: a day, or a whole week, month, quarter or year. [value] is its first day.
  final RawCalendarUnit unit;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// The first day of the week, such as `DateTime.monday`; null follows the language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it in the calendar. Null shows the numbers where weeks are chosen.
  final bool? showWeekNumbers;

  /// Shown while no day is chosen; null says "Choose a date" in the user's language.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.textFieldStyle]. It is for the field.
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final NeumorphicStyle? style;

  @override
  State<NeumorphicDateField> createState() => _NeumorphicDateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _NeumorphicDateFieldState extends State<NeumorphicDateField> {
  bool _focused = false;

  Future<void> _pick(ValueChanged<DateTime> change) async {
    final day = widget.value;
    final picked = await showNeumorphicDatePicker(
      context,
      value: day,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      unit: widget.unit,
      currentDate: widget.currentDate,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      title: widget.labelText,
    );
    if (picked != null && picked != day) change(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final day = widget.value;
    final change = widget.onChanged;
    final shown = day == null
        ? null
        : widget.unit == RawCalendarUnit.day
        ? NeumorphicFormat.mediumDate(context, day)
        : RawPeriodWords.of(context).dateLabel(
            day,
            unit: widget.unit,
            firstWeekday:
                widget.firstWeekday ??
                NeumorphicLocalizations.of(context).firstDayOfWeek,
            numbersWeeks: widget.showWeekNumbers ?? true,
          );
    final hint =
        widget.hintText ?? NeumorphicLocalizations.of(context).chooseDate;
    final error = widget.errorText;
    final helper = widget.helperText;
    final face = NeumorphicTap(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      style: widget.style,
      themeStyle: t.textFieldStyle,
      // A field: its focus deepens its groove and lights its label, as a text field's does, and never raises the face.
      showFocus: false,
      onStatesChanged: (states) {
        final focused = states.contains(WidgetState.focused);
        if (focused != _focused) setState(() => _focused = focused);
      },
      semanticLabel: widget.labelText,
      semanticValue: shown,
      onPressed: change == null ? null : () => _pick(change),
      child: Builder(
        builder: (context) {
          final states = {
            ...NeumorphicStatesScope.of(context),
            if (error != null || RawInputDecorator.isErrorOf(context))
              WidgetState.error,
          };
          final look = neumorphicStyleOf([
            widget.style,
            t.textFieldStyle,
          ], states);
          final words = t.textTheme.body.merge(look.textStyle);
          return NeumorphicOutOfUse(
            off: change == null,
            child: NeumorphicStatesScope(
              states: states,
              child: NeumorphicFieldBox(
                style: widget.style,
                states: states,
                // The density's air, as the select's; a height the app gives sets the face itself.
                child: Padding(
                  padding: neumorphicGivenSize(look) != null
                      ? EdgeInsets.zero
                      : t.density.padding(
                          const EdgeInsets.symmetric(vertical: 10),
                        ),
                  child: Row(
                    children: [
                      Expanded(
                        child: neumorphicLabel(
                          Text(
                            shown ?? hint,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(
                              color:
                                  look.foregroundColor ??
                                  (shown == null
                                      ? t.colors.textTertiary
                                      : null),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // The calendar stays in a failed field too: the mark leads the line under it, as under
                      // every field.
                      neumorphicGlyph(
                        context,
                        RawGlyph.calendar,
                        size: look.iconSize ?? 18,
                        color: look.foregroundColor ?? t.colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    return RawInputDecorator(
      helperText: helper,
      errorText: error,
      enabled: change != null,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The one label style, lit in the pigment's ink while focused, as a text field's.
          NeumorphicFieldLabel(
            focused: _focused,
            style: t.textTheme.caption.copyWith(fontWeight: FontWeight.w700),
            child: ExcludeSemantics(child: Text(widget.labelText)),
          ),
          const SizedBox(height: 8),
          parts.control,
          // The help or the failure eases in under the face.
          NeumorphicHintSlot(
            child: error != null
                ? NeumorphicErrorLine(live: false, child: parts.error!)
                : helper != null
                ? DefaultTextStyle.merge(
                    style: t.textTheme.caption,
                    child: parts.helper!,
                  )
                : null,
          ),
        ],
      ),
      child: face,
    );
  }
}
