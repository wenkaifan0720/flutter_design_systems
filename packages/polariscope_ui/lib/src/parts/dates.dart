import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'field.dart';
import '../material/merge.dart';

/// A span of days from [start] to [end], both included.
@immutable
class PolariscopeDateRange {
  /// The days from [start] to [end].
  const PolariscopeDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is PolariscopeDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PolariscopeDateRange($start, $end)';
}

/// A time of day, as [PolariscopeTimeField] holds it.
typedef PolariscopeTimeOfDay = RawTimeOfDay;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// A month of days to choose one from, or a span with
/// [PolariscopeCalendar.range]. The arrow keys move through the days, Page
/// Up and Page Down through the months; a screen reader hears each day's
/// full date and whether it is chosen.
///
/// The chosen day is printed in the key ink; the day under the keyboard or
/// the finger takes the stress.
///
/// {@category Inputs}
class PolariscopeCalendar extends StatefulWidget {
  /// A calendar choosing one day between [firstDate] and [lastDate].
  const PolariscopeCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
  }) : selectedRange = null,
       onRangeChanged = null,
       months = 1,
       _range = false;

  /// A calendar choosing a span of days, over [months] months side by side.
  const PolariscopeCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.autofocus = false,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The chosen day.
  final DateTime? selectedDate;

  /// Called with the day chosen; null disables the calendar.
  final ValueChanged<DateTime>? onDateChanged;

  /// The chosen span.
  final PolariscopeDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null disables the
  /// calendar.
  final ValueChanged<PolariscopeDateRange>? onRangeChanged;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months show side by side.
  final int months;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  final bool _range;

  @override
  State<PolariscopeCalendar> createState() => _CalendarState();
}

class _CalendarState extends State<PolariscopeCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: switch (widget.selectedRange) {
      final r? => RawDateRange(r.start, r.end),
      null => null,
    },
    currentDate: widget.currentDate,
    selectable: (d) =>
        _enabled && (widget.selectableDayPredicate?.call(d) ?? true),
  );

  @override
  void didUpdateWidget(PolariscopeCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _day(widget.selectedDate!) != _controller.selectedDate;
    if (rebuilt || moved) {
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
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    final r = _controller.selectedRange;
    if (r != null && r.end != null) {
      widget.onRangeChanged?.call(
        PolariscopeDateRange(start: r.start, end: r.end!),
      );
    }
  }

  @override
  Widget build(BuildContext context) => _CalendarFace(
    controller: _controller,
    range: widget._range,
    months: widget.months,
    autofocus: widget.autofocus,
    onChanged: _changed,
  );
}

/// The calendar's face over [controller]: a [PolariscopeCalendar]'s and a
/// date and time picker's.
class _CalendarFace extends StatelessWidget {
  const _CalendarFace({
    required this.controller,
    required this.range,
    this.months = 1,
    this.autofocus = false,
    this.onChanged,
  });

  /// The calendar.
  final RawCalendarController controller;

  /// Whether it chooses a span.
  final bool range;

  /// How many months show.
  final int months;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Called with each day chosen.
  final ValueChanged<DateTime>? onChanged;

  /// A day's cell at the given text size: room for two figures and the
  /// printed disc round them.
  static double cellOf(BuildContext context) => math.max(
    40,
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(14) + 24,
  );

