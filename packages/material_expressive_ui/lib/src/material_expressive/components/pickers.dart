/// Pickers for dates, ranges of dates and times.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import 'form.dart' show ExpressiveFormField;
import '../parts/cap_label.dart';
import '../parts/error_line.dart';
import '../parts/part_style.dart';
import '../parts/corners.dart';
import '../parts/field_node.dart';
import '../parts/focus_ring.dart';
import '../parts/style_side.dart';
import '../parts/styled_content.dart';
import '../parts/state_container.dart';
import '../elevation.dart';
import '../display_format.dart';
import '../icons.dart';
import '../internal/date_layout.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/button_small_tokens.g.dart';
import '../internal/tokens/date_picker_modal_tokens.g.dart';
import '../internal/tokens/dialog_tokens.g.dart';
import '../internal/tokens/divider_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/outlined_text_field_tokens.g.dart';
import '../internal/tokens/time_input_tokens.g.dart';
import '../internal/tokens/time_picker_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../states.dart';
import '../strings.dart';
import '../theme.dart';
import 'buttons.dart';
import 'chips.dart';
import 'icon_buttons.dart';
import 'lists.dart';
import 'menus.dart';
import 'overlays.dart';
import 'text_fields.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';
import 'text_editing.dart';

// ---------------------------------------------------------------------------
// The calendar.

/// [d] without its time.
DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

/// The number of days in [month].
int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

/// The empty places before the first day of the month.
int _leadingCells(int year, int month, int firstDayOfWeek) =>
    (DateTime(year, month).weekday - firstDayOfWeek + DateTime.daysPerWeek) %
    DateTime.daysPerWeek;

/// The month and the year, as "March 2031".
String _monthYear(BuildContext context, DateTime month) =>
    RawWidgetsLocalizations.of(context).formatMonthYear(month);

/// The whole date, for a screen reader.
String _spokenDay(BuildContext context, DateTime d) =>
    RawWidgetsLocalizations.of(context).formatFullDate(d);

/// The date above a calendar, as "20 Nov 2026".
String _headlineDay(BuildContext context, DateTime d) {
  final words = RawWidgetsLocalizations.of(context);
  final language = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
  if (language != 'en') return words.formatMediumDate(d);
  return '${words.formatDecimal(d.day)} ${words.formatShortMonth(d)} '
      '${words.formatYear(d)}';
}

/// The date in a field that can't be typed in.
String _fieldDate(BuildContext context, DateTime d) {
  final words = RawWidgetsLocalizations.of(context);
  if ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en' &&
      words.dateFieldPattern ==
          const DefaultRawWidgetsLocalizations().dateFieldPattern &&
      words.formatDecimal(0) == '0') {
    return ExpressiveDisplayFormat.date(d);
  }
  String digits(int n, int width) {
    final said = words.formatDecimal(n);
    return said.length >= width
        ? said
        : words.formatDecimal(0) * (width - said.length) + said;
  }

  return words.dateFieldPattern.replaceAllMapped(
    RegExp(r"'([^']*)'|y+|M+|d+"),
    (part) => switch (part[0]![0]) {
      "'" => part[1]!.isEmpty ? "'" : part[1]!,
      'y' => String.fromCharCodes(
        d.year.toString().codeUnits.map(
          (c) => words.formatDecimal(0).codeUnitAt(0) + c - 0x30,
        ),
      ),
      'M' => digits(d.month, part[0]!.length),
      _ => digits(d.day, part[0]!.length),
    },
  );
}

/// [v] with two digits of the app's language.
String _timeDigits(BuildContext context, int v) {
  final words = RawWidgetsLocalizations.of(context);
  final figure = words.formatDecimal(v);
  return v < 10 ? '${words.formatDecimal(0)}$figure' : figure;
}

/// The number in [text], or null. [zero] is the 0 of the app's language.
int? _timeDigitsValue(String text, String zero) {
  if (text.isEmpty) return null;
  final base = zero.codeUnitAt(0);
  var value = 0;
  for (final c in text.codeUnits) {
    final d = c >= 0x30 && c <= 0x39 ? c - 0x30 : c - base;
    if (d < 0 || d > 9) return null;
    value = value * 10 + d;
  }
  return value;
}

/// The days that can be chosen.
@immutable
class _Selectable {
  const _Selectable({
    required this.firstYear,
    required this.lastYear,
    this.firstDate,
    this.lastDate,
    this.predicate,
  });

  final int firstYear;
  final int lastYear;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool Function(DateTime day)? predicate;

  bool year(int y) =>
      y >= firstYear &&
      y <= lastYear &&
      (firstDate == null || y >= firstDate!.year) &&
      (lastDate == null || y <= lastDate!.year);

  bool day(DateTime d) {
    if (!year(d.year)) return false;
    if (firstDate != null && d.isBefore(_dayOf(firstDate!))) return false;
    if (lastDate != null && d.isAfter(_dayOf(lastDate!))) return false;
    return predicate?.call(d) ?? true;
  }

  /// The first and the last day on offer.
  DateTime get first => firstDate ?? DateTime(firstYear);
  DateTime get last => lastDate ?? DateTime(lastYear, DateTime.december, 31);

  int get monthCount => (lastYear - firstYear + 1) * DateTime.monthsPerYear;

  int indexOf(DateTime month) =>
      ((month.year - firstYear) * DateTime.monthsPerYear + month.month - 1)
          .clamp(0, monthCount - 1);

  DateTime monthAt(int index) => DateTime(
    firstYear + index ~/ DateTime.monthsPerYear,
    index % DateTime.monthsPerYear + 1,
  );
}

_Selectable _selectableOf({
  int? firstYear,
  int? lastYear,
  DateTime? firstDate,
  DateTime? lastDate,
  bool Function(DateTime day)? predicate,
}) => _Selectable(
  firstYear: firstYear ?? ExpressiveDatePickerBehavior.firstYear.toInt(),
  lastYear: lastYear ?? ExpressiveDatePickerBehavior.lastYear.toInt(),
  firstDate: firstDate,
  lastDate: lastDate,
  predicate: predicate,
);

// ---------------------------------------------------------------------------
// Colours.

/// The colours of a date picker.
@immutable
class _DateColors {
  // [error]: in a field in error, the headline (the chosen date) takes the
  // error colour, as a text field's label does.
  _DateColors.of(ExpressiveThemeData t, {bool error = false})
    : container = t.colors.role(ExpressiveDatePickerModalTokens.containerColor),
      title = t.colors.role(
        ExpressiveDatePickerModalTokens.headerSupportingTextColor,
      ),
      headline = error
          ? t.colors.error
          : t.colors.role(ExpressiveDatePickerModalTokens.headerHeadlineColor),
      weekday = t.colors.role(
        ExpressiveDatePickerModalTokens.weekdaysLabelTextColor,
      ),
      subhead = t.colors.role(
        ExpressiveDatePickerModalTokens.rangeSelectionMonthSubheadColor,
      ),
      navigation = t.colors.onSurfaceVariant,
      year = t.colors.role(
        ExpressiveDatePickerModalTokens.selectionYearUnselectedLabelTextColor,
      ),
      currentYear = t.colors.role(
        ExpressiveDatePickerModalTokens.dateTodayLabelTextColor,
      ),
      selectedYear = t.colors.role(
        ExpressiveDatePickerModalTokens.selectionYearSelectedLabelTextColor,
      ),
      selectedYearContainer = t.colors.role(
        ExpressiveDatePickerModalTokens.selectionYearSelectedContainerColor,
      ),
      day = t.colors.role(
        ExpressiveDatePickerModalTokens.dateUnselectedLabelTextColor,
      ),
      selectedDay = t.colors.role(
        ExpressiveDatePickerModalTokens.dateSelectedLabelTextColor,
      ),
      selectedDayContainer = t.colors.role(
        ExpressiveDatePickerModalTokens.dateSelectedContainerColor,
      ),
      today = t.colors.role(
        ExpressiveDatePickerModalTokens.dateTodayLabelTextColor,
      ),
      todayBorder = t.colors.role(
        ExpressiveDatePickerModalTokens.dateTodayContainerOutlineColor,
      ),
      inRange = t.colors.role(
        ExpressiveDatePickerModalTokens.selectionDateInRangeLabelTextColor,
      ),
      rangeContainer = t.colors.role(
        ExpressiveDatePickerModalTokens
            .rangeSelectionActiveIndicatorContainerColor,
      ),
      divider = t.colors.role(ExpressiveDividerTokens.color);

  final Color container;
  final Color title;
  final Color headline;
  final Color weekday;
  final Color subhead;
  final Color navigation;
  final Color year;
  final Color currentYear;
  final Color selectedYear;
  final Color selectedYearContainer;
  final Color day;
  final Color selectedDay;
  final Color selectedDayContainer;
  final Color today;
  final Color todayBorder;
  final Color inRange;
  final Color rangeContainer;
  final Color divider;

  static Color faded(Color c) =>
      c.withValues(alpha: c.a * ExpressiveDatePickerBehavior.disabledAlpha);

  /// The colour of a day's number.
  Color dayContent({
    required bool today,
    required bool selected,
    required bool inRange,
    required bool enabled,
  }) => switch ((selected, inRange, today)) {
    (true, _, _) => enabled ? selectedDay : faded(selectedDay),
    (false, true, _) => enabled ? this.inRange : faded(day),
    (false, false, true) => enabled ? this.today : faded(day),
    _ => enabled ? day : faded(day),
  };

  /// The background of a day.
  Color dayContainer({required bool selected, required bool enabled}) =>
      selected
      ? (enabled ? selectedDayContainer : faded(selectedDayContainer))
      : selectedDayContainer.withValues(alpha: 0);

  /// The colour of a year's number.
  Color yearContent({
    required bool current,
    required bool selected,
    required bool enabled,
  }) => switch ((selected, current)) {
    (true, _) => enabled ? selectedYear : faded(selectedYear),
    (false, true) => enabled ? currentYear : faded(year),
    _ => enabled ? year : faded(year),
  };

  /// The background of a year.
  Color yearContainer({required bool selected, required bool enabled}) =>
      selected
      ? (enabled ? selectedYearContainer : faded(selectedYearContainer))
      : selectedYearContainer.withValues(alpha: 0);
}

// ---------------------------------------------------------------------------
// Spring scrolling.

/// Scrolls to [target] with a spring.
void _springScroll(
  ScrollPosition position,
  double target,
  SpringDescription spring,
) {
  if (position is! ScrollPositionWithSingleContext) {
    position.jumpTo(target);
    return;
  }
  position.beginActivity(
    BallisticScrollActivity(
      position,
      rawSpringSimulation(spring, from: position.pixels, to: target),
      position.context.vsync,
      true,
    ),
  );
}

/// Scrolls from page to page with a spring.
class _SpringPagePhysics extends PageScrollPhysics {
  const _SpringPagePhysics(this._spring, {super.parent});

  final SpringDescription _spring;

  @override
  SpringDescription get spring => _spring;

  @override
  _SpringPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _SpringPagePhysics(_spring, parent: buildParent(ancestor));
}

/// Moves to [page] with a spring.
void _springToPage(
  BuildContext context,
  PageController controller,
  int page,
  ExpressiveMotionKey key,
) {
  if (!controller.hasClients) return;
  final position = controller.position;
  final extent = position.viewportDimension * controller.viewportFraction;
  final current = controller.page ?? page.toDouble();
  final target = position.pixels + (page - current) * extent;
  _springScroll(position, target, ExpressiveMotion.of(context).spring(key));
}

// ---------------------------------------------------------------------------
// The date picker.

/// Whether a date is chosen in a calendar or typed.
enum ExpressiveDatePickerMode {
  /// A calendar.
  picker,

  /// A field to type the date.
  input,
}

/// A calendar to choose a day, with a button to type the date instead.
///
/// It is for a place on a page. [showExpressiveDatePicker] opens it in a
/// dialog, and an [ExpressiveDockedDatePicker] is a field that opens it.
class ExpressiveDatePicker extends StatefulWidget {
  /// A calendar with [selected] chosen.
  const ExpressiveDatePicker({
    this.style,
    this.selected,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.selectableDayPredicate,
    this.firstYear,
    this.lastYear,
    this.initialMonth,
    this.initialMode = ExpressiveDatePickerMode.picker,
    this.onModeChanged,
    this.title,
    this.headline,
    this.showHeader = true,
    this.showModeToggle = true,
    this.currentDate,
    this.unit = RawCalendarUnit.day,
    this.firstDayOfWeek,
    this.errorText,
    super.key,
  });

  /// The chosen day, or null.
  final DateTime? selected;

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Whether a day can be chosen; when null, every day can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first year; 1900 when null.
  final int? firstYear;

  /// The last year; 2100 when null.
  final int? lastYear;

  /// The month shown first; when null, the one of [selected], or else of today.
  final DateTime? initialMonth;

  /// Whether it starts with the calendar or with the field.
  final ExpressiveDatePickerMode initialMode;

  /// Called when the user changes between the calendar and the field.
  final ValueChanged<ExpressiveDatePickerMode>? onModeChanged;

  /// The title; "Select date" when null.
  final Widget? title;

  /// The text above the calendar; the chosen date when null.
  final Widget? headline;

  /// Whether the title and the chosen date are shown.
  final bool showHeader;

  /// Whether there is a button to type the date.
  final bool showModeToggle;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// What people choose: a day, or whole weeks, months, quarters or years.
  ///
  /// Those are chosen in the calendar and not typed, and the first day of one is
  /// [selected].
  final RawCalendarUnit unit;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// that of the app's language when null.
  final int? firstDayOfWeek;

  /// Its style, over [ExpressiveThemeData.datePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The error text under it.
  final String? errorText;
  @override
  State<ExpressiveDatePicker> createState() => _ExpressiveDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<DateTime?>(
          'selected',
          selected,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'lastDate',
          lastDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(IntProperty('firstYear', firstYear, defaultValue: null))
      ..add(IntProperty('lastYear', lastYear, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime?>(
          'initialMonth',
          initialMonth,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveDatePickerMode>(
          'initialMode',
          initialMode,
          defaultValue: ExpressiveDatePickerMode.picker,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<ExpressiveDatePickerMode>?>.has(
          'onModeChanged',
          onModeChanged,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('headline', headline, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<bool>('showHeader', showHeader, defaultValue: true),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'showModeToggle',
          showModeToggle,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveDatePickerState extends State<ExpressiveDatePicker> {
  late ExpressiveDatePickerMode _mode = widget.initialMode;
  late DateTime _month = _initialMonth();

  // The calendar keeps its month, and the field its text, as the dialog turns
  // sideways with the phone and back.
  final GlobalKey _content = GlobalKey();

  DateTime _initialMonth() {
    final d = widget.initialMonth ?? widget.selected ?? _today;
    return DateTime(d.year, d.month);
  }

  DateTime get _today => _dayOf(widget.currentDate ?? DateTime.now());

  void _setMode(ExpressiveDatePickerMode mode) {
    setState(() {
      // Compose's `displayMode` setter: back on the calendar, show the
      // selected day's month.
      final s = widget.selected;
      if (s != null) _month = DateTime(s.year, s.month);
      _mode = mode;
    });
    widget.onModeChanged?.call(mode);
  }

  @override
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: widget.errorText,
    errorBuilder: expressiveErrorLine,
    enabled: widget.onChanged != null,
    mergeSemantics: false,
    // The picker's group is heard as invalid.
    child: Semantics(
      validationResult: widget.errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Builder(builder: _built),
    ),
  );

  Widget _built(BuildContext context) => ExpressiveTheme(
    data: context.expressiveTheme.copyWith(
      datePickerTheme: context.expressiveTheme.datePickerTheme.layeredUnder(
        widget.style,
      ),
    ),
    child: Builder(builder: _buildPicker),
  );

  Widget _buildPicker(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = _DateColors.of(
      t,
      error: RawInputDecorator.isErrorOf(context),
    );
    final selectable = _selectableOf(
      firstYear: widget.firstYear,
      lastYear: widget.lastYear,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      predicate: widget.selectableDayPredicate,
    );
    final showsDays = widget.unit == RawCalendarUnit.day;
    final mode = showsDays ? _mode : ExpressiveDatePickerMode.picker;
    final typing = mode == ExpressiveDatePickerMode.input;
    // Material's date picker header: 1.6x, 1.4x while a date is typed. Past
    // it the chosen date cut ("18 S…") at 300% text.
    final headerScale = typing ? 1.4 : 1.6;
    final sides = _PickerSides.maybeOf(context);
    final selected = widget.selected;
    final words = selected != null
        ? showsDays
              ? _headlineDay(context, selected)
              : _periodText(
                  context,
                  selected,
                  widget.unit,
                  widget.firstDayOfWeek,
                )
        : typing
        ? ExpressiveLocalizations.of(context).enteredDate
        : ExpressiveLocalizations.of(context).selectedDate;
    final headline =
        widget.headline ??
        (sides == null ? Text(words) : _NarrowHeadline(words));
    final spoken = selected != null
        ? '${typing ? ExpressiveLocalizations.of(context).enteredDate : ExpressiveLocalizations.of(context).selectedDate}: '
              '${showsDays ? _spokenDay(context, selected) : words}'
        : widget.headline == null
        ? words
        : expressiveChildText(headline) ?? '';
    return _DateEntryContainer(
      sides: sides,
      typing: typing,
      colors: colors,
      title: widget.showHeader
          ? MediaQuery.withClampedTextScaling(
              maxScaleFactor: headerScale,
              child: _HeaderTitle(
                // Android's `m3c_date_input_title` reads as the picker's title.
                widget.title ??
                    Text(ExpressiveLocalizations.of(context).selectDate),
                colors: colors,
                range: false,
                sideways: sides != null,
              ),
            )
          : null,
      headline: widget.showHeader
          ? MediaQuery.withClampedTextScaling(
              maxScaleFactor: headerScale,
              child: _HeaderHeadline(
                spoken: spoken,
                colors: colors,
                style: t.type.of(
                  ExpressiveDatePickerModalTokens.headerHeadlineFont,
                ),
                range: false,
                sideways: sides != null,
                child: expressiveTextChild(headline),
              ),
            )
          : null,
      modeToggle: widget.showHeader && widget.showModeToggle && showsDays
          ? _ModeToggle(
              mode: _mode,
              onChanged: _setMode,
              sideways: sides != null,
            )
          : null,
      headerMinHeight: ExpressiveDatePickerModalTokens.headerContainerHeight,
      child: _ModeSwitch(
        key: _content,
        mode: mode,
        child: switch (mode) {
          _ when !showsDays => _Periods(
            fill: sides != null,
            child: ExpressiveCalendar(
              style: widget.style,
              unit: widget.unit,
              value: selected,
              firstDate: selectable.first,
              lastDate: selectable.last,
              selectableDayPredicate: widget.selectableDayPredicate,
              currentDate: widget.currentDate,
              initialMonth: widget.initialMonth,
              firstDayOfWeek: widget.firstDayOfWeek,
              onChanged: widget.onChanged,
            ),
          ),
          ExpressiveDatePickerMode.picker => _CalendarContent(
            fill: sides != null,
            month: _month,
            selected: selected,
            onChanged: widget.onChanged,
            onMonthChanged: (m) => _month = m,
            selectable: selectable,
            today: _today,
            firstDayOfWeek:
                widget.firstDayOfWeek ??
                ExpressiveLocalizations.of(context).firstDayOfWeek,
            colors: colors,
          ),
          ExpressiveDatePickerMode.input => _DateInputContent(
            selected: selected,
            onChanged: widget.onChanged,
            selectable: selectable,
          ),
        },
      ),
    );
  }
}

// A whole week, month, quarter or year, as the headline and a field have it.
String _periodText(
  BuildContext context,
  DateTime day,
  RawCalendarUnit unit,
  int? firstDayOfWeek, {
  bool numbersWeeks = true,
}) => RawPeriodWords.of(context).dateLabel(
  day,
  unit: unit,
  firstWeekday: firstDayOfWeek,
  numbersWeeks: numbersWeeks,
);

/// The calendar of whole weeks, months, quarters or years in a date picker.
class _Periods extends StatelessWidget {
  const _Periods({required this.child, this.fill = false});

  final Widget child;
  // Whether it has a set height, beside the header in a low window.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final calendar = Padding(
      padding: const EdgeInsets.fromLTRB(
        ExpressiveDatePickerBehavior.horizontalPadding,
        0,
        ExpressiveDatePickerBehavior.horizontalPadding,
        ExpressiveSpacing.s12,
      ),
      child: child,
    );
    return fill
        ? SingleChildScrollView(primary: false, child: calendar)
        : calendar;
  }
}

/// The title and the chosen date with the calendar. In a low window they are
/// side by side.
class _DateEntryContainer extends StatelessWidget {
  const _DateEntryContainer({
    required this.sides,
    required this.typing,
    required this.colors,
    required this.title,
    required this.headline,
    required this.modeToggle,
    required this.headerMinHeight,
    required this.child,
  });

  final _PickerSides? sides;
  final bool typing;
  final _DateColors colors;
  final Widget? title;
  final Widget? headline;
  final Widget? modeToggle;
  final double headerMinHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (sides case final sides?) {
      return LayoutBuilder(
        builder: (context, box) => _sideways(context, box, sides),
      );
    }
    final hasHeader = title != null || headline != null || modeToggle != null;
    final header = hasHeader
        ? ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: title != null ? headerMinHeight : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (title != null)
                  Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: title,
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // DateEntryContainer provides the headline colour as
                    // LocalContentColor to the headline row, so the mode
                    // toggle's icon wears it.
                    IconTheme.merge(
                      data: IconThemeData(color: colors.headline),
                      child: Row(
                        children: <Widget>[
                          if (headline != null)
                            Expanded(child: headline!)
                          else
                            const Spacer(),
                          ?modeToggle,
                        ],
                      ),
                    ),
                    _Divider(color: colors.divider),
                  ],
                ),
              ],
            ),
          )
        : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: ExpressiveDatePickerModalTokens.containerWidth,
      ),
      child: ExpressiveSurface(
        componentStyle: context.expressiveTheme.datePickerTheme,
        shape: context.expressiveTheme.shapes.none,
        clipBehavior: _pickerPlateClip(
          context,
          context.expressiveTheme.datePickerTheme,
        ),
        color: colors.container,
        child: _PickerViewport(
          naturalWidth: ExpressiveDatePickerModalTokens.containerWidth,
          minimumWidth: _calendarMinimumWidth,
          naturalHeight: ExpressiveDatePickerModalTokens.containerHeight,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ?header,
                // A box shorter than the picker (a bounded space at large
                // text, where the headings wrap) scrolls the body under the
                // header, as the dialog scrolls the whole picker; with room
                // to spare nothing moves or clips.
                Flexible(
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        constraints.hasBoundedHeight
                        ? SingleChildScrollView(child: child)
                        : child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sideways(
    BuildContext context,
    BoxConstraints box,
    _PickerSides sides,
  ) {
    // The header widens with its text while the week keeps its days.
    final scale = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _HeaderHeadline.maxRangeTextScale)
        .scale(1);
    final header = math.min(
      _sidesHeaderWidth * math.max(1, scale),
      box.maxWidth - _sidesLeastCalendar,
    );
    return SizedBox(
      height: math.min(
        box.maxHeight,
        typing ? _sidesInputHeight * math.max(1, scale) : _sidesHeight,
      ),
      child: ExpressiveSurface(
        componentStyle: context.expressiveTheme.datePickerTheme,
        shape: context.expressiveTheme.shapes.none,
        clipBehavior: _pickerPlateClip(
          context,
          context.expressiveTheme.datePickerTheme,
        ),
        color: colors.container,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: header,
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                        ?.requestFocusCallback,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: SingleChildScrollView(
                          primary: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[?title, ?headline],
                          ),
                        ),
                      ),
                      if (modeToggle case final toggle?)
                        IconTheme.merge(
                          data: IconThemeData(color: colors.headline),
                          child: toggle,
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: ExpressiveDividerTokens.thickness,
                child: ColoredBox(color: colors.divider),
              ),
              Expanded(
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(
                    requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                        ?.requestFocusCallback,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: typing
                            ? SingleChildScrollView(child: child)
                            : child,
                      ),
                      sides.actions,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells a date picker that its dialog is wide and low, and gives it the
/// [actions] to place.
class _PickerSides extends InheritedWidget {
  const _PickerSides({required this.actions, required super.child});

  final Widget actions;

  static _PickerSides? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PickerSides>();

  @override
  bool updateShouldNotify(_PickerSides old) => actions != old.actions;
}

// Material's date picker in landscape (date_picker.dart): 496 wide, its header
// 152 of it, 16 from its edges.
const double _sidesWidth = 496;
const double _sidesHeaderWidth = 152;
const double _sidesInset = 16;

// The least a calendar beside its header takes: seven days' circles and the
// grid's sides.
const double _sidesLeastCalendar =
    DateTime.daysPerWeek * ExpressiveDatePickerModalTokens.dateContainerWidth +
    2 * ExpressiveDatePickerBehavior.horizontalPadding +
    ExpressiveDividerTokens.thickness;

// The tallest: the month's row, the weekdays and six weeks at their own size,
// the actions. Lower than that the weeks close up, as Material's do.
const double _sidesHeight =
    ExpressiveDatePickerBehavior.monthYearHeight +
    ExpressiveDatePickerBehavior.cellSize *
        (ExpressiveDatePickerBehavior.maxCalendarRows + 1) +
    _sidesActionsHeight;
const double _sidesActionsHeight =
    ExpressiveDatePickerBehavior.cellSize + ExpressiveSpacing.s4;

// While a date is typed: the title, two lines of headline and the toggle.
const double _sidesInputHeight = 208;

// The least height of a week, a target for a pointer; where six of them do not
// fit under the weekdays, the calendar scrolls.
const double _sidesLeastWeek = 24;

/// A thin line.
class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ExpressiveDividerTokens.thickness,
    child: ColoredBox(color: color),
  );
}

/// The title of a picker.
class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle(
    this.text, {
    required this.colors,
    required this.range,
    required this.sideways,
  });

  final Widget text;
  final _DateColors colors;
  final bool range;
  final bool sideways;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Padding(
      padding: sideways
          ? const EdgeInsets.fromLTRB(_sidesInset, _sidesInset, _sidesInset, 0)
          : EdgeInsetsDirectional.only(
              start: range
                  ? ExpressiveDateRangePickerBehavior.titlePaddingStart
                  : ExpressiveDatePickerBehavior.titlePaddingStart,
              end: ExpressiveDatePickerBehavior.titlePaddingEnd,
              top: range ? 0 : ExpressiveDatePickerBehavior.titlePaddingTop,
            ),
      child: expressiveTextChild(
        text,
        style: t.type
            .of(ExpressiveDatePickerModalTokens.headerSupportingTextFont)
            .merge(t.datePickerTheme.textStyle?.resolve(const <WidgetState>{}))
            .copyWith(
              color:
                  t.datePickerTheme.foregroundColor?.resolve(
                    const <WidgetState>{},
                  ) ??
                  colors.title,
            ),
      ),
    );
  }
}

