import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawInputDecorator, RawWidgetsLocalizations;

import '../../theme.dart';
import '../fieldset/fieldset.dart';
import '../text-field/text_field.dart';

/// Which box of a [CivicDateInput].
enum CivicDatePart {
  /// The day's box.
  day,

  /// The month's box.
  month,

  /// The year's box.
  year,
}

/// A date the reader knows (a birthday, a date on a document), as three
/// boxes sized for what they take, each with its own label, under the
/// question, in the order the reader writes a date ([partsOf]): month, day,
/// year in American English, as USWDS's memorable date stands; day, month,
/// year in British, as GOV.UK's. A picker is for a date the reader chooses;
/// a date they know is quicker typed.
///
/// [errorText] says what is wrong with the date; [errorParts] names the
/// boxes to put right, which take the error edge.
///
/// Each box reads [CivicStyle] as [CivicTextField] does: [style], then
/// [CivicThemeData.textFieldStyle].
///
/// ```dart
/// CivicDateInput(
///   labelText: 'What is your date of birth?',
///   helperText: 'For example, 27 3 1987',
///   dayLabel: 'Day',
///   monthLabel: 'Month',
///   yearLabel: 'Year',
///   dayController: day,
///   monthController: month,
///   yearController: year,
/// )
/// ```
class CivicDateInput extends StatelessWidget {
  /// A date's three boxes.
  const CivicDateInput({
    super.key,
    required this.dayLabel,
    required this.monthLabel,
    required this.yearLabel,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.errorParts = const {},
    this.isPageHeading = false,
    this.dayController,
    this.monthController,
    this.yearController,
    this.dayFocusNode,
    this.monthFocusNode,
    this.yearFocusNode,
    this.onChanged,
    this.enabled = true,
    this.style,
  });

  /// The day box's label, in the reader's language.
  final String dayLabel;

  /// The month box's label.
  final String monthLabel;

  /// The year box's label.
  final String yearLabel;

  /// The question.
  final String? labelText;

  /// An example of the answer.
  final String? helperText;

  /// What is wrong with the date; null while it is fine.
  final String? errorText;

  /// The label as a widget, in place of [labelText]: a [Text] is set as the
  /// label's words are, and a screen reader hears its text.
  final Widget? label;

  /// The help as a widget, in place of [helperText].
  final Widget? helper;

  /// The error as a widget, in place of [errorText]: it puts the field in
  /// error. A screen reader hears a [Text]'s words; for any other widget give
  /// [errorText] too.
  final Widget? error;

  /// The boxes to put right.
  final Set<CivicDatePart> errorParts;

  /// Whether the question is the page's heading.
  final bool isPageHeading;

  /// The day's words; the box's own when null.
  final TextEditingController? dayController;

  /// The month's words.
  final TextEditingController? monthController;

  /// The year's words.
  final TextEditingController? yearController;

  /// The day box's focus; an error summary's link focuses it.
  final FocusNode? dayFocusNode;

  /// The month box's focus.
  final FocusNode? monthFocusNode;

  /// The year box's focus.
  final FocusNode? yearFocusNode;

  /// Called with the box and its text as they are typed.
  final void Function(CivicDatePart part, String value)? onChanged;

  /// Whether the boxes take input.
  final bool enabled;

  /// Overrides for the boxes' look.
  ///
  /// `iconSize` doesn't apply: its boxes hold figures, no glyph.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `shadows`.
  final CivicStyle? style;

  /// The boxes in the order the reader writes a date, as
  /// [RawWidgetsLocalizations.dateFieldPattern] gives it: month, day, year
  /// in American English (`M/d/y`), day, month, year in British (`dd/MM/y`).
  static List<CivicDatePart> partsOf(RawWidgetsLocalizations words) {
    final pattern = words.dateFieldPattern;
    int at(String letters) {
      final i = pattern.indexOf(RegExp('[$letters]'));
      return i < 0 ? pattern.length : i;
    }

    final place = {
      CivicDatePart.day: at('d'),
      CivicDatePart.month: at('ML'),
      CivicDatePart.year: at('y'),
    };
    return [...CivicDatePart.values]
      ..sort((a, b) => place[a]!.compareTo(place[b]!));
  }

  @override
  Widget build(BuildContext context) {
    // Where no box is named, an error marks all three; a field's round it
    // marks all three too.
    final marked =
        errorText == null &&
            error == null &&
            !RawInputDecorator.isErrorOf(context)
        ? const <CivicDatePart>{}
        : errorParts.isEmpty
        ? CivicDatePart.values.toSet()
        : errorParts;
    final scaler = MediaQuery.textScalerOf(context);
    final text = context.civicText;
    final words = text.body.copyWith(
      fontSize: scaler.scale(text.body.fontSize ?? 19),
    );
    // Each box as wide as its characters, or its label where that is wider.
    double widthOf(String label, int characters) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: text.body),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      final box = CivicTextField.widthFor(characters, words);
      return (w > box ? w : box).ceilToDouble();
    }

    Widget box(
      CivicDatePart part,
      String label,
      int width,
      TextEditingController? controller,
      FocusNode? node,
      Iterable<String> autofill,
    ) => SizedBox(
      width: widthOf(label, width),
      child: CivicTextField(
        labelText: label,
        controller: controller,
        focusNode: node,
        isError: marked.contains(part),
        enabled: enabled,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(width),
        ],
        autofillHints: autofill,
        textInputAction:
            part == partsOf(RawWidgetsLocalizations.of(context)).last
            ? TextInputAction.done
            : TextInputAction.next,
        onChanged: onChanged == null ? null : (v) => onChanged!(part, v),
        style: style,
      ),
    );
    return CivicFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      isPageHeading: isPageHeading,
      direction: Axis.horizontal,
      children: [
        for (final part in partsOf(RawWidgetsLocalizations.of(context)))
          switch (part) {
            CivicDatePart.day => box(
              part,
              dayLabel,
              2,
              dayController,
              dayFocusNode,
              const [AutofillHints.birthdayDay],
            ),
            CivicDatePart.month => box(
              part,
              monthLabel,
              2,
              monthController,
              monthFocusNode,
              const [AutofillHints.birthdayMonth],
            ),
            CivicDatePart.year => box(
              part,
              yearLabel,
              4,
              yearController,
              yearFocusNode,
              const [AutofillHints.birthdayYear],
            ),
          },
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(IterableProperty<CivicDatePart>('errorParts', errorParts))
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
