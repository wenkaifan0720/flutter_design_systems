/// A calendar in the page, and a field for a range of days.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../component_themes.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../helpers/month_grid.dart';
import '../helpers/period_text.dart';
import '../helpers/range_box.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'chip.dart';
import 'form_field.dart';

// A range of days is ui_core's, exported with the picker so a screen names
// it without a Material import.
export 'package:ui_core/ui_core.dart'
    show RawCalendarUnit, RawDateRange, RawNamedDateRange;

// The list of ranges with a name beside the months.
const double _namedWidth = 152;

/// A calendar in the page for choosing a day. For a form row that opens one,
/// use a [MinimalDatePicker]; for a range of days, a [MinimalDateRangePicker].
///
/// With a [unit] the user chooses a whole week, month, quarter or year. Its value is
/// the first day.
///
/// It is one Tab stop; the arrow keys move by a day or a week, Page Up and Page
/// Down by a month. The name of the month opens the other months and years.
///
/// ```dart
/// MinimalCalendar(firstDate: DateTime(2026), lastDate: DateTime(2030), value: day, onChanged: setDay)
/// ```
class MinimalCalendar extends StatefulWidget {
  /// A calendar from [firstDate] to [lastDate].
  const MinimalCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.months = 1,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectable,
    this.style,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? value;

  /// Called with the day that is chosen; null only shows the days.
  final ValueChanged<DateTime>? onChanged;

  /// What is chosen: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// How many months it shows, side by side where there is room.
  final int months;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses the language's.
  final int? firstWeekday;

  /// Whether the number of each week stands beside it. Null shows them where weeks
  /// that begin on Monday are chosen.
  final bool? showWeekNumbers;

  /// Which days between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// The style of its days, over [MinimalComponentThemes.calendar];
  /// [WidgetState.selected] is the chosen one. `padding` is the space around
  /// the grid.
  ///
  /// Doesn't use `iconSize` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalCalendar> createState() => _MinimalCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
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
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalCalendarState extends State<MinimalCalendar> {
  late RawCalendarController _controller = _make();

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    unit: widget.unit,
    selectedDate: widget.value,
    currentDate: widget.currentDate,
    selectable: widget.onChanged == null ? (_) => false : widget.selectable,
  );

  @override
  void didUpdateWidget(MinimalCalendar old) {
    super.didUpdateWidget(old);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.unit != widget.unit ||
        old.selectable != widget.selectable ||
        (old.onChanged == null) != (widget.onChanged == null)) {
      _controller.dispose();
      _controller = _make();
      return;
    }
    final v = widget.value;
    if (v == null) {
      if (_controller.selectedDate != null) _controller.clear();
    } else if (!minimalIsSelected(_controller, v)) {
      _controller.select(v);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final styles = [widget.style, context.minimalTheme.components.calendar];
    final room = RawStyleOf(styles, const {}).paddingIn(context);
    final grid = MinimalMonthGrid(
      controller: _controller,
      months: widget.months,
      firstWeekday: widget.firstWeekday,
      showWeekNumbers: widget.showWeekNumbers,
      styles: styles,
      onChanged: (_) {
        final day = _controller.selectedDate;
        if (day != null) widget.onChanged?.call(day);
      },
    );
    return room == null ? grid : Padding(padding: room, child: grid);
  }
}