/// The chosen date above the calendar.
class _HeaderHeadline extends StatelessWidget {
  const _HeaderHeadline({
    required this.spoken,
    required this.colors,
    required this.style,
    required this.range,
    required this.sideways,
    required this.child,
  });

  final String spoken;
  final _DateColors colors;
  final TextStyle style;
  final bool range;
  final bool sideways;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: sideways
        ? const EdgeInsets.all(_sidesInset)
        : EdgeInsetsDirectional.only(
            start: range
                ? ExpressiveDateRangePickerBehavior.titlePaddingStart
                : ExpressiveDatePickerBehavior.titlePaddingStart,
            end: ExpressiveDatePickerBehavior.titlePaddingEnd,
            bottom: ExpressiveDatePickerBehavior.headlinePaddingBottom,
          ),
    child: Semantics(
      liveRegion: true,
      label: spoken,
      excludeSemantics: true,
      child: DefaultTextStyle(
        style: style
            .merge(
              context.expressiveTheme.datePickerTheme.textStyle?.resolve(
                const <WidgetState>{},
              ),
            )
            .copyWith(
              color:
                  context.expressiveTheme.datePickerTheme.foregroundColor
                      ?.resolve(const <WidgetState>{}) ??
                  colors.headline,
            ),
        child: range
            ? MediaQuery.withClampedTextScaling(
                maxScaleFactor: maxRangeTextScale,
                child: child,
              )
            : child,
      ),
    ),
  );

  /// How large the text of a range can get.
  static const double maxRangeTextScale = 1.3;
}

/// The start and the end of a range, on two lines when there is no room for
/// one.
class _RangeHeadlineRow extends StatelessWidget {
  const _RangeHeadlineRow({
    required this.start,
    required this.end,
    required this.sideways,
  });

  final String start;
  final String end;
  final bool sideways;

  static const String _dash = '-';

  @override
  Widget build(BuildContext context) {
    final first = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: Text(start)),
        const SizedBox(
          width: ExpressiveDateRangePickerBehavior.headlineSpacing,
        ),
        const Text(_dash),
      ],
    );
    if (sideways) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.topStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[first, Text(end)],
        ),
      );
    }
    return Wrap(
      spacing: ExpressiveDateRangePickerBehavior.headlineSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[first, Text(end)],
    );
  }
}

/// A text that gets smaller when its longest word doesn't fit.
class _NarrowHeadline extends StatelessWidget {
  const _NarrowHeadline(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = DefaultTextStyle.of(context).style.fontSize ?? 0;
      final scale = size == 0
          ? 1.0
          : MediaQuery.textScalerOf(context).scale(size) / size;
      final widest = _widestWord(context, words);
      return Text(
        words,
        textScaler: widest <= box.maxWidth
            ? null
            : TextScaler.linear(scale * box.maxWidth / widest),
      );
    },
  );
}

/// The button to change between the calendar and the field.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.mode,
    required this.onChanged,
    required this.sideways,
  });

  final ExpressiveDatePickerMode mode;
  final ValueChanged<ExpressiveDatePickerMode> onChanged;
  final bool sideways;

  @override
  Widget build(BuildContext context) {
    final toInput = mode == ExpressiveDatePickerMode.picker;
    final label = toInput
        ? ExpressiveLocalizations.of(context).toDateInput
        : ExpressiveLocalizations.of(context).toCalendar;
    return Padding(
      padding: sideways
          ? const EdgeInsetsDirectional.only(
              start: ExpressiveSpacing.s8,
              bottom: ExpressiveSpacing.s6,
            )
          : const EdgeInsetsDirectional.only(
              end: ExpressiveDatePickerBehavior.modeTogglePaddingEnd,
              bottom: ExpressiveDatePickerBehavior.modeTogglePaddingBottom,
            ),
      child: ExpressiveIconButton(
        toInput
            ? const Icon(ExpressiveSymbols.edit)
            : const ExpressiveGlyph(RawGlyph.calendar),
        semanticLabel: label,
        tooltip: label,
        onPressed: () => onChanged(
          toInput
              ? ExpressiveDatePickerMode.input
              : ExpressiveDatePickerMode.picker,
        ),
      ),
    );
  }
}

/// The change from the calendar to the field and back.
class _ModeSwitch extends StatefulWidget {
  const _ModeSwitch({required this.mode, required this.child, super.key});

  final ExpressiveDatePickerMode mode;
  final Widget child;

  @override
  State<_ModeSwitch> createState() => _ModeSwitchState();
}

class _ModeSwitchState extends State<_ModeSwitch>
    with TickerProviderStateMixin {
  late final AnimationController _fade = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _slide = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  bool _fromBelow = true;

  @override
  void didUpdateWidget(_ModeSwitch old) {
    super.didUpdateWidget(old);
    if (old.mode == widget.mode) return;
    final motion = ExpressiveMotion.of(context);
    _fromBelow = widget.mode == ExpressiveDatePickerMode.input;
    _fade
      ..value = 0
      ..springTo(1, motion.defaultEffects);
    _slide
      ..value = 0
      ..springTo(1, motion.defaultSpatial);
  }

  @override
  void dispose() {
    _fade.dispose();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_fade, _slide]),
      child: KeyedSubtree(
        key: ValueKey<ExpressiveDatePickerMode>(widget.mode),
        child: widget.child,
      ),
      builder: (context, child) {
        final remaining = 1 - _slide.value;
        final dy = _fromBelow
            ? remaining * ExpressiveDatePickerBehavior.modeParallax
            : -remaining * ExpressiveDatePickerBehavior.modeParallax;
        return Opacity(
          opacity: _fade.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
    ),
  );
}

/// The months, and the years over them.
class _CalendarContent extends StatefulWidget {
  const _CalendarContent({
    required this.fill,
    required this.month,
    required this.selected,
    required this.onChanged,
    required this.onMonthChanged,
    required this.selectable,
    required this.today,
    required this.firstDayOfWeek,
    required this.colors,
  });

  /// Whether it takes all the height it gets.
  final bool fill;
  final DateTime month;
  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final ValueChanged<DateTime> onMonthChanged;
  final _Selectable selectable;
  final DateTime today;
  final int firstDayOfWeek;
  final _DateColors colors;

  @override
  State<_CalendarContent> createState() => _CalendarContentState();
}

class _CalendarContentState extends State<_CalendarContent> {
  late int _index = widget.selectable.indexOf(widget.month);
  late final PageController _pages = PageController(initialPage: _index);
  bool _years = false;

  /// The place of the months and the years.
  final GlobalKey _yearsArea = GlobalKey();

  /// How much of the list of years is cut off at the bottom.
  double _yearsCut = 0;

  void _toggleYears() {
    setState(() {
      _years = !_years;
      if (!_years) _yearsCut = 0;
    });
    if (_years) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitYears());
    }
  }

  // Where the picker scrolls in something shorter than itself (a dialog on a
  // short window or at large text), the year grid ends at the scroll's foot,
  // above what stands under it (the dialog's actions), as Material's grid
  // ends above them: the grid's own foot is cut, and the headline stays
  // where it stood. Only where that would leave the grid less than three
  // rows does the scroll spring on until the grid's foot is in view.
  void _fitYears() {
    final area = _yearsArea.currentContext;
    if (!mounted || area == null) return;
    final scrollable = Scrollable.maybeOf(area, axis: Axis.vertical);
    final grid = area.findRenderObject();
    final view = scrollable?.context.findRenderObject();
    if (scrollable == null || grid is! RenderBox || view is! RenderBox) return;
    final over =
        grid.localToGlobal(grid.size.bottomLeft(Offset.zero)).dy -
        view.localToGlobal(view.size.bottomLeft(Offset.zero)).dy;
    if (over <= 0) return;
    final least =
        3 * ExpressiveDatePickerModalTokens.selectionYearContainerHeight +
        2 * ExpressiveDatePickerBehavior.yearsVerticalSpacing;
    final cut = math.min(over, math.max(0.0, grid.size.height - least));
    if (cut > 0) setState(() => _yearsCut = cut);
    if (over - cut <= 0) return;
    final position = scrollable.position;
    _springScroll(
      position,
      math.min(position.pixels + over - cut, position.maxScrollExtent),
      ExpressiveMotion.of(context).spring(ExpressiveMotionKey.defaultSpatial),
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _onPage(int index) {
    setState(() => _index = index);
    widget.onMonthChanged(widget.selectable.monthAt(index));
  }

  void _step(int by) => _springToPage(
    context,
    _pages,
    (_index + by).clamp(0, widget.selectable.monthCount - 1),
    ExpressiveMotionKey.defaultSpatial,
  );

  void _pickYear(int year) {
    final month = widget.selectable.monthAt(_index).month;
    final index = widget.selectable.indexOf(DateTime(year, month));
    setState(() {
      _years = false;
      _index = index;
    });
    _pages.jumpToPage(index);
    widget.onMonthChanged(widget.selectable.monthAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final selectable = widget.selectable;
    final month = selectable.monthAt(_index);
    final motion = ExpressiveMotion.of(context);
    // The weekdays and six weeks, each [week] tall.
    Widget calendar(double week) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ExpressiveDatePickerBehavior.horizontalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _WeekDays(
            height: week,
            firstDayOfWeek: widget.firstDayOfWeek,
            colors: colors,
          ),
          // A whole-pixel page: two thousand fractional pages add up past
          // the sliver's precision.
          LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SizedBox(
                width: constraints.maxWidth.floorToDouble(),
                height: week * ExpressiveDatePickerBehavior.maxCalendarRows,
                child: PageView.builder(
                  controller: _pages,
                  physics: _SpringPagePhysics(motion.defaultEffects),
                  onPageChanged: _onPage,
                  itemCount: selectable.monthCount,
                  itemBuilder: (context, index) => _Month(
                    week: week,
                    month: selectable.monthAt(index),
                    selected: widget.selected,
                    onChanged: widget.onChanged,
                    selectable: selectable,
                    today: widget.today,
                    firstDayOfWeek: widget.firstDayOfWeek,
                    colors: colors,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Widget months(double week) => Stack(
      key: _yearsArea,
      children: <Widget>[
        ExcludeSemantics(excluding: _years, child: calendar(week)),
        Positioned.fill(
          bottom: _yearsCut,
          child: _Reveal(
            open: _years,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: _YearPicker(
                    displayedYear: month.year,
                    currentYear: widget.today.year,
                    selectable: selectable,
                    colors: colors,
                    onYear: _pickYear,
                  ),
                ),
                _Divider(color: colors.divider),
              ],
            ),
          ),
        ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MonthsNavigation(
          label: _monthYear(context, month),
          yearsOpen: _years,
          previous: _index > 0 ? () => _step(-1) : null,
          next: _index < selectable.monthCount - 1 ? () => _step(1) : null,
          onYears: _toggleYears,
          colors: colors,
        ),
        if (widget.fill)
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                primary: false,
                child: months(
                  // Whole pixels, so that seven of them never pass the box.
                  (box.maxHeight /
                          (ExpressiveDatePickerBehavior.maxCalendarRows + 1))
                      .floorToDouble()
                      .clamp(
                        _sidesLeastWeek,
                        ExpressiveDatePickerBehavior.cellSize,
                      ),
                ),
              ),
            ),
          )
        else
          months(ExpressiveDatePickerBehavior.cellSize),
      ],
    );
  }
}

/// The way in which the years appear.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with TickerProviderStateMixin {
  late final AnimationController _size = AnimationController.unbounded(
    vsync: this,
    value: widget.open ? 1 : 0,
  );
  late final AnimationController _fade = AnimationController.unbounded(
    vsync: this,
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Reveal old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    final motion = ExpressiveMotion.of(context);
    _size.springTo(widget.open ? 1 : 0, motion.defaultEffects);
    if (widget.open) {
      _fade
        ..value = ExpressiveDatePickerBehavior.yearsFadeInAlpha
        ..springTo(1, motion.defaultEffects);
    } else {
      _fade.springTo(0, motion.fastEffects);
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[_size, _fade]),
    child: widget.child,
    builder: (context, child) {
      final size = _size.value.clamp(0.0, 1.0);
      if (size <= 0 && !widget.open) return const SizedBox.shrink();
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: size,
          child: Opacity(opacity: _fade.value.clamp(0.0, 1.0), child: child),
        ),
      );
    },
  );
}

/// The button for the years, and the arrows for the months.
class _MonthsNavigation extends StatelessWidget {
  const _MonthsNavigation({
    required this.label,
    required this.yearsOpen,
    required this.previous,
    required this.next,
    required this.onYears,
    required this.colors,
  });

  final String label;
  final bool yearsOpen;
  final VoidCallback? previous;
  final VoidCallback? next;
  final VoidCallback onYears;
  final _DateColors colors;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ExpressiveDatePickerBehavior.horizontalPadding,
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: ExpressiveDatePickerBehavior.monthYearHeight,
      ),
      // The row is as wide as the grid under it (the same padding), so its
      // sevenths are the grid's columns.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: _YearMenuButton(
                label: label,
                expanded: yearsOpen,
                color: colors.navigation,
                onTap: onYears,
              ),
            ),
            if (!yearsOpen)
              // CompositionLocalProvider(LocalContentColor provides
              // navigationContentColor) around the arrows.
              IconTheme.merge(
                data: IconThemeData(color: colors.navigation),
                child: _MonthArrows(
                  column: constraints.maxWidth / DateTime.daysPerWeek,
                  previous: previous,
                  next: next,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The arrows for the months, above the last two days of the week.
class _MonthArrows extends StatelessWidget {
  const _MonthArrows({
    required this.column,
    this.back = true,
    this.on = true,
    required this.previous,
    required this.next,
    this.previousLabel,
    this.nextLabel,
  });

  final double column;
  // Which of the two it has: months side by side share a pair.
  final bool back;
  final bool on;
  final VoidCallback? previous;
  final VoidCallback? next;
  // What the two do, where they don't turn to another month.
  final String? previousLabel;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final strings = ExpressiveLocalizations.of(context);
    final previousLabel = this.previousLabel ?? strings.previousMonth;
    final nextLabel = this.nextLabel ?? strings.nextMonth;
    final slot = math.max(column, ExpressiveDatePickerBehavior.cellSize);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (back)
          SizedBox(
            width: slot,
            child: Center(
              child: ExpressiveIconButton(
                Icon(_monthBack(context)),
                onPressed: previous,
                semanticLabel: previousLabel,
                tooltip: previousLabel,
              ),
            ),
          ),
        if (on)
          SizedBox(
            width: slot,
            child: Center(
              child: ExpressiveIconButton(
                Icon(_monthOn(context)),
                onPressed: next,
                semanticLabel: nextLabel,
                tooltip: nextLabel,
              ),
            ),
          ),
      ],
    );
  }
}

/// A text on at most two lines that is never cut within a word.
class _WholeWords extends StatelessWidget {
  const _WholeWords(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Text(
      label,
      maxLines: _widestWord(context, label) <= constraints.maxWidth ? 2 : 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// The width of the longest word in [label].
double _widestWord(BuildContext context, String label) {
  var style = DefaultTextStyle.of(context).style;
  if (MediaQuery.boldTextOf(context)) {
    style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
  );
  var widest = 0.0;
  for (final word in label.split(RegExp(r'\s+'))) {
    painter
      ..text = TextSpan(text: word, style: style)
      ..layout();
    widest = math.max(widest, painter.width);
  }
  painter.dispose();
  return widest;
}

class _YearMenuButton extends StatelessWidget {
  const _YearMenuButton({
    required this.label,
    required this.expanded,
    required this.color,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final bool expanded;
  final Color color;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    // textButtonColors(contentColor = LocalContentColor.current): the
    // button (its ripple and the arrow) wears the ambient content colour;
    // only the label is set in the navigation colour.
    final ambient = IconTheme.of(context).color ?? t.colors.onSurface;
    return ExpressivePressable(
      componentStyle: _pickerControlStyle(t.datePickerTheme),
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveShapeKey.cornerFull),
      ),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: ambient.withValues(alpha: 0),
      contentColor: ambient,
      onPressed: onTap,
      semanticLabel:
          semanticLabel ??
          '$label, ${expanded ? ExpressiveLocalizations.of(context).toDays : ExpressiveLocalizations.of(context).toYears}',
      child: ExpressiveStyledContent(
        minimumSize: const Size(0, ExpressiveButtonSmallTokens.containerHeight),
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveAlertDialogBehavior.actionHorizontalPadding,
        ),
        // The month stands on the header's start line, under the title and
        // the headline, at every density: compact density (a desktop's)
        // drew it 4dp before them.
        keylineSides: true,
        textStyle: t.type.labelLarge.copyWith(color: color),
        iconSize: ExpressiveDialogTokens.iconSize,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // At most 2x, as Material's month label, in whole words: past it
            // "September 2026" broke mid-word beside the arrows.
            Flexible(
              child: ExcludeSemantics(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 2,
                  child: _WholeWords(label),
                ),
              ),
            ),
            const SizedBox(width: ExpressiveButtonSmallTokens.iconLabelSpace),
            Transform.rotate(
              angle: expanded ? math.pi : 0,
              child: const ExpressiveGlyph(RawGlyph.dropdown),
            ),
          ],
        ),
      ),
    );
  }
}

/// The letter of a weekday in the app's language.
String _weekdayLetter(BuildContext context, int weekday) =>
    RawWidgetsLocalizations.of(context).formatNarrowWeekday(weekday);

/// The row of weekdays.
class _WeekDays extends StatelessWidget {
  const _WeekDays({
    required this.firstDayOfWeek,
    required this.colors,
    this.height = ExpressiveDatePickerBehavior.cellSize,
  });

