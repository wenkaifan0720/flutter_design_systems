/// Date, date range and time pickers with calendar, dial and text entry.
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
import 'icon_buttons.dart';
import 'menus.dart';
import 'overlays.dart';
import 'text_fields.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';
import 'text_editing.dart';

// ---------------------------------------------------------------------------
// The calendar.

/// [d] as a day, midnight local.
DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

/// Days in [month] of [year].
int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

/// Cells before the first of the month in a week starting on
/// [firstDayOfWeek] (`CalendarMonth.daysFromStartOfWeekToFirstOfMonth`).
int _leadingCells(int year, int month, int firstDayOfWeek) =>
    (DateTime(year, month).weekday - firstDayOfWeek + DateTime.daysPerWeek) %
    DateTime.daysPerWeek;

/// "March 2031": the year menu button's and the range list's month, in the
/// app's localizations ([RawWidgetsLocalizations.formatMonthYear]).
String _monthYear(BuildContext context, DateTime month) =>
    RawWidgetsLocalizations.of(context).formatMonthYear(month);

/// "Thursday, 12 March 2031": what a screen reader reads for a day, in the
/// app's localizations ([RawWidgetsLocalizations.formatFullDate]).
String _spokenDay(BuildContext context, DateTime d) =>
    RawWidgetsLocalizations.of(context).formatFullDate(d);

/// "20 Nov 2026": a picker's headline, in the reader's digits and month
/// text (Arabic's ٢٠ نوفمبر ٢٠٢٦), as its calendar's days and month are.
String _headlineDay(BuildContext context, DateTime d) {
  final words = RawWidgetsLocalizations.of(context);
  return '${words.formatDecimal(d.day)} ${words.formatShortMonth(d)} '
      '${words.formatYear(d)}';
}

/// "03/12/2031": a date as the input field holds it.
String _inputText(DateTime d) =>
    '${_two(d.month)}/${_two(d.day)}/${d.year.toString().padLeft(4, '0')}';

/// [d] as a docked field prints it: in English, the look's medium date with
/// the year (the look's own English date: 3 Oct 2026), which reads as one
/// day to every reader; in another language, that language's short date
/// ([RawWidgetsLocalizations.dateFieldPattern]) in its digits, as Material's
/// date field prints `formatCompactDate`. The year is the bare figure,
/// ungrouped: Japanese's 2026/9/18, not the year said on its own (2026年).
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

/// [v] in two Western digits: the date input's MM/DD/YYYY, which takes and
/// prints Western digits as Compose's `DateInputFormat` does.
String _two(int v) => v.toString().padLeft(2, '0');

/// [v] in two of the app's digits (07, Arabic's ٠٧): a time selector's,
/// a time field's and a scroll field's figure, as Compose writes them
/// (`toLocalString(minDigits = 2)`) and as
/// [RawTimeFormatting.formatMinute] writes a minute. An hour keeps its two
/// digits on the 12-hour clock too, where [RawTimeFormatting.formatHour]
/// writes one.
String _timeDigits(BuildContext context, int v) {
  final words = RawWidgetsLocalizations.of(context);
  final figure = words.formatDecimal(v);
  return v < 10 ? '${words.formatDecimal(0)}$figure' : figure;
}

/// [text]'s value when every character is a digit, Western or the app's
/// ([zero] is its 0: Arabic's ٠); else null. A time field takes either, as
/// [RawTimeField] does.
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

/// Which days a picker lets the user choose (Compose's `SelectableDates`
/// with the bounds the caller gives).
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

/// Compose's `DatePickerDefaults.colors()`, resolved.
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

  /// `DatePickerColors.dayContentColor`.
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

  /// `DatePickerColors.dayContainerColor`.
  Color dayContainer({required bool selected, required bool enabled}) =>
      selected
      ? (enabled ? selectedDayContainer : faded(selectedDayContainer))
      : selectedDayContainer.withValues(alpha: 0);

  /// `DatePickerColors.yearContentColor`.
  Color yearContent({
    required bool current,
    required bool selected,
    required bool enabled,
  }) => switch ((selected, current)) {
    (true, _) => enabled ? selectedYear : faded(selectedYear),
    (false, true) => enabled ? currentYear : faded(year),
    _ => enabled ? year : faded(year),
  };

  /// `DatePickerColors.yearContainerColor`.
  Color yearContainer({required bool selected, required bool enabled}) =>
      selected
      ? (enabled ? selectedYearContainer : faded(selectedYearContainer))
      : selectedYearContainer.withValues(alpha: 0);
}

// ---------------------------------------------------------------------------
// Spring scrolling.

/// Springs [position] to [target] on [spring]: a ballistic activity driven
/// by the spring's simulation, never a duration.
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

/// A page view's snapping, on a motion key's spring rather than the
/// framework's default.
class _SpringPagePhysics extends PageScrollPhysics {
  const _SpringPagePhysics(this._spring, {super.parent});

  final SpringDescription _spring;

  @override
  SpringDescription get spring => _spring;

  @override
  _SpringPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _SpringPagePhysics(_spring, parent: buildParent(ancestor));
}

/// Springs the pages of [controller] to [page] on [key]'s spring.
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

/// Which mode a date picker shows (Compose's `DisplayMode`).
enum ExpressiveDatePickerMode {
  /// The calendar.
  picker,

  /// The typed field.
  input,
}