  @override
  Widget build(BuildContext context) =>
      // A month is seven cells wide whatever the text size: past 130% the
      // figures stop growing, as Material's and Cupertino's do.
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(builder: _build),
      );

  int _index(DateTime month) {
    final first = controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  bool _isFirst(DateTime month) => _index(month) <= 0;

  bool _isLast(DateTime month) => _index(month) >= months - 1;

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final cell = cellOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: months * cell * 7 + (months - 1) * 24,
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        minDayWidth: cell,
        headerBuilder: (context, header) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Text(
                    header.label,
                    style: theme.textTheme.body.copyWith(
                      color: c.ink,
                      fontVariations: const [FontVariation.weight(600)],
                    ),
                  ),
                ),
              ),
              // Months side by side share one pair of arrows: back on the
              // first, on on the last.
              if (_isFirst(header.month))
                PolariscopeIconButton(
                  flat: true,
                  small: true,
                  onPressed: header.previous,
                  semanticLabel: words.previousMonthTooltip,
                  icon: const PolariscopeIcon(PolariscopeIcons.chevronStart),
                ),
              if (_isFirst(header.month) && _isLast(header.month)) const Gap(4),
              if (_isLast(header.month))
                PolariscopeIconButton(
                  flat: true,
                  small: true,
                  onPressed: header.next,
                  semanticLabel: words.nextMonthTooltip,
                  icon: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
                ),
            ],
          ),
        ),
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.caption.copyWith(color: c.inkSoft),
            ),
          ),
        ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, m) in list.indexed) ...[
              if (i > 0) const Gap(24),
              Expanded(child: m),
            ],
          ],
        ),
        dayBuilder: (context, day, states) => _Day(
          day: day,
          states: states,
          cell: cell,
          finished: switch (controller.selectedRange) {
            final r? => range && r.end != null && r.start != r.end,
            null => false,
          },
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.states,
    required this.cell,
    required this.finished,
  });

  final RawCalendarDayDetails day;
  final Set<WidgetState> states;
  final double cell;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final printed =
        day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;
    final d = cell - 4;
    final band =
        (day.inRange || day.inPreview) && !(day.isRangeStart && !finished);
    final ink = !day.enabled
        ? c.inkFaint
        : printed
        ? c.onKey
        : day.inMonth
        ? c.ink
        : c.inkSoft;
    return SizedBox(
      height: cell,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (band || ((day.isRangeStart || day.isRangeEnd) && finished))
            Positioned.fill(
              child: _Band(
                // A span's band runs between its ends' centres.
                from: day.isRangeStart ? 0.5 : 0,
                to: day.isRangeEnd || day.isPreviewEnd ? 0.5 : 1,
                rtl: rtl,
                inset: (cell - d) / 2,
                preview: day.inPreview && !day.inRange,
              ),
            ),
          // The day is a round piece of the plastic: loaded under the
          // pointer, harder under a press, tinted while the grid holds the
          // keyboard's focus (the calendar marks the day focused then; the
          // roving day alone is not a focus), printed when chosen.
          SizedBox.square(
            dimension: d,
            child: MouldedItem(
              states: {...states, if (!day.enabled) WidgetState.disabled},
              selected: printed,
              circle: true,
              inset: 0,
              // The number keeps a halo of the day's plastic (of the print's
              // ink when chosen), readable over the rings.
              child: Center(
                child: relieved(
                  Text('${day.date.day}'),
                  theme.textTheme.body.copyWith(
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontVariations: [FontVariation.weight(printed ? 620 : 480)],
                  ),
                ),
              ),
            ),
          ),
          // Today: a dot printed under the number, in the words' ink (on a
          // chosen day, the print's), never a ring round the day. It keeps inside the day's round piece and a
          // range band's flat middle, clear of their stressed edges.
          if (day.isToday)
            IgnorePointer(
              child: Transform.translate(
                offset: Offset(0, d * 0.31),
                child: _TodayDot(
                  size: (d * 0.12).clamp(4.0, 7.0),
                  color: printed ? c.onKey : (day.enabled ? c.ink : c.inkFaint),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Today's mark: a printed dot.
class _TodayDot extends StatelessWidget {
  const _TodayDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _DotPainter(color));
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.shortestSide / 2,
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// A day's share of a range's band: a moulded strip run through the days,
/// its edges carrying the stress frozen in at moulding, its ends round under
/// the range's printed ends. Each day draws its share of one strip, its own
/// ends out of sight beyond the day, so the strip runs on unbroken. A
/// preview (the end not yet picked) carries half the stress.
class _Band extends StatelessWidget {
  const _Band({
    required this.from,
    required this.to,
    required this.rtl,
    required this.inset,
    required this.preview,
  });

  /// Where the band starts and ends across the day, 0 to 1 in reading
  /// order.
  final double from;
  final double to;
  final bool rtl;
  final double inset;
  final bool preview;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight - 2 * inset;
      final a = rtl ? 1 - to : from;
      final b = rtl ? 1 - from : to;
      return ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: a > 0 ? a * w - h / 2 : -w,
              right: b < 1 ? (1 - b) * w - h / 2 : -w,
              top: inset,
              bottom: inset,
              child: PolariscopeSurface(
                optics: opticsOf(context),
                mould: Mould(
                  ground: groundOf(context),
                  radius: h / 2,
                  residual: preview ? 0.5 : 1,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// A field's window that opens a picker: the value, or a hint, and a
/// glyph at its end.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.anchor,
    required this.enabled,
    required this.error,
    required this.glyph,
    this.text,
    this.spoken,
    this.hint,
    this.focusNode,
    this.kind,
    this.merge,
  });

  final RawOverlayAnchor anchor;
  final bool enabled;
  final bool error;
  final PolariscopeIconData glyph;
  final String? text;
  final String? spoken;
  final String? hint;
  final FocusNode? focusNode;
  final Object? kind;
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    // Its frame names it by the field's label, with the help or error as
    // its hint; the button says only its value.
    return RawButton(
      focusNode: focusNode,
      onPressed: enabled ? anchor.toggle : null,
      expanded: anchor.isOpen,
      semanticValue: spoken ?? text,
      isError: error,
      builder: (context, states, _) => FieldWindow(
        kind: kind,
        merge: merge,
        focused: focusedIn(states) || anchor.isOpen,
        enabled: enabled,
        error: error,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            error ? kFieldNotchRoom : 14,
            12,
            12,
            12,
          ),
          child: Row(
            children: [
              Expanded(
                // A value is heard once, in full, as the button's value.
                child: ExcludeSemantics(
                  excluding: text != null,
                  child: ReliefText(
                    text ?? hint ?? '',
                    maxLines: text == null ? 1 : null,
                    overflow: text == null ? TextOverflow.ellipsis : null,
                    style: theme.textTheme.body.copyWith(
                      color: !enabled
                          ? c.annealedInk
                          : text == null
                          ? c.inkSoft
                          : c.ink,
                    ),
                  ),
                ),
              ),
              const Gap(8),
              PolariscopeIcon(
                glyph,
                size: 20,
                color: enabled ? c.inkSoft : c.annealedInk,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The plate a picker opens on, under its field. Where neither side of
/// the field holds it, it keeps to the room there and scrolls.
Widget _pickerPlate(RawPopoverInfo info, Widget child) =>
    PolariscopeMenuSurface(
      animation: info.animation,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: info.maxSize.width,
          maxHeight: info.maxSize.height,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      ),
    );

// A calendar keeps its own width (seven days, or two months of them) and
// its whole height, taking the other side of its field when it must.
const RawPopoverPlacement _placement = RawPopoverPlacement(
  gap: 6,
  align: RawPopoverAlign.start,
  fit: RawPopoverFit.whole,
  matchAnchorWidth: false,
);

/// A field that opens a calendar to choose a day.
///
/// {@category Inputs}
class PolariscopeDatePicker extends StatelessWidget {
  /// A field holding [value], one of the days from [firstDate] to
  /// [lastDate].
  const PolariscopeDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.clearable = false,
    this.focusNode,
    this.merge,
  });

  /// The chosen day.
  final DateTime? value;

  /// Called with the day chosen, or null when cleared; null disables it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words over it.
  final String? label;

  /// Shown while no day is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the calendar offers a key to clear the day.
  final bool clearable;

  /// Its focus.
  final FocusNode? focusNode;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      window: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDatePicker,
          merge: merge,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null ? null : words.formatMediumDate(v),
          spoken: v == null ? null : words.formatFullDate(v),
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PolariscopeCalendar(
                firstDate: firstDate,
                lastDate: lastDate,
                selectedDate: v,
                currentDate: currentDate,
                selectableDayPredicate: selectableDayPredicate,
                autofocus: true,
                onDateChanged: (day) {
                  info.close();
                  change?.call(day);
                },
              ),
              if (clearable && v != null)
                PolariscopeButton.text(
                  onPressed: () {
                    info.close();
                    change?.call(null);
                  },
                  child: Text(words.clearButtonTooltip),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A field that opens a calendar to choose a span of days: the first tap
/// takes the start, the second the end.
///
/// {@category Inputs}
class PolariscopeDateRangePicker extends StatelessWidget {
  /// A field holding [value], a span of the days from [firstDate] to
  /// [lastDate].
  const PolariscopeDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.focusNode,
    this.merge,
  });

  /// The chosen span.
  final PolariscopeDateRange? value;

  /// Called with the span chosen; null disables it.
  final ValueChanged<PolariscopeDateRange>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words over it.
  final String? label;

  /// Shown while no span is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Its focus.
  final FocusNode? focusNode;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final v = value;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      window: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDateRangePicker,
          merge: merge,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null
              ? null
              : '${words.formatMediumDate(v.start)} – '
                    '${words.formatMediumDate(v.end)}',
          spoken: v == null
              ? null
              : '${words.dateRangeStartLabel} ${words.formatFullDate(v.start)}'
                    '${words.listSeparator}${words.dateRangeEndLabel} '
                    '${words.formatFullDate(v.end)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          PolariscopeCalendar.range(
            firstDate: firstDate,
            lastDate: lastDate,
            selectedRange: v,
            currentDate: currentDate,
            // Two months side by side where the window has room.
            months: info.maxSize.width >= 2 * 7 * 44 + 24 + 24 ? 2 : 1,
            autofocus: true,
            onRangeChanged: (r) {
              info.close();
              change?.call(r);
            },
          ),
        ),
      ),
    );
  }
}

Widget _segment(
  BuildContext context,
  RawDateSegmentDetails segment, {
  required bool enabled,
}) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  final focused = focusedIn(segment.states);
  final highlight = focused
      ? c.selection.withValues(alpha: c.selection.a * 2.4)
      : null;
  final pane = Relief.maybeOf(context);
  Widget words = Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
    child: ReliefText(
      segment.text,
      style: theme.textTheme.body.copyWith(
        color: !enabled
            ? c.annealedInk
            : segment.isPlaceholder
            ? c.inkSoft
            : c.ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
  if (highlight != null && pane != null) {
    words = Relief(ground: Color.alphaBlend(highlight, pane), child: words);
  }
  return DecoratedBox(
    decoration: BoxDecoration(
      color: highlight,
      borderRadius: BorderRadius.circular(6),
    ),
    child: words,
  );
}

Widget _literal(BuildContext context, String literal, bool enabled) {
  final theme = PolariscopeTheme.of(context);
  final c = theme.colors;
  return ReliefText(
    literal,
    style: theme.textTheme.body.copyWith(
      color: enabled ? c.inkSoft : c.annealedInk,
    ),
  );
}

Widget _segmentWindow(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  required bool enabled,
  required bool error,
  required PolariscopeIconData glyph,
  Object? kind,
  PolariscopeMerge? merge,
}) {
  final c = PolariscopeTheme.of(context).colors;
  return FieldWindow(
    kind: kind,
    merge: merge,
    focused: focusedIn(states),
    typing: true,
    enabled: enabled,
    error: error,
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        error ? kFieldNotchRoom : 12,
        12,
        12,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: segments,
            ),
          ),
          const Gap(8),
          PolariscopeIcon(
            glyph,
            size: 20,
            color: enabled ? c.inkSoft : c.annealedInk,
          ),
        ],
      ),
    ),
  );
}