  final double height;
  final int firstDayOfWeek;
  final _DateColors colors;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final style = t.type
        .of(ExpressiveDatePickerModalTokens.weekdaysLabelTextFont)
        .merge(t.datePickerTheme.textStyle?.resolve(const <WidgetState>{}))
        .copyWith(
          color:
              t.datePickerTheme.foregroundColor?.resolve(
                const <WidgetState>{},
              ) ??
              colors.weekday,
        );
    // A week from a known Monday (5 January 2026), turned to start on
    // firstDayOfWeek.
    final monday = DateTime(2026, 1, 5);
    // At most 2x, as Material's day picker: past it a letter's line outgrew
    // the 48dp row and lost its lower edge; as much less in a lower row.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: math.max(
        1,
        2 * height / ExpressiveDatePickerBehavior.cellSize,
      ),
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            for (var i = 0; i < DateTime.daysPerWeek; i++)
              Builder(
                builder: (context) {
                  final day = DateTime(
                    monday.year,
                    monday.month,
                    monday.day +
                        (firstDayOfWeek - DateTime.monday + i) %
                            DateTime.daysPerWeek,
                  );
                  // The letter in the app's words; the name read aloud is
                  // Expressive's, or in another language the app's short one.
                  final name = ExpressiveLocalizations.of(context)
                      .weekdayName(day.weekday);
                  final letter = _weekdayLetter(context, day.weekday);
                  return Expanded(
                    child: Semantics(
                      label: name,
                      excludeSemantics: true,
                      child: Center(child: Text(letter, style: style)),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Where a range starts and ends in a month.
@immutable
class _RangeInfo {
  const _RangeInfo(this.start, this.end, this.firstIsStart, this.lastIsEnd);

  final (int, int) start;
  final (int, int) end;
  final bool firstIsStart;
  final bool lastIsEnd;

  /// The range within [month], or null.
  static _RangeInfo? of(
    DateTime month,
    DateTime start,
    DateTime end,
    int firstDayOfWeek,
  ) {
    final first = DateTime(month.year, month.month);
    final days = _daysIn(month.year, month.month);
    final last = DateTime(month.year, month.month, days);
    if (start.isAfter(last) || end.isBefore(first)) return null;
    final lead = _leadingCells(month.year, month.month, firstDayOfWeek);
    final firstIsStart = !start.isBefore(first);
    final lastIsEnd = !end.isAfter(last);
    final startCell = firstIsStart ? lead + start.day - 1 : lead;
    final endCell = lastIsEnd ? lead + end.day - 1 : lead + days - 1;
    const week = DateTime.daysPerWeek;
    return _RangeInfo(
      (startCell % week, startCell ~/ week),
      (endCell % week, endCell ~/ week),
      firstIsStart,
      lastIsEnd,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _RangeInfo &&
      other.start == start &&
      other.end == end &&
      other.firstIsStart == firstIsStart &&
      other.lastIsEnd == lastIsEnd;

  @override
  int get hashCode => Object.hash(start, end, firstIsStart, lastIsEnd);
}

/// Paints the band of a range.
class _RangePainter extends CustomPainter {
  _RangePainter(this.info, this.color, this.textDirection);

  final _RangeInfo info;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    const week = DateTime.daysPerWeek;
    const cell = ExpressiveDatePickerBehavior.cellSize;
    const layer = ExpressiveDatePickerModalTokens.dateStateLayerHeight;
    const pad = (cell - layer) / 2;
    final column = size.width / week;
    final reach = _dayCellWidth(column);
    final (x1, y1) = info.start;
    final (x2, y2) = info.end;
    var startX =
        x1 * column + (info.firstIsStart ? column : column - reach) / 2;
    final startY = y1 * cell + pad;
    var endX = x2 * column + (info.lastIsEnd ? column : column + reach) / 2;
    final endY = y2 * cell + pad;
    final rtl = textDirection == TextDirection.rtl;
    if (rtl) {
      startX = size.width - startX;
      endX = size.width - endX;
    }
    final paint = Paint()..color = color;
    final firstWidth = y1 == y2
        ? endX - startX
        : rtl
        ? -startX
        : size.width - startX;
    canvas.drawRect(Rect.fromLTWH(startX, startY, firstWidth, layer), paint);
    if (y1 != y2) {
      for (var y = y2 - y1 - 1; y >= 1; y--) {
        canvas.drawRect(
          Rect.fromLTWH(0, startY + y * cell, size.width, layer),
          paint,
        );
      }
      final left = rtl ? size.width : 0.0;
      canvas.drawRect(
        Rect.fromLTWH(left, endY, rtl ? endX - size.width : endX, layer),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.info != info ||
      old.color != color ||
      old.textDirection != textDirection;
}

/// The width of a day, which gets smaller in a narrow window.
double _dayCellWidth(double column) {
  const cell = ExpressiveDatePickerBehavior.cellSize;
  const clear = (cell + ExpressiveDatePickerModalTokens.dateContainerWidth) / 2;
  return column < clear ? column : cell;
}

/// The days of one month.
class _Month extends StatelessWidget {
  const _Month({
    required this.month,
    required this.selected,
    required this.onChanged,
    required this.selectable,
    required this.today,
    required this.firstDayOfWeek,
    required this.colors,
    this.week = ExpressiveDatePickerBehavior.cellSize,
    this.range = false,
    this.rangeEnd,
  });

  /// The height of a week.
  final double week;
  final DateTime month;
  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final _Selectable selectable;
  final DateTime today;
  final int firstDayOfWeek;
  final _DateColors colors;
  final bool range;
  final DateTime? rangeEnd;

  @override
  Widget build(BuildContext context) {
    final lead = _leadingCells(month.year, month.month, firstDayOfWeek);
    final days = _daysIn(month.year, month.month);
    final start = selected;
    final end = rangeEnd;
    final info = range && start != null && end != null
        ? _RangeInfo.of(month, start, end, firstDayOfWeek)
        : null;
    Widget cell(int index, double width) {
      if (index < lead || index >= lead + days) {
        return const SizedBox.shrink();
      }
      final date = DateTime(month.year, month.month, index - lead + 1);
      final isStart = _sameDay(date, start);
      final isEnd = _sameDay(date, end);
      final inRange =
          range &&
          start != null &&
          end != null &&
          !date.isBefore(start) &&
          !date.isAfter(end);
      return _Day(
        cell: Size(width, week),
        date: date,
        selected: isStart || isEnd,
        animate: isStart,
        today: _sameDay(date, today),
        inRange: inRange,
        range: range,
        isStart: isStart,
        isEnd: isEnd,
        enabled: onChanged != null && selectable.day(date),
        onTap: () => onChanged?.call(date),
        colors: colors,
      );
    }

    final grid = LayoutBuilder(
      builder: (context, box) {
        final column = box.maxWidth / DateTime.daysPerWeek;
        final cellWidth = _dayCellWidth(column);
        // Where days overhang their columns, the outer ones stand flush with
        // the month's edges, so the pager's clip leaves their whole target.
        AlignmentGeometry align(int d) => cellWidth <= column
            ? Alignment.center
            : d == 0
            ? AlignmentDirectional.centerStart
            : d == DateTime.daysPerWeek - 1
            ? AlignmentDirectional.centerEnd
            : Alignment.center;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (
              var row = 0;
              row < ExpressiveDatePickerBehavior.maxCalendarRows;
              row++
            )
              SizedBox(
                height: week,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    // A day keeps its 48dp cell where seven all but fit
                    // (Compose's overlap): it overhangs its seventh.
                    for (var d = 0; d < DateTime.daysPerWeek; d++)
                      Expanded(
                        child: Center(
                          child: OverflowBox(
                            maxWidth: cellWidth,
                            alignment: align(d),
                            child: cell(
                              row * DateTime.daysPerWeek + d,
                              cellWidth,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
    if (info == null) return grid;
    return CustomPaint(
      painter: _RangePainter(
        info,
        colors.rangeContainer,
        Directionality.of(context),
      ),
      child: grid,
    );
  }
}

/// One day.
class _Day extends StatelessWidget {
  const _Day({
    required this.cell,
    required this.date,
    required this.selected,
    required this.animate,
    required this.today,
    required this.inRange,
    required this.range,
    required this.isStart,
    required this.isEnd,
    required this.enabled,
    required this.onTap,
    required this.colors,
  });

  /// The size of its place in the month.
  final Size cell;
  final DateTime date;
  final bool selected;
  final bool animate;
  final bool today;
  final bool inRange;
  final bool range;
  final bool isStart;
  final bool isEnd;
  final bool enabled;
  final VoidCallback onTap;
  final _DateColors colors;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final container = colors.dayContainer(selected: selected, enabled: enabled);
    final content = colors.dayContent(
      today: today,
      selected: selected,
      inRange: inRange,
      enabled: enabled,
    );
    final spoken = <String>[
      if (range && isStart) ExpressiveLocalizations.of(context).startDate,
      if (range && isEnd) ExpressiveLocalizations.of(context).endDate,
      if (range && inRange && !isStart && !isEnd)
        ExpressiveLocalizations.of(context).inRange,
      if (today) ExpressiveLocalizations.of(context).today,
      _spokenDay(context, date),
    ].join(', ');
    final style = t.type.of(ExpressiveDatePickerModalTokens.dateLabelTextFont);
    return ExpressivePressable(
      componentStyle: _pickerControlStyle(t.datePickerTheme),
      shapes: ExpressivePressShapes.all(
        t.shapes.of(ExpressiveDatePickerModalTokens.dateContainerShape),
      ),
      motion: ExpressiveMotionKey.defaultSpatial,
      color: container,
      contentColor: content,
      colorMotion: animate ? ExpressiveMotionKey.defaultEffects : null,
      side: today && !selected
          ? BorderSide(
              color: colors.todayBorder,
              width: ExpressiveDatePickerModalTokens
                  .dateTodayContainerOutlineWidth,
            )
          : BorderSide.none,
      role: ExpressivePressRole.tab,
      selected: selected,
      semanticLabel: spoken,
      onPressed: enabled ? onTap : null,
      child: Builder(
        builder: (context) {
          final inset = ExpressiveStyleScope.maybeOf(context)!.inset
              .resolve(Directionality.of(context));
          final custom = inset.horizontal > 0 || inset.vertical > 0;
          return SizedBox.square(
            dimension: math.min(
              cell.shortestSide,
              custom
                  ? ExpressiveDatePickerBehavior.cellSize
                  : ExpressiveDatePickerModalTokens.dateContainerWidth,
            ),
            child: ExpressiveStyledContent(
              textStyle: style,
              child: ExcludeSemantics(
                child: _PickerLabel(
                  // In the app's digits (Arabic's ٢٠), as Material's day
                  // picker writes them.
                  RawWidgetsLocalizations.of(context).formatDecimal(date.day),
                  fitAs: RawWidgetsLocalizations.of(context).formatDecimal(30),
                  singleLine: false,
                  textAlign: TextAlign.center,
                  shape: custom
                      ? null
                      : t.shapes.of(
                          ExpressiveDatePickerModalTokens.dateContainerShape,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The years to choose from, three in a row.
class _YearPicker extends StatefulWidget {
  const _YearPicker({
    required this.displayedYear,
    required this.currentYear,
    required this.selectable,
    required this.colors,
    required this.onYear,
  });

  final int displayedYear;
  final int currentYear;
  final _Selectable selectable;
  final _DateColors colors;
  final ValueChanged<int> onYear;

  @override
  State<_YearPicker> createState() => _YearPickerState();
}

class _YearPickerState extends State<_YearPicker> {
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: _initialOffset,
  );

  double get _initialOffset {
    final perRow = ExpressiveDatePickerBehavior.yearsInRow.toInt();
    final index = math.max(
      0,
      widget.displayedYear - widget.selectable.firstYear - perRow,
    );
    return (index ~/ perRow) *
        (ExpressiveDatePickerModalTokens.selectionYearContainerHeight +
            ExpressiveDatePickerBehavior.yearsVerticalSpacing);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.selectable;
    return ColoredBox(
      color: widget.colors.container,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveDatePickerBehavior.horizontalPadding,
        ),
        child: GridView.builder(
          controller: _scroll,
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ExpressiveDatePickerBehavior.yearsInRow.toInt(),
            mainAxisExtent:
                ExpressiveDatePickerModalTokens.selectionYearContainerHeight,
            mainAxisSpacing: ExpressiveDatePickerBehavior.yearsVerticalSpacing,
          ),
          itemCount: s.lastYear - s.firstYear + 1,
          itemBuilder: (context, i) {
            final year = s.firstYear + i;
            return Center(
              child: _Year(
                year: year,
                selected: year == widget.displayedYear,
                current: year == widget.currentYear,
                enabled: s.year(year),
                colors: widget.colors,
                onTap: () => widget.onYear(year),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One year.
class _Year extends StatelessWidget {
  const _Year({
    required this.year,
    required this.selected,
    required this.current,
    required this.enabled,
    required this.colors,
    required this.onTap,
  });

  final int year;
  final bool selected;
  final bool current;
  final bool enabled;
  final _DateColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final content = colors.yearContent(
      current: current,
      selected: selected,
      enabled: enabled,
    );
    return ExpressivePressable(
      componentStyle: _pickerControlStyle(t.datePickerTheme),
      shapes: ExpressivePressShapes.all(
        t.shapes.of(
          ExpressiveDatePickerModalTokens.selectionYearStateLayerShape,
        ),
      ),
      motion: ExpressiveMotionKey.defaultSpatial,
      color: colors.yearContainer(selected: selected, enabled: enabled),
      contentColor: content,
      colorMotion: ExpressiveMotionKey.defaultEffects,
      side: current && !selected
          ? BorderSide(
              color: colors.todayBorder,
              width: ExpressiveDatePickerModalTokens
                  .dateTodayContainerOutlineWidth,
            )
          : BorderSide.none,
      role: ExpressivePressRole.tab,
      selected: selected,
      minimumInteractiveSize: false,
      semanticLabel: ExpressiveLocalizations.of(context).goToYear(year),
      onPressed: enabled ? onTap : null,
      child: SizedBox(
        width: ExpressiveDatePickerModalTokens.selectionYearContainerWidth,
        height: ExpressiveDatePickerModalTokens.selectionYearContainerHeight,
        child: ExpressiveStyledContent(
          textStyle: t.type.of(
            ExpressiveDatePickerModalTokens.selectionYearLabelTextFont,
          ),
          child: Builder(
            builder: (context) {
              final inset = ExpressiveStyleScope.maybeOf(context)!.inset
                  .resolve(Directionality.of(context));
              return ExcludeSemantics(
                child: _PickerLabel(
                  RawWidgetsLocalizations.of(context)
                      .formatYear(DateTime(year)),
                  singleLine: false,
                  shape: inset == EdgeInsets.zero
                      ? t.shapes.of(
                          ExpressiveDatePickerModalTokens
                              .selectionYearStateLayerShape,
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Date input.

/// Formats the date while it is typed.
class _DateFormatter extends TextInputFormatter {
  const _DateFormatter(this.words);

  final RawWidgetsLocalizations words;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final all = [
      for (final c in newValue.text.split('')) ?words.parseDecimal(c)?.toInt(),
    ].join();
    final text = DateLayout(words).spaced(all);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// The date in [text], or the error text; both are null while it isn't
/// complete.
(DateTime?, String?) _parseInput(
  BuildContext context,
  String text,
  _Selectable selectable, {
  DateTime? rangeStart,
}) {
  final strings = ExpressiveLocalizations.of(context);
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.length < DateLayout.digits) return (null, null);
  final (y, m, d) = DateLayout(RawWidgetsLocalizations.of(context))
      .read(digits);
  if (m < 1 || m > DateTime.monthsPerYear || d < 1 || d > _daysIn(y, m)) {
    return (null, strings.badDatePattern);
  }
  final date = DateTime(y, m, d);
  if (y < selectable.firstYear || y > selectable.lastYear) {
    return (
      null,
      strings.outOfYears(selectable.firstYear, selectable.lastYear),
    );
  }
  if (!selectable.day(date)) return (null, strings.dateNotAllowed);
  if (rangeStart != null && date.isBefore(rangeStart)) {
    return (null, strings.endBeforeStart);
  }
  return (date, null);
}

/// The field to type a date.
class _DateField extends StatefulWidget {
  const _DateField({
    required this.label,
    required this.initial,
    required this.onChanged,
    required this.validate,
  });

  final String label;
  final DateTime? initial;
  final ValueChanged<DateTime>? onChanged;
  final (DateTime?, String?) Function(String text) validate;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial == null
        ? ''
        : DateLayout(RawWidgetsLocalizations.of(context)).text(widget.initial!),
  );
  late String? _error = widget.validate(_text.text).$2;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed(String text) {
    final (date, error) = widget.validate(text);
    setState(() => _error = error);
    if (date != null) widget.onChanged?.call(date);
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Compose always passes `supportingText`, so its space keeps
    // `MinSupportingTextLineHeight` under the field even when blank; a shown
    // error's line brings its own top padding, which comes off the bottom
    // padding so the content keeps its height (`DateInputTextField`).
    padding: EdgeInsets.only(
      bottom: _error == null
          ? ExpressiveDateInputBehavior.fieldPaddingBottom +
                ExpressiveTextFieldBehavior.minSupportingTextLineHeight
          : ExpressiveDateInputBehavior.fieldPaddingBottom -
                ExpressiveTextFieldBehavior.supportingTopPadding,
    ),
    child: ExpressiveTextField(
      style: _pickerControlStyle(context.expressiveTheme.datePickerTheme),
      controller: _text,
      kind: ExpressiveTextFieldKind.outlined,
      labelText: widget.label,
      hintText: ExpressiveLocalizations.of(context).datePattern,
      semanticLabel:
          '${widget.label}, ${ExpressiveLocalizations.of(context).datePattern}',
      errorText: _error,
      enabled: widget.onChanged != null,
      keyboardType: TextInputType.datetime,
      inputFormatters: <TextInputFormatter>[
        _DateFormatter(RawWidgetsLocalizations.of(context)),
      ],
      onChanged: _changed,
    ),
  );
}

/// The field with the space around it.
class _DateInputContent extends StatelessWidget {
  const _DateInputContent({
    required this.selected,
    required this.onChanged,
    required this.selectable,
  });

  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final _Selectable selectable;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: ExpressiveDateInputBehavior.fieldPaddingHorizontal,
      right: ExpressiveDateInputBehavior.fieldPaddingHorizontal,
      top: ExpressiveDateInputBehavior.fieldPaddingTop,
    ),
    child: _DateField(
      label: ExpressiveLocalizations.of(context).date,
      initial: selected,
      onChanged: onChanged,
      validate: (text) => _parseInput(context, text, selectable),
    ),
  );
}

// ---------------------------------------------------------------------------
// The date range picker.

/// A calendar to choose the first and the last day of a range.
///
/// It is for a place on a page and scrolls through the months.
/// [showExpressiveDateRangePicker] opens it in a dialog.
class ExpressiveDateRangePicker extends StatefulWidget {
  /// A calendar with the days from [start] to [end] chosen.
  const ExpressiveDateRangePicker({
    this.style,
    this.start,
    this.end,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.firstYear,
    this.lastYear,
    this.initialMonth,
    this.initialMode = ExpressiveDatePickerMode.picker,
    this.title,
    this.showModeToggle = true,
    this.currentDate,
    this.unit = RawCalendarUnit.day,
    this.firstDayOfWeek,
    this.errorText,
    super.key,
  });

  /// The first day of the range, or null.
  final DateTime? start;

  /// The last day of the range, or null.
  final DateTime? end;

  /// Called with the range while the user chooses; the end is null until it is
  /// chosen. Null disables it.
  final void Function(DateTime? start, DateTime? end)? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Whether a day can be chosen; when null, every day can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// calendar.
  final List<RawNamedDateRange> namedRanges;

  /// The first year; 1900 when null.
  final int? firstYear;

  /// The last year; 2100 when null.
  final int? lastYear;

  /// The month shown first; when null, the one of [start], or else of today.
  final DateTime? initialMonth;

  /// Whether it starts with the calendar or with the fields.
  final ExpressiveDatePickerMode initialMode;

  /// The title; "Select dates" when null.
  final Widget? title;

  /// Whether there is a button to type the dates.
  final bool showModeToggle;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// What people choose: days, or whole weeks, months, quarters or years.
  ///
  /// Those are chosen in the calendar and not typed, and [end] is the last day of
  /// the last one.
  final RawCalendarUnit unit;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// that of the app's language when null.
  final int? firstDayOfWeek;

  /// Its style, over [ExpressiveThemeData.datePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The error text under it.
  final String? errorText;
  @override
  State<ExpressiveDateRangePicker> createState() =>
      _ExpressiveDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<DateTime?>('start', start, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime?>('end', end, defaultValue: null))
      ..add(
        ObjectFlagProperty<void Function(DateTime? start, DateTime? end)?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'lastDate',
          lastDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(IntProperty('firstYear', firstYear, defaultValue: null))
      ..add(IntProperty('lastYear', lastYear, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime?>(
          'initialMonth',
          initialMonth,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveDatePickerMode>(
          'initialMode',
          initialMode,
          defaultValue: ExpressiveDatePickerMode.picker,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showModeToggle',
          showModeToggle,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveDateRangePickerState extends State<ExpressiveDateRangePicker> {
  late ExpressiveDatePickerMode _mode = widget.initialMode;

  // The list keeps its place, and the fields their text, as the dialog turns
  // sideways with the phone and back.
  final GlobalKey _content = GlobalKey();
  final GlobalKey<_RangeCalendarState> _months = GlobalKey();

  // The [ExpressiveDateRangePicker.namedRanges] choose in this one; the days
  // are the picker's own list.
  RawCalendarController? _named;

  _Selectable get _selectable => _selectableOf(
    firstYear: widget.firstYear,
    lastYear: widget.lastYear,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    predicate: widget.selectableDayPredicate,
  );

  RawCalendarController _makeNamed() {
    final offered = _selectable;
    final start = widget.start;
    return RawCalendarController(
      firstDate: offered.first,
      lastDate: offered.last,
      mode: RawCalendarMode.range,
      selectedRange: start == null ? null : RawDateRange(start, widget.end),
      currentDate: widget.currentDate,
      selectable: (day) => widget.onChanged != null && _selectable.day(day),
    );
  }

  @override
  void didUpdateWidget(ExpressiveDateRangePicker old) {
    super.didUpdateWidget(old);
    final chosen = _named?.selectedRange;
    if (chosen?.start != widget.start ||
        chosen?.end != widget.end ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.firstYear != widget.firstYear ||
        old.lastYear != widget.lastYear ||
        old.currentDate != widget.currentDate) {
      _named?.dispose();
      _named = null;
    }
  }

  @override
  void dispose() {
    _named?.dispose();
    super.dispose();
  }

  // [calendar] with the ranges beside it, or over it where it is too narrow.
  Widget _withNamedRanges(Widget calendar, {required bool sideways}) {
    if (widget.namedRanges.isEmpty) return calendar;
    const day = ExpressiveDatePickerBehavior.cellSize;
    return LayoutBuilder(
      builder: (context, box) {
        final beside =
            !sideways &&
            box.maxWidth >=
                ExpressiveDatePickerModalTokens.containerWidth +
                    _NamedRanges.width;
        final named = _named ??= _makeNamed();
        final list = _NamedRanges(
          controller: named,
          ranges: widget.namedRanges,
          firstDayOfWeek: widget.firstDayOfWeek,
          beside: beside,
          onChanged: (range) {
            _months.currentState?.show(named.month);
            widget.onChanged?.call(range.start, range.end);
          },
        );
        if (beside) {
          return SizedBox(
            // The weekdays and seven rows, as the calendar has alone.
            height: day * (ExpressiveDatePickerBehavior.maxCalendarRows + 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: _NamedRanges.width,
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveDatePickerBehavior.horizontalPadding,
                    ),
                    child: list,
                  ),
                ),
                Expanded(child: calendar),
              ],
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(
                left: ExpressiveDatePickerBehavior.horizontalPadding,
                right: ExpressiveDatePickerBehavior.horizontalPadding,
                top: ExpressiveSpacing.s4,
              ),
              child: list,
            ),
            // A row less than it has alone.
            if (box.hasBoundedHeight)
              Flexible(child: calendar)
            else
              SizedBox(
                height:
                    day * (ExpressiveDatePickerBehavior.maxCalendarRows + 1),
                child: calendar,
              ),
          ],
        );
      },
    );
  }

  DateTime get _today => _dayOf(widget.currentDate ?? DateTime.now());

  /// Starts a range with [day], or ends it.
  void _tap(DateTime day) {
    final start = widget.start;
    final end = widget.end;
    if ((start == null && end == null) || (start != null && end != null)) {
      widget.onChanged?.call(day, null);
    } else if (start != null && !day.isBefore(start)) {
      widget.onChanged?.call(start, day);
    } else {
      widget.onChanged?.call(day, null);
    }
  }

  @override
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: widget.errorText,
    errorBuilder: expressiveErrorLine,
    enabled: widget.onChanged != null,
    mergeSemantics: false,
    // The picker's group is heard as invalid.
    child: Semantics(
      validationResult: widget.errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: Builder(builder: _built),
    ),
  );

  Widget _built(BuildContext context) => ExpressiveTheme(
    data: context.expressiveTheme.copyWith(
      datePickerTheme: context.expressiveTheme.datePickerTheme.layeredUnder(
        widget.style,
      ),
    ),
    child: Builder(builder: _buildPicker),
  );

  Widget _buildPicker(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = _DateColors.of(
      t,
      error: RawInputDecorator.isErrorOf(context),
    );
    final selectable = _selectable;
    final start = widget.start;
    final end = widget.end;
    final showsDays = widget.unit == RawCalendarUnit.day;
    final mode = showsDays ? _mode : ExpressiveDatePickerMode.picker;
    final typing = mode == ExpressiveDatePickerMode.input;
    String period(DateTime day) =>
        _periodText(context, day, widget.unit, widget.firstDayOfWeek);
    String said(DateTime? day) => day == null
        ? '-'
        : showsDays
        ? _spokenDay(context, day)
        : period(day);
    final spoken =
        '${ExpressiveLocalizations.of(context).startDate}: ${said(start)}, '
        '${ExpressiveLocalizations.of(context).endDate}: ${said(end)}';
    final onChanged = widget.onChanged;
    final sides = _PickerSides.maybeOf(context);
    return _DateEntryContainer(
      sides: sides,
      typing: typing,
      colors: colors,
      title: _HeaderTitle(
        widget.title ??
            Text(
              typing
                  ? ExpressiveLocalizations.of(context).enterDates
                  : ExpressiveLocalizations.of(context).selectDates,
            ),
        colors: colors,
        range: true,
        sideways: sides != null,
      ),
      headline: _HeaderHeadline(
        spoken: spoken,
        colors: colors,
        style: t.type.of(
          ExpressiveDatePickerModalTokens.rangeSelectionHeaderHeadlineFont,
        ),
        range: true,
        sideways: sides != null,
        child: _RangeHeadlineRow(
          sideways: sides != null,
          start: start == null
              ? ExpressiveLocalizations.of(context).startDate
              : showsDays
              ? _headlineDay(context, start)
              : period(start),
          end: end == null
              ? ExpressiveLocalizations.of(context).endDate
              : showsDays
              ? _headlineDay(context, end)
              : period(end),
        ),
      ),
      modeToggle: widget.showModeToggle && showsDays
          ? _ModeToggle(
              mode: _mode,
              onChanged: (m) => setState(() => _mode = m),
              sideways: sides != null,
            )
          : null,
      headerMinHeight:
          ExpressiveDatePickerModalTokens.rangeSelectionHeaderContainerHeight -
          ExpressiveDateRangePickerBehavior.headerHeightOffset,
      child: _ModeSwitch(
        key: _content,
        mode: mode,
        child: switch (mode) {
          _ when !showsDays => _Periods(
            fill: sides != null,
            child: ExpressiveCalendar.range(
              style: widget.style,
              unit: widget.unit,
              start: start,
              end: end,
              firstDate: selectable.first,
              lastDate: selectable.last,
              selectableDayPredicate: widget.selectableDayPredicate,
              currentDate: widget.currentDate,
              initialMonth: widget.initialMonth,
              firstDayOfWeek: widget.firstDayOfWeek,
              namedRanges: widget.namedRanges,
              onChanged: onChanged,
            ),
          ),
          ExpressiveDatePickerMode.picker => _withNamedRanges(
            _RangeCalendar(
              key: _months,
              start: start,
              end: end,
              onTap: onChanged == null ? null : _tap,
              selectable: selectable,
              today: _today,
              initialMonth: widget.initialMonth ?? start ?? _today,
              firstDayOfWeek:
                  widget.firstDayOfWeek ??
                  ExpressiveLocalizations.of(context).firstDayOfWeek,
              colors: colors,
            ),
            sideways: sides != null,
          ),
          ExpressiveDatePickerMode.input => Padding(
            padding: const EdgeInsets.only(
              left: ExpressiveDateInputBehavior.fieldPaddingHorizontal,
              right: ExpressiveDateInputBehavior.fieldPaddingHorizontal,
              top: ExpressiveDateInputBehavior.fieldPaddingTop,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ExpressiveDateInputBehavior.rangeFieldSpacing,
              children: <Widget>[
                Expanded(
                  child: _DateField(
                    label: ExpressiveLocalizations.of(context).startDate,
                    initial: start,
                    onChanged: onChanged == null
                        ? null
                        : (d) => onChanged(
                            d,
                            end != null && end.isBefore(d) ? null : end,
                          ),
                    validate: (text) => _parseInput(context, text, selectable),
                  ),
                ),
                Expanded(
                  child: _DateField(
                    label: ExpressiveLocalizations.of(context).endDate,
                    initial: end,
                    onChanged: onChanged == null
                        ? null
                        : (d) => onChanged(start, d),
                    validate: (text) => _parseInput(
                      context,
                      text,
                      selectable,
                      rangeStart: start,
                    ),
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

/// The months below each other, for a range.
class _RangeCalendar extends StatefulWidget {
  const _RangeCalendar({
    super.key,
    required this.start,
    required this.end,
    required this.onTap,
    required this.selectable,
    required this.today,
    required this.initialMonth,
    required this.firstDayOfWeek,
    required this.colors,
  });

  final DateTime? start;
  final DateTime? end;
  final ValueChanged<DateTime>? onTap;
  final _Selectable selectable;
  final DateTime today;
  final DateTime initialMonth;
  final int firstDayOfWeek;
  final _DateColors colors;

  @override
  State<_RangeCalendar> createState() => _RangeCalendarState();
}

class _RangeCalendarState extends State<_RangeCalendar> {
  static const double _gridExtent =
      ExpressiveDatePickerBehavior.cellSize *
      ExpressiveDatePickerBehavior.maxCalendarRows;

  ScrollController? _scroll;
  double _extent = _gridExtent;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Scrolls to [month].
  void show(DateTime month) {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    scroll.jumpTo(
      math.min(
        widget.selectable.indexOf(month) * _extent,
        scroll.position.maxScrollExtent,
      ),
    );
  }

  // At most Material's range calendar scale (its weekday letters, month
  // subheads and days, `_kMaxRangeTextScaleFactor`): past it, at 300% text,
  // a month and its subhead outgrew the calendar's box and its first row
  // stood cut under the weekday letters.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _HeaderHeadline.maxRangeTextScale,
    child: Builder(builder: _calendar),
  );

  Widget _calendar(BuildContext context) {
    final t = context.expressiveTheme;
    final subhead = t.type
        .of(ExpressiveDatePickerModalTokens.rangeSelectionMonthSubheadFont)
        .copyWith(color: widget.colors.subhead);
    // A month's extent: its subhead (padding and one title-small line) and
    // its six rows.
    final line = MediaQuery.textScalerOf(context)
        .scale((subhead.fontSize ?? 0) * (subhead.height ?? 1));
    // Whole pixels: two thousand fractional extents add up past the
    // sliver's precision.
    final extent =
        (ExpressiveDateRangePickerBehavior.monthSubheadPaddingTop +
                ExpressiveDateRangePickerBehavior.monthSubheadPaddingBottom +
                line +
                _gridExtent)
            .ceilToDouble();
    final s = widget.selectable;
    if (_scroll == null || extent != _extent) {
      final offset = _scroll == null
          ? s.indexOf(widget.initialMonth) * extent
          : _scroll!.hasClients
          ? _scroll!.offset / _extent * extent
          : 0.0;
      _scroll?.dispose();
      _scroll = ScrollController(initialScrollOffset: offset);
      _extent = extent;
    }
    final list = ListView.builder(
      controller: _scroll,
      padding: EdgeInsets.zero,
      scrollCacheExtent: const ScrollCacheExtent.pixels(0),
      itemExtent: extent,
      itemCount: s.monthCount,
      itemBuilder: (context, index) {
        final month = s.monthAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start:
                    ExpressiveDateRangePickerBehavior.monthSubheadPaddingStart,
                top: ExpressiveDateRangePickerBehavior.monthSubheadPaddingTop,
                bottom:
                    ExpressiveDateRangePickerBehavior.monthSubheadPaddingBottom,
              ),
              child: Text(
                _monthYear(context, month),
                style: subhead,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _Month(
              month: month,
              selected: widget.start,
              rangeEnd: widget.end,
              range: true,
              onChanged: widget.onTap,
              selectable: s,
              today: widget.today,
              firstDayOfWeek: widget.firstDayOfWeek,
              colors: widget.colors,
            ),
          ],
        );
      },
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ExpressiveDatePickerBehavior.horizontalPadding,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _WeekDays(
              firstDayOfWeek: widget.firstDayOfWeek,
              colors: widget.colors,
            ),
            if (constraints.hasBoundedHeight)
              Flexible(child: list)
            else
              SizedBox(
                height:
                    ExpressiveDatePickerBehavior.cellSize *
                    (ExpressiveDatePickerBehavior.maxCalendarRows + 1),
                child: list,
              ),
          ],
        ),
      ),
    );
  }
}

/// The ranges with a name, as a list beside the calendar or as chips above it.
class _NamedRanges extends StatelessWidget {
  const _NamedRanges({
    required this.controller,
    required this.ranges,
    this.months = 1,
    required this.firstDayOfWeek,
    required this.beside,
    required this.onChanged,
  });

  final RawCalendarController controller;
  final List<RawNamedDateRange> ranges;
  final int months;
  final int? firstDayOfWeek;
  final bool beside;
  final ValueChanged<RawDateRange> onChanged;

  /// The width of the list.
  static const double width = 184;

  // As high as a week, and on the calendar's own surface unless it is chosen.
  static final _row = ExpressiveComponentThemeData(
    minimumSize: const WidgetStatePropertyAll<Size>(
      Size(0, ExpressiveDatePickerBehavior.cellSize),
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? null
          : const Color(0x00000000),
    ),
  );

  @override
  Widget build(BuildContext context) => RawNamedDateRanges(
    controller: controller,
    ranges: ranges,
    months: months,
    firstWeekday:
        firstDayOfWeek ?? ExpressiveLocalizations.of(context).firstDayOfWeek,
    onChanged: onChanged,
    direction: beside ? Axis.vertical : Axis.horizontal,
    spacing: beside ? 0 : ExpressiveSpacing.s8,
    rangeBuilder: (context, range) => beside
        ? ExpressiveListTile.selectable(
            title: Text(range.label),
            selected: range.selected,
            enabled: range.onPressed != null,
            onTap: range.onPressed,
            focusNode: range.focusNode,
            style: _row,
          )
        : ExpressiveChip.filter(
            Text(range.label),
            selected: range.selected,
            onPressed: range.onPressed,
            focusNode: range.focusNode,
          ),
  );
}

// ---------------------------------------------------------------------------
// The docked date picker.

/// A field that opens a calendar beside it, to choose a day, or with another
/// [unit] a whole week, month, quarter or year. A choice closes the calendar.
///
/// The date can't be typed in it.
class ExpressiveDockedDatePicker extends StatefulWidget {
  /// A field with [value].
  const ExpressiveDockedDatePicker({
    this.style,
    this.value,
    this.onChanged,
    this.label,
    this.firstDate,
    this.lastDate,
    this.selectableDayPredicate,
    this.currentDate,
    this.unit = RawCalendarUnit.day,
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.supportingText,
    this.format,
    this.kind = ExpressiveTextFieldKind.filled,
    this.errorText,
    super.key,
  });

  /// The chosen day, or null.
  final DateTime? value;

  /// How the field writes [value]; when null, as is usual in the app's
  /// language, such as "3 Oct 2026".
  final String Function(DateTime day)? format;

  /// Called with the day the user chose; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The label; "Date" when null.
  final String? label;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Whether a day can be chosen; when null, every day can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// that of the app's language when null.
  final int? firstDayOfWeek;

  /// What people choose: a day, or a whole week, month, quarter or year, which
  /// [value] has as its first day.
  final RawCalendarUnit unit;

  /// Whether the number of each week is beside it, and that of a chosen week in
  /// the field; when null, only where people choose weeks.
  final bool? showWeekNumbers;

  /// The help text under it.
  final String? supportingText;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// The style of the field, over [ExpressiveThemeData.datePickerTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The error text under it.
  final String? errorText;
  @override
  State<ExpressiveDockedDatePicker> createState() =>
      _ExpressiveDockedDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(DiagnosticsProperty<DateTime?>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(DateTime day)?>.has(
          'format',
          format,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime?>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'lastDate',
          lastDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        FlagProperty(
          'showWeekNumbers',
          value: showWeekNumbers,
          ifTrue: 'week numbers',
          ifFalse: 'no week numbers',
        ),
      )
      ..add(
        StringProperty('supportingText', supportingText, defaultValue: null),
      )
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveDockedDatePickerState
    extends State<ExpressiveDockedDatePicker> {
  final TextEditingController _text = TextEditingController();
  bool _open = false;

  String _shown(DateTime? day) => day == null
      ? ''
      : widget.format?.call(day) ??
            (widget.unit == RawCalendarUnit.day
                ? _fieldDate(context, day)
                : _periodText(
                    context,
                    day,
                    widget.unit,
                    widget.firstDayOfWeek,
                    numbersWeeks: widget.showWeekNumbers ?? true,
                  ));

  // The calendar of whole weeks, months, quarters or years, and that with the
  // numbers of the weeks, in the container of the date picker.
  Widget _periods(DateTime? chosen, ValueChanged<DateTime> onChanged) {
    final offered = _selectableOf(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    return ColoredBox(
      color: context.expressiveTheme.colors.role(
        ExpressiveDatePickerModalTokens.containerColor,
      ),
      child: _Periods(
        child: ExpressiveCalendar(
          style: widget.style,
          unit: widget.unit,
          value: chosen,
          firstDate: offered.first,
          lastDate: offered.last,
          selectableDayPredicate: widget.selectableDayPredicate,
          currentDate: widget.currentDate,
          firstDayOfWeek: widget.firstDayOfWeek,
          showWeekNumbers: widget.showWeekNumbers,
          autofocus: true,
          onChanged: onChanged,
        ),
      ),
    );
  }

  // The app's language decides how the date is printed.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = _shown(widget.value);
    if (_text.text != shown) _text.text = shown;
  }

  @override
  void didUpdateWidget(ExpressiveDockedDatePicker old) {
    super.didUpdateWidget(old);
    if (!_sameDay(old.value, widget.value) &&
        !(old.value == null && widget.value == null)) {
      _text.text = _shown(widget.value);
    } else if (old.format != widget.format ||
        old.unit != widget.unit ||
        old.firstDayOfWeek != widget.firstDayOfWeek ||
        old.showWeekNumbers != widget.showWeekNumbers) {
      _text.text = _shown(widget.value);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _show() async {
    if (_open || widget.onChanged == null) return;
    setState(() => _open = true);
    var chosen = widget.value;
    await showExpressivePopover(
      context,
      padding: EdgeInsets.zero,
      label: widget.label ?? ExpressiveLocalizations.of(context).date,
      // The docked calendar keeps its container's width under its field,
      // however wide the window (a desk's list beside its detail).
      // Where the window has less room than the calendar beside its field
      // (a field mid-way down a phone), the calendar scrolls in the room
      // it has rather than covering the field.
      builder: (context) => SingleChildScrollView(
        child: SizedBox(
          width: ExpressiveDatePickerModalTokens.containerWidth,
          child: StatefulBuilder(
            builder: (context, update) {
              void choose(DateTime day) {
                update(() => chosen = day);
                widget.onChanged?.call(day);
                ExpressivePopover.close(context);
              }

              return widget.unit != RawCalendarUnit.day ||
                      (widget.showWeekNumbers ?? false)
                  ? _periods(chosen, choose)
                  : ExpressiveDatePicker(
                      style: widget.style,
                      selected: chosen,
                      showHeader: false,
                      showModeToggle: false,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      selectableDayPredicate: widget.selectableDayPredicate,
                      currentDate: widget.currentDate,
                      firstDayOfWeek: widget.firstDayOfWeek,
                      onChanged: choose,
                    );
            },
          ),
        ),
      ),
    );
    if (mounted) setState(() => _open = false);
  }

  // The field shows its focus while its calendar is open, as a select's
  // while its list is, whichever opened it: a tap on its words or its icon.
  @override
  Widget build(BuildContext context) => ExpressiveFieldNodeHost(
    expanded: _open,
    child: ExpressiveTextField(
      style: context.expressiveTheme.datePickerTheme.layeredUnder(widget.style),
      controller: _text,
      kind: widget.kind,
      labelText: widget.label ?? ExpressiveLocalizations.of(context).date,
      hintText: widget.unit == RawCalendarUnit.day
          ? ExpressiveLocalizations.of(context).datePattern
          : null,
      helperText: widget.supportingText,
      errorText: widget.errorText,
      readOnly: true,
      enabled: widget.onChanged != null,
      onTap: _show,
      trailing: ExpressiveIconButton(
        const ExpressiveGlyph(RawGlyph.calendar),
        onPressed: widget.onChanged == null ? null : _show,
        semanticLabel: ExpressiveLocalizations.of(context).selectDate,
      ),
    ),
  );
}

/// A field for a day and a time, which can be typed or chosen with its calendar
/// button.
///
/// ```dart
/// ExpressiveDateTimePicker(label: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (next) => setState(() => callAt = next))
/// ```
class ExpressiveDateTimePicker extends StatelessWidget {
  /// A field with [value].
  const ExpressiveDateTimePicker({
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.supportingText,
    this.errorText,
    this.initialTime = const RawTimeOfDay(hour: 9, minute: 0),
    this.currentDate,
    this.selectableDayPredicate,
    this.firstDayOfWeek,
    this.alwaysUse24HourFormat,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The date and time; null while a part of it is empty.
  final DateTime? value;

  /// Called with the new date and time, or with null while a part of it is
  /// empty; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The label; "Date" when null.
  final String? label;

  /// The help text under it.
  final String? supportingText;

  /// The error text under it.
  final String? errorText;

  /// The time that the calendar offers while [value] is null; null leaves it
  /// empty.
  final RawTimeOfDay? initialTime;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; when null, every day can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// that of the app's language when null.
  final int? firstDayOfWeek;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of the field.
  final ExpressiveComponentThemeData? style;

  Future<void> _show(BuildContext context) async {
    final strings = ExpressiveLocalizations.of(context);
    final raw = RawWidgetsLocalizations.of(context);
    DateTime? when;
    await showExpressivePickerPopover(
      context,
      label: label ?? strings.date,
      builder: (popover) => SingleChildScrollView(
        child: SizedBox(
          width: ExpressiveDatePickerModalTokens.containerWidth,
          child: RawDateTimePicker(
            initialValue: value,
            initialTime: initialTime,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            selectable: selectableDayPredicate,
            onCancel: () => ExpressivePopover.close(popover),
            onCommit: (next) {
              when = next;
              ExpressivePopover.close(popover);
            },
            builder: (context, picker) {
              final time = _typedField(
                context,
                enabled: true,
                isError: errorText != null,
                style: style,
                trailing: const Padding(
                  padding: EdgeInsets.all(ExpressiveSpacing.s8),
                  child: ExpressiveGlyph(RawGlyph.clock),
                ),
              );
              // One container under the month, the time and the actions:
              // the calendar's own colour, so the panel reads as one.
              return ColoredBox(
                color: context.expressiveTheme.colors.role(
                  ExpressiveDatePickerModalTokens.containerColor,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExpressiveDatePicker(
                      style: style,
                      selected: picker.calendar.selectedDate,
                      showHeader: false,
                      showModeToggle: false,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      selectableDayPredicate: selectableDayPredicate,
                      currentDate: currentDate,
                      firstDayOfWeek: firstDayOfWeek,
                      onChanged: picker.calendar.select,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ExpressiveSpacing.s16,
                      ),
                      child: RawTimeField(
                        value: picker.time,
                        onChanged: picker.onTimeChanged,
                        onEditingComplete: picker.commit,
                        alwaysUse24HourFormat: alwaysUse24HourFormat,
                        semanticLabel: raw.timePickerInputHelpText,
                        frameBuilder: time.frame,
                        literalBuilder: time.literal,
                        segmentBuilder: time.segment,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ExpressiveSpacing.s12,
                        ExpressiveSpacing.s8,
                        ExpressiveSpacing.s12,
                        ExpressiveSpacing.s8,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: ExpressiveSpacing.s8,
                        children: [
                          ExpressiveTextButton(
                            onPressed: picker.cancel,
                            child: Text(strings.cancel),
                          ),
                          ExpressiveTextButton(
                            onPressed: picker.commit,
                            child: Text(strings.ok),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    final picked = when;
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final strings = ExpressiveLocalizations.of(context);
    final field = _typedField(
      context,
      enabled: enabled,
      isError: errorText != null,
      style: style,
      trailing: ExpressiveIconButton(
        const ExpressiveGlyph(RawGlyph.calendar),
        onPressed: enabled ? () => _show(context) : null,
        semanticLabel: strings.selectDate,
      ),
    );
    return ExpressiveFormField(
      labelText: label ?? strings.date,
      helperText: supportingText,
      errorText: errorText,
      enabled: enabled,
      child: RawDateTimeField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        autofocus: autofocus,
        frameBuilder: field.frame,
        literalBuilder: field.literal,
        segmentBuilder: field.segment,
        // The time's line under the day's, where both do not fit.
        runSpacing: ExpressiveSpacing.s4,
        separatorBuilder: (context) =>
            const SizedBox(width: ExpressiveSpacing.s12),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime?>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        StringProperty('supportingText', supportingText, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawTimeOfDay?>(
          'initialTime',
          initialTime,
          defaultValue: const RawTimeOfDay(hour: 9, minute: 0),
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A field for a range of times in a day, such as opening hours, which people
/// type. It shows the length beside them.
///
/// An end before the start is on the next day, as of a night shift, and the field
/// says so.
///
/// ```dart
/// ExpressiveTimeRangePicker(label: 'Opening hours', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class ExpressiveTimeRangePicker extends StatelessWidget {
  /// A field with [value].
  const ExpressiveTimeRangePicker({
    required this.value,
    required this.onChanged,
    this.label,
    this.supportingText,
    this.errorText,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The range; null while a part of it is empty.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label.
  final String? label;

  /// The help text under it.
  final String? supportingText;

  /// The error text under it.
  final String? errorText;

  /// Whether it uses a 24-hour clock; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls it, where it has no [label].
  final String? semanticLabel;

  /// The style of the field.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = context.expressiveTheme;
    final words = RawPeriodWords.of(context);
    final enabled = change != null;
    final isWrong = range != null && range.isEmpty;
    final error = errorText ?? (isWrong ? words.sameTimesLabel : null);
    final quiet = enabled
        ? t.colors.onSurfaceVariant
        : t.colors.onSurface.withValues(alpha: 0.38);
    final field = _typedField(
      context,
      enabled: enabled,
      isError: error != null,
      style: style,
      trailing: Padding(
        padding: const EdgeInsets.all(ExpressiveSpacing.s8),
        child: IconTheme.merge(
          data: IconThemeData(color: quiet),
          child: const ExpressiveGlyph(RawGlyph.clock),
        ),
      ),
    );
    return ExpressiveFormField(
      labelText: label,
      helperText: supportingText,
      errorText: error,
      enabled: enabled,
      child: RawTimeRangeField(
        value: range,
        onChanged: change,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: label ?? semanticLabel,
        frameBuilder: (context, states, times) => field.frame(
          context,
          states,
          // On one line, or under one another where that is too long.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ExpressiveSpacing.s12,
            children: [
              times,
              if (range != null && !isWrong)
                // A screen reader hears it with the range.
                ExcludeSemantics(
                  child: Padding(
                    // On the line of the figures, which have room round them.
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      [
                        words.durationLabel(range.duration),
                        if (range.endsNextDay) words.nextDayLabel,
                      ].join(' · '),
                      style: t.type.bodyMedium.copyWith(color: quiet),
                    ),
                  ),
                ),
            ],
          ),
        ),
        literalBuilder: field.literal,
        separatorBuilder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s4),
          child: field.literal(context, '–'),
        ),
        segmentBuilder: field.segment,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange?>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        StringProperty('supportingText', supportingText, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'alwaysUse24HourFormat',
          value: alwaysUse24HourFormat,
          ifTrue: '24-hour',
          ifFalse: '12-hour',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The outlined frame round the figures; [trailing] at its end.
({
  RawDateFieldFrameBuilder frame,
  RawDateLiteralBuilder literal,
  RawDateSegmentBuilder segment,
})
_typedField(
  BuildContext context, {
  required bool enabled,
  required Widget trailing,
  bool isError = false,
  ExpressiveComponentThemeData? style,
}) {
  final t = context.expressiveTheme;
  final c = t.colors;
  final figures = t.type.bodyLarge.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  return (
    frame: (context, states, segments) => ExpressiveFieldFrame(
      states: {...states, if (isError) WidgetState.error},
      style: style,
      padding: const EdgeInsetsDirectional.only(
        start: ExpressiveSpacing.s16,
        end: ExpressiveSpacing.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: segments,
            ),
          ),
          trailing,
        ],
      ),
    ),
    literal: (context, literal) => Text(
      literal,
      style: figures.copyWith(
        color: enabled
            ? c.onSurfaceVariant
            : c.onSurface.withValues(alpha: 0.38),
      ),
    ),
    segment: (context, segment) {
      final on = enabled && segment.states.contains(WidgetState.focused);
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: on ? c.primaryContainer : null,
          shape: t.shapes.extraSmall,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            segment.text,
            style: figures.copyWith(
              color: !enabled
                  ? c.onSurface.withValues(alpha: 0.38)
                  : on
                  ? c.onPrimaryContainer
                  : segment.isPlaceholder
                  ? c.onSurfaceVariant
                  : c.onSurface,
            ),
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// The date picker dialog.

/// A dialog around a date picker, with buttons below it.
///
/// [showExpressiveDatePicker] and [showExpressiveDateRangePicker] make one for
/// you.
class ExpressiveDatePickerDialog extends StatefulWidget {
  /// A dialog around [child].
  const ExpressiveDatePickerDialog({
    this.style,
    required this.child,
    required this.confirm,
    this.dismiss,
    super.key,
  });

  /// The picker.
  final Widget child;

  /// The button to accept the date.
  final Widget confirm;

  /// The button to cancel.
  final Widget? dismiss;

  /// Its style, over [ExpressiveThemeData.datePickerTheme].
  final ExpressiveComponentThemeData? style;

  @override
  State<ExpressiveDatePickerDialog> createState() =>
      _ExpressiveDatePickerDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ExpressiveComponentThemeData?>(
        'style',
        style,
        defaultValue: null,
      ),
    );
  }
}

class _ExpressiveDatePickerDialogState
    extends State<ExpressiveDatePickerDialog> {
  // The picker keeps its month and its mode as the phone is turned.
  final GlobalKey _picker = GlobalKey();

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildDialog);

  // Too short for the picker upright, and wide enough for its header beside
  // the week. A message under the picker, or a picker without its header,
  // stays upright and scrolls.
  bool _sideways(BoxConstraints room) =>
      room.maxHeight < ExpressiveDatePickerModalTokens.containerHeight &&
      room.maxWidth >= _sidesHeaderWidth + _sidesLeastCalendar &&
      switch (widget.child) {
        ExpressiveDatePicker(showHeader: true, errorText: null) ||
        ExpressiveDateRangePicker(errorText: null) => true,
        _ => false,
      };

  // A range picker's list of ranges with a name, where the window has room.
  double _namedRoom(BoxConstraints room) {
    final list = switch (widget.child) {
      ExpressiveDateRangePicker(
        namedRanges: [_, ...],
        unit: RawCalendarUnit.day,
      ) =>
        _NamedRanges.width,
      ExpressiveDateRangePicker(namedRanges: [_, ...]) =>
        _NamedRanges.width + ExpressiveSpacing.s24,
      _ => 0.0,
    };
    return room.maxWidth >=
            ExpressiveDatePickerModalTokens.containerWidth + list
        ? list
        : 0;
  }

  Widget _buildDialog(BuildContext context, BoxConstraints constraints) {
    final t = context.expressiveTheme;
    final sideways = _sideways(constraints);
    final picker = KeyedSubtree(key: _picker, child: widget.child);
    final actions = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Padding(
        // DatePickerDialog.android.kt's DialogButtonsPadding (bottom 8, end
        // 6) and DialogButtonsMainAxisSpacing (8): spacing steps, as the
        // behaviour generator reads common sources only.
        padding: EdgeInsetsDirectional.only(
          bottom: sideways ? ExpressiveSpacing.s4 : ExpressiveSpacing.s8,
          end: ExpressiveSpacing.s6,
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: ExpressiveSpacing.s8,
          children: <Widget>[?widget.dismiss, widget.confirm],
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: sideways
            ? _sidesWidth
            : ExpressiveDatePickerModalTokens.containerWidth +
                  _namedRoom(constraints),
        maxHeight: ExpressiveDatePickerModalTokens.containerHeight,
      ),
      child: ExpressiveSurface(
        style: widget.style,
        componentStyle: t.datePickerTheme,
        padding: EdgeInsets.symmetric(
          horizontal: _dateDialogMargin(constraints.maxWidth),
        ),
        shape: t.shapes.of(ExpressiveDatePickerModalTokens.containerShape),
        color: t.colors.role(ExpressiveDatePickerModalTokens.containerColor),
        contentColor: t.colors.onSurface,
        tonalElevation: ExpressiveDatePickerModalTokens.containerElevation,
        child: sideways
            ? _PickerSides(actions: actions, child: picker)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // A window shorter than the dialog scrolls the picker
                  // (Compose clips it); the range picker's own list scrolls
                  // already.
                  Flexible(
                    child: widget.child is ExpressiveDateRangePicker
                        // The range picker's title has no room over it:
                        // Compose stands the row with Save and close there. In
                        // a dialog it takes the date picker's, clear of the
                        // rounded corner.
                        ? Padding(
                            padding: const EdgeInsets.only(
                              top: ExpressiveDatePickerBehavior.titlePaddingTop,
                            ),
                            child: picker,
                          )
                        : SingleChildScrollView(child: picker),
                  ),
                  actions,
                ],
              ),
      ),
    );
  }
}

// Where the dialog holds the week, the picker fills it, as Compose's does: its
// header's divider runs from edge to edge. Narrower than that the calendar
// pans, and a 16 margin round the picker keeps the header inside the corners.
double _dateDialogMargin(double width) =>
    width < _calendarMinimumWidth ? ExpressiveSpacing.s16 : 0;

/// Asks for a day in a dialog, or with another [unit] for a whole week, month,
/// quarter or year. Returns null when the user cancels.
Future<DateTime?> showExpressiveDatePicker({
  required BuildContext context,
  ExpressiveComponentThemeData? style,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  bool Function(DateTime day)? selectableDay,
  ExpressiveDatePickerMode initialMode = ExpressiveDatePickerMode.picker,
  String? title,
  DateTime? currentDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstDayOfWeek,
  String? confirmLabel,
  String? dismissLabel,
}) {
  final strings = ExpressiveLocalizations.of(context);
  var draft = initialDate;
  return showExpressiveDialog<DateTime>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => ExpressiveDatePickerDialog(
        style: style,
        dismiss: ExpressiveTextButton(
          child: Text(dismissLabel ?? strings.cancel),
          onPressed: () => Navigator.of(context).pop(),
        ),
        confirm: ExpressiveTextButton(
          onPressed: draft == null
              ? null
              : () => Navigator.of(context).pop(draft),
          child: Text(confirmLabel ?? strings.ok),
        ),
        child: ExpressiveDatePicker(
          style: style,
          selected: draft,
          onChanged: (d) => update(() => draft = d),
          firstDate: firstDate,
          lastDate: lastDate,
          selectableDayPredicate: selectableDay,
          initialMode: initialMode,
          title: title == null ? null : Text(title),
          currentDate: currentDate,
          unit: unit,
          firstDayOfWeek: firstDayOfWeek,
        ),
      ),
    ),
  );
}

/// Asks for a range of days in a dialog, or with another [unit] for one of whole
/// weeks, months, quarters or years. Returns null when the user cancels.
///
/// [namedRanges] are ranges to choose by name, such as "Last 7 days".
Future<({DateTime start, DateTime end})?> showExpressiveDateRangePicker({
  required BuildContext context,
  ExpressiveComponentThemeData? style,
  DateTime? initialStart,
  DateTime? initialEnd,
  DateTime? firstDate,
  DateTime? lastDate,
  bool Function(DateTime day)? selectableDay,
  List<RawNamedDateRange> namedRanges = const [],
  String? title,
  DateTime? currentDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  int? firstDayOfWeek,
  String? confirmLabel,
  String? dismissLabel,
}) {
  final strings = ExpressiveLocalizations.of(context);
  var start = initialStart;
  var end = initialEnd;
  return showExpressiveDialog<({DateTime start, DateTime end})>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final s = start;
        final e = end;
        return ExpressiveDatePickerDialog(
          style: style,
          dismiss: ExpressiveTextButton(
            child: Text(dismissLabel ?? strings.cancel),
            onPressed: () => Navigator.of(context).pop(),
          ),
          confirm: ExpressiveTextButton(
            onPressed: s == null || e == null
                ? null
                : () => Navigator.of(context).pop((start: s, end: e)),
            child: Text(confirmLabel ?? strings.ok),
          ),
          child: ExpressiveDateRangePicker(
            style: style,
            start: s,
            end: e,
            onChanged: (ns, ne) => update(() {
              start = ns;
              end = ne;
            }),
            firstDate: firstDate,
            lastDate: lastDate,
            selectableDayPredicate: selectableDay,
            namedRanges: namedRanges,
            title: title == null ? null : Text(title),
            currentDate: currentDate,
            unit: unit,
            firstDayOfWeek: firstDayOfWeek,
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Time: the state.

/// The part of a time that is being changed.
enum ExpressiveTimeSelection {
  /// The hour.
  hour,

  /// The minutes.
  minute,
}

const int _half = Duration.hoursPerDay ~/ 2;

/// The time in a time picker, and which of its values is being changed.
///
/// An [ExpressiveTimePicker], an [ExpressiveTimeInput] and an
/// [ExpressiveTimeScroll] can share one. Dispose it yourself.
class ExpressiveTimePickerController extends ChangeNotifier {
  /// A controller at [hour] and [minute].
  ExpressiveTimePickerController({
    int hour = 0,
    int minute = 0,
    this._is24Hour = false,
  }) : assert(hour >= 0 && hour < Duration.hoursPerDay),
       assert(minute >= 0 && minute < Duration.minutesPerHour),
       _hour = hour,
       _minute = minute;

  int _hour;
  int _minute;
  bool _is24Hour;
  ExpressiveTimeSelection _selection = ExpressiveTimeSelection.hour;

  /// The hour, from 0 to 23.
  int get hour => _hour;
  set hour(int value) {
    final v = value % Duration.hoursPerDay;
    if (v == _hour) return;
    _hour = v;
    notifyListeners();
  }

  /// The minute, from 0 to 59.
  int get minute => _minute;
  set minute(int value) {
    final v = value % Duration.minutesPerHour;
    if (v == _minute) return;
    _minute = v;
    notifyListeners();
  }

  /// Whether it uses a 24-hour clock.
  bool get is24Hour => _is24Hour;
  set is24Hour(bool value) {
    if (value == _is24Hour) return;
    _is24Hour = value;
    notifyListeners();
  }

  /// What is being changed: the hour or the minute.
  ExpressiveTimeSelection get selection => _selection;
  set selection(ExpressiveTimeSelection value) {
    if (value == _selection) return;
    _selection = value;
    notifyListeners();
  }

  /// Whether the time is after noon.
  bool get isPm => _hour >= _half;

  /// The hour as it is shown: from 1 to 12, or from 0 to 23 on a 24-hour clock.
  int get hourForDisplay {
    if (_is24Hour) return _hour;
    if (_hour % _half == 0) return _half;
    return isPm ? _hour - _half : _hour;
  }

  /// Sets the hour and the minute.
  void setTime(int hour, int minute) {
    final h = hour % Duration.hoursPerDay;
    final m = minute % Duration.minutesPerHour;
    if (h == _hour && m == _minute) return;
    _hour = h;
    _minute = m;
    notifyListeners();
  }

  /// Changes to AM or PM.
  void setPeriod({required bool pm}) {
    if (pm == isPm) return;
    hour = pm ? _hour + _half : _hour - _half;
  }

  /// Sets the hour as it is shown. AM or PM stays.
  void setDisplayHour(int value) {
    hour = _is24Hour ? value : value % _half + (isPm ? _half : 0);
  }
}

/// How a time picker is laid out.
enum ExpressiveTimePickerLayout {
  /// The time above the clock.
  vertical,

  /// The time beside the clock.
  horizontal,
}

/// The colours of a time picker.
@immutable
class _TimeColors {
  // [error]: in a field in error, the hour and the minute take the error
  // colour and the time fields' outline too, as a text field's.
  _TimeColors.of(
    ExpressiveThemeData t, {
    required this.vibrant,
    bool error = false,
  }) : dial = vibrant
           ? t.colors.surfaceContainerLowest
           : t.colors.role(ExpressiveTimePickerTokens.clockDialColor),
       dialSelectedContent = t.colors.role(
         ExpressiveTimePickerTokens.clockDialSelectedLabelTextColor,
       ),
       dialContent = t.colors.role(
         ExpressiveTimePickerTokens.clockDialUnselectedLabelTextColor,
       ),
       selector = t.colors.role(
         ExpressiveTimePickerTokens.clockDialSelectorHandleContainerColor,
       ),
       periodSelectedContainer = t.colors.primaryContainer,
       // Compose's colors(): the unselected period is transparent inside
       // the 1dp outline; vibrantColors() fills it instead.
       periodContainer = vibrant
           ? t.colors.surfaceContainerLowest
           : expressiveTransparent,
       periodOutline = vibrant
           ? null
           : t.colors.role(
               ExpressiveTimePickerTokens.periodSelectorOutlineColor,
             ),
       periodSelectedContent = t.colors.onPrimaryContainer,
       periodContent = t.colors.role(
         ExpressiveTimePickerTokens.periodSelectorUnselectedLabelTextColor,
       ),
       fieldSelectedContainer = vibrant
           ? t.colors.surfaceContainerLowest
           : t.colors.role(
               ExpressiveTimePickerTokens.timeSelectorSelectedContainerColor,
             ),
       fieldContainer = vibrant
           ? t.colors.surfaceContainerLowest
           : t.colors.role(
               ExpressiveTimePickerTokens.timeSelectorUnselectedContainerColor,
             ),
       fieldSelectedContent = error
           ? t.colors.error
           : vibrant
           ? t.colors.primary
           : t.colors.role(
               ExpressiveTimePickerTokens.timeSelectorSelectedLabelTextColor,
             ),
       fieldContent = error
           ? t.colors.error
           : vibrant
           ? t.colors.onSurface
           : t.colors.role(
               ExpressiveTimePickerTokens.timeSelectorUnselectedLabelTextColor,
             ),
       // `timeTextFieldColors`: `focusedBorderColor` and
       // `unfocusedBorderColor` are both `Outline` (not the spec's
       // `TimeFieldFocusOutlineColor`).
       fieldBorder = error ? t.colors.error : t.colors.outline,
       separator =
           t.timePickerTheme.foregroundColor?.resolve({}) ??
           t.colors.role(ExpressiveTimeInputTokens.timeFieldSeparatorColor),
       error = t.colors.error,
       errorContainer = t.colors.errorContainer,
       onErrorContainer = t.colors.onErrorContainer,
       supporting = t.colors.role(
         ExpressiveTimeInputTokens.timeFieldSupportingTextColor,
       ),
       primary = t.colors.primary;

  final bool vibrant;
  final Color dial;
  final Color dialSelectedContent;
  final Color dialContent;
  final Color selector;
  final Color periodSelectedContainer;
  final Color periodContainer;

  /// The border of AM or PM while not chosen.
  final Color? periodOutline;
  final Color periodSelectedContent;
  final Color periodContent;
  final Color fieldSelectedContainer;
  final Color fieldContainer;
  final Color fieldSelectedContent;
  final Color fieldContent;
  final Color fieldBorder;
  final Color separator;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color supporting;
  final Color primary;
}

// ---------------------------------------------------------------------------
// The time picker (dial).

/// A clock to choose a time.
///
/// To type the time use an [ExpressiveTimeInput]. [showExpressiveTimePicker]
/// opens it in a dialog.
class ExpressiveTimePicker extends StatelessWidget {
  /// A clock for the time in [controller].
  const ExpressiveTimePicker({
    required this.controller,
    this.vibrant = false,
    this.layout,
    this.autoSwitchToMinute = true,
    this.style,
    this.errorText,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.timePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The time.
  final ExpressiveTimePickerController controller;

  /// Whether it has stronger colours and larger fields.
  final bool vibrant;

  /// How it is laid out; when null, by the shape of the window.
  final ExpressiveTimePickerLayout? layout;

  /// Whether it goes on to the minutes when the hour is chosen. With a screen
  /// reader it doesn't.
  final bool autoSwitchToMinute;

  /// The error text under it.
  final String? errorText;
  @override
  Widget build(BuildContext context) => RawErrorBelow(
    errorText: errorText,
    errorBuilder: expressiveErrorLine,
    mergeSemantics: false,
    // The picker's group is heard as invalid.
    child: Semantics(
      validationResult: errorText == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      child: _TimePlate(
        style: style,
        child: Builder(builder: _buildPicker),
      ),
    ),
  );

  Widget _buildPicker(BuildContext context) {
    final colors = _TimeColors.of(
      context.expressiveTheme,
      vibrant: vibrant,
      error: RawInputDecorator.isErrorOf(context),
    );
    final sides = _TimeSides.maybeOf(context);
    final type =
        layout ??
        (MediaQuery.orientationOf(context) == Orientation.landscape
            ? ExpressiveTimePickerLayout.horizontal
            : ExpressiveTimePickerLayout.vertical);
    final auto =
        autoSwitchToMinute && !MediaQuery.accessibleNavigationOf(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final dial = _ClockFace(
          controller: controller,
          colors: colors,
          autoSwitchToMinute: auto,
        );
        if (sides != null) {
          return sides.lay(
            context,
            fields: _ClockDisplay(
              controller: controller,
              colors: colors,
              horizontal: true,
            ),
            dial: dial,
          );
        }
        double widthOf(bool horizontal) {
          final displayWidth = _timeDisplayWidth(
            vibrant: vibrant,
            horizontal: horizontal,
            is24Hour: controller.is24Hour,
          );
          return horizontal
              ? displayWidth +
                    _dialGap(vibrant: vibrant) +
                    ExpressiveTimePickerTokens.clockDialContainerSize
              : math.max(
                  displayWidth,
                  ExpressiveTimePickerTokens.clockDialContainerSize,
                );
        }

        double heightOf(bool horizontal) => horizontal
            ? ExpressiveTimePickerTokens.clockDialContainerSize
            : (vibrant
                      ? ExpressiveTimePickerBehavior.vibrantFieldHeight +
                            ExpressiveTimePickerBehavior.vibrantVerticalGap
                      : ExpressiveTimePickerTokens.timeSelectorContainerHeight +
                            ExpressiveTimePickerBehavior
                                .clockDisplayBottomMargin +
                            ExpressiveTimePickerBehavior
                                .clockFaceBottomMargin) +
                  ExpressiveTimePickerTokens.clockDialContainerSize;

        Widget laid(bool horizontal) => _PickerViewport(
          naturalWidth: widthOf(horizontal),
          minimumWidth: horizontal
              ? null
              : _timeMinimumWidth(
                  _timeDisplayWidth(
                    vibrant: vibrant,
                    horizontal: false,
                    is24Hour: controller.is24Hour,
                  ),
                  field: _timeSelectorWidth(
                    vibrant: vibrant,
                    horizontal: false,
                    is24Hour: controller.is24Hour,
                  ),
                ),
          naturalHeight: heightOf(horizontal),
          child: Semantics(
            explicitChildNodes: true,
            child: horizontal
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _ClockDisplay(
                        controller: controller,
                        colors: colors,
                        horizontal: true,
                      ),
                      SizedBox(width: _dialGap(vibrant: vibrant)),
                      dial,
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _ClockDisplay(
                        controller: controller,
                        colors: colors,
                        horizontal: false,
                      ),
                      SizedBox(
                        height: vibrant
                            ? ExpressiveTimePickerBehavior.vibrantVerticalGap
                            : ExpressiveTimePickerBehavior
                                  .clockDisplayBottomMargin,
                      ),
                      // Narrower than the dial, a surface shows it whole and
                      // smaller.
                      FittedBox(fit: BoxFit.scaleDown, child: dial),
                      if (!vibrant)
                        const SizedBox(
                          height: ExpressiveTimePickerBehavior
                              .clockFaceBottomMargin,
                        ),
                    ],
                  ),
          ),
        );

        final horizontal = type == ExpressiveTimePickerLayout.horizontal;
        if (layout != null || !horizontal) return laid(horizontal);
        // A landscape window and no layout asked for: the dial beside the
        // fields when the room given holds both, under them (as in portrait)
        // when it does not, rather than panning a cut dial.
        return _PickerWidth(
          width: widthOf(true),
          height: heightOf(true),
          child: LayoutBuilder(
            builder: (context, box) => laid(box.maxWidth >= widthOf(true)),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveTimePickerController>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'))
      ..add(
        EnumProperty<ExpressiveTimePickerLayout>(
          'layout',
          layout,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'autoSwitchToMinute',
          autoSwitchToMinute,
          defaultValue: true,
        ),
      );
  }
}

// Between the fields and the dial beside them.
double _dialGap({required bool vibrant}) => vibrant
    ? ExpressiveTimePickerBehavior.vibrantHorizontalGap
    : ExpressiveTimePickerBehavior.clockDisplayBottomMargin;

/// Tells a time picker that its dialog is wide and low.
class _TimeSides extends InheritedWidget {
  const _TimeSides({
    required this.title,
    required this.dial,
    required this.gap,
    required super.child,
  });

  final Widget? title;
  final double dial;
  final double gap;

  static _TimeSides? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TimeSides>();

  Widget lay(
    BuildContext context, {
    required Widget fields,
    required Widget dial,
  }) => SizedBox(
    height: this.dial,
    child: Semantics(
      explicitChildNodes: true,
      child: Row(
        children: <Widget>[
          Expanded(
            // The fields are centred beside the dial, clear of the title.
            child: CustomMultiChildLayout(
              delegate: _TitledFields(),
              children: <Widget>[
                if (title case final title?)
                  LayoutId(id: _TitledFields.title, child: title),
                LayoutId(
                  id: _TitledFields.fields,
                  child: FittedBox(fit: BoxFit.scaleDown, child: fields),
                ),
              ],
            ),
          ),
          SizedBox(width: gap),
          SizedBox.square(
            dimension: this.dial,
            child: FittedBox(child: dial),
          ),
        ],
      ),
    ),
  );

  @override
  bool updateShouldNotify(_TimeSides old) =>
      title != old.title || dial != old.dial || gap != old.gap;
}

// The title at the top start, the fields centred in the whole height, or lower
// where the title would reach them.
class _TitledFields extends MultiChildLayoutDelegate {
  _TitledFields();

  static const String title = 'title';
  static const String fields = 'fields';

  @override
  void performLayout(Size size) {
    var top = 0.0;
    if (hasChild(title)) {
      top = layoutChild(
        title,
        BoxConstraints.tightFor(width: size.width),
      ).height;
      positionChild(title, Offset.zero);
    }
    final room = Size(size.width, math.max(0, size.height - top));
    final box = layoutChild(fields, BoxConstraints.loose(room));
    positionChild(
      fields,
      Offset(
        (size.width - box.width) / 2,
        math.max(top, (size.height - box.height) / 2),
      ),
    );
  }

  @override
  bool shouldRelayout(_TitledFields old) => false;
}

/// The hour, the minutes, and AM or PM.
class _ClockDisplay extends StatelessWidget {
  const _ClockDisplay({
    required this.controller,
    required this.colors,
    required this.horizontal,
  });

  final ExpressiveTimePickerController controller;
  final _TimeColors colors;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final vibrant = colors.vibrant;
    final fieldWidth = _timeSelectorWidth(
      vibrant: vibrant,
      horizontal: horizontal,
      is24Hour: controller.is24Hour,
    );
    final fieldHeight = vibrant
        ? ExpressiveTimePickerBehavior.vibrantFieldHeight
        : ExpressiveTimePickerTokens.timeSelectorContainerHeight;
    final style = t.type.of(
      ExpressiveTimePickerTokens.timeSelectorLabelTextFont,
    );
    final numbers = Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: _TimeSelector(
              value: controller.hourForDisplay,
              selection: ExpressiveTimeSelection.hour,
              controller: controller,
              colors: colors,
              width: fieldWidth,
              height: fieldHeight,
              style: style,
            ),
          ),
          _Separator(
            width: vibrant
                ? ExpressiveTimePickerBehavior.vibrantSeparatorWidth
                : ExpressiveTimePickerBehavior.separatorWidth,
            height: fieldHeight,
            style: t.type.of(
              ExpressiveTimePickerTokens.timeSelectorSeparatorFont,
            ),
            color: colors.separator,
          ),
          Flexible(
            child: _TimeSelector(
              value: controller.minute,
              selection: ExpressiveTimeSelection.minute,
              controller: controller,
              colors: colors,
              width: fieldWidth,
              height: fieldHeight,
              style: style,
            ),
          ),
        ],
      ),
    );
    if (controller.is24Hour) return numbers;
    if (horizontal) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          numbers,
          Padding(
            padding: const EdgeInsets.only(
              top: ExpressiveTimePickerBehavior.vibrantPeriodToggleLargePadding,
            ),
            child: _PeriodToggle(
              controller: controller,
              colors: colors,
              horizontal: true,
              width: ExpressiveTimePickerTokens
                  .periodSelectorHorizontalContainerWidth,
              height: vibrant
                  ? ExpressiveTimePickerBehavior
                        .vibrantPeriodToggleHorizontalHeight
                  : ExpressiveTimePickerTokens
                        .periodSelectorHorizontalContainerHeight,
              gap: vibrant
                  ? ExpressiveTimePickerBehavior.vibrantPeriodTogglePadding
                  : ExpressiveTimePickerBehavior.periodTogglePadding,
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(child: numbers),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: vibrant
                ? ExpressiveTimePickerBehavior.vibrantPeriodToggleLargePadding
                : ExpressiveTimePickerBehavior.periodTogglePadding,
          ),
          child: _PeriodToggle(
            controller: controller,
            colors: colors,
            horizontal: false,
            width: vibrant
                ? ExpressiveTimePickerBehavior.vibrantPeriodToggleWidth
                : ExpressiveTimePickerTokens
                      .periodSelectorVerticalContainerWidth,
            height: vibrant
                ? ExpressiveTimePickerBehavior.vibrantPeriodToggleHeight
                : ExpressiveTimePickerTokens
                      .periodSelectorVerticalContainerHeight,
            gap: vibrant
                ? ExpressiveTimePickerBehavior.vibrantPeriodTogglePadding
                : ExpressiveTimePickerBehavior.periodTogglePadding,
          ),
        ),
      ],
    );
  }
}

/// [number] for a screen reader.
String _spokenNumber(
  ExpressiveTimeSelection selection, {
  required ExpressiveLocalizations strings,
  required bool is24Hour,
  required int number,
}) => switch (selection) {
  ExpressiveTimeSelection.minute => strings.minutes(number),
  ExpressiveTimeSelection.hour =>
    is24Hour ? strings.hours(number) : strings.oClock(number),
};

/// The hour or the minutes, to choose which one the clock changes.
class _TimeSelector extends StatelessWidget {
  const _TimeSelector({
    required this.value,
    required this.selection,
    required this.controller,
    required this.colors,
    required this.width,
    required this.height,
    required this.style,
    this.valid = true,
  });

  final int value;
  final ExpressiveTimeSelection selection;
  final ExpressiveTimePickerController controller;
  final _TimeColors colors;
  final double width;
  final double height;
  final TextStyle style;
  final bool valid;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final selected = controller.selection == selection;
    final container = !valid
        ? colors.errorContainer
        : selected
        ? colors.fieldSelectedContainer
        : colors.fieldContainer;
    final content = !valid
        ? colors.onErrorContainer
        : selected
        ? colors.fieldSelectedContent
        : colors.fieldContent;
    final shape = colors.vibrant
        ? t.shapes.of(ExpressiveShapeKey.cornerLarge)
        : t.shapes.of(ExpressiveTimePickerTokens.timeSelectorContainerShape);
    final spoken = _spokenNumber(
      selection,
      strings: ExpressiveLocalizations.of(context),
      is24Hour: controller.is24Hour,
      number: value,
    );
    return ExpressivePressable(
      componentStyle: _pickerControlStyle(t.timePickerTheme),
      shapes: ExpressivePressShapes.all(shape),
      motion: ExpressiveMotionKey.defaultSpatial,
      color: container,
      contentColor: content,
      side: colors.vibrant && selected
          ? BorderSide(
              color: valid ? colors.primary : colors.error,
              width: ExpressiveTimePickerBehavior.selectedFieldBorder,
            )
          : BorderSide.none,
      role: ExpressivePressRole.radio,
      selected: selected,
      error: !valid,
      semanticLabel:
          '${selection == ExpressiveTimeSelection.hour ? ExpressiveLocalizations.of(context).selectHour : ExpressiveLocalizations.of(context).selectMinute}, $spoken',
      onPressed: () => controller.selection = selection,
      child: SizedBox(
        width: width,
        height: height,
        child: ExpressiveStyledContent(
          textStyle: style.copyWith(color: content),
          child: ExcludeSemantics(
            child: _PickerLabel(_timeDigits(context, value)),
          ),
        ),
      ),
    );
  }
}

/// The colon between them.
class _Separator extends StatelessWidget {
  const _Separator({
    required this.width,
    required this.height,
    required this.style,
    required this.color,
  });

  final double width;
  final double height;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: height,
      child: OverflowBox(
        // Loose: the colon's line box is centred in the separator, not
        // stretched to it (a tight box would set the text at its top).
        minWidth: 0,
        minHeight: 0,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        // LineHeightStyle(Center, Trim.Both), then offset(y = -4dp). The
        // display styles' line heights all but equal the font's own
        // height, so the trimmed box is the evenly distributed line box
        // (the style's leading distribution) centred in the separator.
        child: Transform.translate(
          offset: const Offset(0, -ExpressiveTimePickerBehavior.separatorLift),
          child: Text(
            ':',
            textAlign: TextAlign.center,
            style: _fitPickerFieldStyle(
              context,
              style
                  .merge(
                    context.expressiveTheme.timePickerTheme.textStyle?.resolve(
                      {},
                    ),
                  )
                  .copyWith(
                    color: color,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
              Size(
                double.infinity,
                height -
                    ExpressiveTimePickerBehavior.separatorLift -
                    ExpressiveTimePickerBehavior.separatorLift,
              ),
              text: ':',
            ),
          ),
        ),
      ),
    ),
  );
}

/// The buttons for AM and PM.
class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({
    required this.controller,
    required this.colors,
    required this.horizontal,
    required this.width,
    required this.height,
    required this.gap,
  });

  final ExpressiveTimePickerController controller;
  final _TimeColors colors;
  final bool horizontal;
  final double width;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final touch = ExpressiveMinimumInteractiveSize.minimumSizeAt(context)
        .height;
    final customized = theme.timePickerTheme.shape != null;
    // Custom outlines reserve content insets inside both buttons. Give their
    // actual targets room instead of extending semantics beyond a short pair.
    final pairWidth = customized
        ? math.max(width, horizontal ? touch * 2 + gap : touch)
        : width;
    final pairHeight = customized
        ? math.max(height, horizontal ? touch : touch * 2 + gap)
        : height;
    final itemWidth = horizontal ? (pairWidth - gap) / 2 : pairWidth;
    final itemHeight = horizontal ? pairHeight : (pairHeight - gap) / 2;
    Widget item(String label, {required bool pm}) => _PeriodTarget(
      touch: touch,
      child: _PeriodItem(
        label: label,
        checked: controller.isPm == pm,
        colors: colors,
        width: itemWidth,
        height: itemHeight,
        onTap: () => controller.setPeriod(pm: pm),
      ),
    );
    final children = <Widget>[
      item(ExpressiveLocalizations.of(context).am, pm: false),
      item(ExpressiveLocalizations.of(context).pm, pm: true),
    ];
    return Semantics(
      label: ExpressiveLocalizations.of(context).period,
      explicitChildNodes: true,
      child: SizedBox(
        width: pairWidth,
        height: pairHeight,
        child: horizontal
            ? Row(spacing: gap, children: children)
            : Column(spacing: gap, children: children),
      ),
    );
  }
}

/// The tap target of AM or PM.
class _PeriodTarget extends SingleChildRenderObjectWidget {
  const _PeriodTarget({required this.touch, required super.child});

  /// The least size of the tap target.
  final double touch;

  @override
  _RenderPeriodTarget createRenderObject(BuildContext context) =>
      _RenderPeriodTarget(touch);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPeriodTarget renderObject,
  ) => renderObject.touch = touch;
}

class _RenderPeriodTarget extends RenderProxyBox {
  _RenderPeriodTarget(this._touch);

  double _touch;
  set touch(double value) {
    if (value == _touch) return;
    _touch = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect get semanticBounds {
    final dx = math.max(0.0, (_touch - size.width) / 2);
    final dy = math.max(0.0, (_touch - size.height) / 2);
    return Rect.fromLTRB(-dx, -dy, size.width + dx, size.height + dy);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }
}

/// AM or PM.
class _PeriodItem extends StatelessWidget {
  const _PeriodItem({
    required this.label,
    required this.checked,
    required this.colors,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final _TimeColors colors;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final rounded = t.shapes.medium;
    final content = checked
        ? colors.periodSelectedContent
        : colors.periodContent;
    final base = t.type.of(
      ExpressiveTimePickerTokens.periodSelectorLabelTextFont,
    );
    return ExpressivePressable(
      componentStyle: _pickerControlStyle(t.timePickerTheme),
      shapes: ExpressivePressShapes(
        shape: t.shapes.of(ExpressiveShapeKey.cornerFull),
        pressed: rounded,
        selected: rounded,
      ),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: checked ? colors.periodSelectedContainer : colors.periodContainer,
      contentColor: content,
      side: switch (colors.periodOutline) {
        final outline? when !checked => BorderSide(
          color: outline,
          width: ExpressiveTimePickerTokens.periodSelectorOutlineWidth,
        ),
        _ => BorderSide.none,
      },
      role: ExpressivePressRole.radio,
      selected: checked,
      minimumInteractiveSize: false,
      semanticLabel: label,
      onPressed: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: ExpressiveStyledContent(
          textStyle: (checked ? _bold(base) : base).copyWith(color: content),
          child: Builder(
            builder: (context) => ExcludeSemantics(
              child: _PickerLabel(
                label,
                shape:
                    ExpressiveStyleScope.maybeOf(context)!.inset ==
                        EdgeInsets.zero
                    ? (checked
                          ? rounded
                          : t.shapes.of(ExpressiveShapeKey.cornerFull))
                    : null,
                // A key's words keep 4dp from its sides where large text
                // shrinks them to fit, as Material's buttons keep theirs.
                margin: ExpressiveSpacing.s4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [style] in bold.
TextStyle _bold(TextStyle style) => style.copyWith(
  fontWeight: FontWeight.bold,
  fontVariations: <FontVariation>[
    for (final v in style.fontVariations ?? const <FontVariation>[])
      if (v.axis != 'wght') v,
    FontVariation.weight(FontWeight.bold.value.toDouble()),
  ],
);

/// The radius of the round handle.
const double _handleRadius =
    ExpressiveTimePickerTokens.clockDialSelectorHandleContainerSize / 2;

/// The middle of the clock.
const double _dialCentre =
    ExpressiveTimePickerTokens.clockDialContainerSize / 2;

/// The clock with its numbers and its hand.
class _ClockFace extends StatefulWidget {
  const _ClockFace({
    required this.controller,
    required this.colors,
    required this.autoSwitchToMinute,
  });

  final ExpressiveTimePickerController controller;
  final _TimeColors colors;
  final bool autoSwitchToMinute;

  @override
  State<_ClockFace> createState() => _ClockFaceState();
}

class _ClockFaceState extends State<_ClockFace> with TickerProviderStateMixin {
  static const double _full = math.pi * 2;
  static const double _quarter = math.pi / 2;
  static const int _fiveMinutes = 5;

  /// The angle of the hand.
  late final AnimationController _angle = AnimationController.unbounded(
    vsync: this,
    value: _targetAngle,
  );

  /// The change between the hours and the minutes.
  late final AnimationController _fade = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late ExpressiveTimeSelection _face = widget.controller.selection;
  ExpressiveTimeSelection? _previousFace;
  late int _hour = widget.controller.hour;
  late int _minute = widget.controller.minute;
  final _numbersFocus = <(ExpressiveTimeSelection, int), FocusNode>{};
  (ExpressiveTimeSelection, int)? _atFocus;
  bool _dragging = false;
  Offset _drag = Offset.zero;
  Timer? _switch;

  ExpressiveTimePickerController get _c => widget.controller;

  double get _targetAngle => _c.selection == ExpressiveTimeSelection.hour
      ? (_c.hour % _half) * (_full / _half) - _quarter
      : _c.minute * (_full / Duration.minutesPerHour) - _quarter;

  @override
  void didUpdateWidget(_ClockFace old) {
    super.didUpdateWidget(old);
    final c = _c;
    var moved = c.hour != _hour || c.minute != _minute;
    if (c.selection != _face) {
      final moveFocus = _numbersFocus.entries.any(
        (entry) => entry.value.hasPrimaryFocus,
      );
      _previousFace = _face;
      _face = c.selection;
      _atFocus = null;
      if (moveFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _numbersFocus[(_face, _entryValue(_face))]?.requestFocus();
          }
        });
      }
      _fade
        ..value = 0
        ..springTo(1, ExpressiveMotion.of(context).defaultEffects);
      moved = true;
    }
    if (!_dragging && moved) _springAngle();
    _hour = c.hour;
    _minute = c.minute;
  }

  /// Turns the hand to the value.
  void _springAngle() {
    var diff = _angle.value - _targetAngle;
    while (diff > math.pi) {
      diff -= _full;
    }
    while (diff <= -math.pi) {
      diff += _full;
    }
    _angle.springTo(
      _angle.value - diff,
      ExpressiveMotion.of(context).defaultSpatial,
    );
  }

  @override
  void dispose() {
    _switch?.cancel();
    for (final node in _numbersFocus.values) {
      node.dispose();
    }
    _angle.dispose();
    _fade.dispose();
    super.dispose();
  }

  /// Sets the value at [local], a place on the clock.
  void _setAt(Offset local, {required bool tap}) {
    final v = local - const Offset(_dialCentre, _dialCentre);
    final screen = math.atan2(v.dy, v.dx);
    final fromTwelve = (screen + _quarter) % _full;
    final c = _c;
    if (c.selection == ExpressiveTimeSelection.hour) {
      final h = (fromTwelve / (_full / _half)).round() % _half;
      final pm = c.is24Hour
          ? v.distance < ExpressiveTimePickerBehavior.innerRingDistance
          : c.isPm;
      c.hour = h + (pm ? _half : 0);
    } else {
      var m = (fromTwelve / (_full / Duration.minutesPerHour)).round();
      if (tap) m = (m / _fiveMinutes).round() * _fiveMinutes;
      c.minute = m % Duration.minutesPerHour;
    }
    if (!tap) _angle.value = screen;
  }

  void _afterHour() {
    if (!widget.autoSwitchToMinute) return;
    _switch?.cancel();
    _switch = Timer(
      const Duration(
        milliseconds: ExpressiveTimePickerBehavior.autoSwitchDelay,
      ),
      () {
        if (mounted) _c.selection = ExpressiveTimeSelection.minute;
      },
    );
  }

  void _onTap(Offset local) {
    final wasHour = _c.selection == ExpressiveTimeSelection.hour;
    _setAt(local, tap: true);
    _springAngle();
    if (wasHour) _afterHour();
  }

  /// The numbers on the outer circle of the clock, and those on the inner one.
  (List<int>, List<int>) _values(ExpressiveTimeSelection face) {
    if (face == ExpressiveTimeSelection.minute) {
      return (
        <int>[for (var i = 0; i < _half; i++) i * _fiveMinutes],
        const <int>[],
      );
    }
    if (!_c.is24Hour) {
      return (<int>[_half, for (var i = 1; i < _half; i++) i], const <int>[]);
    }
    return (
      <int>[for (var i = 0; i < _half; i++) i],
      <int>[for (var i = 0; i < _half; i++) i + _half],
    );
  }

  bool _isValue(ExpressiveTimeSelection face, int value) {
    final c = _c;
    if (face == ExpressiveTimeSelection.hour) {
      return c.is24Hour ? value == c.hour : value == c.hourForDisplay;
    }
    return value == c.minute;
  }

  int _entryValue(ExpressiveTimeSelection face) =>
      face == ExpressiveTimeSelection.hour
      ? (_c.is24Hour ? _c.hour : _c.hourForDisplay)
      : (_c.minute ~/ _fiveMinutes) * _fiveMinutes;

  KeyEventResult _dialKey(
    KeyEvent event,
    ExpressiveTimeSelection face,
    int value,
  ) {
    final key = event.logicalKey;
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _choose(face, value);
      return KeyEventResult.handled;
    }
    final step = switch (key) {
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowDown => -1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    final (outer, inner) = _values(face);
    final numbers = [...outer, ...inner];
    final next = numbers[(numbers.indexOf(value) + step) % numbers.length];
    _numbersFocus[(face, next)]?.requestFocus();
    return KeyEventResult.handled;
  }

  Widget _numberButton(ExpressiveTimeSelection face, int value, Widget label) {
    final id = (face, value);
    final node = _numbersFocus.putIfAbsent(
      id,
      () => FocusNode(debugLabel: 'Clock $value'),
    );
    final current = _atFocus;
    final tabStop = current != null && current.$1 == face
        ? current.$2
        : _entryValue(face);
    return Focus(
      focusNode: node,
      skipTraversal: value != tabStop,
      onFocusChange: (focused) {
        if (mounted && focused) setState(() => _atFocus = id);
      },
      onKeyEvent: (_, event) => _dialKey(event, face, value),
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasPrimaryFocus;
          final accent = context.expressiveTheme.colors.secondary;
          return Semantics(
            button: true,
            selected: _isValue(face, value),
            label: _spokenNumber(
              face,
              strings: ExpressiveLocalizations.of(context),
              is24Hour: _c.is24Hour,
              number: value,
            ),
            onTap: () => _choose(face, value),
            excludeSemantics: true,
            // The focus ring is drawn over the number's target, beside its
            // number rather than around it: the ring holds no words, so a
            // number set larger than the circle's square is never read as
            // spilling out of it.
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                label,
                IgnorePointer(
                  child: ExpressiveSpringColor(
                    value: focused ? accent : accent.withValues(alpha: 0),
                    motion: ExpressiveMotionKey.fastEffects,
                    builder: (context, color, _) => DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: CircleBorder(
                          side: BorderSide(color: color, width: 2),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Sets a number that was chosen with the keyboard or a screen reader.
  void _choose(ExpressiveTimeSelection face, int value) {
    final c = _c;
    if (face == ExpressiveTimeSelection.hour) {
      c.setDisplayHour(value);
      _afterHour();
    } else {
      c.minute = value;
    }
  }

  Widget _numbers(
    ExpressiveTimeSelection face,
    TextStyle style,
    Color color, {
    required bool semantics,
  }) {
    const target = ExpressiveTimePickerBehavior.numberTarget;
    const halfTarget = target / 2;
    final (outer, inner) = _values(face);
    Iterable<Widget> ring(List<int> values, double radius) sync* {
      for (var i = 0; i < values.length; i++) {
        final value = values[i];
        final angle = _full / values.length * i - _quarter;
        final label = Center(
          child: Text(
            RawWidgetsLocalizations.of(context).formatDecimal(value),
            maxLines: 1,
            softWrap: false,
            style: style.copyWith(color: color),
          ),
        );
        yield Positioned(
          left: _dialCentre + radius * math.cos(angle) - halfTarget,
          top: _dialCentre + radius * math.sin(angle) - halfTarget,
          width: target,
          height: target,
          child: semantics ? _numberButton(face, value, label) : label,
        );
      }
    }

    return Stack(
      children: <Widget>[
        ...ring(outer, ExpressiveTimePickerBehavior.outerCircleRadius),
        ...ring(inner, ExpressiveTimePickerBehavior.innerCircleRadius),
      ],
    );
  }

  /// Where the round handle is.
  Offset _handle() {
    final c = _c;
    final inner =
        c.is24Hour && c.isPm && c.selection == ExpressiveTimeSelection.hour;
    final length = inner
        ? ExpressiveTimePickerBehavior.innerCircleRadius
        : ExpressiveTimePickerBehavior.outerCircleRadius;
    final a = _angle.value;
    return Offset(
      _dialCentre + length * math.cos(a),
      _dialCentre + length * math.sin(a),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = widget.colors;
    final states = <WidgetState>{if (_dragging) WidgetState.dragged};
    final visual = t.timePickerTheme;
    final style = t.type
        .of(ExpressiveTimePickerTokens.clockDialLabelTextFont)
        .merge(visual.textStyle?.resolve(states));
    final fill = Color.alphaBlend(
      visual.overlayColor?.resolve(states) ?? expressiveTransparent,
      visual.backgroundColor?.resolve(states) ?? colors.dial,
    );
    final content =
        visual.foregroundColor?.resolve(states) ?? colors.dialContent;
    final selectedContent =
        visual.foregroundColor?.resolve({...states, WidgetState.selected}) ??
        colors.dialSelectedContent;
    final side =
        expressiveStyleSide(visual.side, states) ??
        BorderSide.none.copyWith(
          color: expressiveStyleOutline(visual.outline, states),
        );
    // Each number is its own button to assistive technology: the dial's
    // tap and drag are not actions of their own. The pointer shows the click
    // cursor over the whole dial, as over a slider: it is a value set by a
    // tap or a drag.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) => _onTap(d.localPosition),
        onPanStart: (d) {
          setState(() => _dragging = true);
          _drag = d.localPosition;
          _angle.stop();
        },
        onPanUpdate: (d) {
          _drag += d.delta;
          _setAt(_drag, tap: false);
        },
        onPanEnd: (_) {
          setState(() => _dragging = false);
          final wasHour = _c.selection == ExpressiveTimeSelection.hour;
          _springAngle();
          if (wasHour && widget.autoSwitchToMinute) {
            _c.selection = ExpressiveTimeSelection.minute;
          }
        },
        child: SizedBox.square(
          dimension: ExpressiveTimePickerTokens.clockDialContainerSize,
          child: AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[_angle, _fade]),
            builder: (context, _) {
              final handle = _handle();
              final fade = _fade.value.clamp(0.0, 1.0);
              final previous = _previousFace;
              Widget layer(Color color, {required bool semantics}) => Stack(
                children: <Widget>[
                  if (previous != null && fade < 1)
                    Positioned.fill(
                      child: Opacity(
                        opacity: 1 - fade,
                        child: ExcludeSemantics(
                          child: _numbers(
                            previous,
                            style,
                            color,
                            semantics: false,
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: fade,
                      child: _numbers(
                        _face,
                        style,
                        color,
                        semantics: semantics,
                      ),
                    ),
                  ),
                ],
              );
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DialPainter(
                        dial: fill,
                        side: side,
                        trackWidth: ExpressiveTimePickerTokens
                            .clockDialSelectorTrackContainerWidth,
                        selector: colors.selector,
                        handle: handle,
                        angle: _angle.value,
                      ),
                    ),
                  ),
                  Positioned.fill(child: layer(content, semantics: true)),
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: ClipPath(
                        clipper: _HandleClip(handle),
                        child: layer(selectedContent, semantics: false),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Paints the clock and its hand.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.dial,
    required this.selector,
    required this.handle,
    required this.angle,
    required this.side,
    required this.trackWidth,
  });

  final Color dial;
  final Color selector;
  final Offset handle;
  final double angle;
  final BorderSide side;
  final double trackWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(center, size.shortestSide / 2, Paint()..color = dial);
    if (side.style != BorderStyle.none) {
      canvas.drawCircle(
        center,
        math.max(0, size.shortestSide / 2 - side.width / 2),
        side.toPaint(),
      );
    }
    final paint = Paint()..color = selector;
    canvas.drawCircle(handle, _handleRadius, paint);
    final end =
        handle -
        Offset(
          _handleRadius * math.cos(angle),
          _handleRadius * math.sin(angle),
        );
    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = selector
        ..strokeWidth = trackWidth,
    );
    canvas.drawCircle(
      center,
      ExpressiveTimePickerTokens.clockDialSelectorCenterContainerSize / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.dial != dial ||
      old.selector != selector ||
      old.handle != handle ||
      old.angle != angle ||
      old.side != side ||
      old.trackWidth != trackWidth;
}

/// Cuts to the round handle.
class _HandleClip extends CustomClipper<Path> {
  _HandleClip(this.handle);

  final Offset handle;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: handle, radius: _handleRadius));

  @override
  bool shouldReclip(_HandleClip old) => old.handle != handle;
}

// ---------------------------------------------------------------------------
// The time input.

/// Two fields to type the hour and the minutes.
///
/// For a clock use an [ExpressiveTimePicker].
class ExpressiveTimeInput extends StatelessWidget {
  /// Fields for the time in [controller].
  const ExpressiveTimeInput({
    required this.controller,
    this.vibrant = false,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.timePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The time.
  final ExpressiveTimePickerController controller;

  /// Whether it has stronger colours and larger fields.
  final bool vibrant;

  @override
  Widget build(BuildContext context) => _TimePlate(
    style: style,
    child: Builder(builder: _buildPicker),
  );

  Widget _buildPicker(BuildContext context) {
    final colors = _TimeColors.of(
      context.expressiveTheme,
      vibrant: vibrant,
      error: RawInputDecorator.isErrorOf(context),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final t = context.expressiveTheme;
        final style = vibrant
            ? t.type.displayLarge
            : t.type.of(ExpressiveTimeInputTokens.timeFieldLabelTextFont);
        final fieldHeight = vibrant
            ? ExpressiveTimePickerBehavior.vibrantFieldHeight
            : ExpressiveTimeInputTokens.timeFieldContainerHeight;
        final naturalWidth = _timeInputWidth(
          vibrant: vibrant,
          is24Hour: controller.is24Hour,
        );
        return _PickerViewport(
          naturalHeight:
              fieldHeight + (vibrant ? 0 : _timeSupportingHeight(context)),
          naturalWidth: naturalWidth,
          minimumWidth: _timeMinimumWidth(
            naturalWidth,
            field: vibrant
                ? ExpressiveTimePickerBehavior.vibrantFieldWidth
                : ExpressiveTimeInputTokens.timeFieldContainerWidth,
          ),
          child: Semantics(
            explicitChildNodes: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Flexible(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Flexible(
                          child: _TimeField(
                            controller: controller,
                            selection: ExpressiveTimeSelection.hour,
                            colors: colors,
                            style: style,
                          ),
                        ),
                        _Separator(
                          width: vibrant
                              ? ExpressiveTimePickerBehavior
                                    .vibrantSeparatorWidth
                              : ExpressiveTimePickerBehavior.separatorWidth,
                          // DisplaySeparator reads LocalTextStyle: the field's
                          // style, 72dp tall unless vibrant.
                          height: vibrant
                              ? fieldHeight
                              : ExpressiveTimeInputTokens
                                    .periodSelectorContainerHeight,
                          style: style,
                          color: colors.separator,
                        ),
                        Flexible(
                          child: _TimeField(
                            controller: controller,
                            selection: ExpressiveTimeSelection.minute,
                            colors: colors,
                            style: style,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!controller.is24Hour)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveTimePickerBehavior.periodTogglePadding,
                    ),
                    child: _PeriodToggle(
                      controller: controller,
                      colors: colors,
                      horizontal: false,
                      width: vibrant
                          ? ExpressiveTimePickerBehavior
                                .vibrantPeriodToggleWidth
                          : ExpressiveTimeInputTokens
                                .periodSelectorContainerWidth,
                      height: vibrant
                          ? ExpressiveTimePickerBehavior
                                .vibrantPeriodToggleHeight
                          : ExpressiveTimeInputTokens
                                .periodSelectorContainerHeight,
                      gap: vibrant
                          ? ExpressiveTimePickerBehavior
                                .vibrantPeriodTogglePadding
                          : ExpressiveTimePickerBehavior.periodTogglePadding,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveTimePickerController>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'));
  }
}

/// Lets only two digits be typed.
class _TimeDigitsFormatter extends TextInputFormatter {
  const _TimeDigitsFormatter(this.zero);

  /// The 0 of the app's language.
  final String zero;

  /// How many digits fit.
  static const int digits = 2;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    if (text.isEmpty) return newValue;
    if (_timeDigitsValue(text, zero) == null) return oldValue;
    var selection = newValue.selection;
    if (oldValue.selection.isCollapsed &&
        oldValue.text.length == digits &&
        text.length == digits + 1) {
      // The typed digit is the one next to the caret; the old two go.
      final at = selection.start;
      if (at >= 1 && at <= digits + 1) {
        text = text.substring(at - 1, at);
        selection = TextSelection.collapsed(offset: text.length);
      }
    }
    if (text.length > digits) {
      _rejectTimeEntry();
      return oldValue;
    }
    return TextEditingValue(text: text, selection: selection);
  }
}

/// A short vibration for a wrong key.
void _rejectTimeEntry() => unawaited(HapticFeedback.errorNotification());

class _TimeField extends StatefulWidget {
  const _TimeField({
    required this.controller,
    required this.selection,
    required this.colors,
    required this.style,
  });

  final ExpressiveTimePickerController controller;
  final ExpressiveTimeSelection selection;
  final _TimeColors colors;
  final TextStyle style;

  @override
  State<_TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<_TimeField> {
  // `rememberTextFieldState(…, initialSelection = TextRange.Zero)`; its
  // digits are the app's, written once the localizations can be read.
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _valid = true;
  bool _hovered = false;
  late bool _wasSelected = _selected;

  bool get _isHour => widget.selection == ExpressiveTimeSelection.hour;

  int get _value =>
      _isHour ? widget.controller.hourForDisplay : widget.controller.minute;

  /// The value in digits of the app's language.
  String get _figure => _timeDigits(context, _value);

  bool get _selected => widget.controller.selection == widget.selection;

  @override
  void initState() {
    super.initState();
    // The outline thickens with focus (2dp focused, 1dp otherwise).
    _focus.addListener(_focusChanged);
    // `LaunchedEffect(selection)`: the selected field takes the focus from
    // its first composition, not only when chosen later.
    if (_selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selected) _focus.requestFocus();
      });
    }
  }

  void _focusChanged() => setState(() {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The value in the app's digits: on the first build, and again when the
    // app's language changes while the reader is not typing.
    if (_valid && !_focus.hasFocus && _text.text != _figure) {
      _text.value = TextEditingValue(
        text: _figure,
        selection: const TextSelection.collapsed(offset: 0),
      );
    }
  }

  @override
  void didUpdateWidget(_TimeField old) {
    super.didUpdateWidget(old);
    if (_valid && !_focus.hasFocus && _text.text != _figure) {
      _text.text = _figure;
    }
    // Chosen for editing (a tap on its selector, or the hour's two digits
    // moving on): take the keyboard focus once the field is built.
    final selected = _selected;
    if (selected && !_wasSelected) {
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selected) _focus.requestFocus();
      });
    }
    _wasSelected = selected;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool _inRange(int v) {
    if (!_isHour) return v >= 0 && v < Duration.minutesPerHour;
    return widget.controller.is24Hour
        ? v >= 0 && v < Duration.hoursPerDay
        : v >= 1 && v <= _half;
  }

  void _changed(String text) {
    final v = _timeDigitsValue(
      text,
      RawWidgetsLocalizations.of(context).formatDecimal(0),
    );
    final c = widget.controller;
    if (v == null) {
      setState(() => _valid = text.isEmpty);
      return;
    }
    final valid = _inRange(v);
    setState(() => _valid = valid);
    if (!valid) return;
    if (_isHour) {
      c.setDisplayHour(v);
      // `shouldSwitchFocusToMinute`: two valid digits move on.
      if (text.length == 2) c.selection = ExpressiveTimeSelection.minute;
    } else {
      c.minute = v;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = widget.colors;
    final vibrant = colors.vibrant;
    final width = vibrant
        ? ExpressiveTimePickerBehavior.vibrantFieldWidth
        : ExpressiveTimeInputTokens.timeFieldContainerWidth;
    final height = vibrant
        ? ExpressiveTimePickerBehavior.vibrantFieldHeight
        : ExpressiveTimeInputTokens.timeFieldContainerHeight;
    final selected = _selected;
    final Widget box;
    if (!selected) {
      box = _TimeSelector(
        value: _value,
        selection: widget.selection,
        controller: widget.controller,
        colors: colors,
        width: width,
        height: height,
        style: widget.style,
        valid: _valid,
      );
    } else {
      final shape = vibrant
          ? t.shapes.of(ExpressiveShapeKey.cornerLarge)
          : t.shapes.of(ExpressiveTimeInputTokens.timeFieldContainerShape);
      final text = _valid ? colors.fieldSelectedContent : colors.error;
      final focused = _focus.hasFocus;
      // The whole box is the field: a tap above or below the digits
      // focuses it, as a tap anywhere on Compose's decorated
      // `BasicTextField` does; the digits' own tap wins where it lands.
      box = GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: _focus.requestFocus,
        child: SizedBox(
          width: width,
          height: height,
          // The plate is the field's container (the editable inside is one line):
          // the checks read the field by it, beside the selector boxes.
          child: _TimeInputPlate(
            states: {
              WidgetState.selected,
              if (focused) WidgetState.focused,
              if (_hovered) WidgetState.hovered,
              if (!_valid) WidgetState.error,
            },
            shape: shape,
            color: _valid
                ? colors.fieldSelectedContainer
                : colors.errorContainer,
            side: _valid && vibrant && !focused
                ? BorderSide.none
                : BorderSide(
                    color: !_valid
                        ? colors.error
                        : vibrant
                        ? colors.primary
                        : colors.fieldBorder,
                    width: focused
                        ? ExpressiveTimeInputTokens.timeFieldFocusOutlineWidth
                        : ExpressiveOutlinedTextFieldTokens.outlineWidth,
                  ),
            child: MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final states = <WidgetState>{
                    WidgetState.selected,
                    if (focused) WidgetState.focused,
                    if (_hovered) WidgetState.hovered,
                    if (!_valid) WidgetState.error,
                  };
                  final visual = t.timePickerTheme;
                  final fieldStyle = widget.style
                      .merge(visual.textStyle?.resolve(states))
                      .copyWith(
                        color: visual.foregroundColor?.resolve(states) ?? text,
                      );
                  // The digits by their capitals on the plate's middle, as
                  // the selector boxes' are.
                  return Center(
                    child: expressiveCapLabel(
                      RawTextField(
                        controller: _text,
                        focusNode: _focus,
                        contextMenuBuilder: ExpressiveTextContextMenu.editable,
                        textAlign: TextAlign.center,
                        style: _fitPickerFieldStyle(
                          context,
                          fieldStyle,
                          constraints.biggest,
                        ),
                        cursorColor: _valid ? colors.primary : colors.error,
                        keyboardType: TextInputType.number,
                        textInputAction: _isHour
                            ? TextInputAction.next
                            : TextInputAction.done,
                        inputFormatters: <TextInputFormatter>[
                          _TimeDigitsFormatter(
                            RawWidgetsLocalizations.of(context)
                                .formatDecimal(0),
                          ),
                        ],
                        onChanged: _changed,
                        onSubmitted: (_) {
                          if (_isHour && _valid) {
                            widget.controller.selection =
                                ExpressiveTimeSelection.minute;
                          }
                        },
                        selectionControls: ExpressiveTextSelectionControls.of(
                          RawPlatformScope.of(context),
                        ),
                        magnifierConfiguration:
                            ExpressiveTextMagnifier.configuration,
                        keyboardAppearance: ExpressiveTheme.of(context)
                            .brightness,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    }
    final showSupporting = !vibrant || !_valid;
    final supporting = !_valid
        ? (_isHour
              ? ExpressiveLocalizations.of(context).badHour
              : ExpressiveLocalizations.of(context).badMinute)
        : (_isHour
              ? ExpressiveLocalizations.of(context).hour
              : ExpressiveLocalizations.of(context).minute);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            label: _isHour
                ? ExpressiveLocalizations.of(context).hour
                : ExpressiveLocalizations.of(context).minute,
            child: box,
          ),
          if (showSupporting)
            Padding(
              padding: const EdgeInsets.only(
                top: ExpressiveTimePickerBehavior.supportingTextTop,
              ),
              // One style for the label and the two-line reserve.
              child: DefaultTextStyle(
                style: t.type
                    .of(ExpressiveTimeInputTokens.timeFieldSupportingTextFont)
                    .merge(
                      t.timePickerTheme.textStyle?.resolve({
                        if (!_valid) WidgetState.error,
                      }),
                    )
                    .copyWith(
                      color:
                          t.timePickerTheme.foregroundColor?.resolve({
                            if (!_valid) WidgetState.error,
                          }) ??
                          (_valid ? colors.supporting : colors.error),
                    ),
                overflow: TextOverflow.ellipsis,
                child: Semantics(
                  liveRegion: !_valid,
                  // `minLines = 2`: the label always keeps two lines' height.
                  child: Stack(
                    children: <Widget>[
                      const ExcludeSemantics(
                        child: Visibility.maintain(
                          visible: false,
                          child: Text('\n'),
                        ),
                      ),
                      Text(supporting, maxLines: 2),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The scroll field and the time scroll.

/// A wheel of numbers that starts again after its last one.
class ExpressiveScrollField extends StatefulWidget {
  /// A wheel with [itemCount] numbers.
  const ExpressiveScrollField({
    required this.itemCount,
    required this.value,
    this.onChanged,
    this.label,
    this.itemLabel,
    this.spokenItem,
    this.width,
    this.height = ExpressiveScrollFieldBehavior.height,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(itemCount > 0),
       _looping = true,
       _words = false;

  /// Whether it starts again after its last number.
  final bool _looping;

  /// Whether the items are texts and not numbers.
  final bool _words;

  /// Its style, over [ExpressiveThemeData.timePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// How many numbers there are, starting with 0.
  final int itemCount;

  /// The index of the chosen number.
  final int value;

  /// Called with the index of the chosen number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The name for a screen reader.
  final String? label;

  /// The text for an index; when null, the index with two digits.
  final String Function(int index)? itemLabel;

  /// What a screen reader reads for an index; when null, the text of
  /// [itemLabel].
  final String Function(int index)? spokenItem;

  /// The width; when null, all it gets.
  final double? width;

  /// The height.
  final double height;

  @override
  State<ExpressiveScrollField> createState() => _ExpressiveScrollFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IntProperty('itemCount', itemCount))
      ..add(IntProperty('value', value))
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onChanged', onChanged))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int index)?>.has(
          'itemLabel',
          itemLabel,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(int index)?>.has(
          'spokenItem',
          spokenItem,
        ),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(
        DoubleProperty(
          'height',
          height,
          defaultValue: ExpressiveScrollFieldBehavior.height,
        ),
      );
  }
}

class _ExpressiveScrollFieldState extends State<ExpressiveScrollField> {
  /// How many pages there are, so that it seems to have no end.
  static const int _pages = 1200;
  bool _focused = false;
  bool _hovered = false;
  bool _dragged = false;

  late int _page = _initialPage(widget.value);
  late PageController _controller = _make();

  /// Whether to show the focus ring.
  late final RawFocusShown _focusShown;

  bool get _keyboard => _focusShown.value;

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
  }

  int get _pageCount => widget._looping ? _pages : widget.itemCount;

  int _initialPage(int index) => widget._looping
      ? _pages ~/ 2 - (_pages ~/ 2 % widget.itemCount) + index
      : index.clamp(0, widget.itemCount - 1);

  PageController _make() => PageController(
    initialPage: _page,
    viewportFraction: ExpressiveScrollFieldBehavior.itemHeight / widget.height,
  );

  @override
  void didUpdateWidget(ExpressiveScrollField old) {
    super.didUpdateWidget(old);
    if (old.height != widget.height ||
        old.itemCount != widget.itemCount ||
        old._looping != widget._looping) {
      _page = _initialPage(widget.value % widget.itemCount);
      _controller.dispose();
      _controller = _make();
      return;
    }
    final current = _page % widget.itemCount;
    if (widget.value != current &&
        _controller.hasClients &&
        !_controller.position.isScrollingNotifier.value) {
      _page += widget.value - current;
      _controller.jumpToPage(_page);
    }
  }

  @override
  void dispose() {
    _focusShown.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _springTo(int page) {
    if (page < 0 || page >= _pageCount) return;
    _springToPage(
      context,
      _controller,
      page,
      ExpressiveMotionKey.defaultSpatial,
    );
  }

  String _label(int index) =>
      widget.itemLabel?.call(index) ?? _timeDigits(context, index);

  String _spoken(int index) => widget.spokenItem?.call(index) ?? _label(index);

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final enabled = widget.onChanged != null;
    final motion = ExpressiveMotion.of(context);
    final index = _page % widget.itemCount;
    final canIncrease = widget._looping || _page < _pageCount - 1;
    final canDecrease = widget._looping || _page > 0;
    final states = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (_focused && _keyboard) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (_dragged) WidgetState.dragged,
    };
    final visual = _pickerControlStyle(t.timePickerTheme)
        .layeredUnder(widget.style);
    final shape = expressiveOutline(
      t,
      visual,
      states,
      t.shapes.of(ExpressiveShapeKey.cornerLarge),
    );
    // A pointer, the keyboard's focus or a drag lays the `onSurface` state
    // layer on the container (a style's own overlay replaces it), and the
    // keyboard's focus rings it: a wheel the arrow keys turn shows it has
    // them.
    final container = !enabled
        ? _DateColors.faded(c.surfaceContainerLowest)
        : visual.overlayColor != null
        ? c.surfaceContainerLowest
        : t.stateLayers.composite(
            c.surfaceContainerLowest,
            c.onSurface,
            states,
          );
    final ring =
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled);
    return RawValueSemantics(
      label: widget.label,
      value: _spoken(index),
      enabled: enabled,
      increasedValue: canIncrease
          ? _spoken((index + 1) % widget.itemCount)
          : null,
      decreasedValue: canDecrease
          ? _spoken((index - 1) % widget.itemCount)
          : null,
      onIncrease: enabled && canIncrease ? () => _springTo(_page + 1) : null,
      onDecrease: enabled && canDecrease ? () => _springTo(_page - 1) : null,
      child: ExcludeSemantics(
        child: Focus(
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: enabled,
          onFocusChange: (value) {
            setState(() => _focused = value);
            _focusShown.onFocusChange(value);
          },
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
              return KeyEventResult.ignored;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              _springTo(_page + 1);
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              _springTo(_page - 1);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: CustomPaint(
              foregroundPainter: ring
                  ? _WheelRing(
                      shape: shape,
                      color: c.secondary,
                      thickness: ExpressiveFocusRing.thickness,
                      textDirection: Directionality.maybeOf(context),
                    )
                  : null,
              child: ExpressiveStyleScope(
                style: visual,
                states: states,
                inset: EdgeInsets.zero,
                child: ExpressiveSurface(
                  componentStyle: visual,
                  states: states,
                  shape: shape,
                  color: container,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ExpressiveSpacing.s16,
                  ),
                  child: MouseRegion(
                    // A value set by a drag or a tap on a number: the click
                    // cursor over the whole field, as over a slider.
                    cursor: enabled
                        ? SystemMouseCursors.click
                        : MouseCursor.defer,
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notice) {
                        if (notice is ScrollStartNotification &&
                            notice.dragDetails != null) {
                          setState(() => _dragged = true);
                        } else if (notice is ScrollEndNotification &&
                            _dragged) {
                          setState(() => _dragged = false);
                        }
                        return false;
                      },
                      child: PageView.builder(
                        // A new controller (looping, height or count changed)
                        // starts at its own page: a kept scrollable would
                        // carry the old offset into it.
                        key: ObjectKey(_controller),
                        controller: _controller,
                        scrollDirection: Axis.vertical,
                        physics: enabled
                            ? _SpringPagePhysics(motion.defaultSpatial)
                            : const NeverScrollableScrollPhysics(),
                        onPageChanged: (page) {
                          setState(() => _page = page);
                          widget.onChanged?.call(page % widget.itemCount);
                        },
                        itemCount: _pageCount,
                        itemBuilder: (context, page) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: enabled ? () => _springTo(page) : null,
                          // The larger selected number stays centred on its
                          // row and overlaps its neighbours, as Compose's
                          // `wrapContentHeight(unbounded = true)` lets it; the
                          // tap stays one row tall.
                          child: OverflowBox(
                            maxHeight: double.infinity,
                            child: _ScrollItem(
                              text: _label(page % widget.itemCount),
                              selected: page == _page,
                              enabled: enabled,
                              words: widget._words,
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
  }
}

/// Paints the focus ring.
class _WheelRing extends CustomPainter {
  const _WheelRing({
    required this.shape,
    required this.color,
    required this.thickness,
    required this.textDirection,
  });

  final OutlinedBorder shape;
  final Color color;
  final double thickness;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    Offset.zero & size,
    shape,
    color: color,
    thickness: thickness,
    offset: 2,
    textDirection: textDirection,
  );

  @override
  bool shouldRepaint(_WheelRing old) =>
      old.shape != shape ||
      old.color != color ||
      old.thickness != thickness ||
      old.textDirection != textDirection;
}

/// One number of the wheel.
class _ScrollItem extends StatelessWidget {
  const _ScrollItem({
    required this.text,
    required this.selected,
    required this.enabled,
    this.words = false,
  });

  final String text;
  final bool selected;
  final bool enabled;

  /// Whether it is a text and not a number.
  final bool words;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final target = switch ((enabled, selected)) {
      (true, true) => c.onSurface,
      (true, false) => c.outline,
      (false, _) => _DateColors.faded(c.onSurface),
    };
    final scope = ExpressiveStyleScope.maybeOf(context)!;
    final states = {...scope.states, if (selected) WidgetState.selected};
    final visual = scope.style;
    return ExpressiveSpringValue(
      value: selected ? 1 : 0,
      motion: ExpressiveMotionKey.fastSpatial,
      builder: (context, fraction, _) => ExpressiveSpringColor(
        value: visual.foregroundColor?.resolve(states) ?? target,
        motion: ExpressiveMotionKey.fastEffects,
        builder: (context, color, _) => DefaultTextStyle.merge(
          style: TextStyle.lerp(
            words ? t.type.titleLarge : t.type.displayMedium,
            words
                ? t.type.headlineSmallEmphasized
                : t.type.displayLargeEmphasized,
            fraction.clamp(0.0, 1.0),
          )!.merge(visual.textStyle?.resolve(states)).copyWith(color: color),
          child: _PickerLabel(text),
        ),
      ),
    );
  }
}

/// Two wheels to choose the hour and the minutes.
class ExpressiveTimeScroll extends StatelessWidget {
  /// Wheels for the time in [controller].
  const ExpressiveTimeScroll({required this.controller, this.style, super.key});

  /// Its style, over [ExpressiveThemeData.timePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The time.
  final ExpressiveTimePickerController controller;

  @override
  Widget build(BuildContext context) => _TimePlate(
    style: style,
    child: Builder(builder: _buildPicker),
  );

  Widget _buildPicker(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = _TimeColors.of(t, vibrant: true);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final hourCount = c.is24Hour ? Duration.hoursPerDay : _half;
        // 12-hour: index 0 is 1 o'clock, 11 is 12.
        final hourIndex = c.is24Hour ? c.hour : c.hourForDisplay - 1;
        const height = ExpressiveTimePickerBehavior.vibrantFieldHeight;
        final naturalWidth =
            ExpressiveTimePickerBehavior.scrollFieldWidth * 2 +
            ExpressiveTimePickerBehavior.vibrantSeparatorWidth +
            (c.is24Hour
                ? 0
                : ExpressiveTimePickerBehavior.vibrantPeriodTogglePadding +
                      ExpressiveTimePickerBehavior.vibrantPeriodToggleWidth);
        return _PickerViewport(
          naturalHeight: height,
          naturalWidth: naturalWidth,
          minimumWidth: _timeMinimumWidth(
            naturalWidth,
            field: ExpressiveTimePickerBehavior.scrollFieldWidth,
          ),
          child: Semantics(
            explicitChildNodes: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: ExpressiveScrollField(
                            itemCount: hourCount,
                            value: hourIndex,
                            width:
                                ExpressiveTimePickerBehavior.scrollFieldWidth,
                            height: height,
                            label: ExpressiveLocalizations.of(context)
                                .selectHour,
                            itemLabel: (i) =>
                                _timeDigits(context, c.is24Hour ? i : i + 1),
                            spokenItem: (i) => _spokenNumber(
                              ExpressiveTimeSelection.hour,
                              strings: ExpressiveLocalizations.of(context),
                              is24Hour: c.is24Hour,
                              number: c.is24Hour ? i : i + 1,
                            ),
                            onChanged: (i) =>
                                c.setDisplayHour(c.is24Hour ? i : i + 1),
                          ),
                        ),
                        _Separator(
                          width: ExpressiveTimePickerBehavior
                              .vibrantSeparatorWidth,
                          height: height,
                          style: t.type.displayLarge,
                          color: colors.separator,
                        ),
                        Flexible(
                          child: ExpressiveScrollField(
                            itemCount: Duration.minutesPerHour,
                            value: c.minute,
                            width:
                                ExpressiveTimePickerBehavior.scrollFieldWidth,
                            height: height,
                            label: ExpressiveLocalizations.of(context)
                                .selectMinute,
                            spokenItem: (i) => _spokenNumber(
                              ExpressiveTimeSelection.minute,
                              strings: ExpressiveLocalizations.of(context),
                              is24Hour: c.is24Hour,
                              number: i,
                            ),
                            onChanged: (i) => c.minute = i,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!c.is24Hour)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveTimePickerBehavior
                          .vibrantPeriodTogglePadding,
                    ),
                    child: _PeriodToggle(
                      controller: c,
                      colors: colors,
                      horizontal: false,
                      width:
                          ExpressiveTimePickerBehavior.vibrantPeriodToggleWidth,
                      height: ExpressiveTimePickerBehavior
                          .vibrantPeriodToggleHeight,
                      gap: ExpressiveTimePickerBehavior
                          .vibrantPeriodTogglePadding,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveTimePickerController>(
          'controller',
          controller,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// The time picker dialogs.

/// How a time is chosen in the dialog.
enum ExpressiveTimePickerMode {
  /// With a clock, an [ExpressiveTimePicker].
  dial,

  /// By typing, in an [ExpressiveTimeInput].
  input,

  /// With wheels, an [ExpressiveTimeScroll].
  scroll,
}

/// The button in a time dialog to change between the clock and typing.
class ExpressiveTimePickerModeToggle extends StatelessWidget {
  /// A button for a dialog that shows [mode].
  const ExpressiveTimePickerModeToggle({
    required this.mode,
    required this.onChanged,
    this.scroll = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// What the dialog shows now.
  final ExpressiveTimePickerMode mode;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called with what to show next.
  final ValueChanged<ExpressiveTimePickerMode> onChanged;

  /// Whether it changes between typing and the wheels, not the clock.
  final bool scroll;

  /// Its style, over [ExpressiveThemeData.iconButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final typing = mode == ExpressiveTimePickerMode.input;
    final other = scroll
        ? ExpressiveTimePickerMode.scroll
        : ExpressiveTimePickerMode.dial;
    final label = typing
        ? (scroll
              ? ExpressiveLocalizations.of(context).toScroll
              : ExpressiveLocalizations.of(context).toDial)
        : ExpressiveLocalizations.of(context).toKeyboard;
    return ExpressiveIconButton(
      Icon(
        typing
            ? (scroll
                  ? ExpressiveSymbols.unfoldMore
                  : ExpressiveSymbols.schedule)
            : ExpressiveSymbols.keyboard,
      ),
      style: style,
      semanticLabel: label,
      tooltip: label,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: () =>
          onChanged(typing ? other : ExpressiveTimePickerMode.input),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveTimePickerMode>('mode', mode))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<ValueChanged<ExpressiveTimePickerMode>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(FlagProperty('scroll', value: scroll, ifTrue: 'scroll'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A dialog around a time picker, with buttons below it.
///
/// [showExpressiveTimePicker] makes one for you.
class ExpressiveTimePickerDialog extends StatelessWidget {
  /// A dialog around [child].
  const ExpressiveTimePickerDialog({
    required this.child,
    required this.confirm,
    this.dismiss,
    this.title,
    this.modeToggle,
    this.vibrant = false,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.timePickerTheme].
  final ExpressiveComponentThemeData? style;

  /// The time picker.
  final Widget child;

  /// The button to accept the time.
  final Widget confirm;

  /// The button to cancel.
  final Widget? dismiss;

  /// The title. A [vibrant] dialog has none.
  final Widget? title;

  /// The button to change how the time is chosen.
  final Widget? modeToggle;

  /// Whether it has stronger colours.
  final bool vibrant;

  @override
  Widget build(BuildContext context) => ExpressiveTheme(
    data: context.expressiveTheme.copyWith(
      timePickerTheme: context.expressiveTheme.timePickerTheme.layeredUnder(
        style,
      ),
    ),
    child: LayoutBuilder(builder: _buildDialog),
  );

  Widget _buildDialog(BuildContext context, BoxConstraints constraints) {
    final t = context.expressiveTheme;
    final pad = vibrant
        ? ExpressiveTimePickerDialogBehavior.vibrantPadding
        : ExpressiveTimePickerDialogBehavior.contentPadding;
    // On a narrow phone the sides give way, down to 16, before the picker's
    // fields and dial do.
    final is24Hour = switch (child) {
      ExpressiveTimePicker(:final controller) ||
      ExpressiveTimeInput(:final controller) ||
      ExpressiveTimeScroll(:final controller) => controller.is24Hour,
      _ => false,
    };
    final natural = math.max(
      ExpressiveTimePickerTokens.clockDialContainerSize,
      _timeDisplayWidth(
        vibrant: vibrant,
        horizontal: false,
        is24Hour: is24Hour,
      ),
    );
    final titled = vibrant || title == null
        ? null
        : expressiveTextChild(
            title!,
            style: t.type
                .of(ExpressiveTimePickerTokens.headlineFont)
                .merge(t.timePickerTheme.textStyle?.resolve({}))
                .copyWith(
                  color:
                      t.timePickerTheme.foregroundColor?.resolve({}) ??
                      t.colors.role(ExpressiveTimePickerTokens.headlineColor),
                ),
          );
    final beside = _dialBeside(
      context,
      constraints,
      pad: pad,
      is24Hour: is24Hour,
    );
    final content = beside?.width ?? natural;
    final side = math.min(
      pad,
      math.max(ExpressiveSpacing.s16, (constraints.maxWidth - content) / 2),
    );
    final low = _fieldsBeside(context, constraints, pad: pad);
    return _sized(
      width: beside == null ? null : content + 2 * side,
      child: ExpressiveSurface(
        style: style,
        componentStyle: t.timePickerTheme,
        shape: t.shapes.of(ExpressiveTimePickerTokens.containerShape),
        color: vibrant
            ? t.colors.surfaceContainer
            : t.colors.role(ExpressiveTimePickerTokens.containerColor),
        contentColor: t.colors.onSurface,
        tonalElevation: ExpressiveTimePickerTokens.containerElevation,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: side,
            vertical: low?.pad ?? pad,
          ),
          // One flex either way: the field typed in keeps its focus as the
          // keyboard comes up.
          child: Flex(
            direction: low == null ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: low == null
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: <Widget>[
              if (beside == null) ...<Widget>[
                if (titled != null && low == null)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom:
                          ExpressiveTimePickerDialogBehavior.titleBottomPadding,
                    ),
                    child: titled,
                  ),
                Flexible(
                  key: const ValueKey<String>('picker'),
                  child: SingleChildScrollView(child: Center(child: child)),
                ),
              ] else
                Flexible(
                  child: SingleChildScrollView(
                    child: _TimeSides(
                      title: titled,
                      dial: beside.dial,
                      gap: _dialGap(vibrant: vibrant),
                      child: child,
                    ),
                  ),
                ),
              if (low != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: low.field,
                    maxWidth: constraints.maxWidth - 2 * side - low.width,
                  ),
                  child: Align(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: ExpressiveSpacing.s24,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing:
                            ExpressiveTimePickerDialogBehavior.actionsSpacing,
                        children: <Widget>[?modeToggle, ?dismiss, confirm],
                      ),
                    ),
                  ),
                )
              else ...<Widget>[
                if (vibrant)
                  const SizedBox(
                    height: ExpressiveTimePickerDialogBehavior.vibrantPadding,
                  ),
                _TimeDialogActions(
                  hasModeToggle: modeToggle != null,
                  spacing: ExpressiveTimePickerDialogBehavior.actionsSpacing,
                  children: <Widget>[
                    ?modeToggle,
                    const Spacer(),
                    ?dismiss,
                    confirm,
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // As wide as its content; sideways, as wide as [width] says.
  static Widget _sized({required double? width, required Widget child}) =>
      width == null
      ? IntrinsicWidth(child: child)
      : SizedBox(width: width, child: child);

  // The height round a picker upright: the padding with the actions, and the
  // title.
  ({double around, double heading}) _chrome(BuildContext context, double pad) {
    final scaler = MediaQuery.textScalerOf(context);
    return (
      around:
          2 * pad +
          (vibrant ? ExpressiveTimePickerDialogBehavior.vibrantPadding : 0) +
          // The actions' words in the 10 above and below them: with large text
          // they pass their target.
          math.max<double>(
            ExpressiveTimePickerBehavior.numberTarget,
            scaler.scale(ExpressiveSpacing.s20) + 2 * ExpressiveSpacing.s10,
          ),
      heading: vibrant || title == null
          ? 0
          : ExpressiveTimePickerDialogBehavior.titleBottomPadding +
                scaler.scale(ExpressiveSpacing.s16),
    );
  }

  // The padding over and under a time being typed, the height of its fields
  // and the least width they take, where [room] is too short for the title,
  // the fields and the actions over one another (a phone on its side with its
  // keyboard up): the actions then stand beside the fields, and the title
  // leaves them its room. Null where the dialog stands upright.
  ({double pad, double field, double width})? _fieldsBeside(
    BuildContext context,
    BoxConstraints room, {
    required double pad,
  }) {
    final input = child;
    if (input is! ExpressiveTimeInput) return null;
    final field = vibrant
        ? ExpressiveTimePickerBehavior.vibrantFieldHeight
        : ExpressiveTimeInputTokens.timeFieldContainerHeight;
    final fields = field + (vibrant ? 0 : _timeSupportingHeight(context));
    final (:around, :heading) = _chrome(context, pad);
    if (room.maxHeight >= around + heading + fields) return null;
    final width = _timeMinimumWidth(
      _timeInputWidth(vibrant: vibrant, is24Hour: input.controller.is24Hour),
      field: vibrant
          ? ExpressiveTimePickerBehavior.vibrantFieldWidth
          : ExpressiveTimeInputTokens.timeFieldContainerWidth,
    );
    // The toggle and two actions beside them, each a target at least.
    const actions =
        ExpressiveSpacing.s24 +
        3 * ExpressiveTimePickerBehavior.numberTarget +
        2 * ExpressiveTimePickerDialogBehavior.actionsSpacing;
    if (width + actions + 2 * ExpressiveSpacing.s16 > room.maxWidth) {
      return null;
    }
    return (
      pad: ((room.maxHeight - fields) / 2).clamp(ExpressiveSpacing.s8, pad),
      field: field,
      width: width,
    );
  }

  // The dial's size and the picker's width with the dial beside the fields,
  // where [room] is too short for the picker upright and wide enough for it
  // sideways; null where it stands upright. The dial takes the height the
  // actions leave, as Material's does.
  ({double dial, double width})? _dialBeside(
    BuildContext context,
    BoxConstraints room, {
    required double pad,
    required bool is24Hour,
  }) {
    final picker = child;
    if (picker is! ExpressiveTimePicker || picker.errorText != null) {
      return null;
    }
    const full = ExpressiveTimePickerTokens.clockDialContainerSize;
    final (:around, :heading) = _chrome(context, pad);
    final fields = vibrant
        ? ExpressiveTimePickerBehavior.vibrantFieldHeight +
              ExpressiveTimePickerBehavior.vibrantVerticalGap
        : ExpressiveTimePickerTokens.timeSelectorContainerHeight +
              ExpressiveTimePickerBehavior.clockDisplayBottomMargin +
              ExpressiveTimePickerBehavior.clockFaceBottomMargin;
    if (room.maxHeight >= around + heading + fields + full) return null;
    final dial = math.min<double>(full, room.maxHeight - around);
    final width =
        _timeDisplayWidth(
          vibrant: vibrant,
          horizontal: true,
          is24Hour: is24Hour,
        ) +
        _dialGap(vibrant: vibrant) +
        dial;
    return dial < full / 2 || width + 2 * ExpressiveSpacing.s16 > room.maxWidth
        ? null
        : (dial: dial, width: width);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'));
  }
}

// Keep the native Row's measurement and offsets whenever it fits. On a narrow
// surface, stack the actions instead of letting the spacer's row overflow.
class _TimeDialogActions extends Flex {
  const _TimeDialogActions({
    required this.hasModeToggle,
    required super.spacing,
    required super.children,
  }) : super(direction: Axis.horizontal);

  final bool hasModeToggle;

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderTimeDialogActions(
        hasModeToggle,
        spacing: spacing,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderTimeDialogActions).hasModeToggle = hasModeToggle;
  }
}

class _RenderTimeDialogActions extends RenderFlex {
  _RenderTimeDialogActions(
    this._hasModeToggle, {
    required super.spacing,
    required super.textDirection,
  }) : super(direction: Axis.horizontal);

  bool _hasModeToggle;
  set hasModeToggle(bool value) {
    if (_hasModeToggle == value) return;
    _hasModeToggle = value;
    markNeedsLayout();
  }

  bool _fits(BoxConstraints constraints) {
    var width = spacing * math.max(0, childCount - 1);
    RenderBox? child = firstChild;
    while (child != null) {
      final data = child.parentData! as FlexParentData;
      if ((data.flex ?? 0) == 0) {
        width += child.getMaxIntrinsicWidth(constraints.maxHeight);
      }
      child = data.nextSibling;
    }
    return width <= constraints.maxWidth;
  }

  Size _stack(BoxConstraints constraints, {required bool dry}) {
    final childConstraints = BoxConstraints(maxWidth: constraints.maxWidth);
    var height = 0.0;
    var count = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      final data = child.parentData! as FlexParentData;
      if ((data.flex ?? 0) > 0) {
        if (!dry) child.layout(BoxConstraints.tight(Size.zero));
      } else {
        final Size childSize;
        if (dry) {
          childSize = child.getDryLayout(childConstraints);
        } else {
          child.layout(childConstraints, parentUsesSize: true);
          childSize = child.size;
        }
        if (count > 0) height += spacing;
        if (!dry) {
          final atStart = _hasModeToggle && count == 0;
          final left = atStart == (textDirection == TextDirection.ltr);
          data.offset = Offset(
            left ? 0 : constraints.maxWidth - childSize.width,
            height,
          );
        }
        height += childSize.height;
        count++;
      }
      child = data.nextSibling;
    }
    return constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _fits(constraints)
      ? super.computeDryLayout(constraints)
      : _stack(constraints, dry: true);

  @override
  void performLayout() {
    if (_fits(constraints)) {
      super.performLayout();
    } else {
      size = _stack(constraints, dry: false);
    }
  }
}

/// Asks for a time in a dialog. Returns null when the user cancels.
///
/// [initialMode] is how the time is chosen at first. [is24Hour] follows the
/// device when null.
Future<({int hour, int minute})?> showExpressiveTimePicker({
  required BuildContext context,
  int initialHour = 0,
  int initialMinute = 0,
  bool? is24Hour,
  bool vibrant = false,
  ExpressiveTimePickerMode initialMode = ExpressiveTimePickerMode.dial,
  ExpressiveComponentThemeData? style,
  String? confirmLabel,
  String? dismissLabel,
}) {
  final strings = ExpressiveLocalizations.of(context);
  final hours24 = is24Hour ?? MediaQuery.alwaysUse24HourFormatOf(context);
  return showExpressiveDialog<({int hour, int minute})>(
    context: context,
    builder: (context) => _TimeDialog(
      initialHour: initialHour,
      initialMinute: initialMinute,
      is24Hour: hours24,
      vibrant: vibrant || initialMode == ExpressiveTimePickerMode.scroll,
      initialMode: initialMode,
      style: style,
      confirmLabel: confirmLabel ?? strings.ok,
      dismissLabel: dismissLabel ?? strings.cancel,
    ),
  );
}

// The dialog owns the controller, so that it goes with the dialog also when the
// page under it is taken away.
class _TimeDialog extends StatefulWidget {
  const _TimeDialog({
    required this.initialHour,
    required this.initialMinute,
    required this.is24Hour,
    required this.vibrant,
    required this.initialMode,
    required this.style,
    required this.confirmLabel,
    required this.dismissLabel,
  });
  final int initialHour, initialMinute;
  final bool is24Hour, vibrant;
  final ExpressiveTimePickerMode initialMode;
  final ExpressiveComponentThemeData? style;
  final String confirmLabel, dismissLabel;
  @override
  State<_TimeDialog> createState() => _TimeDialogState();
}

class _TimeDialogState extends State<_TimeDialog> {
  late final _controller = ExpressiveTimePickerController(
    hour: widget.initialHour,
    minute: widget.initialMinute,
    is24Hour: widget.is24Hour,
  );
  late var _mode = widget.initialMode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final vibrant = widget.vibrant;
    return ExpressiveTimePickerDialog(
      style: style,
      vibrant: vibrant,
      title: Text(
        _mode == ExpressiveTimePickerMode.input
            ? ExpressiveLocalizations.of(context).enterTime
            : ExpressiveLocalizations.of(context).selectTime,
      ),
      modeToggle: ExpressiveTimePickerModeToggle(
        mode: _mode,
        scroll: widget.initialMode == ExpressiveTimePickerMode.scroll,
        onChanged: (mode) => setState(() => _mode = mode),
      ),
      dismiss: ExpressiveTextButton(
        child: Text(widget.dismissLabel),
        onPressed: () => Navigator.of(context).pop(),
      ),
      confirm: ExpressiveTextButton(
        child: Text(widget.confirmLabel),
        onPressed: () =>
            Navigator.of(context)
                .pop((hour: _controller.hour, minute: _controller.minute)),
      ),
      child: switch (_mode) {
        ExpressiveTimePickerMode.dial => ExpressiveTimePicker(
          style: style,
          controller: _controller,
          vibrant: vibrant,
          layout: ExpressiveTimePickerLayout.vertical,
        ),
        ExpressiveTimePickerMode.input => ExpressiveTimeInput(
          style: style,
          controller: _controller,
          vibrant: vibrant,
        ),
        ExpressiveTimePickerMode.scroll => ExpressiveTimeScroll(
          style: style,
          controller: _controller,
        ),
      },
    );
  }
}

// A picker plate owns its padding, minimum size and shape. Its private controls
// keep role-specific geometry while sharing stateful paint and type overrides.
ExpressiveComponentThemeData _pickerControlStyle(
  ExpressiveComponentThemeData style,
) => ExpressiveComponentThemeData(
  backgroundColor: style.backgroundColor,
  foregroundColor: style.foregroundColor,
  outline: style.outline,
  overlayColor: style.overlayColor,
  side: style.side,
  textStyle: style.textStyle,
  iconSize: style.iconSize,
);

// Native picker plates were unclipped. Adding an anti-aliased rectangle clips
// the scroll fields' edge pixels twice; only an explicit outline needs a mask.
Clip _pickerPlateClip(
  BuildContext context,
  ExpressiveComponentThemeData style,
) => style.outlineIn(context.expressiveTheme, const <WidgetState>{}) != null
    ? Clip.antiAlias
    : Clip.none;

// The narrowest a calendar gets before it pans: a dialog's width in a 280dp
// window, the narrowest phone screen. Its seven days share what width there is.
const double _calendarMinimumWidth =
    280 - 2 * ExpressiveAlertDialogBehavior.padding;

// Calendar and clock layouts have a known minimum width. They pan inside a
// narrow surface instead of overlapping their actions or clipping their labels.
class _PickerViewport extends StatelessWidget {
  const _PickerViewport({
    required this.naturalWidth,
    required this.naturalHeight,
    required this.child,
    this.minimumWidth,
  });
  final double naturalWidth;
  final double naturalHeight;
  // A calendar's days and a clock's fields give way before the picker needs to
  // pan. In particular, the native 358dp gallery plate must not become a 360dp
  // canvas.
  final double? minimumWidth;
  final Widget child;
  @override
  Widget build(BuildContext context) => _PickerWidth(
    width: naturalWidth,
    height: naturalHeight,
    child: LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < (minimumWidth ?? naturalWidth)
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: naturalWidth, child: child),
            )
          : child,
    ),
  );
}

class _PickerWidth extends SingleChildRenderObjectWidget {
  const _PickerWidth({
    required this.width,
    required this.height,
    required super.child,
  });
  final double width;
  final double height;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPickerWidth(width, height);
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPickerWidth renderObject,
  ) {
    renderObject
      ..width = width
      ..height = height;
  }
}

class _RenderPickerWidth extends RenderProxyBox {
  _RenderPickerWidth(this._width, this._height);
  double _width;
  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _width;
  @override
  double computeMaxIntrinsicWidth(double height) => _width;
  @override
  double computeMinIntrinsicHeight(double width) => _height;
  @override
  double computeMaxIntrinsicHeight(double width) => _height;
}

/// The arrow to the month before.
IconData _monthBack(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? ExpressiveSymbols.keyboardArrowRight
    : ExpressiveSymbols.keyboardArrowLeft;

/// The arrow to the next month.
IconData _monthOn(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? ExpressiveSymbols.keyboardArrowLeft
    : ExpressiveSymbols.keyboardArrowRight;

// Keep fixed calendar cells stable, fitting only text that would cross their
// outline. Default-size labels that already fit retain their exact text scale.
class _PickerLabel extends StatelessWidget {
  const _PickerLabel(
    this.text, {
    this.shape,
    this.textAlign = TextAlign.start,
    this.singleLine = true,
    this.fitAs,
    this.margin = 0,
  });
  final String text;
  final ShapeBorder? shape;
  final TextAlign textAlign;
  final bool singleLine;

  /// The space at both sides of the text.
  final double margin;

  /// The longest text beside it, so that all get the same size.
  final String? fitAs;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final shape = this.shape;
      // A number or a period on its cell's container, centred by its capitals.
      final child = expressiveCapLabel(
        Text(
          text,
          textAlign: textAlign,
          maxLines: singleLine ? 1 : null,
          softWrap: singleLine ? false : null,
          overflow: singleLine ? TextOverflow.visible : null,
        ),
      );
      if (shape == null) return FittedBox(fit: BoxFit.scaleDown, child: child);
      Size measure(String text) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: DefaultTextStyle.of(context).style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final size = painter.size;
        painter.dispose();
        return size;
      }

      final own = measure(text);
      final widest = fitAs == null ? own : measure(fitAs!);
      final measured = Size(
        math.max(own.width, widest.width),
        math.max(own.height, widest.height),
      );
      final size = constraints.biggest;
      final bounds = Offset.zero & size;
      final direction = Directionality.of(context);
      // The native rounded outline has an exact Dart containment check.
      // Avoid repeated renderer path calls for every calendar number.
      final contains = switch (shape) {
        ExpressiveCornerBorder() =>
          shape
              .radiiOn(bounds, direction)
              .toRRect(bounds)
              .scaleRadii()
              .contains,
        RoundedRectangleBorder() =>
          shape.borderRadius
              .resolve(direction)
              .toRRect(bounds)
              .scaleRadii()
              .contains,
        _ => shape.getOuterPath(bounds, textDirection: direction).contains,
      };
      bool fits(double scale) {
        final rect = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: measured.width * scale + 2 * margin,
          height: measured.height * scale,
        ).deflate(.001);
        return [
          rect.topLeft,
          rect.topCenter,
          rect.topRight,
          rect.centerLeft,
          rect.centerRight,
          rect.bottomLeft,
          rect.bottomCenter,
          rect.bottomRight,
        ].every(contains);
      }

      var high = math.min(
        1.0,
        math.min(
          math.max(0.0, size.width - 2 * margin) / measured.width,
          size.height / measured.height,
        ),
      );
      if (!fits(high)) {
        var low = 0.0;
        for (var i = 0; i < 20; i++) {
          final middle = (low + high) / 2;
          if (fits(middle)) {
            low = middle;
          } else {
            high = middle;
          }
        }
        high = low;
      }
      if (high == 1) return Center(child: child);
      return Center(
        child: SizedBox(
          width: own.width * high,
          height: own.height * high,
          child: FittedBox(fit: BoxFit.contain, child: child),
        ),
      );
    },
  );
}

// A typed field uses ShapeDecoration's interior paint, as the native input did:
// it keeps an opaque border from blending twice with the fill at curved edges.
class _TimeInputPlate extends StatelessWidget {
  const _TimeInputPlate({
    required this.child,
    required this.shape,
    required this.color,
    required this.side,
    required this.states,
  });
  final Widget child;
  final OutlinedBorder shape;
  final Color color;
  final BorderSide side;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final style = _pickerControlStyle(theme.timePickerTheme);
    final outline = expressiveStyleOutline(style.outline, states);
    final side =
        expressiveStyleSide(style.side, states) ??
        this.side.copyWith(
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    final shape = this.shape.copyWith(side: side);
    final fill = Color.alphaBlend(
      style.overlayColor?.resolve(states) ?? expressiveTransparent,
      style.backgroundColor?.resolve(states) ?? color,
    );
    final customOutline =
        expressiveStyleSide(style.side, states) != null || outline != null;
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: customOutline
          ? ClipPath(
              clipper: ShapeBorderClipper(
                shape: shape,
                textDirection: Directionality.of(context),
              ),
              child: Padding(padding: shape.dimensions, child: child),
            )
          : child,
    );
  }
}

class _TimePlate extends StatelessWidget {
  const _TimePlate({required this.child, this.style});
  final Widget child;
  final ExpressiveComponentThemeData? style;
  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final merged = t.timePickerTheme.layeredUnder(style);
    return ExpressiveTheme(
      data: t.copyWith(timePickerTheme: merged),
      child: ExpressiveSurface(
        componentStyle: merged,
        shape: t.shapes.of(ExpressiveShapeKey.cornerNone),
        clipBehavior: _pickerPlateClip(context, merged),
        color: expressiveTransparent,
        child: child,
      ),
    );
  }
}

double _timeSelectorWidth({
  required bool vibrant,
  required bool horizontal,
  required bool is24Hour,
}) => vibrant
    ? (!horizontal && is24Hour
          ? ExpressiveTimePickerBehavior.vibrantFieldWidthPortrait
          : ExpressiveTimePickerBehavior.vibrantFieldWidth)
    // Compose's ClockDisplay reads `TimeSelectorContainerWidth` for every
    // non-vibrant layout; only the vibrant width widens in portrait 24h.
    : ExpressiveTimePickerTokens.timeSelectorContainerWidth;

// The hour and minute, [field] wide each in a picker [width] wide, give way on
// a narrow surface together, down to a touch target each: AM and PM stay in
// view beside them.
double _timeMinimumWidth(double width, {required double field}) =>
    width - 2 * (field - ExpressiveTimePickerBehavior.numberTarget);

double _timeDisplayWidth({
  required bool vibrant,
  required bool horizontal,
  required bool is24Hour,
}) {
  final field = _timeSelectorWidth(
    vibrant: vibrant,
    horizontal: horizontal,
    is24Hour: is24Hour,
  );
  return field * 2 +
      (vibrant
          ? ExpressiveTimePickerBehavior.vibrantSeparatorWidth
          : ExpressiveTimePickerBehavior.separatorWidth) +
      (is24Hour || horizontal
          ? 0
          : (vibrant
                ? ExpressiveTimePickerBehavior.vibrantPeriodToggleLargePadding +
                      ExpressiveTimePickerBehavior.vibrantPeriodToggleWidth
                : ExpressiveTimePickerBehavior.periodTogglePadding +
                      ExpressiveTimePickerTokens
                          .periodSelectorVerticalContainerWidth));
}

double _timeInputWidth({required bool vibrant, required bool is24Hour}) =>
    (vibrant
            ? ExpressiveTimePickerBehavior.vibrantFieldWidth
            : ExpressiveTimeInputTokens.timeFieldContainerWidth) *
        2 +
    (vibrant
        ? ExpressiveTimePickerBehavior.vibrantSeparatorWidth
        : ExpressiveTimePickerBehavior.separatorWidth) +
    (is24Hour
        ? 0
        : ExpressiveTimePickerBehavior.periodTogglePadding +
              (vibrant
                  ? ExpressiveTimePickerBehavior.vibrantPeriodToggleWidth
                  : ExpressiveTimeInputTokens.periodSelectorContainerWidth));

TextStyle _fitPickerFieldStyle(
  BuildContext context,
  TextStyle style,
  Size available, {
  String? text,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text ?? RawWidgetsLocalizations.of(context).formatDecimal(0) * 2,
      style: style,
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final factor = math.min(
    1.0,
    math.min(
      available.width / painter.width,
      available.height / painter.height,
    ),
  );
  painter.dispose();
  return factor < 1
      ? style.copyWith(fontSize: (style.fontSize ?? 1) * factor)
      : style;
}

double _timeSupportingHeight(BuildContext context) {
  final painter = TextPainter(
    text: TextSpan(
      text: '\n',
      style: context.expressiveTheme.type.of(
        ExpressiveTimeInputTokens.timeFieldSupportingTextFont,
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height =
      painter.height + ExpressiveTimePickerBehavior.supportingTextTop;
  painter.dispose();
  return height;
}

// ---------------------------------------------------------------------------
// The inline calendar
// ---------------------------------------------------------------------------

/// A calendar on a page, to choose a day, or with [ExpressiveCalendar.range] a
/// range. With another [unit] people choose whole weeks, months, quarters or
/// years.
///
/// The name of the month leads to the other months and years. The arrow keys
/// move by a day or a week, and Page Up and Page Down by a month.
///
/// ```dart
/// ExpressiveCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), value: day, onChanged: setDay)
/// ```
class ExpressiveCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const ExpressiveCalendar({
    required this.firstDate,
    required this.lastDate,
    this._value,
    this._onChanged,
    this.currentDate,
    this.selectableDayPredicate,
    this.initialMonth,
    this.unit = RawCalendarUnit.day,
    this.months = 1,
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : start = null,
       end = null,
       namedRanges = const [],
       _onRange = null,
       _range = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const ExpressiveCalendar.range({
    required this.firstDate,
    required this.lastDate,
    this.start,
    this.end,
    void Function(DateTime? start, DateTime? end)? onChanged,
    this.currentDate,
    this.selectableDayPredicate,
    this.initialMonth,
    this.unit = RawCalendarUnit.day,
    this.months = 1,
    this.namedRanges = const [],
    this.firstDayOfWeek,
    this.showWeekNumbers,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _onRange = onChanged,
       _value = null,
       _onChanged = null,
       _range = true;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; when null, every day can.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The month shown first; when null, the one that is chosen, or else of today.
  final DateTime? initialMonth;

  /// What people choose: days, or whole weeks, months, quarters or years.
  ///
  /// The value of a month is its first day, and a range of months ends on the
  /// last day of its last month.
  final RawCalendarUnit unit;

  /// How many months are side by side, or with months, quarters or years how
  /// many pages of them.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday];
  /// that of the app's language when null.
  final int? firstDayOfWeek;

  /// Whether the number of each week is beside it; when null, only where people
  /// choose weeks.
  final bool? showWeekNumbers;

  /// The first day of the range, or null.
  final DateTime? start;

  /// The last day of the range, or null.
  final DateTime? end;

  /// The focus node of the days; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of a day, over [ExpressiveThemeData.calendarTheme].
  ///
  /// A chosen day is `WidgetState.selected`. `side` is for today's ring, and
  /// `outline` for the band of a range. Uses only `backgroundColor`,
  /// `foregroundColor`, `outline`, `side`, `shape`, `corners`, `textStyle` and
  /// `borderRadius`.
  final ExpressiveComponentThemeData? style;

  final DateTime? _value;
  final ValueChanged<DateTime>? _onChanged;
  final void Function(DateTime? start, DateTime? end)? _onRange;
  final bool _range;

  @override
  State<ExpressiveCalendar> createState() => _ExpressiveCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<DateTime?>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)?>.has(
          'selectableDayPredicate',
          selectableDayPredicate,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime?>(
          'initialMonth',
          initialMonth,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
      ..add(
        FlagProperty(
          'showWeekNumbers',
          value: showWeekNumbers,
          ifTrue: 'week numbers',
          ifFalse: 'no week numbers',
        ),
      )
      ..add(DiagnosticsProperty<DateTime?>('start', start, defaultValue: null))
      ..add(DiagnosticsProperty<DateTime?>('end', end, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveCalendarState extends State<ExpressiveCalendar> {
  // A month's seven days.
  static const double _month =
      DateTime.daysPerWeek * ExpressiveDatePickerBehavior.cellSize;

  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    initialMonth: widget.initialMonth,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget._value,
    selectedRange: widget._range && widget.start != null
        ? RawDateRange(widget.start!, widget.end)
        : null,
    selectable: widget.selectableDayPredicate,
    currentDate: widget.currentDate,
  );

  @override
  void didUpdateWidget(ExpressiveCalendar old) {
    super.didUpdateWidget(old);
    final range = _controller.selectedRange;
    final changed = switch (widget._value) {
      // Another day of the month that is chosen changes nothing.
      _ when widget._range && widget.unit != RawCalendarUnit.day =>
        (widget.start != old.start || widget.end != old.end) &&
            (range?.start != widget.start || range?.end != widget.end),
      _ when widget._range =>
        range?.start != widget.start || range?.end != widget.end,
      final day? => !_controller.isSelected(day),
      null => _controller.selectedDate != null,
    };
    if (changed ||
        old.unit != widget.unit ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _numbersWeeks =>
      widget.showWeekNumbers ?? widget.unit == RawCalendarUnit.week;

  // The width of a page: seven days, and the numbers of their weeks.
  double get _width =>
      _month + (_numbersWeeks ? ExpressiveDatePickerBehavior.cellSize : 0);

  void _changed(DateTime day) {
    if (widget._range) {
      widget._onRange?.call(
        _controller.selectedRange?.start,
        _controller.selectedRange?.end,
      );
    } else {
      final day = _controller.selectedDate;
      if (day != null) widget._onChanged?.call(day);
    }
  }

  @override
  Widget build(BuildContext context) => widget.namedRanges.isEmpty
      ? _buildMonths(context)
      : LayoutBuilder(builder: _buildWithNamedRanges);

  // The ranges beside the months, or over them where they are too narrow.
  Widget _buildWithNamedRanges(BuildContext context, BoxConstraints box) {
    const gap = ExpressiveSpacing.s24;
    final months = widget.months;
    final width = months * _width + (months - 1) * gap;
    final beside = box.maxWidth >= _NamedRanges.width + gap + width;
    final list = _NamedRanges(
      controller: _controller,
      ranges: widget.namedRanges,
      months: months,
      firstDayOfWeek: widget.firstDayOfWeek,
      beside: beside,
      onChanged: (range) => _changed(range.end!),
    );
    return beside
        ? Row(
            mainAxisSize: MainAxisSize.min,
            // The first name on the line of the month's.
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: gap,
            children: <Widget>[
              SizedBox(width: _NamedRanges.width, child: list),
              Flexible(child: _buildMonths(context)),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ExpressiveSpacing.s4,
            children: <Widget>[list, _buildMonths(context)],
          );
  }

  Widget _buildMonths(BuildContext context) {
    final t = context.expressiveTheme;
    final colors = _DateColors.of(
      t,
      error: RawInputDecorator.isErrorOf(context),
    );
    final strings = ExpressiveLocalizations.of(context);
    final enabled = widget._range
        ? widget._onRange != null
        : widget._onChanged != null;
    return RawCalendarDatePicker(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstDayOfWeek ?? strings.firstDayOfWeek,
      showOutsideDays: false,
      showWeekNumbers: _numbersWeeks,
      // Where seven 48dp cells do not fit, a day keeps its 48dp cell and
      // overhangs its seventh, as the date picker's days do.
      minDayWidth: ExpressiveDatePickerBehavior.cellSize,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onChanged: enabled ? _changed : null,
      monthsBuilder: (context, months) => LayoutBuilder(
        builder: (context, box) {
          const gap = ExpressiveSpacing.s24;
          // Side by side at their own width; one under the other as wide as
          // there is room.
          final width = months.length > 1 && box.maxWidth >= 2 * _width + gap
              ? _width
              : box.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: ExpressiveSpacing.s16,
            children: <Widget>[
              for (final month in months) SizedBox(width: width, child: month),
            ],
          );
        },
      ),
      // The month's width is its grid's: the arrows stand on the columns of
      // the week's last two days. At large text a long month takes a second
      // line, and the row grows with it.
      headerBuilder: (context, header) {
        final showsDays = header.unit.index <= RawCalendarUnit.week.index;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: ExpressiveDatePickerBehavior.monthYearHeight,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: header.zoomOut == null
                        ? Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: ExpressiveSpacing.s12,
                            ),
                            child: Text(
                              header.label,
                              style: t.type.labelLarge.copyWith(
                                color: colors.navigation,
                              ),
                            ),
                          )
                        : _YearMenuButton(
                            label: header.label,
                            semanticLabel: header.label,
                            expanded: false,
                            color: colors.navigation,
                            onTap: header.zoomOut!,
                          ),
                  ),
                ),
                IconTheme.merge(
                  data: IconThemeData(color: colors.navigation),
                  child: _MonthArrows(
                    column:
                        constraints.maxWidth /
                        (DateTime.daysPerWeek +
                            (showsDays && _numbersWeeks ? 1 : 0)),
                    // Back over the first month, on over the last.
                    back: header.index == 0,
                    on: header.index == widget.months - 1,
                    previous: header.previous,
                    next: header.next,
                    previousLabel: showsDays ? null : header.previousLabel,
                    nextLabel: showsDays ? null : header.nextLabel,
                  ),
                ),
              ],
            ),
          ),
        );
      },
      weekdayBuilder: (context, weekday, label) => SizedBox(
        width: ExpressiveDatePickerBehavior.cellSize,
        height: ExpressiveDatePickerBehavior.cellSize,
        child: Center(
          child: Text(
            _weekdayLetter(context, weekday),
            style: t.type
                .of(ExpressiveDatePickerModalTokens.weekdaysLabelTextFont)
                .copyWith(color: colors.weekday),
          ),
        ),
      ),
      weekNumberBuilder: (context, week, label) => SizedBox.square(
        dimension: ExpressiveDatePickerBehavior.cellSize,
        child: Center(
          child: Text(
            label,
            style: t.type.labelMedium.copyWith(color: colors.weekday),
          ),
        ),
      ),
      weekBuilder: (context, week, states, days) =>
          _week(t, colors, week, states, days),
      dayBuilder: (context, day, states) => switch (day.unit) {
        RawCalendarUnit.day => _day(t, colors, day, states),
        RawCalendarUnit.week => _weekDay(t, colors, day),
        _ => _period(t, colors, day, states),
      },
    );
  }

  // The space over and under a day's container.
  static const double _inset =
      (ExpressiveDatePickerBehavior.cellSize -
          ExpressiveDatePickerModalTokens.dateContainerHeight) /
      2;

  ExpressivePartStyle _styleOf(
    ExpressiveThemeData t,
    RawCalendarDayDetails day,
    Set<WidgetState> states,
  ) => ExpressivePartStyle(t.calendarTheme, widget.style, {
    ...states,
    if (day.isChosen) WidgetState.selected,
    if (!day.enabled) WidgetState.disabled,
  });

  // Today's ring; a chosen day has none.
  BorderSide _ring(
    _DateColors colors,
    RawCalendarDayDetails day,
    ExpressivePartStyle own,
  ) => day.isToday && !day.isChosen
      ? own.side ??
            BorderSide(
              color: colors.todayBorder,
              width: ExpressiveDatePickerModalTokens
                  .dateTodayContainerOutlineWidth,
            )
      : BorderSide.none;

  // The circle of a day, or the longer container of a month or a week.
  Widget _container(
    ExpressiveThemeData t,
    _DateColors colors,
    RawCalendarDayDetails day,
    Set<WidgetState> states, {
    required Widget child,
  }) {
    final own = _styleOf(t, day, states);
    return ExpressiveStateContainer(
      states: states,
      // A style's shape or radius, else its corners over the day's circle.
      shape: expressiveOutline(
        t,
        own.layered,
        own.states,
        t.shapes.of(ExpressiveDatePickerModalTokens.dateContainerShape),
      ),
      color:
          own.background ??
          colors.dayContainer(selected: day.isChosen, enabled: day.enabled),
      contentColor: own.foreground ?? _ink(colors, day),
      side: day.unit == RawCalendarUnit.week
          ? BorderSide.none
          : _ring(colors, day, own),
      child: child,
    );
  }

  static Color _ink(_DateColors colors, RawCalendarDayDetails day) =>
      day.unit.index <= RawCalendarUnit.week.index || day.inRange
      ? colors.dayContent(
          today: day.isToday,
          selected: day.isChosen,
          inRange: day.inRange,
          enabled: day.enabled,
        )
      : colors.yearContent(
          current: day.isToday,
          selected: day.isChosen,
          enabled: day.enabled,
        );

  // A day's number on its container's middle, by its capitals.
  static Widget _number(
    ExpressiveThemeData t,
    RawCalendarDayDetails day,
    ExpressivePartStyle own, {
    Color? color,
  }) => Center(
    child: expressiveCapLabel(
      Text(
        day.label,
        style: t.type
            .of(ExpressiveDatePickerModalTokens.dateLabelTextFont)
            .merge(own.textStyle)
            .copyWith(color: color),
      ),
    ),
  );

  Widget _day(
    ExpressiveThemeData t,
    _DateColors colors,
    RawCalendarDayDetails day,
    Set<WidgetState> states,
  ) {
    final own = _styleOf(t, day, states);
    final rangeColor = own.outline ?? colors.rangeContainer;
    // The day a waiting start's preview ends on (the pointer's, or the
    // keyboard's): its band stops there with a finished end's round cap.
    final previewEnd = day.isPreviewEnd && !day.inRange;
    return SizedBox.square(
      dimension: ExpressiveDatePickerBehavior.cellSize,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (previewEnd && !day.isRangeStart)
            Positioned.fill(
              child: CustomPaint(
                painter: _PreviewEndPainter(
                  color: rangeColor.withValues(alpha: 0.5),
                  diameter: ExpressiveDatePickerModalTokens.dateContainerWidth,
                  ltr: Directionality.of(context) == TextDirection.ltr,
                ),
              ),
            )
          else if (!previewEnd)
            ?_band(day, rangeColor, inset: _inset),
          _container(
            t,
            colors,
            day,
            states,
            child: SizedBox.square(
              dimension: ExpressiveDatePickerModalTokens.dateContainerWidth,
              child: _number(t, day, own),
            ),
          ),
        ],
      ),
    );
  }

  // The band of a range behind [day]: from the middle of the first to that of
  // the last.
  static Widget? _band(
    RawCalendarDayDetails day,
    Color color, {
    required double inset,
  }) => !day.inBand || (day.isRangeStart && day.isRangeEnd)
      ? null
      : Positioned.fill(
          top: inset,
          bottom: inset,
          child: FractionallySizedBox(
            widthFactor: day.isRangeStart || day.isRangeEnd ? 0.5 : 1,
            alignment: day.isRangeStart
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            // Its edges on whole pixels, so that a week's band is one piece.
            child: ColoredBox(
              color: day.inRange ? color : color.withValues(alpha: 0.5),
              isAntiAlias: false,
            ),
          ),
        );

  // A month, a quarter or a year, as Material's date picker has its years.
  Widget _period(
    ExpressiveThemeData t,
    _DateColors colors,
    RawCalendarDayDetails day,
    Set<WidgetState> states,
  ) {
    final own = _styleOf(t, day, states);
    const gap = ExpressiveDatePickerBehavior.yearsVerticalSpacing / 2;
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        ?_band(day, own.outline ?? colors.rangeContainer, inset: gap),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: gap),
          child: _container(
            t,
            colors,
            day,
            states,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth:
                    ExpressiveDatePickerModalTokens.selectionYearContainerWidth,
                minHeight: ExpressiveDatePickerModalTokens
                    .selectionYearContainerHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ExpressiveSpacing.s4,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    day.label,
                    maxLines: 1,
                    softWrap: false,
                    style: t.type
                        .of(
                          ExpressiveDatePickerModalTokens
                              .selectionYearLabelTextFont,
                        )
                        .merge(own.textStyle),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // A day of a week that is chosen whole.
  Widget _weekDay(
    ExpressiveThemeData t,
    _DateColors colors,
    RawCalendarDayDetails day,
  ) {
    final own = _styleOf(t, day, const {});
    return SizedBox.square(
      dimension: ExpressiveDatePickerBehavior.cellSize,
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: t.shapes
                .of(ExpressiveDatePickerModalTokens.dateContainerShape)
                .copyWith(side: _ring(colors, day, own)),
          ),
          child: _number(
            t,
            day,
            own,
            color: own.foreground ?? _ink(colors, day),
          ),
        ),
      ),
    );
  }

  // What is round the [days] of a whole week.
  Widget _week(
    ExpressiveThemeData t,
    _DateColors colors,
    RawCalendarDayDetails week,
    Set<WidgetState> states,
    Widget days,
  ) => Stack(
    alignment: Alignment.center,
    children: <Widget>[
      if (week.inBand && !week.isChosen)
        Positioned.fill(
          top: _inset,
          bottom: _inset,
          child: ColoredBox(
            color: _styleOf(t, week, states).outline ?? colors.rangeContainer,
          ),
        ),
      Positioned.fill(
        top: _inset,
        bottom: _inset,
        child: _container(
          t,
          colors,
          week,
          states,
          child: const SizedBox.expand(),
        ),
      ),
      days,
    ],
  );
}

/// Paints the end of a range that isn't chosen yet.
class _PreviewEndPainter extends CustomPainter {
  const _PreviewEndPainter({
    required this.color,
    required this.diameter,
    required this.ltr,
  });

  final Color color;
  final double diameter;
  final bool ltr;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = diameter / 2;
    final band = ltr
        ? Rect.fromLTRB(0, centre.dy - r, centre.dx, centre.dy + r)
        : Rect.fromLTRB(centre.dx, centre.dy - r, size.width, centre.dy + r);
    final shape = Path.combine(
      PathOperation.union,
      // On past the day before's edge, and cut there on a whole pixel.
      Path()..addRect(
        Rect.fromLTRB(
          band.left - (ltr ? 1 : 0),
          band.top,
          band.right + (ltr ? 0 : 1),
          band.bottom,
        ),
      ),
      Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size, doAntiAlias: false)
      ..drawPath(shape, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_PreviewEndPainter old) =>
      old.color != color || old.diameter != diameter || old.ltr != ltr;
}