/// Compose's `DatePicker`: a header (the [title], the headline showing the
/// selected date, the mode toggle), then the calendar — month navigation,
/// the weekday letters and the paged months, with the year grid behind the
/// month button — or, in [ExpressiveDatePickerMode.input], an outlined
/// field that takes MM/DD/YYYY.
///
/// [selected] is the chosen day; a tap on an enabled day (or a valid typed
/// date) calls [onChanged]. Days before [firstDate], after [lastDate], or
/// refused by `selectableDay` are disabled; the calendar spans [firstYear]
/// to [lastYear] (1900–2100 by default, `DatePickerDefaults.YearRange`).
/// `today` is outlined (the current day when null).
///
/// Laid out in place it is the picker alone on its container colour; raise
/// it in a dialog with [showExpressiveDatePicker], or dock it under a field
/// with [ExpressiveDockedDatePicker]. [showHeader] false drops the header
/// and the toggle (the docked form).
class ExpressiveDatePicker extends StatefulWidget {
  /// A date picker with [selected] chosen, reporting a choice through [onChanged].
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
    this.firstDayOfWeek,
    this.errorText,
    super.key,
  });

  /// The chosen day, or none.
  final DateTime? selected;

  /// Called with the day the user chooses.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen, if any.
  final DateTime? firstDate;

  /// The last day that can be chosen, if any.
  final DateTime? lastDate;

  /// Refuses days beyond the bounds (a closed weekday, a booked night).
  final bool Function(DateTime day)? selectableDayPredicate;

  /// The calendar's first year; 1900 when null.
  final int? firstYear;

  /// The calendar's last year; 2100 when null.
  final int? lastYear;

  /// The month shown first; [selected]'s (or [currentDate]'s) when null.
  final DateTime? initialMonth;

  /// The mode shown first.
  final ExpressiveDatePickerMode initialMode;

  /// Called when the user switches modes.
  final ValueChanged<ExpressiveDatePickerMode>? onModeChanged;

  /// The header's title; "Select date" ("Enter date" typing) when null.
  final Widget? title;

  /// The header's headline; the selected date (or "Selected date") when
  /// null.
  final Widget? headline;

  /// Whether the header (title, headline, toggle, divider) shows.
  final bool showHeader;

  /// Whether the header's mode toggle shows.
  final bool showModeToggle;

  /// The day outlined as today; the current day when null.
  final DateTime? currentDate;

  /// The weekday the calendar's weeks start on ([DateTime.monday] …
  /// [DateTime.sunday]); the locale's
  /// ([ExpressiveLocalizations.firstDayOfWeek]) when null.
  final int? firstDayOfWeek;

  /// Stateful visual overrides for the date picker.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// What is wrong, under the picker in the error colour, as an
  /// [ExpressiveFormField] writes it, and said with the picker as its hint.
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
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    if (errorText == null) return _built(context);
    // The field writes the message under the picker, said as its hint.
    return ExpressiveFormField(
      errorText: errorText,
      enabled: widget.onChanged != null,
      group: true,
      // The picker's group is heard as invalid.
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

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
    final typing = _mode == ExpressiveDatePickerMode.input;
    // Material's date picker header: 1.6x, 1.4x while a date is typed. Past
    // it the chosen date cut ("18 S…") at 300% text.
    final headerScale = typing ? 1.4 : 1.6;
    final sides = _PickerSides.maybeOf(context);
    final selected = widget.selected;
    final words = selected != null
        ? _headlineDay(context, selected)
        : typing
        ? ExpressiveLocalizations.of(context).enteredDate
        : ExpressiveLocalizations.of(context).selectedDate;
    final headline =
        widget.headline ??
        (sides == null ? Text(words) : _NarrowHeadline(words));
    final spoken = selected != null
        ? '${typing ? ExpressiveLocalizations.of(context).enteredDate : ExpressiveLocalizations.of(context).selectedDate}: '
              '${_spokenDay(context, selected)}'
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
      modeToggle: widget.showHeader && widget.showModeToggle
          ? _ModeToggle(
              mode: _mode,
              onChanged: _setMode,
              sideways: sides != null,
            )
          : null,
      headerMinHeight: ExpressiveDatePickerModalTokens.headerContainerHeight,
      child: _ModeSwitch(
        key: _content,
        mode: _mode,
        child: switch (_mode) {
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

/// `DateEntryContainer`: the header over the content, on the container
/// colour, at least `ExpressiveDatePickerModalTokens.containerWidth` wide where the
/// parent leaves space (Compose's `sizeIn(minWidth)`).
///
/// In a dialog laid sideways ([sides]) the header stands at its start, as in
/// Material's date picker in landscape.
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

/// Round a date picker in a dialog laid sideways, where the window is too
/// short for the header, the calendar and the actions to stand over one
/// another (a phone on its side): the picker puts its header at the start and
/// [actions] under its calendar, as Material's date picker does in landscape.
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

/// `HorizontalDivider`: a hairline in [color].
class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ExpressiveDividerTokens.thickness,
    child: ColoredBox(color: color),
  );
}

/// `DatePickerDefaults.DatePickerTitle` in its padding.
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

/// `DatePickerDefaults.DatePickerHeadline` in its padding: one line,
/// announced politely as it changes.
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

  /// The largest text scale the range headline takes (Material's
  /// `_kMaxRangeTextScaleFactor`, 1.3).
  static const double maxRangeTextScale = 1.3;
}

/// `DateRangePickerHeadline`'s row: start, a dash and end, spaced and
/// centred vertically. Where the two dates don't fit on one line, the end
/// date moves whole to the next line (the dash stays with the start), so a
/// date never breaks inside ("19 Sep / 2026"); a date wider than a whole
/// line still wraps rather than ellipsizing.
///
/// [sideways], the end stands under the start, both as large as the header's
/// width lets them be whole.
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

/// A headline of [words] in the narrow header of a picker laid sideways:
/// smaller where its widest word is wider than the header, as Flutter breaks
/// a word that a line cannot hold.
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

/// `DisplayModeToggleButton`: an icon button switching the mode.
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

/// `SwitchableDateEntryContent`'s transition, incoming half: the new mode
/// fades in on the default effects spring as it slides in on the default
/// spatial spring — from below into input, from the parallax offset above
/// back into the calendar.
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

/// `DatePickerContent`: the month navigation, the weekdays and the paged
/// months, with the year grid revealed over them.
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

  /// Whether it fills the height given to it, its weeks closing up to fit.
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

  /// The months and, over them, the year grid.
  final GlobalKey _yearsArea = GlobalKey();

  /// How much the year grid's foot is cut, so that it ends above what
  /// stands under the scroll it is in (a dialog's actions).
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

/// `AnimatedVisibility(expandVertically + fadeIn(0.6), shrinkVertically +
/// fadeOut)` for the year grid: it grows down from its top on the default
/// effects spring as it fades from 0.6 in (default effects) or out (fast
/// effects).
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

/// `MonthsNavigation`: the year menu button, then (unless the years are
/// open) the previous and next arrows.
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

/// The month arrows, each button centred on one of the week's last two
/// columns ([column] wide, a seventh of the grid), so they stand over its
/// last two days at every width; where a seventh is narrower than a button,
/// the two keep their size side by side.
class _MonthArrows extends StatelessWidget {
  const _MonthArrows({
    required this.column,
    required this.previous,
    required this.next,
  });

  final double column;
  final VoidCallback? previous;
  final VoidCallback? next;

  @override
  Widget build(BuildContext context) {
    final strings = ExpressiveLocalizations.of(context);
    final slot = math.max(column, ExpressiveDatePickerBehavior.cellSize);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: slot,
          child: Center(
            child: ExpressiveIconButton(
              Icon(_monthBack(context)),
              onPressed: previous,
              semanticLabel: strings.previousMonth,
              tooltip: strings.previousMonth,
            ),
          ),
        ),
        SizedBox(
          width: slot,
          child: Center(
            child: ExpressiveIconButton(
              Icon(_monthOn(context)),
              onPressed: next,
              semanticLabel: strings.nextMonth,
              tooltip: strings.nextMonth,
            ),
          ),
        ),
      ],
    );
  }
}

/// `YearPickerMenuButton`: a text button in the ambient content colour, on
/// the full corner, the month and year (in the navigation colour) then the
/// drop-down arrow (turned over while the years are open).
/// [label] on at most two lines, cut short with an ellipsis, never broken
/// inside a word: where its widest word is wider than a line it stands on
/// one line, as Flutter breaks a word that a line cannot hold.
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

/// The width of the widest word of [label] in [context]'s text style.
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
  });

  final String label;
  final bool expanded;
  final Color color;
  final VoidCallback onTap;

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

/// A weekday's letter, M3's narrow form (S M T W T F S): the first of the
/// app's short name for it. The date picker and the calendar head their
/// columns with it alike.
String _weekdayLetter(BuildContext context, int weekday) =>
    RawWidgetsLocalizations.of(context)
        .formatShortWeekday(weekday)
        .characters
        .first;

/// `WeekDays`: the weekday letters, one to each seventh of the width (a
/// 48dp cell and its share of the spare width, as `drawRangeBackground`
/// measures the days).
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