/// A time typed segment by segment: the arrow keys step the segment in
/// focus, figures fill it, and the system's 12- or 24-hour clock decides
/// its form unless [alwaysUse24HourFormat] says.
///
/// {@category Inputs}
class PolariscopeTimeField extends StatelessWidget {
  /// A field holding [value].
  const PolariscopeTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.merge,
  });

  /// The time.
  final PolariscopeTimeOfDay? value;

  /// Called with each new time, or null when it is cleared; null disables
  /// it.
  final ValueChanged<PolariscopeTimeOfDay?>? onChanged;

  /// The words over it.
  final String? label;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Whether it takes seconds.
  final bool showSeconds;

  /// Whether it keeps a 24-hour clock; the system's choice when null.
  final bool? alwaysUse24HourFormat;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      window: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: semanticLabel ?? label,
        frameBuilder: (context, states, segments) => _segmentWindow(
          kind: PolariscopeTimeField,
          merge: merge,
          context,
          states,
          segments,
          enabled: enabled,
          error: error,
          glyph: PolariscopeIcons.clock,
        ),
        literalBuilder: (context, literal) =>
            _literal(context, literal, enabled),
        segmentBuilder: (context, segment) =>
            _segment(context, segment, enabled: enabled),
      ),
    );
  }
}

/// A date typed segment by segment, in the order and with the separators of
/// the app's locale.
///
/// {@category Inputs}
class PolariscopeDateField extends StatelessWidget {
  /// A field holding [value].
  const PolariscopeDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.label,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.merge,
  });

  /// The date.
  final DateTime? value;

  /// Called with each new date, or null when it is cleared; null disables
  /// it.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date it takes.
  final DateTime? firstDate;

  /// The last date it takes.
  final DateTime? lastDate;

  /// The words over it.
  final String? label;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// What a screen reader calls it; [label] when null.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final error = errorText != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      window: RawDateField(
        value: value,
        onChanged: onChanged,
        firstDate: firstDate,
        lastDate: lastDate,
        semanticLabel: semanticLabel ?? label,
        frameBuilder: (context, states, segments) => _segmentWindow(
          kind: PolariscopeDateField,
          merge: merge,
          context,
          states,
          segments,
          enabled: enabled,
          error: error,
          glyph: PolariscopeIcons.calendar,
        ),
        literalBuilder: (context, literal) =>
            _literal(context, literal, enabled),
        segmentBuilder: (context, segment) =>
            _segment(context, segment, enabled: enabled),
      ),
    );
  }
}