/// A field that shows a range of days, such as a stay, and opens a calendar to
/// choose it: the first press is the start, the second the end.
///
/// With a [unit] it is a range of whole weeks, months, quarters or years, such as
/// January to March. The value still has its first and its last day.
///
/// ```dart
/// MinimalDateRangePicker(labelText: 'Stay', firstDate: DateTime(2026), lastDate: DateTime(2030), value: stay, onChanged: setStay)
/// ```
class MinimalDateRangePicker extends StatefulWidget {
  /// A field for a range from [firstDate] to [lastDate].
  const MinimalDateRangePicker({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.value,
    this.onChanged,
    this.unit = RawCalendarUnit.day,
    this.labelText,
    this.hintText,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.selectable,
    this.namedRanges = const [],
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The chosen range; null shows [hintText].
  final RawDateRange? value;

  /// Called with the range when its end is chosen; null disables it.
  final ValueChanged<RawDateRange>? onChanged;

  /// What it is a range of: days, or whole weeks, months, quarters or years.
  final RawCalendarUnit unit;

  /// The label above it, also the name for a screen reader.
  final String? labelText;

  /// Shown while [value] is null; [MinimalLocalizations.choose] when null.
  final String? hintText;

  /// The day marked as today; null uses the device's date.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses the language's.
  final int? firstWeekday;

  /// Whether the number of each week stands beside it. Null shows them where weeks
  /// that begin on Monday are chosen.
  final bool? showWeekNumbers;

  /// Which days between [firstDate] and [lastDate] can be chosen; null for all.
  final bool Function(DateTime day)? selectable;

  /// Ranges that can be chosen by name, such as "Last 7 days". One that doesn't end
  /// with a [unit] is disabled.
  final List<RawNamedDateRange> namedRanges;

  /// Its style, over [MinimalComponentThemes.dateRangePicker]. The calendar
  /// uses [MinimalComponentThemes.calendar] instead.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  /// The error text under it. In a [MinimalFormField], give it to the field
  /// instead.
  final String? errorText;

  /// Whether the range is wrong: the border is red, without an error text.
  final bool invalid;

  @override
  State<MinimalDateRangePicker> createState() => _MinimalDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(
        DiagnosticsProperty<RawDateRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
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
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(DateTime day)>.has(
          'selectable',
          selectable,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'));
  }
}

class _MinimalDateRangePickerState extends State<MinimalDateRangePicker> {
  RawCalendarController _make() {
    final v = widget.value;
    return RawCalendarController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      unit: widget.unit,
      mode: RawCalendarMode.range,
      selectedRange: v,
      currentDate: widget.currentDate,
      selectable: widget.selectable,
    );
  }

  RawCalendarController? _open;

  @override
  void dispose() {
    _open?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final enabled = widget.onChanged != null;
    final value = widget.value;
    final label = widget.labelText;
    final text = value == null
        ? (widget.hintText ?? words.choose)
        : minimalRangeText(context, value, unit: widget.unit);
    final wrong =
        widget.invalid ||
        widget.errorText != null ||
        MinimalFieldErrorScope.of(context);

    final overlay = RawPopover(
      semanticLabel: label,
      // The calendar keeps its own width under a wide field, and opens where
      // its whole month fits: below while below holds it, else above; it
      // shrinks and scrolls only where neither side does.
      placement: const RawPopoverPlacement(
        gap: MinimalSpacing.s4,
        matchAnchorWidth: false,
        fit: RawPopoverFit.whole,
      ),
      onOpenChanged: (open) {
        if (!open) {
          final c = _open;
          WidgetsBinding.instance.addPostFrameCallback((_) => c?.dispose());
          _open = null;
        }
      },
      anchorBuilder: (context, anchor) => MinimalRangeBox(
        icon: LucideIcons.calendarRange,
        text: text,
        isUnset: value == null,
        semanticLabel: label == null ? text : '$label, $text',
        isOpen: anchor.isOpen,
        isWrong: wrong,
        styles: [widget.style, t.components.dateRangePicker],
        onPressed: enabled ? anchor.toggle : null,
      ),
      overlayBuilder: (context, info) {
        final controller = _open ??= _make();
        void take() {
          final r = controller.selectedRange;
          if (r != null && r.isComplete) {
            widget.onChanged?.call(r);
            info.close();
          }
        }

        final ranges = widget.namedRanges;
        final room = info.maxSize.width - 2 * MinimalSpacing.s16;
        final month = MinimalMonthGrid.widthOf(
          context,
          numbersWeeks: minimalNumbersWeeks(
            show: widget.showWeekNumbers,
            unit: widget.unit,
            firstWeekday: widget.firstWeekday ?? words.firstDayOfWeek,
          ),
        );
        const gap = MinimalMonthGrid.monthGap;
        final list = ranges.isEmpty ? 0.0 : _namedWidth + MinimalSpacing.s16;
        final months = room >= 2 * month + gap + list ? 2 : 1;
        final grid = MinimalMonthGrid(
          controller: controller,
          months: months,
          firstWeekday: widget.firstWeekday,
          showWeekNumbers: widget.showWeekNumbers,
          autofocus: true,
          styles: [t.components.calendar],
          onChanged: (_) => take(),
        );
        return minimalKitPresence(
          context,
          info,
          MinimalKitPanel(
            padding: const EdgeInsets.all(MinimalSpacing.s8),
            maxHeight: info.maxSize.height,
            child: SingleChildScrollView(
              primary: false,
              child: ranges.isEmpty
                  ? grid
                  : _NamedRanges(
                      controller: controller,
                      ranges: ranges,
                      months: months,
                      width: months * month + (months - 1) * gap,
                      beside: room >= month + list,
                      firstWeekday: widget.firstWeekday,
                      onChanged: take,
                      grid: grid,
                    ),
            ),
          ),
        );
      },
    );

    return minimalLabelledBox(
      context,
      labelText: label,
      errorText: widget.errorText,
      enabled: enabled,
      box: overlay,
    );
  }
}

/// The named ranges, beside the calendar or above it.
class _NamedRanges extends StatelessWidget {
  const _NamedRanges({
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.beside,
    required this.firstWeekday,
    required this.onChanged,
    required this.grid,
  });

  final RawCalendarController controller;
  final List<RawNamedDateRange> ranges;
  final int months;

  /// The width of the months.
  final double width;
  final bool beside;
  final int? firstWeekday;
  final VoidCallback onChanged;
  final Widget grid;

  @override
  Widget build(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    final list = RawNamedDateRanges(
      controller: controller,
      months: months,
      ranges: ranges,
      firstWeekday: firstWeekday ?? words.firstDayOfWeek,
      dayLabel: words.fullDate,
      onChanged: (_) => onChanged(),
      direction: beside ? Axis.vertical : Axis.horizontal,
      spacing: beside ? 0 : MinimalSpacing.s8,
      rangeBuilder: beside ? _row : _chip,
    );
    return beside
        ? Row(
            mainAxisSize: MainAxisSize.min,
            // The first name on the line of the month's.
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: MinimalSpacing.s16,
            children: [
              // Long names, or large ones, take some of the months' room.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: _namedWidth,
                  maxWidth: 1.5 * _namedWidth,
                ),
                child: list,
              ),
              Flexible(
                child: SizedBox(width: width, child: grid),
              ),
            ],
          )
        : SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s4,
              children: [list, grid],
            ),
          );
  }

  Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawTapTargetPadding(
        child: RawButton(
          focusNode: range.focusNode,
          onPressed: range.onPressed,
          selected: range.selected,
          semanticSelected: range.selected,
          mouseCursor: SystemMouseCursors.basic,
          builder: (context, states, _) => MinimalKitRow(
            states: states,
            label: Text(range.label),
            checked: range.selected,
            choosing: controller.selectedRange != null,
            ring: true,
          ),
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      MinimalChip(
        Text(range.label),
        selected: range.selected,
        onPressed: range.onPressed,
        focusNode: range.focusNode,
      );
}