/// The span a range picker draws behind one month (`SelectedRangeInfo`):
/// grid coordinates of its first and last cells, and whether the span
/// starts and ends inside the month.
@immutable
class _RangeInfo {
  const _RangeInfo(this.start, this.end, this.firstIsStart, this.lastIsEnd);

  final (int, int) start;
  final (int, int) end;
  final bool firstIsStart;
  final bool lastIsEnd;

  /// `SelectedRangeInfo.calculateRangeInfo`.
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

/// `drawRangeBackground`, its cells as wide as [_dayCellWidth] has them.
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

/// The width a day's cell takes in a [column]: 48dp, overhanging a column a
/// little narrower (Compose's overlap). On a narrow phone a 48dp target would
/// reach over the next day's 40dp circle and take its taps: each day keeps to
/// its column there, as Material's day picker lays a week out.
double _dayCellWidth(double column) {
  const cell = ExpressiveDatePickerBehavior.cellSize;
  const clear = (cell + ExpressiveDatePickerModalTokens.dateContainerWidth) / 2;
  return column < clear ? column : cell;
}

/// `Month`: six rows of seven cells, each a seventh of the width (48dp and
/// its share of the spare width; narrower on a narrow window); a day in each
/// cell of the month, empty cells either side. [range] makes it a range month: [selected] and
/// [rangeEnd] both selected and the span drawn behind.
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

/// `Day`: a 40dp circle in its 48dp cell — `primary` when selected, an
/// outline for today, its number in the day's colour.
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

  /// The cell the day stands in: 48dp square, narrower on a narrow phone, lower
  /// on one that lies on its side.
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

/// `YearPicker`: three years a row, 16dp between rows, scrolled so the
/// displayed year sits on the second row.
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

/// `Year`: a 72 × 36dp year on the full corner, `primary` when displayed,
/// outlined when current.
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

/// Keeps digits only and lays them out as MM/DD/YYYY as they are typed
/// (Compose's `DateInputTransformation` + `DateOutputTransformation`).
class _DateFormatter extends TextInputFormatter {
  const _DateFormatter();

  /// Digits in MMDDYYYY.
  static const int digits = 8;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final all = newValue.text.replaceAll(RegExp(r'\D'), '');
    final kept = all.length > digits ? all.substring(0, digits) : all;
    final out = StringBuffer();
    for (var i = 0; i < kept.length; i++) {
      if (i == 2 || i == 4) out.write('/');
      out.write(kept[i]);
    }
    final text = out.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Parses MM/DD/YYYY and validates it (Compose's `DateInputValidator`): the
/// day, or the error to show (both null while it is incomplete).
(DateTime?, String?) _parseInput(
  String text,
  _Selectable selectable,
  ExpressiveLocalizations strings, {
  DateTime? rangeStart,
}) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.length < _DateFormatter.digits) return (null, null);
  final m = int.parse(digits.substring(0, 2));
  final d = int.parse(digits.substring(2, 4));
  final y = int.parse(digits.substring(4));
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

/// `DateInputTextField`: an outlined field that takes MM/DD/YYYY, reports a
/// valid date as it completes and shows the validation error under it.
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
    text: widget.initial == null ? '' : _inputText(widget.initial!),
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
      inputFormatters: const <TextInputFormatter>[_DateFormatter()],
      onChanged: _changed,
    ),
  );
}

/// `DateInputContent`: one field, padded as Compose pads it.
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
      validate: (text) =>
          _parseInput(text, selectable, ExpressiveLocalizations.of(context)),
    ),
  );
}

// ---------------------------------------------------------------------------
// The date range picker.

/// Compose's `DateRangePicker`: the header (title, the "start - end"
/// headline, the mode toggle), the weekday letters, then every month in a
/// scrolling list under its subhead, the chosen span drawn behind its days;
/// in input mode, a start and an end field side by side.
///
/// A tap sets the start; the next tap on or after it sets the end; a tap
/// before the start, or after a complete range, starts again
/// (`updateDateSelection`). [onChanged] reports the start and the end (null
/// until chosen).
///
/// The list fills the height its parent gives; unbounded, it shows seven
/// rows' worth.
class ExpressiveDateRangePicker extends StatefulWidget {
  /// A date range picker from [start] to [end], reporting a change through [onChanged].
  const ExpressiveDateRangePicker({
    this.style,
    this.start,
    this.end,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.selectableDayPredicate,
    this.firstYear,
    this.lastYear,
    this.initialMonth,
    this.initialMode = ExpressiveDatePickerMode.picker,
    this.title,
    this.showModeToggle = true,
    this.currentDate,
    this.firstDayOfWeek,
    this.errorText,
    super.key,
  });

  /// The range's first day, or none.
  final DateTime? start;

  /// The range's last day, or none.
  final DateTime? end;

  /// Called with the new start and end.
  final void Function(DateTime? start, DateTime? end)? onChanged;

  /// As [ExpressiveDatePicker.firstDate].
  final DateTime? firstDate;

  /// As [ExpressiveDatePicker.lastDate].
  final DateTime? lastDate;

  /// As [ExpressiveDatePicker.selectableDayPredicate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// As [ExpressiveDatePicker.firstYear].
  final int? firstYear;

  /// As [ExpressiveDatePicker.lastYear].
  final int? lastYear;

  /// The month scrolled to first; [start]'s (or [currentDate]'s) when null.
  final DateTime? initialMonth;

  /// The mode shown first.
  final ExpressiveDatePickerMode initialMode;

  /// The header's title; "Select dates" ("Enter dates" typing) when null.
  final Widget? title;

  /// Whether the header's mode toggle shows.
  final bool showModeToggle;

  /// As [ExpressiveDatePicker.currentDate].
  final DateTime? currentDate;

  /// As [ExpressiveDatePicker.firstDayOfWeek].
  final int? firstDayOfWeek;

  /// Stateful visual overrides for the date picker.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// What is wrong, under the picker in the error colour, as an
  /// [ExpressiveFormField] writes it, and said with the picker as its hint.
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

  DateTime get _today => _dayOf(widget.currentDate ?? DateTime.now());