/// A field that opens a calendar and a time to choose a moment; the choice
/// is kept with the OK key, dropped with Cancel or Escape.
///
/// {@category Inputs}
class PolariscopeDateTimePicker extends StatelessWidget {
  /// A field holding [value], on one of the days from [firstDate] to
  /// [lastDate].
  const PolariscopeDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.focusNode,
    this.merge,
  });

  /// The chosen moment.
  final DateTime? value;

  /// Called with the moment chosen; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day it offers.
  final DateTime firstDate;

  /// The last day it offers.
  final DateTime lastDate;

  /// The words over it.
  final String? label;

  /// Shown while no moment is chosen.
  final String? hintText;

  /// Help under it.
  final String? helperText;

  /// An error under it.
  final String? errorText;

  /// Today; the clock's day when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it keeps a 24-hour clock; the system's choice when null.
  final bool? alwaysUse24HourFormat;

  /// Its focus.
  final FocusNode? focusNode;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final h24 =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final v = value;
    String time(DateTime t) => words.formatTimeOfDay(
      RawTimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: h24,
    );
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: change != null,
      focusNode: focusNode,
      window: RawPopover(
        semanticLabel: label,
        placement: _placement,
        anchorBuilder: (context, anchor) => _PickerField(
          kind: PolariscopeDateTimePicker,
          merge: merge,
          anchor: anchor,
          focusNode: focusNode,
          enabled: change != null,
          error: errorText != null,
          glyph: PolariscopeIcons.calendar,
          text: v == null ? null : '${words.formatMediumDate(v)}, ${time(v)}',
          spoken: v == null ? null : '${words.formatFullDate(v)}, ${time(v)}',
          hint: hintText,
        ),
        overlayBuilder: (context, info) => _pickerPlate(
          info,
          RawDateTimePicker(
            initialValue: v,
            firstDate: firstDate,
            lastDate: lastDate,
            currentDate: currentDate,
            selectable: selectableDayPredicate,
            onCommit: (when) {
              info.close();
              change?.call(when);
            },
            onCancel: info.close,
            // As wide as the month above the time and the keys.
            builder: (context, picker) => SizedBox(
              width: 7 * _CalendarFace.cellOf(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CalendarFace(
                    controller: picker.calendar,
                    range: false,
                    autofocus: true,
                  ),
                  const Gap(12),
                  RawTimeField(
                    value: picker.time,
                    onChanged: picker.onTimeChanged,
                    onEditingComplete: picker.commit,
                    alwaysUse24HourFormat: h24,
                    semanticLabel: words.timePickerInputHelpText,
                    frameBuilder: (context, states, segments) => _segmentWindow(
                      kind: PolariscopeDateTimePicker,
                      merge: merge,
                      context,
                      states,
                      segments,
                      enabled: true,
                      error: false,
                      glyph: PolariscopeIcons.clock,
                    ),
                    literalBuilder: (context, literal) =>
                        _literal(context, literal, true),
                    segmentBuilder: (context, segment) =>
                        _segment(context, segment, enabled: true),
                  ),
                  const Gap(12),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: 8,
                    overflowSpacing: 8,
                    overflowAlignment: OverflowBarAlignment.end,
                    children: [
                      PolariscopeButton.text(
                        onPressed: picker.cancel,
                        child: Text(words.cancelButtonLabel),
                      ),
                      PolariscopeButton.primary(
                        onPressed: picker.commit,
                        child: Text(words.okButtonLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