  /// `updateDateSelection`.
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
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    if (errorText == null) return _built(context);
    // The field writes the message under the picker, said as its hint.
    return ExpressiveFormField(
      errorText: errorText,
      enabled: widget.onChanged != null,
      group: true,
      // The picker's group is heard as invalid.
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: Builder(builder: _built),
      ),
    );
  }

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
    final start = widget.start;
    final end = widget.end;
    final typing = _mode == ExpressiveDatePickerMode.input;
    final spoken =
        '${ExpressiveLocalizations.of(context).startDate}: ${start == null ? '-' : _spokenDay(context, start)}, '
        '${ExpressiveLocalizations.of(context).endDate}: ${end == null ? '-' : _spokenDay(context, end)}';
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
              : _headlineDay(context, start),
          end: end == null
              ? ExpressiveLocalizations.of(context).endDate
              : _headlineDay(context, end),
        ),
      ),
      modeToggle: widget.showModeToggle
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
        mode: _mode,
        child: switch (_mode) {
          ExpressiveDatePickerMode.picker => _RangeCalendar(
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
                    validate: (text) => _parseInput(
                      text,
                      selectable,
                      ExpressiveLocalizations.of(context),
                    ),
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
                      text,
                      selectable,
                      ExpressiveLocalizations.of(context),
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

/// `DateRangePickerContent` + `VerticalMonthsList`: the weekdays over the
/// scrolling months, each under its subhead.
class _RangeCalendar extends StatefulWidget {
  const _RangeCalendar({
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

// ---------------------------------------------------------------------------
// The docked date picker.

/// The docked date picker (Compose's docked sample): a read-only text field
/// of [kind] (filled, as [ExpressiveTextField] is, so a date sits among a
/// form's fields; Compose's sample draws it outlined) showing [value] as
/// the look's medium date with the year in English (the look's own English date:
/// 3 Oct 2026, never read as another day), the locale's short date in
/// another language (or as [format] prints it), whose tap (or calendar button)
/// raises the calendar in a popover beside it — below where it fits, else
/// above, never over the field — with no header and no toggle. A chosen day
/// is reported through [onChanged] and closes the popover; a tap outside,
/// Escape or the system back closes it too.
class ExpressiveDockedDatePicker extends StatefulWidget {
  /// A docked date picker showing [value] and reporting a choice through [onChanged].
  const ExpressiveDockedDatePicker({
    this.style,
    this.value,
    this.onChanged,
    this.label,
    this.firstDate,
    this.lastDate,
    this.selectableDayPredicate,
    this.currentDate,
    this.firstDayOfWeek,
    this.supportingText,
    this.format,
    this.kind = ExpressiveTextFieldKind.filled,
    this.errorText,
    super.key,
  });

  /// The chosen day, or none.
  final DateTime? value;

  /// How the read-only field prints [value]. When null, the look's medium
  /// date with the year in English (the look's own English date: "3 Oct 2026",
  /// which no reader takes for another day), and in another language the
  /// locale's short date ([RawWidgetsLocalizations.dateFieldPattern]) in its
  /// digits, as Material's date field.
  final String Function(DateTime day)? format;

  /// Called with the day the user chooses; disabled when null.
  final ValueChanged<DateTime>? onChanged;

  /// The field's label (the strings' `date` when null).
  final String? label;

  /// As [ExpressiveDatePicker.firstDate].
  final DateTime? firstDate;

  /// As [ExpressiveDatePicker.lastDate].
  final DateTime? lastDate;

  /// As [ExpressiveDatePicker.selectableDayPredicate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// As [ExpressiveDatePicker.currentDate].
  final DateTime? currentDate;

  /// As [ExpressiveDatePicker.firstDayOfWeek].
  final int? firstDayOfWeek;

  /// The line under the field.
  final String? supportingText;

  /// The field's container: filled (the default, as [ExpressiveTextField]
  /// is) or outlined (Compose's docked sample).
  final ExpressiveTextFieldKind kind;

  /// Stateful visual overrides for the date picker.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `borderRadius`, `maximumSize`, `fixedSize`,
  /// `elevation` and `shadows`. `maximumSize` and `fixedSize` don't apply: the
  /// month's grid of 48dp days sets its size.
  final ExpressiveComponentThemeData? style;

  /// What is wrong, under the field in the error colour: the field's
  /// outline and label take the error colour, as a text field's.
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
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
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

  String _shown(DateTime? day) =>
      day == null ? '' : widget.format?.call(day) ?? _fieldDate(context, day);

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
    } else if (old.format != widget.format) {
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
            builder: (context, update) => ExpressiveDatePicker(
              style: widget.style,
              selected: chosen,
              showHeader: false,
              showModeToggle: false,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              selectableDayPredicate: widget.selectableDayPredicate,
              currentDate: widget.currentDate,
              firstDayOfWeek: widget.firstDayOfWeek,
              onChanged: (d) {
                update(() => chosen = d);
                widget.onChanged?.call(d);
                ExpressivePopover.close(context);
              },
            ),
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
      hintText: ExpressiveLocalizations.of(context).datePattern,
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

/// A day and a time typed in one outlined field (M3's date input and time
/// input in one frame): the date's figures, then the clock's, the one the
/// keys are on in `primaryContainer`, the label over the field in
/// `primary` while it has focus, as a form field's. The calendar button at
/// its end docks the month (no header, no toggle) and the time under the
/// field; OK sets both at once, Cancel or Escape leaves the value as it was.
///
/// [onChanged] gets the moment once every figure is set, and null when one
/// is cleared. [initialTime] is the time the popover offers before one is
/// set (null leaves it to be typed).
///
/// ```dart
/// ExpressiveDateTimePicker(label: 'Call at', value: callAt, firstDate: DateTime(2026), lastDate: DateTime(2027), onChanged: (next) => setState(() => callAt = next))
/// ```
class ExpressiveDateTimePicker extends StatelessWidget {
  /// A date-time field showing [value].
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

  /// The moment; null while a figure is empty.
  final DateTime? value;

  /// Called with the moment typed or chosen; null when a figure is cleared.
  /// Disabled when null.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The label over the field, and its name.
  final String? label;

  /// The line under the field.
  final String? supportingText;

  /// What is wrong, under the field in the error colour: the outline and
  /// the label take the error colour.
  final String? errorText;

  /// The time the popover offers while [value] is null; null leaves it to
  /// be typed.
  final RawTimeOfDay? initialTime;

  /// As [ExpressiveDatePicker.currentDate].
  final DateTime? currentDate;

  /// As [ExpressiveDatePicker.selectableDayPredicate].
  final bool Function(DateTime day)? selectableDayPredicate;

  /// As [ExpressiveDatePicker.firstDayOfWeek].
  final int? firstDayOfWeek;

  /// Whether the clock runs to 24; null follows the platform.
  final bool? alwaysUse24HourFormat;

  /// Whether it takes the focus as it first shows, on its first figure.
  final bool autofocus;

  /// Stateful visual overrides for the field's frame.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  // The outlined frame round the figures; [trailing] at its end.
  ({
    RawDateFieldFrameBuilder frame,
    RawDateLiteralBuilder literal,
    RawDateSegmentBuilder segment,
  })
  _outlined(
    BuildContext context, {
    required bool enabled,
    required Widget trailing,
  }) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final figures = t.type.bodyLarge.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return (
      frame: (context, states, segments) => ExpressiveFieldFrame(
        states: {...states, if (errorText != null) WidgetState.error},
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

  Future<void> _show(BuildContext context) async {
    final strings = ExpressiveLocalizations.of(context);
    final raw = RawWidgetsLocalizations.of(context);
    DateTime? when;
    await showExpressivePopover(
      context,
      padding: EdgeInsets.zero,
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
              final time = _outlined(
                context,
                enabled: true,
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
    final field = _outlined(
      context,
      enabled: enabled,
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

// ---------------------------------------------------------------------------
// The date picker dialog.

/// Compose's `DatePickerDialog`: [child] (an [ExpressiveDatePicker] or an
/// [ExpressiveDateRangePicker]) on the picker's container — 360dp wide,
/// at most 568dp tall, the extra-large corner — over the [dismiss] and
/// [confirm] text buttons at its bottom end. On a window too short for it (a
/// phone on its side) the header stands beside the calendar, 496dp wide in all,
/// as Material's date picker does in landscape; where that is too narrow too,
/// the picker scrolls above the buttons.
class ExpressiveDatePickerDialog extends StatefulWidget {
  /// A dialog around [child] with [confirm] and an optional [dismiss] action.
  const ExpressiveDatePickerDialog({
    this.style,
    required this.child,
    required this.confirm,
    this.dismiss,
    super.key,
  });

  /// The picker.
  final Widget child;

  /// The confirm action (a text button, "OK").
  final Widget confirm;

  /// The dismiss action (a text button, "Cancel").
  final Widget? dismiss;

  /// Stateful visual overrides for the date picker.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
            : ExpressiveDatePickerModalTokens.containerWidth,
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

/// Raises an [ExpressiveDatePicker] in an [ExpressiveDatePickerDialog] and
/// resolves to the day confirmed with OK, or null when cancelled. The
/// choice is a draft until OK, which waits for one.
///
/// [style] reads only `backgroundColor`, `foregroundColor`, `outline`,
/// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
/// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
/// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
/// `backgroundBuilder` and `foregroundBuilder`.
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
          firstDayOfWeek: firstDayOfWeek,
        ),
      ),
    ),
  );
}

/// Raises an [ExpressiveDateRangePicker] in an [ExpressiveDatePickerDialog]
/// and resolves to the range confirmed with OK (OK waits for both ends), or
/// null when cancelled.
Future<({DateTime start, DateTime end})?> showExpressiveDateRangePicker({
  required BuildContext context,
  ExpressiveComponentThemeData? style,
  DateTime? initialStart,
  DateTime? initialEnd,
  DateTime? firstDate,
  DateTime? lastDate,
  bool Function(DateTime day)? selectableDay,
  String? title,
  DateTime? currentDate,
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
            title: title == null ? null : Text(title),
            currentDate: currentDate,
            firstDayOfWeek: firstDayOfWeek,
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Time: the state.

/// Which value a time picker's dial and fields edit (Compose's
/// `TimePickerSelectionMode`).
enum ExpressiveTimeSelection {
  /// The hour.
  hour,

  /// The minutes.
  minute,
}

const int _half = Duration.hoursPerDay ~/ 2;

/// Compose's `TimePickerState`: the time (hour 0–23, minute 0–59), the
/// clock it is shown on and which value is being edited. Every time picker,
/// time input and time scroll edits one; share it to switch between them
/// (a dialog's mode toggle does). Listen to it for changes.
class ExpressiveTimePickerController extends ChangeNotifier {
  /// A time picker controller at [hour] and [minute], on a 24-hour clock when `_is24Hour`.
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

  /// The hour, 0–23.
  int get hour => _hour;
  set hour(int value) {
    final v = value % Duration.hoursPerDay;
    if (v == _hour) return;
    _hour = v;
    notifyListeners();
  }

  /// The minute, 0–59.
  int get minute => _minute;
  set minute(int value) {
    final v = value % Duration.minutesPerHour;
    if (v == _minute) return;
    _minute = v;
    notifyListeners();
  }

  /// Whether the time shows on the 24-hour clock.
  bool get is24Hour => _is24Hour;
  set is24Hour(bool value) {
    if (value == _is24Hour) return;
    _is24Hour = value;
    notifyListeners();
  }

  /// The value being edited.
  ExpressiveTimeSelection get selection => _selection;
  set selection(ExpressiveTimeSelection value) {
    if (value == _selection) return;
    _selection = value;
    notifyListeners();
  }

  /// Whether the hour is in the afternoon (12–23).
  bool get isPm => _hour >= _half;

  /// The hour as the clock dial prints it: 0–23 on the 24-hour clock, else
  /// 1–12 (`hourForDisplay`).
  int get hourForDisplay {
    if (_is24Hour) return _hour;
    if (_hour % _half == 0) return _half;
    return isPm ? _hour - _half : _hour;
  }

  /// Sets the hour and minute at once.
  void setTime(int hour, int minute) {
    final h = hour % Duration.hoursPerDay;
    final m = minute % Duration.minutesPerHour;
    if (h == _hour && m == _minute) return;
    _hour = h;
    _minute = m;
    notifyListeners();
  }

  /// Switches to AM ([pm] false) or PM, keeping the clock-dial hour.
  void setPeriod({required bool pm}) {
    if (pm == isPm) return;
    hour = pm ? _hour + _half : _hour - _half;
  }

  /// Sets the hour from a clock-dial [value] (1–12, or 0–23 on the 24-hour
  /// clock), keeping the period.
  void setDisplayHour(int value) {
    hour = _is24Hour ? value : value % _half + (isPm ? _half : 0);
  }
}

/// How a time picker lays its fields and dial out (Compose's
/// `TimePickerLayoutType`).
enum ExpressiveTimePickerLayout {
  /// The fields above the dial (portrait).
  vertical,

  /// The fields beside the dial (landscape).
  horizontal,
}

/// Compose's `TimePickerColors`, resolved: `colors()` or `vibrantColors()`.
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

  /// The unselected period's outline (none when vibrant).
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

/// Compose's `TimePicker`: the hour and minute selectors and (on the
/// 12-hour clock) the AM/PM toggle, above the clock dial — or beside it in
/// [ExpressiveTimePickerLayout.horizontal]. A tap on a selector picks what
/// the dial edits; a tap or drag on the dial sets it, the selector
/// springing to the value, and a chosen hour moves on to the minutes.
///
/// [vibrant] is Material 3 Expressive's vibrant picker (Compose's
/// `TimePicker(shapes = …)` with `vibrantColors()`): taller fields on the
/// large corner, the dial on the lowest container.
class ExpressiveTimePicker extends StatelessWidget {
  /// A time picker editing [controller].
  const ExpressiveTimePicker({
    required this.controller,
    this.vibrant = false,
    this.layout,
    this.autoSwitchToMinute = true,
    this.style,
    this.errorText,
    super.key,
  });

  /// Stateful paint, geometry and type overrides.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The time it edits.
  final ExpressiveTimePickerController controller;

  /// Whether it is the vibrant picker.
  final bool vibrant;

  /// The layout; from the window's orientation when null (Compose's
  /// `TimePickerDefaults.layoutType()`).
  final ExpressiveTimePickerLayout? layout;

  /// Whether a chosen hour moves the dial on to the minutes (Compose turns
  /// it off for screen-reader use).
  final bool autoSwitchToMinute;

  /// What is wrong, under the picker in the error colour, as an
  /// [ExpressiveFormField] writes it, and said with the picker as its hint.
  final String? errorText;
  @override
  Widget build(BuildContext context) {
    final plate = _TimePlate(
      style: style,
      child: Builder(builder: _buildPicker),
    );
    final errorText = this.errorText;
    if (errorText == null) return plate;
    // The field writes the message under the picker, said as its hint.
    return ExpressiveFormField(
      errorText: errorText,
      group: true,
      // The picker's group is heard as invalid.
      child: Semantics(
        validationResult: SemanticsValidationResult.invalid,
        child: plate,
      ),
    );
  }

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

/// Round a time picker in a dialog laid sideways, where the window is too
/// short for the title, the fields, the dial and the actions to stand over one
/// another (a phone on its side): [title] and the fields stand at the start and
/// the dial, [dial] wide, beside them, as Material's time picker lays them out
/// in landscape.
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

/// `VerticalClockDisplay` / `HorizontalClockDisplay`: the two selectors
/// with the colon between them, and the AM/PM toggle beside (or under)
/// them on the 12-hour clock.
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

/// The spoken name of [number] on the dial or a field.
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

/// `TimeSelector`: an hour or minute field — a radio that picks what the
/// dial edits — its two digits in the selector type.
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

/// `DisplaySeparator`: the colon, centred in [width] × [height], lifted
/// [ExpressiveTimePickerBehavior.separatorLift].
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

/// `VerticalPeriodToggle` / `HorizontalPeriodToggle`, the updated toggle:
/// AM and PM as two toggle buttons [gap] apart, the checked one on
/// `primaryContainer`, its label bold, its corners springing from full to
/// 12dp while checked or pressed.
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

/// One period button's node, at least [touch] square, centred on the
/// button: Compose's `ToggleButton` is a toggleable `Surface`, which takes
/// `minimumInteractiveComponentSize()`, so its node reaches the minimum size though the
/// toggle draws each half shorter. The layout and the drawing keep the
/// halves' size; the node merges the button's own.
class _PeriodTarget extends SingleChildRenderObjectWidget {
  const _PeriodTarget({required this.touch, required super.child});

  /// The smallest node side; 0 where targets are shrunk.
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

/// `ToggleItem` (the updated toggle): Compose's `ToggleButton` with the
/// period colours and `ToggleButtonShapes(CircleShape, 12dp, 12dp)`.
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

/// [style] at bold weight, its variable axis too.
TextStyle _bold(TextStyle style) => style.copyWith(
  fontWeight: FontWeight.bold,
  fontVariations: <FontVariation>[
    for (final v in style.fontVariations ?? const <FontVariation>[])
      if (v.axis != 'wght') v,
    FontVariation.weight(FontWeight.bold.value.toDouble()),
  ],
);

/// The selector's handle radius.
const double _handleRadius =
    ExpressiveTimePickerTokens.clockDialSelectorHandleContainerSize / 2;

/// The dial's centre, from its top left.
const double _dialCentre =
    ExpressiveTimePickerTokens.clockDialContainerSize / 2;

/// `ClockFace`: the 256dp dial, its numbers on a circle (and a second,
/// inner circle for the 24-hour clock's afternoon hours), the selector — a
/// 48dp handle on a 2dp track from an 8dp centre — springing to the value
/// on the default spatial spring, the numbers under the handle in the
/// selected colour, and the hour and minute dials crossfading on the
/// default effects spring.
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

  /// The selector's screen angle (0 at three o'clock, clockwise).
  late final AnimationController _angle = AnimationController.unbounded(
    vsync: this,
    value: _targetAngle,
  );

  /// The crossfade between the hour and minute dials: 1 shows [_face].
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

  /// Springs the selector to the value along the shorter way round
  /// (`endValueForAnimation`).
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

  /// Sets the value at [local] (relative to the dial's top left): the
  /// nearest hour, the nearest minute (on a tap, the nearest five), the
  /// 24-hour clock's ring by the distance from the centre (`moveSelector`).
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

  /// The values on [face]'s outer circle and, for the 24-hour hours, the
  /// inner one.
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

  /// Sets the number chosen by keyboard or assistive technology.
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

  /// The selector's handle centre for the current angle.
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

/// `ClockFace`'s background and `drawSelector`'s handle, track and centre
/// dot (the numbers under the handle are drawn again above it, clipped to
/// it, in the selected colour).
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

/// Clips to the selector's handle.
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

/// Compose's `TimeInput`: the hour and minute as two fields — the one being
/// edited a text field taking two digits, the other a selector — with the
/// colon between them and the AM/PM toggle after them on the 12-hour clock.
/// An out-of-range value shows the field in the error colours with what
/// went wrong under it; two valid hour digits move on to the minutes.
class ExpressiveTimeInput extends StatelessWidget {
  /// A time input editing [controller].
  const ExpressiveTimeInput({
    required this.controller,
    this.vibrant = false,
    this.style,
    super.key,
  });

  /// Stateful paint, geometry and type overrides.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The time it edits.
  final ExpressiveTimePickerController controller;

  /// Whether it wears the vibrant fields (`TimeInput(shapes = …)`).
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

/// `TimePickerTextField`: while its value is being edited, a two-digit text
/// field on the focused container in an `outline` border (2dp while it has
/// the keyboard focus, 1dp otherwise); otherwise a
/// [_TimeSelector]. Under it (not on the vibrant fields, unless in error)
/// the supporting text, 7dp down, two lines tall.
/// Compose's `TimeInputTransformation` (`TimePicker.kt`) for one time
/// field: digits only (anything else reverts the edit), a digit typed into
/// a full field replaces its two digits (`isReplacingTwoDigits`), and an
/// edit that would leave more than two digits reverts and is rejected with
/// the platform's reject haptic (`TimeInputErrorHandler.onError`). A value
/// out of the hour's or minute's range is not rejected here: the field
/// shows it with its error text, as Compose does.
class _TimeDigitsFormatter extends TextInputFormatter {
  const _TimeDigitsFormatter(this.zero);

  /// The app's 0 (Arabic's ٠): its digits are taken beside Western ones.
  final String zero;

  /// `MaxValueForTextField`'s two digits.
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

/// `TimeInputErrorHandler.onError` (material3 `TimePicker.android.kt`):
/// `HapticFeedbackType.Reject`. Flutter's error notification haptic is the
/// same constant on Android (`HapticFeedbackConstants.REJECT`, the engine's
/// `PlatformPlugin`, API 30 and up) and the iOS error notification
/// (`UINotificationFeedbackGenerator`, `.error`) on iOS — each platform's
/// own reject. Compose's accompanying `FX_KEYPRESS_INVALID` click has no
/// Flutter counterpart and is not played.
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

  /// The value as the field writes it, in the app's digits.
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

/// Compose's `ScrollField`: a
/// vertically paged wheel of [itemCount] numbers that wraps around, each in a
/// row [ExpressiveScrollFieldBehavior.itemHeight] tall, the centred one selected and
/// its neighbours cut off at the field's edges —
/// drawn larger and in `onSurface` as it springs in, the others in
/// `outline` — on the lowest container with the large corner. A fling
/// snaps to a number, a tap on one springs it to the centre, the arrow keys
/// step it. A pointer, a drag or the keyboard's focus lays the `onSurface`
/// state layer on the container, and the keyboard's focus rings it.
/// [onChanged] reports the selected index.
class ExpressiveScrollField extends StatefulWidget {
  /// A wheel of [itemCount] numbers showing [value].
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

  /// Whether the wheel wraps round from its last item to its first: always,
  /// as Compose's does.
  final bool _looping;

  /// Whether the items are text, drawn in the title and headline type
  /// rather than the display type of numbers: never, for numbers.
  final bool _words;

  /// Stateful paint, geometry and type overrides.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The wheel's focus node; one is made when null.
  final FocusNode? focusNode;

  /// Whether the wheel takes focus when first built.
  final bool autofocus;

  /// How many numbers the wheel holds (0 … itemCount − 1).
  final int itemCount;

  /// The selected index.
  final int value;

  /// Called with the index the wheel settles on; disabled when null.
  final ValueChanged<int>? onChanged;

  /// What the wheel is called to assistive technology.
  final String? label;

  /// The number printed for an index; when null, the index in two of the
  /// app's digits (07, Arabic's ٠٧).
  final String Function(int index)? itemLabel;

  /// What a screen reader reads for an index; [itemLabel]'s when null.
  final String Function(int index)? spokenItem;

  /// The wheel's width; its parent's when null.
  final double? width;

  /// The wheel's height.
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
  /// Pages enough to feel endless (Compose's pager counts `Int.MAX_VALUE`;
  /// far fewer here, as fractional pages add up past the sliver's
  /// precision), a multiple of 12, 24 and 60 so both ends wrap evenly.
  static const int _pages = 1200;
  bool _focused = false;
  bool _hovered = false;
  bool _dragged = false;

  late int _page = _initialPage(widget.value);
  late PageController _controller = _make();

  /// Whether the keyboard drives: the ring shows for its focus alone, as
  /// ui_core's own parts show theirs (after a key, not after a press). Made
  /// with the wheel, not at its first focus: it hears which input came last
  /// from then on, the key that brings the focus too.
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
    return Semantics(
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

/// The wheel's focus ring: the M3 focus indicator, [thickness] in `secondary`
/// 2dp out from [shape], as ExpressiveStateContainer draws it.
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

/// `ScrollFieldDefaults.Item`: two digits, springing on the fast spatial
/// spring between `displayMedium` in `outline` and
/// `displayLargeEmphasized` in `onSurface` as it is selected.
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

  /// Words, not numbers: `titleLarge` springing to
  /// `headlineSmallEmphasized`.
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

/// Compose's `TimeScroll`: the hour and minute as two
/// [ExpressiveScrollField]s (100 × 120dp) with the colon between them and
/// the vibrant AM/PM toggle after them on the 12-hour clock.
class ExpressiveTimeScroll extends StatelessWidget {
  /// A time scroll editing [controller].
  const ExpressiveTimeScroll({required this.controller, this.style, super.key});

  /// Stateful paint, geometry and type overrides.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The time it edits.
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

/// Which mode a time picker dialog shows (Compose's
/// `TimePickerDisplayMode`).
enum ExpressiveTimePickerMode {
  /// The dial ([ExpressiveTimePicker]).
  dial,

  /// The typed fields ([ExpressiveTimeInput]).
  input,

  /// The scroll fields ([ExpressiveTimeScroll]).
  scroll,
}

/// `TimePickerDialogDefaults.DisplayModeToggle`: the icon button in a time
/// picker dialog's action row that switches between the dial (or, with
/// [scroll], the scroll fields) and typing.
class ExpressiveTimePickerModeToggle extends StatelessWidget {
  /// A toggle in [mode] that reports a switch through [onChanged].
  const ExpressiveTimePickerModeToggle({
    required this.mode,
    required this.onChanged,
    this.scroll = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The mode shown.
  final ExpressiveTimePickerMode mode;

  /// The toggle's focus node; one is made when null.
  final FocusNode? focusNode;

  /// Whether the toggle takes focus when first built.
  final bool autofocus;

  /// Called with the mode to switch to.
  final ValueChanged<ExpressiveTimePickerMode> onChanged;

  /// Whether the other mode is the scroll fields rather than the dial.
  final bool scroll;

  /// Visual overrides for the icon button.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

/// Compose's `TimePickerDialog` (and, [vibrant], `VibrantTimePickerDialog`):
/// [child] (a time picker, time input or time scroll) on the dialog's
/// container, the [title] above it (not on the vibrant dialog), and the
/// action row under it — the [modeToggle] at its start, then [dismiss] and
/// [confirm] at its end, 8dp apart. The dialog is as wide as its content
/// plus 24dp either side (12dp, vibrant), less on a narrow phone, where the
/// hour, the minute and the dial then share the width with AM and PM. On a
/// window too short for a time picker upright (a phone on its side) the title
/// and the fields stand beside the dial, whatever its layout, as Material's
/// time picker does in landscape.
class ExpressiveTimePickerDialog extends StatelessWidget {
  /// A time picker dialog around [child] with [confirm] and an optional [dismiss] action.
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

  /// Stateful paint, geometry and type overrides.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The time picker.
  final Widget child;

  /// The confirm action (a text button, "OK").
  final Widget confirm;

  /// The dismiss action (a text button, "Cancel").
  final Widget? dismiss;

  /// The title ("Select time"); none on the vibrant dialog.
  final Widget? title;

  /// The mode toggle at the action row's start.
  final Widget? modeToggle;

  /// Whether it is the vibrant dialog.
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

/// Raises a time picker in an [ExpressiveTimePickerDialog] and resolves to
/// the time confirmed with OK, or null when cancelled. [initialMode] picks
/// the mode (the dialog's toggle switches to typing and back); [vibrant]
/// the vibrant dialog (always so for the scroll mode); [is24Hour] follows
/// the platform's setting when null.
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
  final controller = ExpressiveTimePickerController(
    hour: initialHour,
    minute: initialMinute,
    is24Hour: is24Hour ?? MediaQuery.alwaysUse24HourFormatOf(context),
  );
  final scroll = initialMode == ExpressiveTimePickerMode.scroll;
  final isVibrant = vibrant || scroll;
  var mode = initialMode;
  return showExpressiveDialog<({int hour, int minute})>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => ExpressiveTimePickerDialog(
        style: style,
        vibrant: isVibrant,
        title: Text(
          mode == ExpressiveTimePickerMode.input
              ? ExpressiveLocalizations.of(context).enterTime
              : ExpressiveLocalizations.of(context).selectTime,
        ),
        modeToggle: ExpressiveTimePickerModeToggle(
          mode: mode,
          scroll: scroll,
          onChanged: (m) => update(() => mode = m),
        ),
        dismiss: ExpressiveTextButton(
          child: Text(dismissLabel ?? strings.cancel),
          onPressed: () => Navigator.of(context).pop(),
        ),
        confirm: ExpressiveTextButton(
          child: Text(confirmLabel ?? strings.ok),
          onPressed: () =>
              Navigator.of(context)
                  .pop((hour: controller.hour, minute: controller.minute)),
        ),
        child: switch (mode) {
          ExpressiveTimePickerMode.dial => ExpressiveTimePicker(
            style: style,
            controller: controller,
            vibrant: isVibrant,
            layout: ExpressiveTimePickerLayout.vertical,
          ),
          ExpressiveTimePickerMode.input => ExpressiveTimeInput(
            style: style,
            controller: controller,
            vibrant: isVibrant,
          ),
          ExpressiveTimePickerMode.scroll => ExpressiveTimeScroll(
            style: style,
            controller: controller,
          ),
        },
      ),
    ),
  ).whenComplete(controller.dispose);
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

/// The previous month's arrow: Compose's auto-mirrored KeyboardArrowLeft,
/// pointing back against the reading direction.
IconData _monthBack(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? ExpressiveSymbols.keyboardArrowRight
    : ExpressiveSymbols.keyboardArrowLeft;

/// The next month's arrow, pointing on with the reading direction.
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

  /// The space the text keeps inside [shape] at either side, where they
  /// shrink to fit it.
  final double margin;

  /// A sibling's widest text this one fits as, so a grid's labels shrink
  /// together (a month's 1 and 30 print at one size at large text).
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
  String text = '00',
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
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

/// A month calendar standing in the page (shadcn's `Calendar`; the date
/// picker's grid without its dialog): the month's name over its arrows,
/// the weekdays as the picker's (its letters, S M T W T F S, in its weekday
/// type) with the arrows over the last two, each day a 40dp circle in a
/// 48dp cell (overhanging its seventh where seven do not fit) — the chosen
/// day in `primary`, today ringed in `primary`, a range's days on its
/// `secondaryContainer` band. The keyboard is ui_core's
/// `RawCalendarDatePicker`: the arrows move a day or a week, Page Up and Down a
/// month, Home and End to the week's ends, Enter chooses; the keyboard's day
/// shows the focus state layer and ring. A pointer resting on a day while a
/// range has its start shows where the range would end.
///
/// [ExpressiveCalendar] chooses a day ([value]); [ExpressiveCalendar.range]
/// a start and an end. [months] lays that many months side by side.
///
/// ```dart
/// ExpressiveCalendar(firstDate: DateTime(2026), lastDate: DateTime(2027), value: day, onChanged: setDay)
/// ```
class ExpressiveCalendar extends StatefulWidget {
  /// A calendar choosing one day, [value].
  const ExpressiveCalendar({
    required this.firstDate,
    required this.lastDate,
    this._value,
    this._onChanged,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.firstDayOfWeek,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : start = null,
       end = null,
       _onRange = null,
       _range = false;

  /// A calendar choosing a range, [start] to [end].
  const ExpressiveCalendar.range({
    required this.firstDate,
    required this.lastDate,
    this.start,
    this.end,
    void Function(DateTime? start, DateTime? end)? onChanged,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.firstDayOfWeek,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _onRange = onChanged,
       _value = null,
       _onChanged = null,
       _range = true;

  /// The earliest day offered.
  final DateTime firstDate;

  /// The latest day offered.
  final DateTime lastDate;

  /// Today; the clock's when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; every day when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months stand side by side.
  final int months;

  /// The week's first day (`DateTime.monday` … `DateTime.sunday`); the
  /// locale's ([ExpressiveLocalizations.firstDayOfWeek]) when null.
  final int? firstDayOfWeek;

  /// A range's first day (range).
  final DateTime? start;

  /// A range's last day (range).
  final DateTime? end;

  /// The focus node of the days' grid; null lets the calendar keep its own.
  final FocusNode? focusNode;

  /// Whether the days' grid takes focus when first built.
  final bool autofocus;

  /// Stateful visual overrides before the calendar theme: each day's
  /// background, foreground, outline and text style (textStyle), resolved selected for a
  /// chosen day and disabled for one that can't be chosen; today's ring
  /// (side) and the range band (outline).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`, `side`,
  /// `shape`, `corners`, `textStyle` and `borderRadius`. `minimumSize`,
  /// `maximumSize` and `fixedSize` don't apply: the months' grids of 48dp days
  /// set its size. `iconSize` doesn't apply either: the month arrows are icon
  /// buttons, in the icon button theme.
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
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstDayOfWeek', firstDayOfWeek, defaultValue: null))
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
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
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
    final changed = widget._range
        ? range?.start != widget.start || range?.end != widget.end
        : _controller.selectedDate != widget._value;
    if (changed ||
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
  Widget build(BuildContext context) {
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
      // Where seven 48dp cells do not fit, a day keeps its 48dp cell and
      // overhangs its seventh, as the date picker's days do.
      minDayWidth: ExpressiveDatePickerBehavior.cellSize,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onChanged: enabled ? _changed : null,
      monthsBuilder: (context, months) => Wrap(
        spacing: ExpressiveSpacing.s24,
        runSpacing: ExpressiveSpacing.s16,
        children: months,
      ),
      // The month's width is its grid's: the arrows stand on the columns of
      // the week's last two days. At large text a long month takes a second
      // line, and the row grows with it.
      headerBuilder: (context, header) => ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: ExpressiveDatePickerBehavior.monthYearHeight,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: <Widget>[
              const SizedBox(width: ExpressiveSpacing.s12),
              Expanded(
                child: Text(
                  header.label,
                  style: t.type.labelLarge.copyWith(color: colors.navigation),
                ),
              ),
              IconTheme.merge(
                data: IconThemeData(color: colors.navigation),
                child: _MonthArrows(
                  column: constraints.maxWidth / DateTime.daysPerWeek,
                  previous: header.previous,
                  next: header.next,
                ),
              ),
            ],
          ),
        ),
      ),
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
      dayBuilder: (context, day, states) {
        final chosen = day.selected || day.isRangeStart || day.isRangeEnd;
        final band = day.inRange || day.inPreview;
        // The day a waiting start's preview ends on (the pointer's, or the
        // keyboard's): its band stops there with a finished end's round cap.
        final previewEnd = day.isPreviewEnd && !day.inRange;
        final ltr = Directionality.of(context) == TextDirection.ltr;
        final half = ExpressiveDatePickerBehavior.cellSize / 2;
        final inset =
            (ExpressiveDatePickerBehavior.cellSize -
                ExpressiveDatePickerModalTokens.dateContainerWidth) /
            2;
        final own = ExpressivePartStyle(t.calendarTheme, widget.style, {
          ...states,
          if (chosen) WidgetState.selected,
          if (!day.enabled) WidgetState.disabled,
        });
        final rangeColor = own.outline ?? colors.rangeContainer;
        final face = ExpressiveStateContainer(
          states: states,
          // A style's shape or radius, else its corners over the day's
          // circle.
          shape: expressiveOutline(
            t,
            own.layered,
            own.states,
            t.shapes.of(ExpressiveDatePickerModalTokens.dateContainerShape),
          ),
          color:
              own.background ??
              colors.dayContainer(selected: chosen, enabled: day.enabled),
          contentColor:
              own.foreground ??
              colors.dayContent(
                today: day.isToday,
                selected: chosen,
                inRange: day.inRange,
                enabled: day.enabled,
              ),
          side: day.isToday && !chosen
              ? own.side ??
                    BorderSide(
                      color: colors.todayBorder,
                      width: ExpressiveDatePickerModalTokens
                          .dateTodayContainerOutlineWidth,
                    )
              : BorderSide.none,
          child: SizedBox.square(
            dimension: ExpressiveDatePickerModalTokens.dateContainerWidth,
            // The day's number on its container's middle, by its capitals.
            child: Center(
              child: expressiveCapLabel(
                Text(
                  day.label,
                  style: t.type
                      .of(ExpressiveDatePickerModalTokens.dateLabelTextFont)
                      .merge(own.textStyle),
                ),
              ),
            ),
          ),
        );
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
                      diameter:
                          ExpressiveDatePickerModalTokens.dateContainerWidth,
                      ltr: ltr,
                    ),
                  ),
                )
              else if (band &&
                  !previewEnd &&
                  !(day.isRangeStart && day.isRangeEnd))
                Positioned(
                  top: inset,
                  bottom: inset,
                  left: (ltr ? day.isRangeStart : day.isRangeEnd) ? half : 0,
                  right: (ltr ? day.isRangeEnd : day.isRangeStart) ? half : 0,
                  child: ColoredBox(
                    color: day.inRange
                        ? rangeColor
                        : rangeColor.withValues(alpha: 0.5),
                  ),
                ),
              face,
            ],
          ),
        );
      },
    );
  }
}

/// A range preview's end, as one shape so its translucent tint is laid
/// once: the band from the cell's start edge to the day's centre, then the
/// day's own circle (a finished range's end), measured from the cell as laid
/// out (a day is wider than its circle where seven cells share the width).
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
      Path()..addRect(band),
      Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
    );
    canvas.drawPath(shape, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PreviewEndPainter old) =>
      old.color != color || old.diameter != diameter || old.ltr != ltr;
}
