import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, listEquals, setEquals;
import 'package:flutter/gestures.dart'
    show
        DragStartBehavior,
        GestureDisposition,
        PanGestureRecognizer,
        PointerDeviceKind,
        kPrimaryButton;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'built_in_words.dart';
import 'check_mark.dart';
import 'chip.dart' show GlassChip;
import 'dim.dart' show Tinted;
import 'faint.dart';
import 'glass.dart';
import 'grip.dart';
import 'hand.dart' show OtherScrolling;
import 'on_glass.dart' show OnSheet;
import 'over_all.dart' show placeOver;
import 'page.dart';
import 'plain_colour.dart';
import 'programs.dart' show GlassProgram;
import 'popover.dart';
import 'segments.dart';
import 'sheet.dart';
import 'button.dart';
import 'field_error.dart';
import 'fields.dart' show GlassTextFieldStyle, deskFieldLine, deskFieldPaper;
import 'fonts.dart';
import 'press_reach.dart';
import 'ring.dart';
import 'run.dart' show CriticalSpring, Eased, Moves;
import 'scaled.dart';
import 'sizes.dart';
import 'slab.dart' show wayUp;
import 'strips.dart' show PageLook;
import 'time_field.dart';
import 'typed_time.dart';
import 'tone.dart';
import 'tones.dart';
import 'squircle.dart';
import 'ramp.dart';

// A stretch of days, as GlassCalendar.range takes it, and one with a name.
export 'package:ui_core/ui_core.dart' show RawDateRange, RawNamedDateRange;

// Apple's date pickers and wheels, as iOS 27 draws SwiftUI's DatePicker (.graphical and .wheel) and Picker (.wheel); every number
// is measured on Apple's.

// The weekdays' heads: the secondary label.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

// What can't be used: the ink at three tenths.
const _off = Tones(
  Color(0x4D000000),
  Color(0x4DFFFFFF),
  Color(0x4D000000),
  Color(0x4DFFFFFF),
);

// A wheel that can't be used: the ink at .40, at .36 in the dark.
const _wheelOff = Tones(
  Color(0x66000000),
  Color(0x5CFFFFFF),
  Color(0x66000000),
  Color(0x5CFFFFFF),
);

// The band behind a wheel's chosen row, laid over its words: the quaternary fill.
const _band = Tones(
  Color(0x14747480),
  Color(0x2E767680),
  Color(0x28747480),
  Color(0x43767680),
);

// Apple's text styles at a body size, from extra small (14) to accessibility 1 (28), where the calendar's stop growing.
const _bodies = <double>[14, 15, 16, 17, 19, 21, 23, 28];
const _title3 = <double>[17, 18, 19, 20, 22, 24, 26, 31];
const _headline = <double>[14, 15, 16, 17, 19, 21, 23, 28];
const _footnote = <double>[12, 12, 12, 13, 15, 17, 19, 23];

// A weekday's head: three letters in English, as Apple's calendar has them (SUN, MON); elsewhere the locale's short name.
const _english = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String _weekday(BuildContext context, int weekday, String short) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'en' ||
        Localizations.maybeLocaleOf(context) == null
    ? _english[weekday - 1]
    : short;

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;
int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

// How many days [to] is after [from]; in UTC, for a day the clocks change on isn't 24 hours long.
int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

double _style(List<double> sizes, double body) {
  final b = body.clamp(_bodies.first, _bodies.last);
  for (var i = 1; i < _bodies.length; i++) {
    if (b <= _bodies[i]) {
      final t = (b - _bodies[i - 1]) / (_bodies[i] - _bodies[i - 1]);
      return sizes[i - 1] + (sizes[i] - sizes[i - 1]) * t;
    }
  }
  return sizes.last;
}

TextStyle _words(
  double size,
  Color color, {
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontSize: size,
  height: 1,
  color: color,
  fontWeight: weight,
  decoration: TextDecoration.none,
  leadingDistribution: TextLeadingDistribution.even,
);

// A chevron as the system draws its symbols: two lines with round ends meeting at a point, [turn] quarters round from pointing to the end
// of the line.
class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(
    this.color,
    this.width, {
    this.turn = 0,
    this.back = false,
  });

  final Color color;
  final double width, turn;
  final bool back;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - width, h = size.height - width;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(turn * math.pi / 2 + (back ? math.pi : 0));
    final path = Path()
      ..moveTo(-w / 2, -h / 2)
      ..lineTo(w / 2, 0)
      ..lineTo(-w / 2, h / 2);
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color ||
      old.width != width ||
      old.turn != turn ||
      old.back != back;
}

/// A month of days to choose one from, as iOS draws SwiftUI's graphical DatePicker: the month and year over the weekdays, arrows to the
/// months before and after, and the chosen day in a disc of the ink.
///
/// A tap on the month's name turns the days into wheels of months and years, and back. The keyboard moves through the days with the
/// arrows, Page Up and Down turn the months, with Shift the years, Enter or Space chooses (RawCalendarDatePicker's keys). Its words grow with the
/// text size up to accessibility 1, as Apple's do.
///
/// With a Mac's sizes ([GlassDevice]) the month's name is no button and there are no wheels, as in AppKit's calendar. An arrow goes on while the
/// mouse holds it, by a year with Option and by ten with Command. The mouse dragged over the days takes a day along, or in
/// [GlassCalendar.range] chooses all of them, and a click with Shift moves the end of the stretch.
///
/// ```dart
/// GlassCalendar(
///   value: day,
///   onChanged: (next) => setState(() => day = next),
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027, 12, 31),
/// )
/// ```
class GlassCalendar extends StatefulWidget {
  /// Creates a calendar showing [value]'s month, [value] chosen.
  const GlassCalendar({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.showTime = false,
    this.timeLabel,
    this.alwaysUse24HourFormat,
    this.brightness,
  }) : _popover = false,
       _mode = RawCalendarMode.single,
       range = null,
       namedRanges = const [],
       onRangeChanged = null,
       days = const {},
       onDaysChanged = null;

  /// Creates a calendar to choose a stretch of days in: the first tap its first day, the next its last (or, before the first, a new first
  /// day); [range] chosen, its end null while only its first day is.
  ///
  /// ```dart
  /// GlassCalendar.range(
  ///   range: stay,
  ///   onRangeChanged: (next) => setState(() => stay = next),
  ///   firstDate: today,
  ///   lastDate: today.add(const Duration(days: 365)),
  /// )
  /// ```
  ///
  /// With [namedRanges] a whole stretch is one tap away:
  ///
  /// ```dart
  /// GlassCalendar.range(
  ///   range: period,
  ///   onRangeChanged: (next) => setState(() => period = next),
  ///   firstDate: DateTime(2020),
  ///   lastDate: today,
  ///   namedRanges: [
  ///     const RawNamedDateRange.today('Today'),
  ///     RawNamedDateRange.lastDays(7, 'Last 7 days'),
  ///     const RawNamedDateRange.thisMonth('This month'),
  ///   ],
  /// )
  /// ```
  GlassCalendar.range({
    super.key,
    required this.range,
    required this.onRangeChanged,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.brightness,
  }) : value = range?.start ?? firstDate,
       onChanged = onRangeChanged == null ? null : _ignore,
       _popover = false,
       _mode = RawCalendarMode.range,
       days = const {},
       onDaysChanged = null,
       showTime = false,
       timeLabel = null,
       alwaysUse24HourFormat = null;

  /// Creates a calendar to choose several single days in: a tap chooses a day, another one on it lets it go. It opens on the month of the first of
  /// [days], or on today's where none is chosen.
  ///
  /// Each day has a disc of its own, also beside another, as in SwiftUI's MultiDatePicker. For days that belong together take
  /// [GlassCalendar.range].
  ///
  /// ```dart
  /// GlassCalendar.multiple(
  ///   days: shifts,
  ///   onDaysChanged: (next) => setState(() => shifts = next),
  ///   firstDate: DateTime(2026),
  ///   lastDate: DateTime(2027, 12, 31),
  /// )
  /// ```
  GlassCalendar.multiple({
    super.key,
    required this.days,
    required this.onDaysChanged,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.brightness,
  }) : value = firstDate,
       onChanged = onDaysChanged == null ? null : _ignore,
       _popover = false,
       _mode = RawCalendarMode.multiple,
       range = null,
       namedRanges = const [],
       onRangeChanged = null,
       showTime = false,
       timeLabel = null,
       alwaysUse24HourFormat = null;

  static void _ignore(DateTime _) {}

  // The calendar a compact GlassDatePicker opens: narrower columns and weeks, black arrows.
  const GlassCalendar._popover({
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.brightness,
  }) : _popover = true,
       _mode = RawCalendarMode.single,
       range = null,
       namedRanges = const [],
       onRangeChanged = null,
       days = const {},
       onDaysChanged = null,
       showTime = false,
       timeLabel = null,
       alwaysUse24HourFormat = null;

  final bool _popover;

  /// The chosen day.
  final DateTime value;

  /// The chosen stretch of days ([GlassCalendar.range]).
  final RawDateRange? range;

  /// Called with the stretch a tap or a key made ([GlassCalendar.range]): a first day alone, then the whole; null: it can't be used.
  final ValueChanged<RawDateRange>? onRangeChanged;

  /// Stretches to choose by their names ([GlassCalendar.range]), such as "Last 7 days": a tap chooses both ends, and the one with the days
  /// chosen is marked. Where there is room they stand under each other beside the days, elsewhere, as on a phone, in a row over them that
  /// scrolls. None by default.
  final List<RawNamedDateRange> namedRanges;

  /// The chosen days ([GlassCalendar.multiple]). Their times don't matter.
  final Set<DateTime> days;

  /// Called with all the chosen days once a tap or a key chose one or let one go ([GlassCalendar.multiple]); null: it can't be used.
  final ValueChanged<Set<DateTime>>? onDaysChanged;

  final RawCalendarMode _mode;
  bool get _ranged => _mode == RawCalendarMode.range;
  bool get _several => _mode == RawCalendarMode.multiple;
  bool get _single => _mode == RawCalendarMode.single;

  /// Called with the day a tap or a key chooses; null: the calendar can't be used, and shows it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Today, its number in the accent colour, on a faint disc of it unless several days can be chosen; null: the device's today.
  final DateTime? currentDate;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether a row under the weeks shows [value]'s time, in a capsule that opens its wheels on glass, as SwiftUI's graphical date picker
  /// with the hour and minute does. A day chosen keeps the time.
  final bool showTime;

  /// The words at the start of the time's row; "Time", in the app's language, when null.
  final String? timeLabel;

  /// Whether the time is shown in 24 hours; null: as the platform shows it.
  final bool? alwaysUse24HourFormat;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassCalendar> createState() => _GlassCalendarState();
}

// The calendar's measures, by the size of its numbers (20 at the default text size, 26 at xxxLarge, 31 from accessibility 1): how far below
// its top the title's middle, the weekdays' and the first week's stand, and how far apart the weeks are. The calendar ends 3.65 below its last week, so it is as tall as its month's
// weeks.
const _numbers = <double>[20, 26, 31];
const _titleMid = <double>[27.5, 31.5, 35.8],
    _weekdayMid = <double>[70.2, 81.3, 91.1],
    _firstMid = <double>[106.7, 121.2, 132.6];
const _pitch = <double>[55.65, 54.65, 52.7];
const _dot = 44.0, _below = 3.65;

// Those are of a calendar in 408 points of room. Apple's is 399 wide at most and stands in the middle of a wider room, so that 4.5 are beside
// it there (iPad, in 802 points: its days from 200 to 600). In less than 399 it takes the whole room.
const _fullRoom = 408.0, _beside = 4.5;

// How much nearer to its edges what a calendar shows is in [room] points than in 408.
double _tuck(double room) =>
    math.min(_beside, math.max(0, (_fullRoom - room) / 2));

bool _never(DateTime _) => false;

// The least room between two weekday names, edge to edge of their lines: about 5.5 points of ink (Apple's least, at 408 points wide and its
// largest text, is 6.0; ours there is 6.67 and stays as it is).
const _weekGap = 4.0;

// How wide [words] are set in [style].
double _width(
  String words,
  TextStyle style,
  TextDirection way,
  TextScaler scaler,
) {
  final p = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: way,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final w = p.width;
  p.dispose();
  return w;
}

// The band under a stretch of days: the ink at .12 (.18 in the dark), more with Increase Contrast; a preview at half.
const _stretch = Tones(
  Color(0x1F000000),
  Color(0x2EFFFFFF),
  Color(0x33000000),
  Color(0x47FFFFFF),
);

// A stretch of days' band in one day's cell: from its start (or its middle, on the first day) to its end (or its middle, on the last), as
// tall as the discs, half round where a week or a month breaks it.
class _Band extends CustomPainter {
  const _Band({
    required this.color,
    required this.dot,
    required this.corner,
    required this.fromMiddle,
    required this.toMiddle,
    required this.roundStart,
    required this.roundEnd,
    required this.rtl,
  });

  final Color color;
  final double dot, corner;
  final bool fromMiddle, toMiddle, roundStart, roundEnd, rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.width / 2, r = dot / 2;
    var a = fromMiddle ? mid : (roundStart ? mid - r : 0.0),
        b = toMiddle ? mid : (roundEnd ? mid + r : size.width);
    if (rtl) (a, b) = (size.width - b, size.width - a);
    final ra = Radius.circular(
          !fromMiddle && (rtl ? roundEnd : roundStart) ? corner : 0,
        ),
        rb = Radius.circular(
          !toMiddle && (rtl ? roundStart : roundEnd) ? corner : 0,
        );
    final rect = Rect.fromLTRB(a, size.height / 2 - r, b, size.height / 2 + r);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: ra,
        bottomLeft: ra,
        topRight: rb,
        bottomRight: rb,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color ||
      old.dot != dot ||
      old.corner != corner ||
      old.fromMiddle != fromMiddle ||
      old.toMiddle != toMiddle ||
      old.roundStart != roundStart ||
      old.roundEnd != roundEnd ||
      old.rtl != rtl;
}

// The calendar in a compact GlassDatePicker's popover: as wide as Apple's between the rims (320.33); the rim of ours lies about half a point
// outside its box.
const _popWidth = 319.7;

// The time wheels in a compact GlassDatePicker's popover, as wide as Apple's between the rims (232.33).
const _popTimeWidth = 231.7;

// The days' room in from the start and the end, by numeral size 20, 26 and 31: the columns narrow as the type grows (Apple's chosen day's
// middle at 40.5, 43.15 and 47.3 points in, the columns 55.67, 54.95 and 53.3 apart).
const _dayStart = <double>[12.67, 15.67, 20.65],
    _dayEnd = <double>[5.67, 7.67, 14.25];

double _byNumber(List<double> values, double n) {
  final m = n.clamp(_numbers.first, _numbers.last);
  final i = m <= _numbers[1] ? 1 : 2;
  return values[i - 1] +
      (values[i] - values[i - 1]) *
          (m - _numbers[i - 1]) /
          (_numbers[i] - _numbers[i - 1]);
}

// A new month pages in sideways, the old one out, 391 points (the days' width and 1.33) in 0.3 s on an even ease, also with Reduce Motion
// (as Apple's); the title changes at once. Where nothing may move, the new month is there at once.
const _pageCurve = Cubic(.364, 0, .636, 1),
    _pageTime = Duration(milliseconds: 300),
    _page = 391 / 389.67;

// The days and the month wheels fade one into the other over 0.245 s on an ease in and out, the arrows with the days and the title's chevron
// turning down; the title takes the accent at once. Also with Reduce Motion; at once where nothing may move.
const _fadeTime = Duration(milliseconds: 245);

class _GlassCalendarState extends State<GlassCalendar>
    with TickerProviderStateMixin {
  late RawCalendarController _days = _controller();
  late DateTime _shown;
  late final _turn = AnimationController(vsync: this, duration: _pageTime)
    ..addStatusListener(_turned);
  late final _fade = AnimationController(vsync: this, duration: _fadeTime);
  late final _faded = CurvedAnimation(parent: _fade, curve: Curves.easeInOut);
  RawCalendarController? _leaving;
  int _way = 1;
  bool _wheels = false;
  // With a Mac's sizes: the day the mouse went down on, and the day it has been dragged to.
  DateTime? _from, _to;

  // The calendar's own model, open on [at] where it is given, or a [still] copy of the month that pages out.
  RawCalendarController _controller({DateTime? at, bool still = false}) {
    final days = RawCalendarController(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      mode: widget._mode,
      initialMonth: at,
      selectedRange: still ? _days.selectedRange : widget.range,
      selectedDate: still
          ? _days.selectedDate
          : widget._single
          ? widget.value
          : null,
      selectedDates: still ? _days.selectedDates : widget.days,
      currentDate: widget.currentDate,
      // A calendar that can't be used takes no day: a tap or a key must not move its choice.
      selectable: widget.onChanged == null
          ? _never
          : widget.selectableDayPredicate,
    );
    if (!still) days.addListener(_changed);
    return days;
  }

  @override
  void initState() {
    super.initState();
    _shown = _days.month;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_wheels && macSizesAt(context)) {
      _wheels = false;
      _fade.value = 0;
    }
  }

  // The month moved: the one shown pages out the way it went. A Mac's is another one in the next frame.
  void _changed() {
    final m = _days.month;
    if (m != _shown) {
      _drop(_leaving);
      _way = m.isAfter(_shown) ? 1 : -1;
      if (Moves.of(context) == Moves.none || macSizesAt(context)) {
        _leaving = null;
        _turn.value = 1;
      } else {
        _leaving = _controller(at: _shown, still: true);
        _turn.forward(from: 0);
      }
      _shown = m;
    }
    setState(() {});
  }

  void _turned(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    setState(() {
      _drop(_leaving);
      _leaving = null;
    });
  }

  // A month's model is let go once no grid shows it any more.
  void _drop(RawCalendarController? days) {
    if (days != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => days.dispose());
    }
  }

  @override
  void didUpdateWidget(GlassCalendar old) {
    super.didUpdateWidget(old);
    // The app chose another day itself.
    final chosen =
        widget._single &&
        !_sameDay(old.value, widget.value) &&
        !_sameDay(_days.selectedDate, widget.value);
    if (old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate ||
        old.selectableDayPredicate != widget.selectableDayPredicate ||
        (old.onChanged == null) != (widget.onChanged == null) ||
        widget._ranged && widget.range != _days.selectedRange ||
        widget._several &&
            !setEquals({
              for (final day in widget.days)
                DateTime(day.year, day.month, day.day),
            }, _days.selectedDates.toSet())) {
      // A predicate written in place is another one each time the app builds: the month stays, and the keyboard on its day.
      final at = chosen ? widget.value : _days.focusedDay;
      _days.dispose();
      _days = _controller(at: at);
      _shown = _days.month;
    } else if (chosen) {
      _days
        ..select(widget.value)
        ..focus(widget.value);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    _faded.dispose();
    _fade.dispose();
    _leaving?.dispose();
    _days.dispose();
    super.dispose();
  }

  // Turns [way], 1 or -1, by a month; with a Mac's sizes by a year with Option and by ten with Command. False where there is no further month.
  bool _step(int way) {
    final keys = HardwareKeyboard.instance, desk = macSizesAt(context);
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    final by = desk && keys.isAltPressed
        ? 12
        : desk && apple && keys.isMetaPressed
        ? 120
        : 1;
    final end = way < 0 ? widget.firstDate : widget.lastDate, m = _days.month;
    final left = way * ((end.year - m.year) * 12 + end.month - m.month);
    if (left <= 0) return false;
    _days.turn(way * math.min(by, left));
    return true;
  }

  // The mouse is dragged from the day it went down on to [day]: a stretch of days is the days between the two, a single one goes along.
  void _dragTo(DateTime day) {
    final from = _from;
    if (from == null || !_days.isSelectable(day)) return;
    if (day == from && _to == null) return;
    _to = day;
    if (widget._ranged) {
      _stretchTo(from, day);
    } else {
      _days.select(day);
      _chose(day);
    }
  }

  void _stretchTo(DateTime a, DateTime b) {
    _days.selectRange(b.isBefore(a) ? RawDateRange(b, a) : RawDateRange(a, b));
    if (_days.selectedRange case final range?) {
      widget.onRangeChanged?.call(range);
    }
  }

  // A day was clicked in a calendar for a stretch. With a Mac's sizes Shift moves the end of the one there is, or its start to a day before it; a
  // drag that ended close to where it began is no click.
  void _clicked(DateTime day) {
    final was = widget.range;
    if ((_from, _to) case (final from?, final to?)) {
      _stretchTo(from, to);
    } else if (was != null &&
        macSizesAt(context) &&
        HardwareKeyboard.instance.isShiftPressed) {
      day.isBefore(was.start)
          ? _stretchTo(day, was.end ?? was.start)
          : _stretchTo(was.start, day);
    } else {
      widget.onRangeChanged?.call(_days.selectedRange!);
    }
  }

  Widget _draggable(RawCalendarDayDetails day, Widget cell) => Listener(
    onPointerDown: (e) {
      if (e.kind != PointerDeviceKind.mouse ||
          e.buttons != kPrimaryButton ||
          !day.enabled) {
        return;
      }
      _from = day.date;
      _to = null;
    },
    // The click this may end as comes after it in the same event.
    onPointerUp: (_) => scheduleMicrotask(() => _from = _to = null),
    onPointerCancel: (_) => _from = _to = null,
    child: MouseRegion(onEnter: (_) => _dragTo(day.date), child: cell),
  );

  void _chose(DateTime day) => switch (widget._mode) {
    RawCalendarMode.range => _clicked(day),
    RawCalendarMode.multiple => widget.onDaysChanged?.call(
      _days.selectedDates.toSet(),
    ),
    RawCalendarMode.single => widget.onChanged?.call(
      widget.showTime
          ? DateTime(
              day.year,
              day.month,
              day.day,
              widget.value.hour,
              widget.value.minute,
            )
          : day,
    ),
  };

  void _toggle() {
    setState(() => _wheels = !_wheels);
    if (Moves.of(context) == Moves.none) {
      _fade.value = _wheels ? 1 : 0;
    } else {
      _wheels ? _fade.forward() : _fade.reverse();
    }
  }

  // The wheels' months: a month of the shown year, or a year with the shown month.
  void _turnTo(int year, int month) {
    final m = DateTime(year, month), now = _days.month;
    final delta = (m.year - now.year) * 12 + m.month - now.month;
    if (delta != 0) _days.turn(delta);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.namedRanges.isNotEmpty) return _named(context);
    if (!widget.showTime) return _month(context);
    if (macSizesAt(context)) return _withTime(context, 0);
    return LayoutBuilder(
      builder: (context, room) => Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: SizedBox(
          width: math.min(_fullRoom, room.maxWidth),
          child: _withTime(
            context,
            _tuck(room.maxWidth),
            _spare(context, room.maxWidth),
          ),
        ),
      ),
    );
  }

  Widget _withTime(BuildContext context, double tuck, [double spare = 0]) {
    final body = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body),
        v = widget.value,
        changed = widget.onChanged,
        timeLabel = widget.timeLabel ?? BuiltInWords.of(context).time;
    // Apple's time row (the picker 30 lower than without it and 42 higher): the capsule's middle 20.7 under the weeks, its end 12.33 from
    // the calendar's, the label's ink 21.33 from the start, semibold.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _month(context, timed: true),
        Padding(
          padding: macSizesAt(context)
              ? const EdgeInsetsDirectional.fromSTEB(16, 4, 10, 4)
              : EdgeInsetsDirectional.fromSTEB(
                  20.8 - tuck,
                  2.7,
                  12.33 - tuck,
                  3.3,
                ),
          child: Row(
            children: [
              Expanded(
                child: TonesChange(
                  brightness: widget.brightness,
                  builder: (context, dark, strong) => ExcludeSemantics(
                    child: Text(
                      timeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: _words(
                        body,
                        pageInk(context).at(dark, strong),
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              GlassDatePicker(
                mode: GlassDatePickerMode.time,
                value: v,
                onChanged: changed == null
                    ? null
                    : (t) => changed(
                        DateTime(v.year, v.month, v.day, t.hour, t.minute),
                      ),
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
                semanticLabel: timeLabel,
                brightness: widget.brightness,
              ),
            ],
          ),
        ),
        if (spare > 0) SizedBox(height: spare),
      ],
    );
  }

  // The stretches with a name beside the month, or over it: both ours. The names have the size of the month's, the first of them on its line.
  Widget _named(BuildContext context) {
    final desk = macSizesAt(context),
        by = desk ? Sizes.desktop.body / Sizes.touch.body : 1.0,
        body = MediaQuery.textScalerOf(context).scale(17);
    final size = _style(_headline, body) * by,
        line = _byNumber(_titleMid, _style(_title3, body)) * by,
        high = math.max(desk ? 24.0 : 44.0, 1.3 * size + 4);
    return LayoutBuilder(
      builder: (context, box) {
        final style = DefaultTextStyle.of(context).style
            .merge(_words(size, const Color(0xFF000000)));
        var widest = 0.0;
        for (final range in widget.namedRanges) {
          widest = math.max(
            widest,
            _width(
              range.label,
              style,
              Directionality.of(context),
              TextScaler.noScaling,
            ),
          );
        }
        // Room for the words, the check after them, and 10 at each side.
        final wide = widest.ceilToDouble() + 1.4 * size + 20,
            gap = desk ? 12.0 : 16.0;
        final beside = box.maxWidth >= wide + gap + 320 * by;
        final names = RawNamedDateRanges(
          controller: _days,
          ranges: widget.namedRanges,
          onChanged: (range) => widget.onRangeChanged?.call(range),
          direction: beside ? Axis.vertical : Axis.horizontal,
          spacing: beside ? 0 : 8,
          rangeBuilder: (context, range) => beside
              ? _name(context, range, size: size, high: high)
              : GlassChip(
                  label: Text(range.label),
                  selected: range.selected,
                  onSelected: switch (range.onPressed) {
                    null => null,
                    final choose => (_) => choose(),
                  },
                  focusNode: range.focusNode,
                  brightness: widget.brightness,
                ),
        );
        if (!beside) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: desk ? 4 : 8,
            children: [names, _month(context)],
          );
        }
        final over = line - high / 2;
        final both = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: math.max(0, over)),
              child: SizedBox(width: wide, child: names),
            ),
            SizedBox(width: gap),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: math.max(0, -over)),
                child: _month(context),
              ),
            ),
          ],
        );
        if (desk) return both;
        return Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: SizedBox(
            width: math.min(wide + gap + _fullRoom, box.maxWidth),
            child: both,
          ),
        );
      },
    );
  }

  // One of them beside the month: its name, and a check after it while it is the one chosen.
  Widget _name(
    BuildContext context,
    RawNamedDateRangeDetails range, {
    required double size,
    required double high,
  }) => TonesChange(
    brightness: widget.brightness,
    builder: (context, dark, strong) {
      final shape = GlassShape.rounded(high < 40 ? 6 : 12);
      return RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        selected: range.selected,
        semanticSelected: range.selected,
        builder: (context, states, _) => Faint(
          off: range.onPressed == null,
          child: Ring(
            shown: states.contains(WidgetState.focused),
            shape: shape,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: GlassRoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(high < 40 ? 6 : 12),
                ),
                color: states.contains(WidgetState.pressed)
                    ? _band.at(dark, strong)
                    : null,
              ),
              child: SizedBox(
                height: high,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          range.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textScaler: TextScaler.noScaling,
                          style: _words(
                            size,
                            pageInk(context).at(dark, strong),
                          ),
                        ),
                      ),
                      if (range.selected)
                        CustomPaint(
                          size: Size.square(.843 * size),
                          painter: CheckMarkPainter(
                            controlTone(context, dark, strong, Tinted.words),
                            size,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  // How far apart a calendar's weeks are in [room] points: as its days beside each other.
  static double _weekIn(double numeral, double room) => math.max(
    _dot,
    _byNumber(_pitch, numeral) -
        math.max(0, _fullRoom - 2 * _beside - room) / 7,
  );

  // What closer weeks leave under a calendar: Apple's is as high in a narrow room as in a wide one.
  double _spare(BuildContext context, double room) {
    final m = _days.month,
        first = RawWidgetsLocalizations.of(context).firstDayOfWeek,
        before = (DateTime(m.year, m.month).weekday - first + 7) % 7,
        weeks = ((before + DateTime(m.year, m.month + 1, 0).day) / 7).ceil(),
        numeral = _style(_title3, MediaQuery.textScalerOf(context).scale(17));
    return weeks * (_byNumber(_pitch, numeral) - _weekIn(numeral, room));
  }

  Widget _month(BuildContext context, {bool timed = false}) =>
      widget._popover || macSizesAt(context)
      ? MacScaled(child: Builder(builder: _monthIn))
      : LayoutBuilder(
          builder: (context, room) => Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: SizedBox(
              width: math.min(_fullRoom, room.maxWidth),
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: timed ? 0 : _spare(context, room.maxWidth),
                ),
                child: _monthIn(context, room.maxWidth),
              ),
            ),
          ),
        );

  Widget _monthIn(BuildContext context, [double room = _fullRoom]) {
    final on = widget.onChanged != null,
        // What [MacScaled] holds is laid out as a phone's.
        desk = macSizesAt(
          this.context,
        ),
        body = MediaQuery.textScalerOf(context).scale(17),
        loc = RawWidgetsLocalizations.of(context);
    final numeral = _style(_title3, body),
        title = _style(_headline, body),
        weekday = _style(_footnote, body);
    final way = Directionality.of(context), square = body >= 28;
    // In a popover: the title's middle 35.2 under the top, the weekdays' 78.35, the first week's 110.7, weeks 45.7 apart.
    final pop = widget._popover,
        dot = pop ? 42.7 : _dot,
        tuck = _tuck(room),
        inset = pop ? 17.2 : 13.8 - tuck;
    final pitch = _byNumber(_pitch, numeral) * (pop ? 45.7 / 55.65 : 1),
        // The weeks are as far apart as the days beside each other, and begin at the same height.
        week = pop
            ? pitch
            : _weekIn(numeral, room),
        header = 2 * (_byNumber(_titleMid, numeral) + (pop ? 7.7 : 0));
    // Our numbers stand 0.8 lower in their line than Apple's, so the weekdays' row is that much shorter.
    final heads =
        _byNumber(_firstMid, numeral) + (pop ? 4 : 0) - pitch / 2 - header - .8;
    final headsDown =
        _byNumber(_weekdayMid, numeral) +
        (pop ? 8.15 : 0) -
        header -
        heads / 2 -
        .15;
    // The arrows: as far apart as the numbers are large, the last one's end 13.8 points from the calendar's.
    final arrowBox = .94 * numeral + 17.2;
    // The sizes above already follow the text size.
    return MediaQuery.withNoTextScaling(
      child: TonesChange(
        brightness: widget.brightness,
        builder: (context, dark, strong) {
          final ink = (on ? pageInk(context) : _off).at(dark, strong),
              tint = on
                  ? controlTone(context, dark, strong, Tinted.words)
                  : _off.at(dark, strong),
              // Greyed, the month's chevron is darker than the arrows.
              more = on
                  ? controlTone(context, dark, strong)
                  : tint;
          // On glass Apple's arrows are in the ink, on a page or on a sheet at its full height in the accent.
          final onGlass =
              pop ||
              GlassWords.of(context) != null && !OnSheet.opaqueOf(context);
          final paper = fullInk.at(1 - dark, strong),
              headInk = on ? _second.at(dark, strong) : _off.at(dark, strong);
          Widget button(VoidCallback? go, bool back, String label) => RawButton(
            onPressed: on ? go : null,
            semanticLabel: label,
            builder: (context, states, _) => Ring(
              shown: states.contains(WidgetState.focused),
              child: SizedBox(
                width: arrowBox,
                height: 44,
                child: Center(
                  child: CustomPaint(
                    size: Size(.52 * numeral, .865 * numeral),
                    painter: _ChevronPainter(
                      go != null
                          ? (onGlass ? ink : tint)
                          : _off.at(dark, strong),
                      .11 * numeral,
                      back: back != (way == TextDirection.rtl),
                    ),
                  ),
                ),
              ),
            ),
          );
          Widget arrow(int step, bool there, String label) => desk && on
              ? _TurnsWhileHeld(
                  turn: () => _step(step),
                  builder: (press) =>
                      button(there ? press : null, step < 0, label),
                )
              : button(there ? () => _step(step) : null, step < 0, label);
          const around = EdgeInsets.symmetric(horizontal: 10, vertical: 6);
          final name = Text(
            loc.formatMonthYear(_days.month),
            textDirection: _ownWay(loc.formatMonthYear(_days.month)),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: _words(title, _wheels ? tint : ink, weight: FontWeight.w600),
          );
          final top = SizedBox(
            height: header,
            child: Row(
              children: [
                // The ring of the keyboard's focus stands 10 points around the title.
                SizedBox(width: pop ? 11.3 : 16 - tuck),
                // The title takes the room the arrows leave, and only as much of it as its words need.
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AnimatedBuilder(
                      animation: _faded,
                      // Over the wheels Apple's title stands higher at large text: 6.2 points at numbers of 31, none at 20.
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                          0,
                          -6.2 * math.max(0, numeral - 20) / 11 * _faded.value,
                        ),
                        child: child,
                      ),
                      // AppKit's is no button: a Mac has no wheels, its arrows go on to any month.
                      child: desk
                          ? Semantics(
                              header: true,
                              child: Padding(padding: around, child: name),
                            )
                          : RawButton(
                              onPressed: on ? _toggle : null,
                              expanded: _wheels,
                              builder: (context, states, _) => Ring(
                                shown: states.contains(WidgetState.focused),
                                shape: const GlassShape.rounded(10),
                                child: Padding(
                                  padding: around,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(child: name),
                                      SizedBox(width: .38 * title),
                                      AnimatedBuilder(
                                        animation: _faded,
                                        builder: (context, _) => CustomPaint(
                                          size: Size(.41 * title, .7 * title),
                                          painter: _ChevronPainter(
                                            more,
                                            .125 * title,
                                            turn: way == TextDirection.rtl
                                                ? 2 - _faded.value
                                                : _faded.value,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                _Hidden(
                  hidden: _wheels,
                  opacity: ReverseAnimation(_faded),
                  // From accessibility 1 Apple's last arrow's box reaches past the calendar's end; ours keeps to it, a point or so further in,
                  // so that a tap reaches all of the box a screen reader outlines.
                  child: Row(
                    children: [
                      arrow(-1, _days.canGoBack, loc.previousMonthTooltip),
                      const SizedBox(width: 9.67),
                      arrow(1, _days.canGoForward(), loc.nextMonthTooltip),
                    ],
                  ),
                ),
                SizedBox(
                  width: math.max(0, inset + .26 * numeral - arrowBox / 2),
                ),
              ],
            ),
          );
          // The weekdays stay while the days page.
          final firstDay = RawWidgetsLocalizations.of(context).firstDayOfWeek;
          final weekdays = ExcludeSemantics(
            child: SizedBox(
              height: heads,
              child: LayoutBuilder(
                builder: (context, box) {
                  Fonts.follow(context);
                  final names = [
                    for (var i = 0; i < 7; i++)
                      _weekday(
                        context,
                        (firstDay - 1 + i) % 7 + 1,
                        loc.formatShortWeekday((firstDay - 1 + i) % 7 + 1),
                      ).toUpperCase(),
                  ];
                  final style = _words(
                    weekday,
                    headInk,
                    weight: FontWeight.w600,
                  );
                  // Neighbouring names keep _weekGap apart: where
                  // the columns are too narrow for that, all seven shrink alike, as they never touch nor break.
                  final widths = [
                    for (final n in names)
                      _width(
                        n,
                        DefaultTextStyle.of(context).style.merge(style),
                        way,
                        MediaQuery.textScalerOf(context),
                      ),
                  ];
                  var pair = 0.0;
                  for (var i = 0; i < 6; i++) {
                    pair = math.max(pair, (widths[i] + widths[i + 1]) / 2);
                  }
                  final column = box.maxWidth / 7,
                      fit = pair + _weekGap <= column
                          ? 1.0
                          : math.max(0.0, column - _weekGap) / pair;
                  final fitted = style.copyWith(fontSize: weekday * fit);
                  return Row(
                    children: [
                      for (final n in names)
                        Expanded(
                          child: Center(
                            child: Transform.translate(
                              offset: Offset(0, headsDown),
                              child: Text(
                                n,
                                maxLines: 1,
                                softWrap: false,
                                style: fitted,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          );
          // A column narrower than the disc with the widest day's figures in it, as a calendar in a narrow box at large text has: the disc
          // keeps to the column, and every day's figures shrink alike to keep 4 points from its rim, as the weekdays' names do, never
          // breaking.
          final figures = DefaultTextStyle.of(context).style
              .merge(_words(numeral, ink, weight: FontWeight.w600));
          var widest = 0.0;
          for (var d = 10; d <= 31; d++) {
            widest = math.max(
              widest,
              _width(loc.formatDecimal(d), figures, way, TextScaler.noScaling),
            );
          }
          Widget held(RawCalendarDayDetails day, Widget child) =>
              desk && on && !widget._several ? _draggable(day, child) : child;
          Widget daysOf(
            RawCalendarController days,
            double dot,
            double numeral,
          ) => RawCalendarDatePicker(
            controller: days,
            onChanged: on ? _chose : null,
            headerBuilder: (context, _) => const SizedBox.shrink(),
            weekdayBuilder: (context, w, label) => const SizedBox.shrink(),
            dayBuilder: (context, day, states) {
              final ranged = widget._ranged,
                  several = widget._several,
                  last = day.isRangeEnd || day.isPreviewEnd;
              final chosen = ranged ? day.isRangeStart || last : day.selected,
                  today = day.isToday && on;
              // Today: its number in the accent colour on a faint disc of it, the number's weight the other days'; chosen, on a disc of the
              // accent, its number white in light and dark alike. Another chosen day: on a disc of the ink, its number the paper's, both
              // semibold (the faint disc 215, 232, 247 on the light glass, 65, 83, 97 on the dark). Among several days today has no disc of its
              // own: its number is in the accent until it is chosen, and then it looks as the others (SwiftUI's MultiDatePicker, iOS 27.2).
              final own = today && !several;
              final faint =
                  own &&
                  !chosen &&
                  day.enabled &&
                  !(ranged && (day.inRange || day.inPreview));
              final face = chosen
                      ? (own ? tint : ink)
                      : (faint
                            ? Color.alphaBlend(
                                tint.withValues(alpha: .15),
                                const Color(0x26FFFFFF),
                              )
                            : null),
                  color = chosen
                      ? (own ? const Color(0xFFFFFFFF) : paper)
                      : (!day.enabled
                            ? _off.at(dark, strong)
                            : today
                            ? tint
                            : ink);
              final cell = SizedBox(
                height: week,
                child: Center(
                  child: Ring(
                    shown: states.contains(WidgetState.focused),
                    shape: square
                        ? const GlassShape.rounded(13)
                        : const GlassShape.capsule(),
                    child: SizedBox.square(
                      dimension: dot,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: face,
                          shape: square
                              ? const GlassRoundedSuperellipseBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(13),
                                  ),
                                )
                              : const CircleBorder(),
                        ),
                        child: Center(
                          child: Text(
                            day.label,
                            style: _words(
                              numeral,
                              color,
                              weight: chosen
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              // A stretch of days: the days between its ends on a band of the ink as tall as the discs, round (as the discs are) where a week
              // or the month breaks it; a stretch the pointer previews at half the ink.
              if (!ranged ||
                  !(day.inRange || day.inPreview) ||
                  (day.isRangeStart && last)) {
                return held(day, cell);
              }
              final col = (day.date.weekday - firstDay + 7) % 7;
              final monthEnd =
                  DateTime(day.date.year, day.date.month + 1, 0).day ==
                  day.date.day;
              final band = on
                  ? _stretch.at(dark, strong)
                  : _off.at(dark, strong).withValues(alpha: .08);
              return held(
                day,
                CustomPaint(
                  painter: _Band(
                    color: day.inRange
                        ? band
                        : band.withValues(alpha: band.a / 2),
                    dot: dot,
                    corner: square ? 13 : dot / 2,
                    fromMiddle: day.isRangeStart,
                    toMiddle: last,
                    roundStart: col == 0 || day.date.day == 1,
                    roundEnd: col == 6 || monthEnd,
                    rtl: way == TextDirection.rtl,
                  ),
                  child: cell,
                ),
              );
            },
            showOutsideDays: false,
          );
          Widget grid(RawCalendarController days) => LayoutBuilder(
            builder: (context, box) {
              final disc = math.min(dot, box.maxWidth / 7),
                  shrink = disc < dot
                      ? math.min(1.0, (disc - 8) / widest)
                      : 1.0;
              return daysOf(days, disc, numeral * shrink);
            },
          );
          final leaving = _leaving, rtl = way == TextDirection.rtl;
          final pages = RepaintBoundary(
            child: AnimatedBuilder(
              animation: _turn,
              builder: (context, _) {
                final t = leaving == null
                        ? 1.0
                        : _pageCurve.transform(_turn.value),
                    dx = _way * (rtl ? -1 : 1) * _page;
                return ClipRect(
                  child: Stack(
                    children: [
                      FractionalTranslation(
                        translation: Offset(dx * (1 - t), 0),
                        child: grid(_days),
                      ),
                      if (leaving != null)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: ExcludeFocus(
                              child: ExcludeSemantics(
                                child: FractionalTranslation(
                                  translation: Offset(-dx * t, 0),
                                  child: grid(leaving),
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
          return Padding(
            padding: EdgeInsets.only(bottom: pop ? 17.3 : _below),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                top,
                Flexible(
                  child: Stack(
                    children: [
                      // The days keep their room under the wheels, as Apple's calendar keeps its size.
                      _Hidden(
                        hidden: _wheels,
                        opacity: ReverseAnimation(_faded),
                        child: Padding(
                          // Right to left Apple's popover days stand 3.5 points further in on each side, a point narrower apart (the
                          // first and last columns 35 from the rims, 41.67 apart; 32 and 42.67 left to right).
                          padding: pop
                              ? EdgeInsetsDirectional.only(
                                  start:
                                      _byNumber(_dayStart, numeral) -
                                      2.32 +
                                      (way == TextDirection.rtl ? 3.5 : 0),
                                  end:
                                      _byNumber(_dayEnd, numeral) +
                                      4.68 +
                                      (way == TextDirection.rtl ? 3.5 : 0),
                                )
                              : EdgeInsetsDirectional.only(
                                  start: _byNumber(_dayStart, numeral) - tuck,
                                  end: _byNumber(_dayEnd, numeral) - tuck,
                                ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            // On the popover's glass the heads take the secondary tone, a step from the glass under them.
                            children: [
                              pop && on
                                  ? DefaultGlassTextTone(
                                      tone: GlassTextTone.secondary,
                                      child: weekdays,
                                    )
                                  : weekdays,
                              pages,
                            ],
                          ),
                        ),
                      ),
                      // Their middle 2.85 points over the days'.
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _fade,
                          builder: (context, child) => _fade.isDismissed
                              ? const SizedBox.shrink()
                              : child!,
                          child: _Hidden(
                            hidden: !_wheels,
                            opacity: _faded,
                            child: Center(
                              child: Transform.translate(
                                offset: const Offset(0, -2.85),
                                child: GlassDateWheel._months(
                                  width: pop ? _popWidth : 408,
                                  value: _days.month,
                                  firstDate: widget.firstDate,
                                  lastDate: widget.lastDate,
                                  onChanged: on
                                      ? (m) => setState(
                                          () => _turnTo(m.year, m.month),
                                        )
                                      : null,
                                  brightness: widget.brightness,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// An arrow that turns as the mouse goes down on it, again after half a second and then ten times in a second until it is let go or left, as AppKit's
// calendar. A finger, a key and a screen reader press what [builder] makes once.
class _TurnsWhileHeld extends StatefulWidget {
  const _TurnsWhileHeld({required this.turn, required this.builder});

  /// Turns once; false where there is nothing further.
  final bool Function() turn;
  final Widget Function(VoidCallback press) builder;

  @override
  State<_TurnsWhileHeld> createState() => _TurnsWhileHeldState();
}

class _TurnsWhileHeldState extends State<_TurnsWhileHeld> {
  Timer? _next;
  bool _mouse = false;

  void _down(PointerDownEvent e) {
    if (e.kind != PointerDeviceKind.mouse || e.buttons != kPrimaryButton) {
      return;
    }
    _mouse = true;
    if (widget.turn()) _next = Timer(const Duration(milliseconds: 500), _again);
  }

  void _again() => _next = widget.turn()
      ? Timer(const Duration(milliseconds: 100), _again)
      : null;

  void _stop() => _next?.cancel();

  void _up() {
    _stop();
    // The button's own press comes after it in the same event.
    scheduleMicrotask(() => _mouse = false);
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: (e) {
      if (!context.size!.contains(e.localPosition)) _stop();
    },
    onPointerUp: (_) => _up(),
    onPointerCancel: (_) => _up(),
    child: widget.builder(() {
      if (!_mouse) widget.turn();
    }),
  );
}

// What fades out with [opacity] and, once [hidden], takes no touch, focus or screen reader's notice, keeping its room.
class _Hidden extends StatelessWidget {
  const _Hidden({
    required this.hidden,
    required this.opacity,
    required this.child,
  });

  final bool hidden;
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: hidden,
    child: ExcludeFocus(
      excluding: hidden,
      child: ExcludeSemantics(
        excluding: hidden,
        child: FadeTransition(opacity: opacity, child: child),
      ),
    ),
  );
}

/// What a [GlassDateWheel] turns through.
enum GlassDatePickerMode {
  /// The month, the day and the year.
  date,

  /// The hour, the minute and, on a twelve-hour clock, AM or PM.
  time,

  /// The day (its weekday, month and number), the hour, the minute and AM or PM.
  dateAndTime,
}

// A place across a wheel: the fraction of its width, and the points beyond that.
typedef _Place = (double, double);

// One wheel of a [_Wheels]. It is as wide as its widest word on the chosen row and [pad] more, or [width]. Its words stand with their left
// side (align -1), middle (0) or right side (1) at [at], and its chosen row grows round [round]. [sample] are the words it is measured by.
class _Column {
  const _Column(
    this.names, {
    this.pad = 0,
    this.width,
    this.at = (.5, 0),
    this.round = (.5, 0),
    this.align = 0,
    this.looping = false,
    this.label,
    Iterable<String>? sample,
  }) : sample = sample ?? names;

  final Iterable<String> names, sample;
  final double pad, align;
  final double? width;
  final _Place at, round;
  final bool looping;
  final String? label;
}

// Where a wheel stands: its [left] side and [width], which take its touches; where its words stand and its chosen row grows round; and how
// far to each side of there its words reach.
typedef _Spot = ({
  double left,
  double width,
  double at,
  double middle,
  double reach,
});

// Apple's wheels: 216 high on a cylinder 1.07 times as wide, seen with a perspective of 0.003; the chosen row's words [magnification] times
// larger, the others at 0.353 of the ink, the band laid over the chosen row. [extent] is a row's height, [squeeze] how close the rows
// stand on the cylinder, [size] the words'. The columns stand 5 points apart, together in the middle, [shift] points further from the start.
class _Wheels extends StatelessWidget {
  const _Wheels({
    required this.columns,
    required this.selection,
    required this.onChanged,
    required this.width,
    required this.extent,
    required this.squeeze,
    required this.size,
    required this.magnification,
    required this.band,
    required this.bandInset,
    this.bandShift = 0,
    this.shift = 0,
    this.dims = true,
    this.fade = (55, 100),
    this.brightness,
    this.semanticLabel,
    this.typing,
  });

  final List<_Column> Function(List<int> selection) columns;
  final List<int> selection;
  final ValueChanged<List<int>>? onChanged;
  final double width, extent, squeeze, size, magnification, band, bandInset;

  // How much further from the start the band's start stands than its end from the end.
  final double bandShift;

  // How much further from the start the wheels stand than in the middle.
  final double shift;

  // Whether its words take the disabled ink when it can't be used.
  final bool dims;

  // How far from the middle the rows start to fade, and where they are gone.
  final (double, double) fade;
  final Brightness? brightness;
  final String? semanticLabel;

  // Where digits can be typed into two of them.
  final _Typing? typing;

  static const _height = 216.0, _lift = -.1, _gap = 5.0;

  // The rows fade between [fade] points from the middle: whole to there, gone at its end.
  static GlassLinearGradient _fading((double, double) fade) =>
      GlassLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0x00FFFFFF),
          Color(0xFFFFFFFF),
          Color(0xFFFFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: [
          (_height / 2 - fade.$2) / _height,
          (_height / 2 - fade.$1) / _height,
          (_height / 2 + fade.$1) / _height,
          (_height / 2 + fade.$2) / _height,
        ],
      );

  static final _widest = _kept();

  // The widths measured so far, which a font that arrives makes wrong.
  static Map<String, double> _kept() {
    final widths = <String, double>{};
    PaintingBinding.instance.systemFonts.addListener(widths.clear);
    return widths;
  }

  static double _widestOf(_Column c, TextStyle style, TextDirection way) {
    final key =
        '${style.fontFamily}|${style.fontSize}|${style.fontWeight}|${c.sample.join('\n')}';
    if (_widest.length > 64) _widest.clear();
    return _widest.putIfAbsent(key, () {
      final paint = TextPainter(textDirection: way, maxLines: 1);
      var most = 0.0;
      for (final name in c.sample) {
        paint
          ..text = TextSpan(text: name, style: style)
          ..layout();
        most = math.max(most, paint.width);
      }
      paint.dispose();
      return most;
    });
  }

  // The wheels' places, the first at the start. Where they need more than there is, each gives up as much.
  List<_Spot> _spots(List<_Column> all, TextStyle style, TextDirection way) {
    final words = [for (final c in all) _widestOf(c, style, way)];
    final widths = [
      for (final (i, c) in all.indexed)
        c.width ?? words[i] * magnification + c.pad,
    ];
    final gaps = _gap * (all.length - 1),
        whole = widths.fold(gaps, (a, b) => a + b),
        over = math.max(0.0, whole - width) / all.length;
    final rtl = way == TextDirection.rtl;
    var x = (width - math.min(whole, width)) / 2 + shift;
    return [
      for (final (i, c) in all.indexed)
        () {
          final w = widths[i] - over, left = rtl ? width - x - w : x;
          x += w + _gap;
          final at = left + w * c.at.$1 + c.at.$2,
              middle = left + w * c.round.$1 + c.round.$2;
          final start = at - (c.align + 1) / 2 * words[i];
          final far = math.max(
            (start - middle).abs(),
            (start + words[i] - middle).abs(),
          );
          return (
            left: left,
            width: w,
            at: at,
            middle: middle,
            // A point to spare on each side, and no less than its own width.
            reach: [
              far * magnification + 1,
              middle - left,
              left + w - middle,
            ].reduce(math.max),
          );
        }(),
    ];
  }

  // The middle row of the two numbers that can be typed: what a finger taps, and while the keyboard is there the numbers themselves, as large as
  // the chosen row's, with a colon between them.
  List<Widget> _typed(
    BuildContext context,
    _Typing typing,
    List<_Column> shown,
    List<_Spot> spots,
    Color ink,
    double dark,
    double strong,
  ) {
    final (:hour, :minute, :open, :typed, :onTap, :field) = typing;
    final accent = accentTone(context, dark, strong),
        loc = RawWidgetsLocalizations.of(context);
    Color tone(TimeNumber number) =>
        typed.only == null || typed.only == number ? accent : ink;
    double place(int i) =>
        spots[i].middle + (spots[i].at - spots[i].middle) * magnification;
    Widget words(double x, double align, InlineSpan span) => Positioned(
      left: x,
      top: 0,
      bottom: 0,
      child: FractionalTranslation(
        translation: Offset(-(align + 1) / 2, 0),
        child: Transform.translate(
          offset: const Offset(0, _lift * 1.17),
          child: Center(child: Text.rich(span, maxLines: 1, softWrap: false)),
        ),
      ),
    );
    TextStyle style(Color color) => _words(size * magnification, color);
    String local(String digits) =>
        [for (final c in digits.characters) loc.formatDecimal(int.parse(c))]
            .join();
    // What is typed, and the wheel's own row for a number that isn't.
    final fresh = typed.digits.isEmpty,
        hours = fresh || typed.only == .minute
            ? shown[hour].names.elementAt(selection[hour])
            : local(typed.hourDigits),
        minutes = fresh || typed.only == .hour
            ? shown[minute].names.elementAt(selection[minute])
            : local(typed.minuteDigits),
        wide =
            _widestOf(
              shown[minute],
              DefaultTextStyle.of(context).style.merge(_words(size, ink)),
              Directionality.of(context),
            ) *
            magnification;
    return [
      for (final (i, number) in [
        (hour, TimeNumber.hour),
        (minute, TimeNumber.minute),
      ])
        Positioned(
          left: spots[i].left - _gap / 2,
          width: spots[i].width + _gap,
          top: (_height - band) / 2,
          height: band,
          // Of the field: a tap on it isn't one beside it.
          child: TapRegion(
            groupId: EditableText,
            behavior: HitTestBehavior.translucent,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onTap: () => onTap(number),
            ),
          ),
        ),
      Positioned(
        left: spots[hour].left,
        width: spots[minute].left + spots[minute].width - spots[hour].left,
        top: (_height - band) / 2,
        height: band,
        child: field,
      ),
      if (open)
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  words(
                    place(hour),
                    shown[hour].align,
                    TextSpan(text: hours, style: style(tone(.hour))),
                  ),
                  words(
                    (place(hour) + place(minute) - wide / 2) / 2,
                    0,
                    TextSpan(
                      text: ':',
                      style: style(typed.only == null ? accent : ink),
                    ),
                  ),
                  // One digit stands where the second of two does.
                  words(
                    place(minute),
                    0,
                    TextSpan(
                      children: [
                        if (minutes.characters.length == 1)
                          TextSpan(
                            text: local('0'),
                            style: style(const Color(0x00000000)),
                          ),
                        TextSpan(text: minutes, style: style(tone(.minute))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final on = onChanged != null, typing = this.typing;
    // Apple's wheels keep their size whatever the text size.
    return MediaQuery.withNoTextScaling(
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          final ink = on || !dims
              ? pageInk(context).at(dark, strong)
              : _wheelOff.at(dark, strong);
          final shown = columns(selection);
          final spots = _spots(
            shown,
            DefaultTextStyle.of(context).style.merge(_words(size, ink)),
            Directionality.of(context),
          );
          final shift = Directionality.of(context) == TextDirection.rtl
              ? -bandShift
              : bandShift;
          // Where a wheel's piece of the band starts, and how wide it is.
          (double, double) ringed(_Spot spot) {
            final left = math.max(spot.left, bandInset + shift),
                right = math.min(
                  spot.left + spot.width,
                  width - bandInset + shift,
                );
            return (left, math.max(0, right - left));
          }

          return SizedBox(
            width: width,
            height: _height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: ScrollConfiguration(
                      behavior: _WheelScroll(ScrollConfiguration.of(context)),
                      child: RawPicker(
                        columns: (s) => [
                          for (final c in columns(s))
                            RawPickerColumn(
                              itemCount: c.names.length,
                              itemLabel: c.names.elementAt,
                              looping: c.looping,
                              semanticLabel: c.label,
                            ),
                        ],
                        selection: selection,
                        onChanged: onChanged,
                        itemExtent: extent,
                        diameterRatio: 1.07,
                        squeeze: squeeze,
                        perspective: .003,
                        useMagnifier: magnification != 1,
                        magnification: magnification,
                        overAndUnderCenterOpacity: .353,
                        semanticLabel: semanticLabel,
                        itemBuilder: (context, d) {
                          final spot = spots[d.column];
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: spot.at - spot.middle + spot.reach,
                                top: 0,
                                bottom: 0,
                                child: FractionalTranslation(
                                  translation: Offset(
                                    -(shown[d.column].align + 1) / 2,
                                    0,
                                  ),
                                  child: Transform.translate(
                                    offset: const Offset(0, _lift),
                                    child: Center(
                                      child: Text(
                                        d.label,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: _words(size, ink),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                        // The keyboard's ring round a focused wheel's middle row: the wheel's piece of the band, and the band itself for a wheel
                        // alone.
                        columnBuilder: (context, d, wheel) => Stack(
                          fit: StackFit.expand,
                          children: [
                            wheel,
                            Positioned(
                              left:
                                  ringed(spots[d.column]).$1 -
                                  spots[d.column].middle +
                                  spots[d.column].reach,
                              width: ringed(spots[d.column]).$2,
                              top: (_height - band) / 2,
                              height: band,
                              child: IgnorePointer(
                                // Within the place: the wheels lie side by side, and the first and the last end at the page's margin.
                                child: Ring(
                                  shown: d.states.contains(WidgetState.focused),
                                  lap: Ring.wide,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Apple fades the rows far from the middle: whole to 55 points from it, nothing at 100 (the third rows at .53, the fourth
                        // at .27 of the others).
                        layoutBuilder: (context, wheels) => ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (r) => _fading(fade).createShader(r),
                          // A wheel reaches as far to both sides of where its chosen row grows round, and takes touches in its own place only.
                          child: Stack(
                            children: [
                              for (final (i, spot) in spots.indexed)
                                Positioned(
                                  left: spot.left - _gap / 2,
                                  width: spot.width + _gap,
                                  top: 0,
                                  bottom: 0,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        left:
                                            spot.middle -
                                            spot.reach -
                                            spot.left +
                                            _gap / 2,
                                        width: spot.reach * 2,
                                        top: 0,
                                        bottom: 0,
                                        // The chosen row of a number that is typed is drawn over the wheel, which turns behind it.
                                        child:
                                            i == typing?.hour ||
                                                i == typing?.minute
                                            ? _Beside(
                                                band: typing!.open ? band : 0,
                                                child: wheels[i],
                                              )
                                            : wheels[i],
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (typing != null)
                  ..._typed(context, typing, shown, spots, ink, dark, strong),
                IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: bandInset + bandShift,
                        end: bandInset - bandShift,
                      ),
                      child: SizedBox(
                        height: band,
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: _band.at(dark, strong),
                            shape: const StadiumBorder(),
                          ),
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
}

// What digits that are typed into the wheels of a time need: which wheels they are, what is typed, and what a tap on the middle row does.
typedef _Typing = ({
  int hour,
  int minute,
  bool open,
  TypedTime typed,
  ValueChanged<TimeNumber> onTap,
  Widget field,
});

// Shows all of a wheel but its chosen row, [band] high, which still takes touches.
class _Beside extends SingleChildRenderObjectWidget {
  const _Beside({required this.band, super.child});
  final double band;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBeside(band);

  @override
  void updateRenderObject(BuildContext context, _RenderBeside renderObject) =>
      renderObject.band = band;
}

class _RenderBeside extends RenderProxyBox {
  _RenderBeside(this._band);

  double _band;
  set band(double value) {
    if (value == _band) return;
    _band = value;
    markNeedsPaint();
  }

  final _clip = LayerHandle<ClipPathLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_band == 0) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    final side = (size.height - _band) / 2;
    _clip.layer = context.pushClipPath(
      needsCompositing,
      offset,
      Offset.zero & size,
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, side))
        ..addRect(Rect.fromLTWH(0, side + _band, size.width, side)),
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

// Wheels of a time into which digits can be typed, as into Apple's (iOS 27.2): a finger's tap on the middle row of the hours or the minutes brings the
// number keyboard, both numbers turn to the accent with a colon between them, and the wheels turn to what is right of what is typed. A second
// tap takes the one under it alone. A tap beside them or a turn of a wheel ends it. With keys a wheel takes digits by itself.
class _TypedWheels extends StatefulWidget {
  const _TypedWheels({
    required this.hour,
    required this.minute,
    required this.h24,
    required this.onTyped,
    required this.brightness,
    required this.builder,
  });

  // The places of the two wheels.
  final int hour, minute;
  final bool h24;

  // Takes the hour as its wheel has it, and the minute; null for what isn't typed or isn't one.
  final void Function(int? hour, int? minute)? onTyped;
  final Brightness? brightness;
  final Widget Function(_Typing? typing) builder;

  @override
  State<_TypedWheels> createState() => _TypedWheelsState();
}

class _TypedWheelsState extends State<_TypedWheels> {
  final _text = TextEditingController();
  late final _keys = FocusNode(
    debugLabel: 'digits of a wheel',
    skipTraversal: true,
  )..addListener(_focused);
  TimeNumber? _only;
  bool _open = false;

  @override
  void didUpdateWidget(_TypedWheels old) {
    super.didUpdateWidget(old);
    if (widget.onTyped == null) _keys.unfocus();
  }

  @override
  void dispose() {
    _text.dispose();
    _keys.dispose();
    super.dispose();
  }

  void _focused() {
    if (_keys.hasFocus == _open) return;
    setState(() {
      _open = _keys.hasFocus;
      _only = null;
      _text.clear();
    });
  }

  void _tap(TimeNumber number) {
    if (!_open) return _keys.requestFocus();
    if (_only == number) return;
    setState(() {
      _only = number;
      _text.clear();
    });
  }

  TypedTime _typed(String digits) =>
      TypedTime(digits, h24: widget.h24, only: _only);

  void _changed(String digits) {
    final typed = _typed(digits);
    setState(() {});
    if (typed.hour != null || typed.minute != null) {
      widget.onTyped?.call(typed.hour, typed.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTyped == null) return widget.builder(null);
    final loc = RawWidgetsLocalizations.of(context),
        digit = {
          for (var d = 0; d < 10; d++) ...{
            '$d': '$d',
            loc.formatDecimal(d): '$d',
          },
        };
    const clear = Color(0x00000000);
    return NotificationListener<ScrollStartNotification>(
      onNotification: (start) {
        if (start.dragDetails != null) _keys.unfocus();
        return false;
      },
      child: widget.builder((
        hour: widget.hour,
        minute: widget.minute,
        open: _open,
        typed: _typed(_text.text),
        onTap: _tap,
        field: ExcludeSemantics(
          child: IgnorePointer(
            child: EditableText(
              controller: _text,
              focusNode: _keys,
              keyboardType: TextInputType.number,
              keyboardAppearance:
                  widget.brightness ?? MediaQuery.platformBrightnessOf(context),
              autocorrect: false,
              enableSuggestions: false,
              enableInteractiveSelection: false,
              rendererIgnoresPointer: true,
              showCursor: false,
              // Smaller words make a phone's browser zoom in.
              style: const TextStyle(color: clear, fontSize: 16, height: 1),
              cursorColor: clear,
              backgroundCursorColor: clear,
              inputFormatters: [
                TextInputFormatter.withFunction((_, next) {
                  final text = _typed(
                    [for (final c in next.text.characters) ?digit[c]].join(),
                  ).digits;
                  return TextEditingValue(
                    text: text,
                    selection: TextSelection.collapsed(offset: text.length),
                  );
                }),
              ],
              onChanged: _changed,
              onSubmitted: (_) => _keys.unfocus(),
              onTapOutside: (_) => _keys.unfocus(),
            ),
          ),
        ),
      )),
    );
  }
}

// The app's scrolling, for wheels, which a gentle flick doesn't throw.
class _WheelScroll extends OtherScrolling {
  const _WheelScroll(super.inner);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _WheelPhysics(parent: super.getScrollPhysics(context));
}

class _WheelPhysics extends ScrollPhysics {
  const _WheelPhysics({super.parent});

  @override
  _WheelPhysics applyTo(ScrollPhysics? ancestor) =>
      _WheelPhysics(parent: buildParent(ancestor));

  // Let go of more slowly than this, Apple's wheel settles on the row it stands at; faster, it runs on as a list does.
  @override
  double get minFlingVelocity => 320;
}

// Apple's date and time wheels: rows 29.06 high, 1.158 close, their words 20.06 points and 1.17 times that on the chosen row, which is
// as tall as the band (34). A wheel of words: rows 32 high, 1.356 close, words 21.4 points, none larger, a band of 32.
const _dateExtent = 29.06,
    _dateSqueeze = 1.158,
    _dateSize = 20.06,
    _dateGrow = 1.17;

/// A wheel of words to turn one of them to the middle, as iOS draws SwiftUI's wheel Picker.
///
/// ```dart
/// GlassPicker(items: const ['Small', 'Medium', 'Large'], value: size, onChanged: (next) => setState(() => size = next))
/// ```
class GlassPicker extends StatelessWidget {
  /// Creates a wheel of [items], [value] in the middle.
  const GlassPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.looping = false,
    this.semanticLabel,
    this.brightness,
  });

  /// What it offers.
  final List<String> items;

  /// The index of the chosen item.
  final int value;

  /// Called with the index of the item the wheel comes to rest on; null: it can't be used (it looks the same, as Apple's does, but takes no touch or key and a screen reader hears it as not enabled).
  final ValueChanged<int>? onChanged;

  /// Whether the last item is followed by the first again.
  final bool looping;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => MacScaled(
    child: LayoutBuilder(
      builder: (context, room) => _Wheels(
        columns: (_) => [
          _Column(
            items,
            width: room.maxWidth,
            looping: looping,
            label: semanticLabel,
          ),
        ],
        selection: [value],
        onChanged: onChanged == null ? null : (s) => onChanged!(s.first),
        width: room.maxWidth,
        extent: 32,
        squeeze: 1.356,
        size: 21.4,
        magnification: 1,
        band: 32,
        bandInset: 9,
        // Apple's wheel of words looks the same when it can't be used (its words stay black); it still takes no touch or key.
        dims: false,
        brightness: brightness,
        semanticLabel: semanticLabel,
      ),
    ),
  );
}

/// Wheels to turn to a date, a time, or both, as iOS draws SwiftUI's wheel DatePicker: 320 points wide, the band over the chosen row.
///
/// Like Apple's, the wheels keep their 320 points in any room and stand in its middle: in a wider room they leave the same room on both
/// sides, and in a narrower one they reach past both sides alike (with 12-hour time the AM and PM column stays inside from about 298
/// points). Give them 320 to keep every word inside.
///
/// A finger's tap on the chosen hour or minute brings a number keyboard, as on an iPhone: 845 is 8:45. With a keyboard of its own each wheel
/// takes what is typed while it has the focus.
///
/// ```dart
/// SizedBox(width: 320, child: GlassDateWheel(value: alarm, onChanged: (next) => setState(() => alarm = next), mode: GlassDatePickerMode.time))
/// ```
class GlassDateWheel extends StatelessWidget {
  /// Creates wheels showing [value].
  const GlassDateWheel({
    super.key,
    required this.value,
    required this.onChanged,
    this.mode = GlassDatePickerMode.date,
    this.firstDate,
    this.lastDate,
    this.alwaysUse24HourFormat,
    this.semanticLabel,
    this.brightness,
  }) : _monthsOnly = false,
       _width = null;

  const GlassDateWheel._months({
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.brightness,
    double width = 408,
  }) : mode = GlassDatePickerMode.date,
       alwaysUse24HourFormat = false,
       semanticLabel = null,
       _monthsOnly = true,
       _width = width;

  // The time wheels a compact GlassDatePicker opens: the inline time wheels in 231.7 points, the band 15.7 in.
  const GlassDateWheel._popover({
    required this.value,
    required this.onChanged,
    this.alwaysUse24HourFormat,
    this.brightness,
  }) : mode = GlassDatePickerMode.time,
       firstDate = null,
       lastDate = null,
       semanticLabel = null,
       _monthsOnly = false,
       _width = _popTimeWidth;

  /// The date and time shown.
  final DateTime value;

  /// Called with the new date and time when a wheel comes to rest; null: they can't be used, and show it.
  final ValueChanged<DateTime>? onChanged;

  /// Which wheels show.
  final GlassDatePickerMode mode;

  /// The earliest it offers; null: a hundred years back.
  final DateTime? firstDate;

  /// The latest it offers; null: a hundred years on.
  final DateTime? lastDate;

  /// Whether the hours go to 23 without AM and PM; null: as the device's settings or else the language say.
  final bool? alwaysUse24HourFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  final bool _monthsOnly;

  // The wheels' width when not Apple's usual (320, or 408 for the calendar's months): their columns keep their places round the middle.
  final double? _width;

  // Apple's wheels keep their 320 points in any room and stand in its middle: a wider room leaves the same room on both sides, a narrower one
  // has them reach past both sides alike (the band 69 to 371 points across in frames 250 to 400 wide round 220, the three modes and right to
  // left alike).
  @override
  Widget build(BuildContext context) {
    final wheels = _wheels(context);
    return _width == null
        ? OverflowBox(
            minWidth: 320,
            maxWidth: 320,
            fit: OverflowBoxFit.deferToChild,
            child: wheels,
          )
        : wheels;
  }

  Widget _wheels(BuildContext context) {
    final loc = RawWidgetsLocalizations.of(context),
        rtl = Directionality.of(context) == TextDirection.rtl;
    final first = firstDate ?? DateTime(value.year - 100),
        last = lastDate ?? DateTime(value.year + 100);
    final years = [for (var y = first.year; y <= last.year; y++) y];
    final months = [
      for (var m = 1; m <= 12; m++) loc.formatMonth(DateTime(2000, m)),
    ];
    final start = DateTime(first.year, first.month, first.day),
        days = _daysBetween(start, last) + 1;
    // The weekday stands where the language writes it in a full date: before the day, or after it.
    final after =
        loc.formatFullDate(_sample).startsWith(loc.formatYear(_sample)) ||
        loc.formatFullDate(_sample).startsWith(loc.formatDecimal(_sample.day));
    String dayName(int i) {
      final d = DateTime(start.year, start.month, start.day + i),
          day = loc.formatShortMonthDay(d),
          weekday = _weekday(
            context,
            d.weekday,
            loc.formatShortWeekday(d.weekday),
          );
      return after ? '$day $weekday' : '$weekday $day';
    }

    final h24 = _hours24(context, alwaysUse24HourFormat);
    final parts = _monthsOnly
        ? [
            for (final part in _dateParts(loc))
              if (part != _Part.day) part,
          ]
        : _partsOf(mode, loc, h24: h24, rtl: rtl);
    final time = mode == GlassDatePickerMode.time;
    int of(List<int> rows, _Part part) => rows[parts.indexOf(part)];
    List<String> count(int from, int to) => [
      for (var i = from; i <= to; i++) loc.formatDecimal(i),
    ];
    // Where numbers end, so that a 9 stands under the last figure of a 10.
    const ends = (0.0, 25.9), grows = (0.0, 8.2);
    _Column column(_Part part, List<int> rows) {
      switch (part) {
        case _Part.year:
          return _Column(
            [for (final y in years) loc.formatYear(DateTime(y))],
            pad: 18.7,
            at: const (.5, .5),
            round: const (.5, .5),
            label: loc.dateFieldYearLabel,
          );
        case _Part.month:
          // Further in after a day than after a year or first.
          final (at, round) = switch (parts.indexOf(part)) {
            0 => rtl ? (-3.2, -26.7) : (6.8, 37.1),
            final i when parts[i - 1] == _Part.day => (10.3, 16.0),
            _ => (.2, .2),
          };
          return _Column(
            months,
            pad: 19.2,
            at: (0, at),
            round: (0, round),
            align: -1,
            looping: true,
            label: loc.dateFieldMonthLabel,
          );
        case _Part.day:
          final mark = _dayMark(loc),
              all = [for (final d in count(1, 31)) '$d$mark'];
          final ending = mark.isEmpty || mark == '.';
          return _Column(
            all.take(
              _daysIn(years[of(rows, _Part.year)], of(rows, _Part.month) + 1),
            ),
            sample: all,
            pad: 20.9,
            at: ending ? ends : const (0, .2),
            round: ending ? grows : const (0, .2),
            align: ending ? 1 : -1,
            looping: true,
            label: loc.dateFieldDayLabel,
          );
        case _Part.date:
          final all = Iterable.generate(days, dayName);
          return _Column(
            all,
            sample: all.take(366),
            pad: 6,
            at: rtl ? const (0, 3) : const (1, -12.3),
            round: rtl ? const (0, -15) : const (1, -12.3),
            align: rtl ? -1 : 1,
            label: loc.dateFieldDayLabel,
          );
        case _Part.hour:
          return _Column(
            h24 ? count(0, 23) : count(1, 12),
            pad: time ? 30.7 : 20.7,
            at: ends,
            round: grows,
            align: 1,
            looping: true,
            label: loc.timePickerHourLabel,
          );
        case _Part.minute:
          final zero = loc.formatDecimal(0);
          return _Column(
            [for (final m in count(0, 59)) m.length < 2 ? '$zero$m' : m],
            pad: 21.2,
            looping: true,
            label: loc.timePickerMinuteLabel,
          );
        case _Part.half:
          return _Column(
            [loc.anteMeridiemAbbreviation, loc.postMeridiemAbbreviation],
            pad: time ? 30.1 : 16.1,
            label: loc.timeFieldDayPeriodLabel,
          );
      }
    }

    DateTime at(List<int> rows) {
      var day = value, hour = value.hour, minute = value.minute;
      if (_monthsOnly) {
        return DateTime(years[of(rows, _Part.year)], of(rows, _Part.month) + 1);
      } else if (mode == GlassDatePickerMode.date) {
        day = DateTime(
          years[of(rows, _Part.year)],
          of(rows, _Part.month) + 1,
          of(rows, _Part.day) + 1,
        );
      } else {
        final row = of(rows, _Part.hour);
        minute = of(rows, _Part.minute);
        hour = h24 ? row : (row + 1) % 12 + 12 * of(rows, _Part.half);
        if (mode == GlassDatePickerMode.dateAndTime) {
          day = DateTime(
            start.year,
            start.month,
            start.day + of(rows, _Part.date),
          );
        }
      }
      return DateTime(day.year, day.month, day.day, hour, minute);
    }

    final popover = time && _width != null;
    final rows = [
      for (final part in parts)
        switch (part) {
          _Part.year => value.year - first.year,
          _Part.month => value.month - 1,
          _Part.day => value.day - 1,
          _Part.date => _daysBetween(start, value),
          _Part.hour => h24 ? value.hour : (value.hour + 11) % 12,
          _Part.minute => value.minute,
          _Part.half => value.hour ~/ 12,
        },
    ];
    Widget wheels(_Typing? typing) => MacScaled(
      child: _Wheels(
        columns: (rows) => [for (final part in parts) column(part, rows)],
        selection: rows,
        onChanged: onChanged == null ? null : (rows) => onChanged!(at(rows)),
        typing: typing,
        width: _width ?? 320,
        extent: _dateExtent,
        squeeze: _dateSqueeze,
        size: _dateSize,
        magnification: _dateGrow,
        band: 34,
        bandInset: popover
            ? 15.7
            : _monthsOnly
            ? 16.5
            : 9,
        // The calendar's month and year stand a little further from the start than in the middle, their band too.
        bandShift: _monthsOnly ? 4.17 : 0,
        shift: _monthsOnly ? 3 : 0,
        // In Apple's time glass the rows two from the middle stand at .72 of the next ones, and the third are gone.
        fade: popover ? (50, 78) : (55, 100),
        brightness: brightness,
        semanticLabel: semanticLabel,
      ),
    );
    final hours = parts.indexOf(_Part.hour),
        minutes = parts.indexOf(_Part.minute);
    return hours < 0
        ? wheels(null)
        : _TypedWheels(
            hour: hours,
            minute: minutes,
            h24: h24,
            onTyped: onChanged == null
                ? null
                : (hour, minute) {
                    final next = [...rows];
                    if (hour != null) {
                      next[hours] = h24 ? hour : (hour + 11) % 12;
                    }
                    if (minute != null) next[minutes] = minute;
                    if (!listEquals(next, rows)) onChanged!(at(next));
                  },
            brightness: brightness,
            builder: wheels,
          );
  }
}

// What a date wheel's column turns.
enum _Part { year, month, day, date, hour, minute, half }

// The columns in the order they are read. A date's is the one the language writes a day in. The hours stand left of the minutes in every
// language, right to left too, as a clock's digits do; AM and PM come where the language says them.
List<_Part> _partsOf(
  GlassDatePickerMode mode,
  RawWidgetsLocalizations loc, {
  required bool h24,
  required bool rtl,
}) {
  if (mode == GlassDatePickerMode.date) return _dateParts(loc);
  final clock = rtl
          ? const [_Part.minute, _Part.hour]
          : const [_Part.hour, _Part.minute],
      halfFirst = loc.timeFieldPattern().startsWith('a');
  return [
    if (mode == GlassDatePickerMode.dateAndTime) _Part.date,
    if (!h24 && halfFirst) _Part.half,
    ...clock,
    if (!h24 && !halfFirst) _Part.half,
  ];
}

// A day whose year, month and day can't be mistaken for one another.
final _sample = DateTime(2033, 11, 22);

List<_Part> _dateParts(RawWidgetsLocalizations loc) {
  final written = loc.formatMediumDate(_sample);
  if (written.startsWith(loc.formatYear(_sample))) {
    return const [_Part.year, _Part.month, _Part.day];
  }
  return written.startsWith(loc.formatDecimal(_sample.day))
      ? const [_Part.day, _Part.month, _Part.year]
      : const [_Part.month, _Part.day, _Part.year];
}

// What a language writes right after a day's number: "9." in German, "9日" in Japanese.
String _dayMark(RawWidgetsLocalizations loc) {
  final written = loc.formatFullDate(_sample),
      day = loc.formatDecimal(_sample.day),
      after = written.indexOf(day) + day.length;
  if (after < day.length || after >= written.length) return '';
  return const ['.', '日', '일'].contains(written[after]) ? written[after] : '';
}

// Whether the hours go to 23: as asked, else as the device's settings or the language say. A browser doesn't tell its settings.
bool _hours24(BuildContext context, bool? asked) =>
    asked ??
    MediaQuery.alwaysUse24HourFormatOf(context) ||
        !RawWidgetsLocalizations.of(context).timeFieldPattern().contains('a');

// A compact date picker's capsule: the tertiary fill (239 on white, 29 on black).
const _capsuleFill = Tones(
  Color(0x1F767680),
  Color(0x3D767680),
  Color(0x1F767680),
  Color(0x3D767680),
);

// How much of a capsule's words is left while it is pressed on a phone or an iPad, in light and in dark, and how long they take there and
// back. A Mac's isn't measured.
const _held = (light: .2, dark: .4), _heldTime = .5;

// How a compact date picker's glass comes and goes, read from films of Apple's picture by picture: it opens 0.1 s after the lift on a spring of
// 0.335 s and 0.18 bounce, and closes 0.047 s after the tap beside it on one of 0.34 s and 0.1 bounce, over its capsule and under it alike.
const _compactFeel = GlassPopoverFeel(
  delay: Duration(milliseconds: 100),
  duration: Duration(milliseconds: 335),
  bounce: .18,
  closeDelay: Duration(milliseconds: 47),
  closeDuration: Duration(milliseconds: 340),
  closeBounce: .1,
);

// A formatted value reads in its own order on a page of the other direction ("3:30 PM", not "PM 3:30", on a right-to-left page): its words
// take the direction of their first strong letter, as a first-strong isolate does and as Apple's capsules show them. With no strong letter
// (digits and signs) they read left to right.
TextDirection _ownWay(String s) {
  for (final r in s.runes) {
    if (r == 0x200F || r == 0x061C) return TextDirection.rtl;
    if (r == 0x200E) return TextDirection.ltr;
    if (!_letter.hasMatch(String.fromCharCode(r))) continue;
    final rtl =
        (r >= 0x0590 && r <= 0x08FF) ||
        (r >= 0xFB1D && r <= 0xFDFF) ||
        (r >= 0xFE70 && r <= 0xFEFF) ||
        (r >= 0x10800 && r <= 0x10FFF) ||
        (r >= 0x1E800 && r <= 0x1EFFF);
    return rtl ? TextDirection.rtl : TextDirection.ltr;
  }
  return TextDirection.ltr;
}

final _letter = RegExp(r'\p{L}', unicode: true);

/// A day, a time or both on grey capsules that open a calendar or time wheels on glass, as iOS draws SwiftUI's compact DatePicker.
///
/// The day reads as the locale's medium date ("Mar 14, 2027"), at every text size. The words of
/// the capsule whose glass is there take the accent. A day chosen or a wheel turned changes [value] and leaves the glass open; a tap beside
/// it, Escape or the system's back closes it. Where the capsules don't fit side by side, the time goes under the day.
///
/// With a Mac's sizes ([GlassDevice]) there is no glass to open, as AppKit's date picker in its text style has none: the month, day and year
/// and the hours and minutes are typed, in the reader's order, or stepped with the arrow keys or the small stepper beside each. They lie in
/// AppKit's white box with a line, 26 high, the part being typed on the accent with white words; [fieldStyle] asks for a grey capsule. Phones and
/// iPads keep the calendar and the wheels.
///
/// Without [onChanged] it can't be used: the capsules lose their fill and keep their ink, as Apple's do, take no touch or key, and a screen
/// reader hears them as not enabled.
///
/// ```dart
/// GlassDatePicker(
///   value: start,
///   onChanged: (next) => setState(() => start = next),
///   firstDate: DateTime(2026),
///   lastDate: DateTime(2027),
///   mode: GlassDatePickerMode.dateAndTime,
/// )
/// ```
class GlassDatePicker extends StatefulWidget {
  /// Creates capsules showing [value].
  const GlassDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.mode = GlassDatePickerMode.date,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.fieldStyle,
    this.semanticLabel,
    this.errorText,
    this.brightness,
  });

  /// The chosen day and time.
  final DateTime value;

  /// Called with the day or time chosen, the other part of [value] kept; null: it can't be used.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// A day ([GlassDatePickerMode.date]), a time, or a day and a time.
  final GlassDatePickerMode mode;

  /// Today, its number in the accent colour on a faint disc of it in the calendar; null: the device's today.
  final DateTime? currentDate;

  /// Which days the calendar lets be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// A 24-hour clock; null: as the device's settings or else the language say.
  final bool? alwaysUse24HourFormat;

  /// With a Mac's sizes, what the typed day and time lie in: a white box with a line ([GlassTextFieldStyle.bordered]) when null, or a grey
  /// capsule ([GlassTextFieldStyle.filled]). Phones and iPads keep their capsules.
  final GlassTextFieldStyle? fieldStyle;

  /// What a screen reader calls it, as the label beside it reads.
  final String? semanticLabel;

  /// What is wrong with the day or the time, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassDatePicker> createState() => _GlassDatePickerState();
}

class _GlassDatePickerState extends State<GlassDatePicker> {
  // Which capsule's glass is there (0 the day's, 1 the time's), and which one the glass shows, also while it goes back.
  int? _open;
  int _shown = 0;

  // The capsules, and how far the middle of the one that the glass shows lies from the left end of them all, as it last came or went.
  final _all = GlobalKey(), _capsules = [GlobalKey(), GlobalKey()];
  double? _middle;

  void _measure() {
    final all = _all.currentContext?.findRenderObject(),
        one = _capsules[_shown].currentContext?.findRenderObject();
    _middle = all is RenderBox && one is RenderBox && one.hasSize
        ? one.localToGlobal(one.size.center(Offset.zero), ancestor: all).dx
        : null;
  }

  @override
  void didUpdateWidget(GlassDatePicker old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null ||
        (widget.mode == GlassDatePickerMode.date && _shown == 1) ||
        (widget.mode == GlassDatePickerMode.time && _shown == 0)) {
      _open = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // At a Mac's sizes a day and a time are fields and have no glass to open.
    if (macSizesAt(context)) _open = null;
  }

  void _toggle(int which) => setState(() {
    _open = _open == which ? null : which;
    _shown = which;
    _measure();
  });

  void _chose(DateTime value) => widget.onChanged?.call(value);

  // Apple's glass keeps off the capsules, alone as in a list's row: 8.25 points under their foot, or over their top where there is more room
  // over them; its end 3.75 points past the picker's end for the day's glass and .75 for the time's. It grows from that edge, over or under the middle of
  // its capsule, keeps 20 points from the sides, and right to left it is mirrored. (One capsule in a form: calendar 37.25-357.75, foot 430, for 226.7-354 at
  // 438-472; wheels 122.4-354.75 over 267-354. A day and a time on a phone 440 wide, alone and in a form, either way round: the rim 8.5
  // under the capsules' foot, the end 3.5-3.85 past the picker's for the day, .8-.85 for the time.)
  ({Offset topLeft, Offset growsFrom}) _place(
    Rect anchor,
    Size glass,
    Rect room,
  ) {
    final ltr = Directionality.of(context) == TextDirection.ltr,
        past = _shown == 0 ? 3.75 : .75;
    final end = ltr ? anchor.right + past : anchor.left - past;
    final under = room.bottom - anchor.center.dy >= anchor.center.dy - room.top,
        edge = under ? anchor.bottom + 8.25 : anchor.top - 8.25;
    final top = under ? edge : edge - glass.height;
    return (
      topLeft: Offset(
        (ltr ? end - glass.width : end).clamp(
          room.left,
          math.max(room.left, room.right - glass.width),
        ),
        top.clamp(room.top, math.max(room.top, room.bottom - glass.height)),
      ),
      growsFrom: Offset(switch (_middle) {
        final middle? => anchor.left + middle,
        null => end,
      }, edge),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = RawWidgetsLocalizations.of(context),
        on = widget.onChanged != null,
        value = widget.value;
    final desk = macSizesAt(context),
        body = MediaQuery.textScalerOf(context).scale(Sizes.of(context).body),
        h24 = _hours24(context, widget.alwaysUse24HourFormat);
    final day = widget.mode != GlassDatePickerMode.time,
        time = widget.mode != GlassDatePickerMode.date;
    // Apple's capsule is as tall as its line and 14 points, 36 with a time in it (34.33 and 36 at 17 points, 53.67 and 54 at accessibility
    // 2). With a Mac's sizes 24 high, as its small controls: ours.
    // AppKit's box is 26.
    final boxed =
        desk &&
        (widget.fieldStyle ?? GlassTextFieldStyle.bordered) ==
            GlassTextFieldStyle.bordered;
    final tall = 34.33 + 1.19 * (body - 17),
        height = desk
            ? body * 16 / 13 + (boxed ? 10 : 8)
            : time
            ? math.max(36.0, tall + .33)
            : tall;
    final words = [
      // Apple's capsule writes the medium date ("Nov 20, 2026") once its row is laid out, at every size and on an iPad; the short date
      // ("11/20/26") shows only before that.
      if (day) loc.formatMediumDate(value),
      // The day period stands a narrow space after the minutes, as Apple writes it.
      if (time)
        loc
            .formatTimeOfDay(
              RawTimeOfDay(hour: value.hour, minute: value.minute),
              alwaysUse24HourFormat: h24,
            )
            .replaceAll(' ', '\u202F'),
    ];
    final which = [if (day) 0, if (time) 1];
    return FieldWithError(
      errorText: widget.errorText,
      enabled: on,
      start: desk ? (boxed ? 8 : 10) : 12,
      brightness: widget.brightness,
      child: GlassPopover.internal(
        open: _open != null,
        onOpenChanged: (open) => open
            ? null
            : setState(() {
                _open = null;
                _measure();
              }),
        // As iOS's compact date picker: its calendar leaves the tint under it as it is.
        greysTint: false,
        folds: true,
        brightness: widget.brightness,
        margin: 20,
        place: _place,
        feel: _compactFeel,
        shape: _pickerShape(context),
        semanticLabel: widget.semanticLabel,
        content: (context) => MacScaled(
          child: _shown == 0
              ? _short(
                  _popWidth,
                  GlassCalendar._popover(
                    value: value,
                    onChanged: on
                        ? (d) => _chose(
                            DateTime(
                              d.year,
                              d.month,
                              d.day,
                              value.hour,
                              value.minute,
                            ),
                          )
                        : null,
                    firstDate: widget.firstDate,
                    lastDate: widget.lastDate,
                    currentDate: widget.currentDate,
                    selectableDayPredicate: widget.selectableDayPredicate,
                    brightness: widget.brightness,
                  ),
                )
              // Apple's time glass shows 204.3 points of the 216 the wheels take, their middle in its middle.
              : SizedBox(
                  width: _popTimeWidth,
                  height: 204.3,
                  child: ClipRect(
                    child: OverflowBox(
                      minHeight: _Wheels._height,
                      maxHeight: _Wheels._height,
                      child: GlassDateWheel._popover(
                        value: value,
                        onChanged: on ? _chose : null,
                        alwaysUse24HourFormat: h24,
                        brightness: widget.brightness,
                      ),
                    ),
                  ),
                ),
        ),
        child: TonesChange(
          brightness: widget.brightness,
          builder: (context, dark, strong) => Wrap(
            key: _all,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var i = 0; i < which.length; i++)
                if (desk && which[i] == 0)
                  DateField(
                    value: value,
                    onChanged: widget.onChanged,
                    firstDate: widget.firstDate,
                    lastDate: widget.lastDate,
                    semanticLabel: widget.semanticLabel,
                    height: height,
                    style: _words(body, pageInk(context).at(dark, strong)),
                    fill: boxed
                        ? deskFieldPaper(on: on, dark: dark, strong: strong)
                        : on
                        ? _capsuleFill.at(dark, strong)
                        : const Color(0x00000000),
                    line: boxed ? deskFieldLine(dark, strong) : null,
                    dark: dark,
                    strong: strong,
                  )
                else if (desk && which[i] == 1)
                  TimeField(
                    value: value,
                    onChanged: widget.onChanged,
                    use24HourFormat: h24,
                    semanticLabel: widget.semanticLabel,
                    height: height,
                    style: _words(body, pageInk(context).at(dark, strong)),
                    fill: boxed
                        ? deskFieldPaper(on: on, dark: dark, strong: strong)
                        : on
                        ? _capsuleFill.at(dark, strong)
                        : const Color(0x00000000),
                    line: boxed ? deskFieldLine(dark, strong) : null,
                    dark: dark,
                    strong: strong,
                  )
                else
                  RawButton(
                    key: _capsules[which[i]],
                    onPressed: on ? () => _toggle(which[i]) : null,
                    expanded: _open == which[i],
                    semanticLabel: widget.semanticLabel,
                    semanticValue: which[i] == 0
                        ? loc.formatFullDate(value)
                        : words[i],
                    builder: (context, states, _) => Ring(
                      shown: states.contains(WidgetState.focused),
                      shape: const GlassShape.capsule(),
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: on
                              ? _capsuleFill.at(dark, strong)
                              : const Color(0x00000000),
                          shape: const StadiumBorder(),
                        ),
                        child: SizedBox(
                          height: height,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: desk ? 10 : 12,
                            ),
                            // A screen reader hears the label and the whole day or time as its value, not the capsule's words.
                            child: Center(
                              widthFactor: 1,
                              // In a row too narrow for them, as with the largest text on a phone, they are drawn smaller and not cut.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: ExcludeSemantics(
                                  child: Eased(
                                    to:
                                        !desk &&
                                            states.contains(WidgetState.pressed)
                                        ? _held.light +
                                              (_held.dark - _held.light) * dark
                                        : 1,
                                    seconds: _heldTime,
                                    curve: const CriticalSpring(
                                      14.3 * _heldTime,
                                    ),
                                    builder: (context, left, _) {
                                      final ink = _open == which[i]
                                          ? controlTone(
                                              context,
                                              dark,
                                              strong,
                                              Tinted.words,
                                            )
                                          : pageInk(context).at(dark, strong);
                                      return Text(
                                        words[i],
                                        textDirection: _ownWay(words[i]),
                                        maxLines: 1,
                                        softWrap: false,
                                        textScaler: TextScaler.noScaling,
                                        style: _words(
                                          body,
                                          ink.withValues(alpha: ink.a * left),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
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

// The hues round Apple's colour well, every 15 degrees clockwise from the right (sampled 12.5 points from its middle).
const _hues = <Color>[
  Color(0xFFE84746),
  Color(0xFFD84774),
  Color(0xFFC948A5),
  Color(0xFFBA44D0),
  Color(0xFFA347D9),
  Color(0xFF8848E1),
  Color(0xFF6D48E7),
  Color(0xFF6176E7),
  Color(0xFF569FE7),
  Color(0xFF45C3E6),
  Color(0xFF4BD0CB),
  Color(0xFF4ADBAC),
  Color(0xFF49E88C),
  Color(0xFF62E874),
  Color(0xFF7AE95F),
  Color(0xFF8DE748),
  Color(0xFFAAE54E),
  Color(0xFFC6E44C),
  Color(0xFFE3E349),
  Color(0xFFE8D04B),
  Color(0xFFE8BA4B),
  Color(0xFFE8A446),
  Color(0xFFE88A4A),
  Color(0xFFE86A47),
];

// The well: the colour in a disc 9 points round, a gap to 11, then a ring of hues 3 wide; 28 across at every text size (AX2). On an iPad: a disc
// of 13, a ring from 15 to 17.75, 35.5 across.
// The line round a swatch whose colour runs into the page: near black in the dark, near white in the light, more the nearer it is. Apple
// draws none, as its picker always stands on glass; ours also stands on a page.
BorderSide _edge(Color colour, double dark) {
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  final page = Color.lerp(white, black, dark)!,
      seen = Color.alphaBlend(colour, page),
      apart = [
        (seen.r - page.r).abs(),
        (seen.g - page.g).abs(),
        (seen.b - page.b).abs(),
      ].reduce(math.max),
      shown = (2 - apart / .15).clamp(0.0, 1.0);
  return shown == 0
      ? BorderSide.none
      : BorderSide(
          color: Color.lerp(black, white, dark)!.withValues(alpha: .3 * shown),
        );
}

class _WellPainter extends CustomPainter {
  const _WellPainter(this.colour, this.edge, {this.wide = false});

  final Color colour;
  final BorderSide edge;
  final bool wide;

  static final _ring = GlassSweepGradient(
    colors: [..._hues, _hues.first],
    stops: [for (var i = 0; i <= _hues.length; i++) i / _hues.length],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        inner = wide ? 15.0 : 11.0,
        outer = wide ? 17.75 : 14.0;
    canvas
      ..drawCircle(
        c,
        (inner + outer) / 2,
        Paint()
          ..shader = _ring.createShader(
            Rect.fromCircle(center: c, radius: outer),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = outer - inner,
      )
      ..drawCircle(c, wide ? 13 : 9, Paint()..color = colour);
    if (edge != BorderSide.none) {
      canvas.drawCircle(c, wide ? 12.5 : 8.5, edge.toPaint());
    }
  }

  @override
  bool shouldRepaint(_WellPainter old) =>
      old.colour != colour || old.edge != edge || old.wide != wide;
}

// The rim of a Mac's well.
const _wellRim = Tones(
  Color(0x18000000),
  Color(0x1AFFFFFF),
  Color(0x66000000),
  Color(0x66FFFFFF),
);

// A Mac's well: a capsule 44 by 24, a rim 3 wide, the colour within it with a line of its own, darker in the light and lighter in the dark.
class _DeskWellPainter extends CustomPainter {
  const _DeskWellPainter(this.colour, {required this.rim, required this.dark});

  final Color colour, rim;
  final double dark;

  @override
  void paint(Canvas canvas, Size size) {
    final all = RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
        inner = all.deflate(3);
    canvas
      ..drawDRRect(all, inner, Paint()..color = rim)
      ..drawRRect(inner, Paint()..color = colour)
      ..drawRRect(
        inner.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Color.lerp(
            const Color(0x26000000),
            const Color(0x4DFFFFFF),
            dark,
          )!,
      );
  }

  @override
  bool shouldRepaint(_DeskWellPainter old) =>
      old.colour != colour || old.rim != rim || old.dark != dark;
}

// A colour as a screen reader says it where it is the value of something: its name and then its code, 'Red #FF4015'.
String _told(BuildContext context, Color c) =>
    '${PlainColour.of(c).called(context)} #${_hexOf(c)}';

// The code of a colour without its opacity, as in 'FF4015'.
String _hexOf(Color c) =>
    (c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

// Apple's colour grid: twelve columns of ten, the greys over the hues, light and dark alike.
const _grid = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFEBEBEB),
  Color(0xFFD6D6D6),
  Color(0xFFC2C2C2),
  Color(0xFFADADAD),
  Color(0xFF999999),
  Color(0xFF858585),
  Color(0xFF707070),
  Color(0xFF5C5C5C),
  Color(0xFF474747),
  Color(0xFF333333),
  Color(0xFF000000),
  Color(0xFF00374A),
  Color(0xFF011D57),
  Color(0xFF11053B),
  Color(0xFF2E063D),
  Color(0xFF3C071B),
  Color(0xFF5C0701),
  Color(0xFF5A1C00),
  Color(0xFF583300),
  Color(0xFF563D00),
  Color(0xFF666100),
  Color(0xFF4F5504),
  Color(0xFF263E0F),
  Color(0xFF004D65),
  Color(0xFF012F7B),
  Color(0xFF1A0A52),
  Color(0xFF450D59),
  Color(0xFF551029),
  Color(0xFF831100),
  Color(0xFF7B2900),
  Color(0xFF7A4A00),
  Color(0xFF785800),
  Color(0xFF8D8602),
  Color(0xFF6F760A),
  Color(0xFF38571A),
  Color(0xFF016E8F),
  Color(0xFF0042A9),
  Color(0xFF2C0977),
  Color(0xFF61187C),
  Color(0xFF791A3D),
  Color(0xFFB51A00),
  Color(0xFFAD3E00),
  Color(0xFFA96800),
  Color(0xFFA67B01),
  Color(0xFFC4BC00),
  Color(0xFF9BA50E),
  Color(0xFF4E7A27),
  Color(0xFF008CB4),
  Color(0xFF0056D6),
  Color(0xFF371A94),
  Color(0xFF7A219E),
  Color(0xFF99244F),
  Color(0xFFE22400),
  Color(0xFFDA5100),
  Color(0xFFD38301),
  Color(0xFFD19D01),
  Color(0xFFF5EC00),
  Color(0xFFC3D117),
  Color(0xFF669D34),
  Color(0xFF00A1D8),
  Color(0xFF0061FE),
  Color(0xFF4D22B2),
  Color(0xFF982ABC),
  Color(0xFFB92D5D),
  Color(0xFFFF4015),
  Color(0xFFFF6A00),
  Color(0xFFFFAB01),
  Color(0xFFFDC700),
  Color(0xFFFEFB41),
  Color(0xFFD9EC37),
  Color(0xFF76BB40),
  Color(0xFF01C7FC),
  Color(0xFF3A87FE),
  Color(0xFF5E30EB),
  Color(0xFFBE38F3),
  Color(0xFFE63B7A),
  Color(0xFFFF6250),
  Color(0xFFFF8648),
  Color(0xFFFEB43F),
  Color(0xFFFECB3E),
  Color(0xFFFFF76B),
  Color(0xFFE4EF65),
  Color(0xFF96D35F),
  Color(0xFF52D6FC),
  Color(0xFF74A7FF),
  Color(0xFF864FFE),
  Color(0xFFD357FE),
  Color(0xFFEE719E),
  Color(0xFFFF8C82),
  Color(0xFFFFA57D),
  Color(0xFFFFC777),
  Color(0xFFFFD977),
  Color(0xFFFFF994),
  Color(0xFFEAF28F),
  Color(0xFFB1DD8B),
  Color(0xFF93E3FD),
  Color(0xFFA7C6FF),
  Color(0xFFB18CFE),
  Color(0xFFE292FE),
  Color(0xFFF4A4C0),
  Color(0xFFFFB5AF),
  Color(0xFFFFC5AB),
  Color(0xFFFFD9A8),
  Color(0xFFFEE4A8),
  Color(0xFFFFFBB9),
  Color(0xFFF2F7B7),
  Color(0xFFCDE8B5),
  Color(0xFFCBF0FF),
  Color(0xFFD3E2FF),
  Color(0xFFD9C9FE),
  Color(0xFFEFCAFF),
  Color(0xFFF9D3E0),
  Color(0xFFFFDBD8),
  Color(0xFFFFE2D6),
  Color(0xFFFFECD4),
  Color(0xFFFFF2D5),
  Color(0xFFFEFCDD),
  Color(0xFFF7FADB),
  Color(0xFFDFEED4),
];

// The spectrum's hues from its top to its foot, and how white its left half and how black its right half is from its edge to its middle:
// Apple's, sampled on the screen (the middle column, and the rows at 150 and 265 points, which agree).
const _hueStops = <(double, Color)>[
  (0.0046, Color(0xFFFF0000)),
  (0.0459, Color(0xFFFF2000)),
  (0.0871, Color(0xFFFF7400)),
  (0.1284, Color(0xFFFFD700)),
  (0.1697, Color(0xFFFEFF00)),
  (0.211, Color(0xFFC8FF00)),
  (0.2523, Color(0xFF61FF00)),
  (0.2936, Color(0xFF16FF00)),
  (0.3349, Color(0xFF00FF00)),
  (0.3761, Color(0xFF00FF1C)),
  (0.4174, Color(0xFF00FF6B)),
  (0.4587, Color(0xFF00FFD1)),
  (0.5, Color(0xFF00FFFF)),
  (0.5413, Color(0xFF00CEFF)),
  (0.5826, Color(0xFF0068FF)),
  (0.6239, Color(0xFF001BFF)),
  (0.6651, Color(0xFF0000FF)),
  (0.7064, Color(0xFF1800FF)),
  (0.7477, Color(0xFF6500FF)),
  (0.789, Color(0xFFCB00FF)),
  (0.8303, Color(0xFFFF00FF)),
  (0.8716, Color(0xFFFF00D4)),
  (0.9129, Color(0xFFFF0071)),
  (0.9541, Color(0xFFFF001E)),
  (0.9954, Color(0xFFFF0001)),
];
const _whiteStops = <(double, double)>[
  (0.0025, 1.0),
  (0.0523, 0.9608),
  (0.102, 0.898),
  (0.1518, 0.8118),
  (0.2015, 0.7098),
  (0.2513, 0.5961),
  (0.301, 0.4667),
  (0.3508, 0.3333),
  (0.4005, 0.1961),
  (0.4503, 0.0784),
  (0.5, 0.0),
];
const _blackStops = <(double, double)>[
  (0.5, 0.0),
  (0.5497, 0.0392),
  (0.5995, 0.102),
  (0.6492, 0.1843),
  (0.699, 0.2863),
  (0.7487, 0.4),
  (0.7985, 0.5255),
  (0.8482, 0.6588),
  (0.898, 0.7961),
  (0.9477, 0.9176),
  (0.9975, 1.0),
];

// The colours saved at first, as Apple's are: black, blue, green, yellow, red.
const _saved = <Color>[
  Color(0xFF000000),
  Color(0xFF0161FD),
  Color(0xFF32C759),
  Color(0xFFFFCC02),
  Color(0xFFFF3A30),
];

/// What a [GlassColorPicker] shows to choose from.
enum GlassColorPickerMode {
  /// Twelve columns of colours, greys over ten shades of each hue.
  grid,

  /// Every hue from top to foot, white at the start and black at the end.
  spectrum,

  /// Red, green and blue, each on a slider and in a field, and the colour's hex code.
  sliders,
}

// The spectrum's colour at x and y, each from 0 to 1 across it.
Color _spectrumAt(double x, double y) {
  Color hue() {
    for (var i = 1; i < _hueStops.length; i++) {
      if (y <= _hueStops[i].$1) {
        final a = _hueStops[i - 1],
            b = _hueStops[i],
            t = ((y - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
        return Color.lerp(a.$2, b.$2, t)!;
      }
    }
    return _hueStops.last.$2;
  }

  double along(List<(double, double)> stops) {
    if (x <= stops.first.$1) return stops.first.$2;
    for (var i = 1; i < stops.length; i++) {
      if (x <= stops[i].$1) {
        final a = stops[i - 1], b = stops[i];
        return a.$2 + (b.$2 - a.$2) * (x - a.$1) / (b.$1 - a.$1);
      }
    }
    return stops.last.$2;
  }

  final h = hue();
  return x <= .5
      ? Color.lerp(h, const Color(0xFFFFFFFF), along(_whiteStops))!
      : Color.lerp(h, const Color(0xFF000000), along(_blackStops))!;
}

// Where [c] lies on the spectrum, each from 0 to 1 across it, as Apple's marker stands: down by its hue, and across by its brightness where
// that is under full (the black half), else by its saturation (the white half). 339966 (hue 150, brightness .6) at .747 across and .423
// down.
Offset _spectrumOf(Color c) {
  final hsv = HSVColor.fromColor(c.withValues(alpha: 1));
  var y = 0.0, last = 0.0;
  for (var i = 0; i < _hueStops.length; i++) {
    var h = HSVColor.fromColor(_hueStops[i].$2).hue;
    if (i > 0 && h < last - 180) h += 360;
    if (i > 0 && hsv.hue <= h && hsv.hue >= last) {
      y =
          _hueStops[i - 1].$1 +
          (_hueStops[i].$1 - _hueStops[i - 1].$1) *
              (h == last ? 0 : (hsv.hue - last) / (h - last));
      break;
    }
    if (i == _hueStops.length - 1) y = _hueStops.last.$1;
    last = h;
  }
  double across(List<(double, double)> stops, double amount) {
    for (var i = 1; i < stops.length; i++) {
      final a = stops[i - 1], b = stops[i];
      if ((amount - a.$2) * (amount - b.$2) <= 0 && a.$2 != b.$2) {
        return a.$1 + (b.$1 - a.$1) * (amount - a.$2) / (b.$2 - a.$2);
      }
    }
    return amount <= stops.first.$2 ? stops.first.$1 : stops.last.$1;
  }

  final x = hsv.value < 1
      ? across(_blackStops, 1 - hsv.value)
      : across(_whiteStops, 1 - hsv.saturation);
  return Offset(x, y);
}

/// Apple's grid: one target for a finger or a pointer, which chooses the colour under it as it comes down and as it slides.
///
/// It is one stop for Tab, at the colour chosen, or at the first where none of them is. The arrows go from colour to colour and stay in the grid,
/// Home and End go to the ends of the row, Space and Return choose. For a screen reader each colour is a button.
class _ColourGrid extends StatefulWidget {
  const _ColourGrid({
    required this.value,
    required this.corner,
    required this.onChosen,
  });

  final Color value;
  final double corner;
  final ValueChanged<Color>? onChosen;

  @override
  State<_ColourGrid> createState() => _ColourGridState();
}

class _ColourGridState extends State<_ColourGrid> {
  static const _across = 12;
  static final _down = _grid.length ~/ _across;
  final _nodes = [for (final _ in _grid) FocusNode(debugLabel: 'colour')];
  final _ringed = ValueNotifier<int?>(null); // the keyboard is there

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _ringed.dispose();
    super.dispose();
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  bool _chosen(Color c) =>
      c.toARGB32() == widget.value.withValues(alpha: 1).toARGB32();

  void _at(Offset at, double side) {
    final column = (at.dx ~/ side).clamp(0, _across - 1),
        row = (at.dy ~/ side).clamp(0, _down - 1);
    final c = _grid[row * _across + (_rtl ? _across - 1 - column : column)];
    if (!_chosen(c)) widget.onChosen!(c);
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final from = _nodes.indexWhere((node) => node.hasPrimaryFocus);
    if (event is KeyUpEvent || from < 0) return KeyEventResult.ignored;
    final row = from ~/ _across, column = from % _across, on = _rtl ? -1 : 1;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (row, column + on),
      LogicalKeyboardKey.arrowLeft => (row, column - on),
      LogicalKeyboardKey.arrowDown => (row + 1, column),
      LogicalKeyboardKey.arrowUp => (row - 1, column),
      LogicalKeyboardKey.home => (row, 0),
      LogicalKeyboardKey.end => (row, _across - 1),
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    final (down, across) = to;
    if (down >= 0 && down < _down && across >= 0 && across < _across) {
      _nodes[down * _across + across].requestFocus();
    }
    return KeyEventResult.handled;
  }

  // Round one colour, over those beside it and past the grid's corners.
  Path? _round(Size size, int? i) {
    if (i == null) return null;
    final side = size.width / _across, column = i % _across;
    return Path()..addRRect(
      RRect.fromRectAndRadius(
        Offset(
              (_rtl ? _across - 1 - column : column) * side,
              i ~/ _across * side,
            ) &
            Size.square(side),
        const Radius.circular(2),
      ),
    );
  }

  Widget _colour(int i, Color c) => RawRovingFocusItem(
    focusNode: _nodes[i],
    order: i,
    selected: _chosen(c),
    child: RawButton(
      reach: ownReach,
      focusNode: _nodes[i],
      onPressed: widget.onChosen == null ? null : () => widget.onChosen!(c),
      onStatesChanged: (states) {
        if (states.contains(WidgetState.focused)) {
          _ringed.value = i;
        } else if (_ringed.value == i) {
          _ringed.value = null;
        }
      },
      selected: _chosen(c),
      semanticSelected: _chosen(c),
      semanticLabel: PlainColour.of(c).called(context),
      semanticValue: '#${_hexOf(c)}',
      builder: (context, _, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: c,
          border: _chosen(c)
              ? const Border.fromBorderSide(
                  BorderSide(color: Color(0xFFFFFFFF), width: 3),
                )
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) => ValueListenableBuilder(
      valueListenable: _ringed,
      builder: (context, i, child) => Ring.along(
        shown: i != null,
        outline: (size, {required round}) => _round(size, i),
        child: child,
      ),
      child: GlassClipRSuperellipse(
        borderRadius: BorderRadius.circular(widget.corner),
        child: Stack(
          children: [
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onKeyEvent: _key,
              child: RawRovingFocusGroup(
                // Its own keys go along one line.
                shortcuts: const {},
                child: GridView.count(
                  crossAxisCount: _across,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  childAspectRatio: 32.78 / 32.77,
                  children: [for (final (i, c) in _grid.indexed) _colour(i, c)],
                ),
              ),
            ),
            if (widget.onChosen != null)
              Positioned.fill(
                child: _Picking(
                  at: (at) => _at(at, room.maxWidth / _across),
                  cursor: SystemMouseCursors.click,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

// A field of colours under a finger, a mouse or a pen: it picks where the pointer comes down and goes on picking as it moves, in any
// direction, so that a page that scrolls under the picker doesn't take the drag. Two fingers on a trackpad still scroll the page. A tap
// from a screen reader has no place on the field: it is not one of its actions.
class _Picking extends StatelessWidget {
  const _Picking({required this.at, required this.cursor, this.child});

  // Where it picks; nothing when the picker can't be used.
  final ValueChanged<Offset>? at;
  // A pointer's over it, while it picks.
  final MouseCursor cursor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final at = this.at;
    return MouseRegion(
      cursor: at == null ? MouseCursor.defer : cursor,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          if (at != null)
            _AtOnce: GestureRecognizerFactoryWithHandlers<_AtOnce>(
              _AtOnce.new,
              (drag) => drag
                ..dragStartBehavior = DragStartBehavior.down
                ..onStart = ((d) => at(d.localPosition))
                ..onUpdate = ((d) => at(d.localPosition)),
            ),
        },
        child: child,
      ),
    );
  }
}

class _AtOnce extends PanGestureRecognizer {
  _AtOnce()
    : super(
        supportedDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      );

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _SpectrumPainter extends CustomPainter {
  const _SpectrumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..drawRect(
        r,
        Paint()
          ..shader = GlassLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [for (final s in _hueStops) s.$2],
            stops: [for (final s in _hueStops) s.$1],
          ).createShader(r),
      )
      ..drawRect(
        r,
        Paint()
          ..shader = GlassLinearGradient(
            colors: [
              for (final s in _whiteStops) Color.fromRGBO(255, 255, 255, s.$2),
              for (final s in _blackStops) Color.fromRGBO(0, 0, 0, s.$2),
            ],
            stops: [
              for (final s in _whiteStops) s.$1,
              for (final s in _blackStops) s.$1,
            ],
          ).createShader(r),
      );
  }

  @override
  bool shouldRepaint(_SpectrumPainter old) => false;
}

/// The words on a [GlassColorPicker], where they aren't the ones it has in the app's language.
///
/// ```dart
/// GlassColorPicker(value: tint, onChanged: setTint, words: const GlassColorPickerWords(grid: 'Swatches', save: 'Keep this tint'))
/// ```
class GlassColorPickerWords {
  /// Each is the app's language's when null.
  const GlassColorPickerWords({
    this.grid,
    this.spectrum,
    this.sliders,
    this.opacity,
    this.red,
    this.green,
    this.blue,
    this.hex,
    this.save,
    this.eyedropper,
  });

  /// The names of the three ways to choose.
  final String? grid, spectrum, sliders;

  /// The opacity's name, over its slider.
  final String? opacity;

  /// The channels' names, over their sliders.
  final String? red, green, blue;

  /// What stands before the hex code's field.
  final String? hex;

  /// What a screen reader calls the button that saves the colour.
  final String? save;

  /// What a screen reader calls the eyedropper button and the loupe it opens.
  final String? eyedropper;
}

// The fields and the saved colours' plus: white and grey in the light, grey and lighter grey in the dark.
const _fieldFill = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
);
// The plus: a light grey disc in light and dark alike, its cross darker grey in the light and as dark as the sheet in the dark (217
// and 74; 217 and 32).
const _plusFill = Tones(
  Color(0xFFD9D9D9),
  Color(0xFFD9D9D9),
  Color(0xFFD9D9D9),
  Color(0xFFD9D9D9),
);
const _plusInk = Tones(
  Color(0xFF4A4A4A),
  Color(0xFF202020),
  Color(0xFF3A3A3A),
  Color(0xFF101010),
);
// The names in capitals over the sliders: the secondary grey in the light, dimmer than it in the dark (134 on 237, 110 on 32).
const _capsInk = Tones(
  Color(0x993C3C43),
  Color(0x61EBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

// The squares behind a colour that lets the page through: a light grey and one near the sheet's own.
const _checkA = Color(0xFFD6D6D6);
const _checkB = Tones(
  Color(0xFFE8E8E8),
  Color(0xFF232323),
  Color(0xFFE8E8E8),
  Color(0xFF232323),
);
const _divider = Tones(
  Color(0x4A3C3C43),
  Color(0x99545458),
  Color(0x803C3C43),
  Color(0xCC545458),
);

// Squares 11.56 points across from the track's top start corner, as Apple's behind the opacity (edges at 35.0, 46.5 … 185.33 from a start
// at 23.33).
class _CheckerPainter extends CustomPainter {
  const _CheckerPainter(this.b, {this.s = 11.56});

  final Color b;

  // A square's side: 11.56 on a phone's track 33 high, 12 on an iPad's 34 high.
  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = b);
    final a = Paint()..color = _checkA;
    for (var y = 0; y * s < size.height; y++) {
      for (var x = 0; x * s < size.width; x++) {
        if ((x + y).isEven) {
          canvas.drawRect(Rect.fromLTWH(x * s, y * s, s, s), a);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) => old.b != b || old.s != s;
}

// A knob on a colour: a white ring round the colour, with a soft shade under it. A slider's knob is open: the track shows through its
// middle, checkers and all, as Apple's does (the middle is the track's colour, its squares at the track's strength there).
class _KnobPainter extends CustomPainter {
  const _KnobPainter(this.colour, this.ring, {this.open = false});

  final Color colour;
  final double ring;
  final bool open;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide / 2;
    if (open) {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect((Offset.zero & size).inflate(4))
            ..addOval(Rect.fromCircle(center: c, radius: r - ring)),
        );
    }
    canvas
      ..drawCircle(
        c + const Offset(0, 1),
        r,
        Paint()
          ..color = const Color(0x1F000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawCircle(c, r, Paint()..color = const Color(0xFFFFFFFF));
    if (open) {
      canvas.restore();
    } else {
      canvas.drawCircle(
        c,
        r - ring,
        Paint()..color = colour.withValues(alpha: 1),
      );
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.colour != colour || old.ring != ring || old.open != open;
}

// A cross as the close button's symbol draws it.
class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(1, 1), Offset(size.width - 1, size.height - 1), p)
      ..drawLine(Offset(size.width - 1, 1), Offset(1, size.height - 1), p);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.colour != colour;
}

// A capsule track 33 high with a knob as high, dragged along it or moved by the keys: a channel of the colour, or its opacity.
class _ColourSlider extends StatefulWidget {
  const _ColourSlider({
    required this.value,
    required this.onChanged,
    required this.track,
    required this.knob,
    required this.label,
    required this.spoken,
    this.height = 33,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final Widget track;
  final Color knob;
  final String label;
  final String Function(double value) spoken;

  final double height;

  @override
  State<_ColourSlider> createState() => _ColourSliderState();
}

class _ColourSliderState extends State<_ColourSlider> {
  bool _held = false;

  void _hold(bool held) {
    if (mounted && held != _held) setState(() => _held = held);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      final _ColourSlider(:value, :onChanged, :track, :knob, :height) = widget;
      final w = room.maxWidth,
          rtl = Directionality.of(context) == TextDirection.rtl;
      double along(double x) => rtl ? w - x : x;
      void go(Offset p) => onChanged?.call(
        ((along(p.dx) - height / 2) / (w - height)).clamp(0.0, 1.0),
      );
      final x = height / 2 + (w - height) * value;
      final slider = GestureDetector(
        behavior: HitTestBehavior.opaque,
        // A screen reader moves the handle, which is the slider for it; the track's taps are for a finger.
        excludeFromSemantics: true,
        onTapDown: onChanged == null ? null : (d) => go(d.localPosition),
        onHorizontalDragUpdate: onChanged == null
            ? null
            : (d) => go(d.localPosition),
        child: SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RoundClip(
                  borderRadius: BorderRadius.all(Radius.circular(height / 2)),
                  child: track,
                ),
              ),
              PositionedDirectional(
                start: x - height / 2,
                top: 0,
                width: height,
                height: height,
                child: RawValueHandle(
                  value: value,
                  onChanged: onChanged,
                  step: 1 / 255,
                  semanticLabel: widget.label,
                  semanticFormatterCallback: widget.spoken,
                  mouseCursor: MouseCursor.defer,
                  minimumSize: Size(height, height),
                  builder: (context, states) => Ring(
                    shown: states.contains(WidgetState.focused),
                    shape: const GlassShape.capsule(),
                    child: CustomPaint(
                      size: Size.square(height),
                      painter: _KnobPainter(knob, 2.7, open: true),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      return Grip(
        knob: onChanged == null
            ? null
            : (at) => (along(at.dx) - x).abs() <= height / 2,
        held: _held,
        child: Listener(
          onPointerDown: onChanged == null
              ? null
              : (event) => _hold(event.buttons == kPrimaryButton),
          onPointerUp: (_) => _hold(false),
          onPointerCancel: (_) => _hold(false),
          child: slider,
        ),
      );
    },
  );
}

/// A colour to choose from a grid, a spectrum or red, green and blue sliders, with its opacity and the colours saved, as iOS's colour picker
/// draws it. [GlassColorWell] opens one on a sheet.
///
/// The keyboard moves the sliders (arrows a step, Page Up and Down ten), and a screen reader hears each one's value. A tap on the plus saves
/// the colour; a tap on a saved one chooses it.
///
/// ```dart
/// GlassColorPicker(value: tint, onChanged: (next) => setState(() => tint = next), title: 'Tint', onClose: () => Navigator.pop(context))
/// ```
class GlassColorPicker extends StatefulWidget {
  /// Creates a picker showing [value].
  const GlassColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.onClose,
    this.onEyedropper,
    this.supportsOpacity = true,
    this.mode = GlassColorPickerMode.grid,
    this.onModeChanged,
    this.saved = _saved,
    this.onSavedChanged,
    this.words = const GlassColorPickerWords(),
    this.brightness,
  }) : _popover = false,
       _side = false;

  // The picker a colour well opens on a phone, whose sheet is in two columns where that is held sideways.
  const GlassColorPicker._sheet({
    required this.value,
    required this.onChanged,
    required bool side,
    this.title,
    required this.onClose,
    this.onEyedropper,
    this.supportsOpacity = true,
    this.mode = GlassColorPickerMode.grid,
    this.onModeChanged,
    this.saved = _saved,
    this.onSavedChanged,
    this.words = const GlassColorPickerWords(),
    this.brightness,
  }) : _popover = false,
       _side = side;

  // The picker a colour well opens on a wider screen, in a popover 320 wide: a lower head without a close button, cells of 24, the saved
  // colours on rows of four.
  const GlassColorPicker._popover({
    required this.value,
    required this.onChanged,
    this.title,
    this.onEyedropper,
    this.supportsOpacity = true,
    this.mode = GlassColorPickerMode.grid,
    this.onModeChanged,
    this.saved = _saved,
    this.onSavedChanged,
    this.words = const GlassColorPickerWords(),
    this.brightness,
  }) : _popover = true,
       _side = false,
       onClose = null;

  final bool _popover, _side;

  /// The colour chosen.
  final Color value;

  /// Called with the colour a tap, a drag or a key chooses; null: it can't be used.
  final ValueChanged<Color>? onChanged;

  /// The words over it, between the close button and the end.
  final String? title;

  /// Called by its close button; null: it has none.
  final VoidCallback? onClose;

  /// Called by its eyedropper button, at the end of its head; null: it has none. [GlassColorWell] answers it by putting the picker away and
  /// showing a [GlassEyedropper] over the page, then shows the picker again.
  final VoidCallback? onEyedropper;

  /// Whether the colour's opacity can be chosen too.
  final bool supportsOpacity;

  /// What it shows first to choose from.
  final GlassColorPickerMode mode;

  /// Called when another way to choose is shown, so that it can be shown again next time, as Apple's picker remembers it.
  final ValueChanged<GlassColorPickerMode>? onModeChanged;

  /// The colours saved, along its foot.
  final List<Color> saved;

  /// Called with the colours saved when the plus adds one; null: the plus keeps them only while it is there.
  final ValueChanged<List<Color>>? onSavedChanged;

  /// Its words.
  final GlassColorPickerWords words;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassColorPicker> createState() => _GlassColorPickerState();
}

// Where the picker's parts lie, in points as Apple's are: on a phone's sheet, whose content is drawn a little smaller; on the sheet of a phone on
// its side, 550 wide, in two columns; in an iPad's popover.
//
// The head with the title's top, and how far in and down its buttons are; how far in everything else is, and how far apart the control for the
// three ways is from the place to choose in, whose [corner] and [knob] come next. A slider's name, track and figure, the opacity's being its own;
// a hair; the chosen colour, and those kept beside it, [dot] across and [pitch] apart.
typedef _Places = ({
  double head,
  double title,
  double buttonIn,
  double buttonTop,
  double inset,
  double ways,
  double corner,
  double knob,
  double nameOver,
  double nameUnder,
  double nameFoot,
  double hexOver,
  double track,
  double gap,
  Size figure,
  Size hex,
  double opacityUnder,
  double opacityTrack,
  double opacityGap,
  Size opacityFigure,
  double hairOver,
  double hairUnder,
  double swatch,
  double swatchCorner,
  double dot,
  double pitch,
});

const _Places _onSheet = (
  head: 72,
  title: 31.67,
  buttonIn: 18.5,
  buttonTop: 19.5,
  inset: 15.33,
  ways: 45,
  corner: 10,
  knob: 27,
  nameOver: .6,
  nameUnder: 6.73,
  nameFoot: 17.34,
  hexOver: 13.67,
  track: 33,
  gap: 15.33,
  figure: Size(73, 34.33),
  hex: Size(96, 34.67),
  opacityUnder: 6,
  opacityTrack: 33,
  opacityGap: 15.33,
  opacityFigure: Size(73, 34.33),
  hairOver: 21,
  hairUnder: 21.33,
  swatch: 75.33,
  swatchCorner: 16,
  dot: 29,
  pitch: 46.33,
);

const _Places _onSide = (
  head: 70.2,
  title: 30.3,
  buttonIn: 15.8,
  buttonTop: 16,
  inset: 20,
  ways: 50.9,
  corner: 18.3,
  knob: 29,
  nameOver: 1.3,
  nameUnder: 6.4,
  nameFoot: 18.4,
  hexOver: 10.3,
  track: 34.2,
  gap: 16,
  figure: Size(70.2, 35.6),
  hex: Size(100, 36),
  opacityUnder: 6.4,
  opacityTrack: 34.2,
  opacityGap: 16,
  opacityFigure: Size(70.2, 35.6),
  hairOver: 22.5,
  hairUnder: 21.7,
  swatch: 72,
  swatchCorner: 18.8,
  dot: 28,
  pitch: 44,
);

const _Places _inPopover = (
  head: 64,
  title: 22,
  buttonIn: 10,
  buttonTop: 10,
  inset: 16,
  ways: 47,
  corner: 10,
  knob: 27,
  nameOver: .6,
  nameUnder: 6.73,
  nameFoot: 17.34,
  hexOver: 13.67,
  track: 33,
  gap: 15.33,
  figure: Size(73, 34.33),
  hex: Size(96, 34.67),
  opacityUnder: 7.67,
  opacityTrack: 34,
  opacityGap: 16,
  opacityFigure: Size(76, 36),
  hairOver: 22,
  hairUnder: 22.2,
  swatch: 77.5,
  swatchCorner: 16,
  dot: 30,
  pitch: 48,
);

class _GlassColorPickerState extends State<GlassColorPicker> {
  late GlassColorPickerMode _mode = widget.mode;
  late List<Color> _kept = widget.saved;

  @override
  void didUpdateWidget(GlassColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.mode != old.mode) _mode = widget.mode;
    if (widget.saved != old.saved) _kept = widget.saved;
  }

  void _pick(Color c) => widget.onChanged?.call(c);

  // A colour from the grid, the spectrum or the saved ones keeps the opacity chosen.
  void _pickKeeping(Color c) => _pick(c.withValues(alpha: widget.value.a));

  @override
  Widget build(BuildContext context) {
    final loc = RawWidgetsLocalizations.of(context),
        on = widget.onChanged != null,
        w = widget.words,
        own = BuiltInWords.of(context),
        opacity = w.opacity ?? own.opacity,
        hex = w.hex ?? own.hex,
        value = widget.value;
    return MacScaled(
      child: MediaQuery.withNoTextScaling(
        child: TonesChange(
          brightness: widget.brightness,
          builder: (context, dark, strong) {
            final ink = pageInk(context).at(dark, strong),
                second = _capsInk.at(dark, strong),
                field = _fieldFill.at(dark, strong);
            Widget caps(String s) => SizedBox(
              height: 13,
              child: Text(
                s.toUpperCase(),
                maxLines: 1,
                style: _words(13, second, weight: FontWeight.w600),
              ),
            );
            Widget box(String s, Size size) => Container(
              width: size.width,
              height: size.height,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: field,
                shape: const StadiumBorder(),
              ),
              child: Text(
                s,
                textDirection: _ownWay(s),
                maxLines: 1,
                style: _words(17, ink),
              ),
            );
            final figures = RawWidgetsLocalizations.of(context);
            String byte(double x) => figures.formatDecimal((x * 255).round());
            final pop = widget._popover,
                side = widget._side,
                at = pop
                    ? _inPopover
                    : side
                    ? _onSide
                    : _onSheet;
            Widget channel(
              String name,
              double v,
              Color Function(double v) to,
            ) => Padding(
              padding: EdgeInsets.only(top: at.nameOver),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 1.33),
                    child: caps(name),
                  ),
                  SizedBox(height: at.nameUnder),
                  Row(
                    children: [
                      Expanded(
                        child: _ColourSlider(
                          height: at.track,
                          value: v,
                          onChanged: on ? (x) => _pick(to(x)) : null,
                          label: name,
                          spoken: byte,
                          knob: value,
                          track: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: GlassLinearGradient(
                                begin: AlignmentDirectional.centerStart,
                                end: AlignmentDirectional.centerEnd,
                                colors: [
                                  to(0).withValues(alpha: 1),
                                  to(1).withValues(alpha: 1),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: at.gap),
                      box(byte(v), at.figure),
                    ],
                  ),
                  SizedBox(height: at.nameFoot),
                ],
              ),
            );
            final content = switch (_mode) {
              GlassColorPickerMode.grid => _ColourGrid(
                value: value,
                corner: at.corner,
                onChosen: on ? _pickKeeping : null,
              ),
              GlassColorPickerMode.spectrum => LayoutBuilder(
                builder: (context, room) {
                  final p = _spectrumOf(value), size = room.biggest;
                  void go(Offset o) => _pickKeeping(
                    _spectrumAt(
                      (o.dx / size.width).clamp(0.0, 1.0),
                      (o.dy / size.height).clamp(0.0, 1.0),
                    ),
                  );
                  return _Picking(
                    at: on ? go : null,
                    cursor: SystemMouseCursors.precise,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: GlassClipRSuperellipse(
                            borderRadius: BorderRadius.circular(at.corner),
                            child: const RepaintBoundary(
                              child: CustomPaint(painter: _SpectrumPainter()),
                            ),
                          ),
                        ),
                        Positioned(
                          left: p.dx * size.width - at.knob / 2,
                          top: p.dy * size.height - at.knob / 2,
                          child: CustomPaint(
                            size: Size.square(at.knob),
                            painter: _KnobPainter(value, 3.3),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              GlassColorPickerMode.sliders => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  channel(
                    w.red ?? own.red,
                    value.r,
                    (x) => value.withValues(red: x),
                  ),
                  channel(
                    w.green ?? own.green,
                    value.g,
                    (x) => value.withValues(green: x),
                  ),
                  channel(
                    w.blue ?? own.blue,
                    value.b,
                    (x) => value.withValues(blue: x),
                  ),
                  SizedBox(height: at.hexOver),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          // In two lines in its column on a phone's side, its last sign never alone.
                          side ? hex.replaceFirst(' #', '\u00A0#') : hex,
                          textDirection: _ownWay(hex),
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          style: _words(
                            17,
                            accentTone(context, dark, strong),
                          ).copyWith(height: side ? 22 / 17 : null),
                        ),
                      ),
                      const SizedBox(width: 16),
                      box(_hexOf(value), at.hex),
                    ],
                  ),
                ],
              ),
            };
            final opaque = value.withValues(alpha: 1);
            final ways = SizedBox(
              height: at.ways,
              child: Align(
                alignment: Alignment.topCenter,
                // As wide as the grid under it.
                child: SizedBox(
                  width: double.infinity,
                  child: GlassSegmentedControl<GlassColorPickerMode>(
                    tabs: true,
                    value: _mode,
                    onChanged: (m) {
                      setState(() => _mode = m);
                      widget.onModeChanged?.call(m);
                    },
                    brightness: widget.brightness,
                    children: {
                      GlassColorPickerMode.grid: Text(w.grid ?? own.grid),
                      GlassColorPickerMode.spectrum: Text(
                        w.spectrum ?? own.spectrum,
                      ),
                      GlassColorPickerMode.sliders: Text(
                        w.sliders ?? own.sliders,
                      ),
                    },
                  ),
                ),
              ),
            );
            final place = LayoutBuilder(
              builder: (context, room) {
                // Beside the opacity the sliders have the height they need, and the sheet scrolls to the last of them.
                if (side && _mode == GlassColorPickerMode.sliders) {
                  return content;
                }
                final grid = room.maxWidth / 12 * 10;
                return SizedBox(
                  height: pop ? 282.3 : grid,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(height: grid, child: content),
                  ),
                );
              },
            );
            final clear = [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 1.0),
                child: caps(opacity),
              ),
              SizedBox(height: at.opacityUnder),
              Row(
                children: [
                  Expanded(
                    child: _ColourSlider(
                      height: at.opacityTrack,
                      value: value.a,
                      onChanged: on
                          ? (x) => _pick(value.withValues(alpha: x))
                          : null,
                      label: opacity,
                      spoken: figures.formatPercent,
                      knob: value,
                      track: CustomPaint(
                        painter: _CheckerPainter(
                          _checkB.at(dark, strong),
                          s: pop ? 12 : 11.56,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: GlassLinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: [opaque.withValues(alpha: 0), opaque],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: at.opacityGap),
                  box(figures.formatPercent(value.a), at.opacityFigure),
                ],
              ),
            ];
            // A hair across.
            final hair = Padding(
              padding: EdgeInsets.only(top: at.hairOver, bottom: at.hairUnder),
              child: SizedBox(
                height: 1 / 3,
                child: ColoredBox(color: _divider.at(dark, strong)),
              ),
            );
            final kept = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: at.swatch,
                  child: CustomPaint(
                    painter: _ChosenPainter(
                      value,
                      _edge(value, dark),
                      at.swatchCorner,
                    ),
                  ),
                ),
                Expanded(
                  child: _SavedColours(
                    from: pop ? 16.5 : 16,
                    dot: at.dot,
                    pitch: at.pitch,
                    children: [
                      for (final c in _kept)
                        RawButton(
                          onPressed: on ? () => _pick(c) : null,
                          semanticLabel: PlainColour.of(c).called(context),
                          semanticValue: '#${_hexOf(c)}',
                          builder: (context, states, _) => Ring(
                            shown: states.contains(WidgetState.focused),
                            shape: const GlassShape.capsule(),
                            child: SizedBox.square(
                              dimension: at.dot,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: c,
                                  shape: CircleBorder(side: _edge(c, dark)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      RawButton(
                        onPressed: on
                            ? () {
                                final next = [
                                  ...?_kept.contains(value) ? null : [value],
                                  ..._kept,
                                ];
                                setState(() => _kept = next);
                                widget.onSavedChanged?.call(next);
                              }
                            : null,
                        semanticLabel: w.save ?? own.save,
                        builder: (context, states, _) => Ring(
                          shown: states.contains(WidgetState.focused),
                          shape: const GlassShape.capsule(),
                          child: SizedBox.square(
                            dimension: at.dot,
                            // On a phone the plus is a little smaller than the colours, its middle half a point lower.
                            child: Padding(
                              padding: pop || side
                                  ? EdgeInsets.zero
                                  : const EdgeInsets.only(
                                      top: 1,
                                      left: .5,
                                      right: .5,
                                    ),
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: _plusFill.at(dark, strong),
                                  shape: const CircleBorder(),
                                ),
                                child: CustomPaint(
                                  painter: _PlusPainter(
                                    _plusInk.at(dark, strong),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The close button's middle 41.5 under the top and 18.5 in, the title's in line with it.
                SizedBox(
                  height: at.head,
                  child: Stack(
                    children: [
                      if (widget.title case final title?)
                        Positioned(
                          left: 70,
                          right: 70,
                          top: at.title,
                          height: 17,
                          child: Center(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _words(17, ink, weight: FontWeight.w600),
                            ),
                          ),
                        ),
                      if (widget.onClose case final close?)
                        PositionedDirectional(
                          start: at.buttonIn,
                          top: at.buttonTop,
                          child: GlassButton.round(
                            onPressed: close,
                            brightness: widget.brightness,
                            semanticLabel: loc.closeButtonLabel,
                            icon: CustomPaint(
                              size: const Size.square(16),
                              painter: _CrossPainter(ink),
                            ),
                          ),
                        ),
                      // The eyedropper's button at the end, as the close button at the start; in an iPad's popover 10 from the top and the end
                      // (369.5-413.2 of 432; 770-814 of 824, 231-275 from a top at 221).
                      if (widget.onEyedropper case final pick?)
                        PositionedDirectional(
                          end: at.buttonIn,
                          top: at.buttonTop,
                          child: GlassButton.round(
                            onPressed: on ? pick : null,
                            brightness: widget.brightness,
                            semanticLabel: w.eyedropper ?? own.eyedropper,
                            icon: CustomPaint(
                              size: const Size.square(22),
                              painter: _EyedropperPainter(ink),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: at.inset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ways,
                      if (side)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: place),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (widget.supportsOpacity) ...[
                                    SizedBox(height: at.nameOver),
                                    ...clear,
                                    hair,
                                  ],
                                  kept,
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        place,
                        if (widget.supportsOpacity) ...[
                          const SizedBox(height: 18.3),
                          ...clear,
                        ],
                        hair,
                        kept,
                      ],
                      // 2.67 above what the safe area leaves (the swatch's foot at 919.3, the safe area's top at 922).
                      SizedBox(
                        height: pop
                            ? 40
                            : 2.67 + MediaQuery.paddingOf(context).bottom,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// The colour chosen, in a rounded square; where it lets the page through, its upper start half shows it over black and the rest over white
// (at 46 %: 18 47 2F and A1 D0 B9 for 339966).
// The saved colours and the plus after the swatch: as many side by side as the room from [from] on holds, and those in its middle, as
// Apple's are (from 20.3 after the swatch on a phone 402 points wide, 36.67 on one of 440, 26.5 in the popover).
class _SavedColours extends StatelessWidget {
  const _SavedColours({
    required this.from,
    required this.dot,
    required this.pitch,
    required this.children,
  });

  final double from, dot, pitch;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = pitch - dot,
          room = box.maxWidth - from,
          across = math.max(1, ((room + gap) / pitch).floor());
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: from + math.max(0, (room - (across * pitch - gap)) / 2),
        ),
        child: Wrap(spacing: gap, runSpacing: gap, children: children),
      );
    },
  );
}

class _ChosenPainter extends CustomPainter {
  const _ChosenPainter(this.colour, this.edge, this.corner);

  final Color colour;
  final BorderSide edge;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RSuperellipse.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(corner),
        ),
        opaque = colour.withValues(alpha: 1);
    canvas.save();
    Squircle.cut(canvas, shape);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.alphaBlend(colour, const Color(0xFFFFFFFF)),
    );
    if (colour.a < 1) {
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(0, size.height)
          ..close(),
        Paint()..color = Color.alphaBlend(colour, const Color(0xFF000000)),
      );
    } else {
      canvas.drawRect(Offset.zero & size, Paint()..color = opaque);
    }
    canvas.restore();
    if (edge != BorderSide.none) {
      Squircle.draw(canvas, shape.deflate(.5), edge.toPaint());
    }
  }

  @override
  bool shouldRepaint(_ChosenPainter old) =>
      old.colour != colour || old.edge != edge || old.corner != corner;
}

class _PlusPainter extends CustomPainter {
  const _PlusPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        p = Paint()
          ..color = colour
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(c - const Offset(6.5, 0), c + const Offset(6.5, 0), p)
      ..drawLine(c - const Offset(0, 6.5), c + const Offset(0, 6.5), p);
  }

  @override
  bool shouldRepaint(_PlusPainter old) => old.colour != colour;
}

/// A colour well, as iOS draws SwiftUI's ColorPicker: the colour in a disc inside a ring of every hue, 28 points across (35.5 on a wider
/// screen). With a Mac's sizes ([GlassDevice]) it is a Mac's: the colour in a capsule 44 by 24 with a grey rim, which takes the accent while
/// the well is held down or its picker is open. A tap opens a [GlassColorPicker] on a sheet, in two columns on a phone held sideways, or on a
/// screen wider than 596 points, as an iPad's, in a popover under the well; it remembers the way it was last used to choose and the colours
/// saved.
///
/// The picker's eyedropper button puts it away and shows a [GlassEyedropper] over the page, which picks the colour of one of this app's
/// own pixels: it never sees the screen outside the app or other apps.
///
/// Without [onChanged] it looks the same, as Apple's does, but takes no touch or key and a screen reader hears it as not enabled.
///
/// ```dart
/// GlassColorWell(value: tint, onChanged: (next) => setState(() => tint = next), title: 'Tint', semanticLabel: 'Tint')
/// ```
class GlassColorWell extends StatefulWidget {
  /// Creates a well showing [value].
  const GlassColorWell({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.supportsOpacity = true,
    this.words = const GlassColorPickerWords(),
    this.semanticLabel,
    this.brightness,
  });

  /// The colour chosen.
  final Color value;

  /// Called with the colour chosen in the picker; null: it can't be used.
  final ValueChanged<Color>? onChanged;

  /// The words over the picker, as the label beside the well reads.
  final String? title;

  /// Whether the colour's opacity can be chosen too.
  final bool supportsOpacity;

  /// The picker's words.
  final GlassColorPickerWords words;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassColorWell> createState() => _GlassColorWellState();
}

class _GlassColorWellState extends State<GlassColorWell> {
  bool _open = false, _waiting = false, _picking = false;
  var _mode = GlassColorPickerMode.grid;
  List<Color> _kept = _saved;

  @override
  void didUpdateWidget(GlassColorWell old) {
    super.didUpdateWidget(old);
    if (widget.onChanged == null) _open = _waiting = _picking = false;
  }

  // The eyedropper: the picker goes away while the loupe is over the page, and comes back after.
  void _eyedrop() => setState(() {
    _open = false;
    _waiting = true;
  });

  // The loupe comes once the picker has gone.
  void _gone() {
    if (mounted && _waiting) {
      setState(() {
        _waiting = false;
        _picking = true;
      });
    }
  }

  void _back() => setState(() {
    _picking = false;
    _open = true;
  });

  // A pixel picked keeps the opacity chosen, as a colour from the grid does.
  void _picked(Color c) {
    widget.onChanged?.call(
      c.withValues(alpha: widget.supportsOpacity ? widget.value.a : 1),
    );
    _back();
  }

  Widget _dropper(Widget child) => GlassEyedropper(
    active: _picking,
    onPicked: _picked,
    onCancelled: _back,
    semanticLabel:
        widget.words.eyedropper ?? BuiltInWords.of(context).eyedropper,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.value,
        size = MediaQuery.sizeOf(context),
        side = onItsSide(size) && !macSizesAt(context),
        wide = size.width > 580 + 16 && !side;
    void moved(GlassColorPickerMode m) => _mode = m;
    void kept(List<Color> s) => setState(() => _kept = s);
    final trigger = RawButton(
      onPressed: widget.onChanged == null
          ? null
          : () => setState(() => _open = true),
      expanded: _open,
      semanticLabel: widget.semanticLabel,
      semanticValue: _told(context, c),
      builder: (context, states, _) => Ring(
        shown: states.contains(WidgetState.focused),
        shape: const GlassShape.capsule(),
        child: TonesChange(
          brightness: widget.brightness,
          builder: (context, dark, strong) => macSizesAt(context)
              ? CustomPaint(
                  size: const Size(44, 24),
                  painter: _DeskWellPainter(
                    c,
                    rim: _open || states.contains(WidgetState.pressed)
                        ? controlTone(context, dark, strong)
                        : _wellRim.at(dark, strong),
                    dark: dark,
                  ),
                )
              : Strength(
                  // Apple's is half there while pressed, at once.
                  strength: states.contains(WidgetState.pressed) ? .5 : 1,
                  child: CustomPaint(
                    size: Size.square(wide ? 35.5 : 28),
                    painter: _WellPainter(c, _edge(c, dark), wide: wide),
                  ),
                ),
        ),
      ),
    );
    // On a wider screen, as on an iPad, it opens in a popover 320 wide under the well, its tail to it. A phone held sideways isn't one: a sheet
    // there too, 550 wide as Apple's.
    if (wide) {
      return _dropper(
        GlassPopover(
          open: _open,
          onOpenChanged: (open) => setState(() => _open = open),
          brightness: widget.brightness,
          semanticLabel: widget.title ?? widget.semanticLabel,
          shape: _pickerShape(context),
          content: (context) => MacScaled(
            child: _short(
              320,
              _Gone(
                onGone: _gone,
                child: GlassColorPicker._popover(
                  value: widget.value,
                  onChanged: widget.onChanged,
                  title: widget.title,
                  onEyedropper: _eyedrop,
                  supportsOpacity: widget.supportsOpacity,
                  mode: _mode,
                  onModeChanged: moved,
                  saved: _kept,
                  onSavedChanged: kept,
                  words: widget.words,
                  brightness: widget.brightness,
                ),
              ),
            ),
          ),
          child: trigger,
        ),
      );
    }
    return _dropper(
      GlassSheet.internal(
        open: _open,
        onOpenChanged: (open) => setState(() => _open = open),
        sideWidth: 550,
        brightness: widget.brightness,
        semanticLabel: widget.title ?? widget.semanticLabel,
        // Along the bottom of a phone the sheet stands 8 above the screen's foot, so its foot keeps clear of what is left of the safe area.
        // Where there is none, as in a browser, it leaves the room a phone's 34 points leave, or its round corner would cut the swatch. Apple's
        // leaves it on an iPhone SE too, where it opens at the full height.
        content: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: side
                ? null
                : MediaQuery.paddingOf(context).copyWith(
                    bottom:
                        math.max(34, MediaQuery.paddingOf(context).bottom) - 8,
                  ),
          ),
          child: SingleChildScrollView(
            primary: false,
            child: _Gone(
              onGone: _gone,
              child: GlassColorPicker._sheet(
                side: side,
                value: widget.value,
                onChanged: widget.onChanged,
                title: widget.title,
                onClose: () => setState(() => _open = false),
                onEyedropper: _eyedrop,
                supportsOpacity: widget.supportsOpacity,
                mode: _mode,
                onModeChanged: moved,
                saved: _kept,
                onSavedChanged: kept,
                words: widget.words,
                brightness: widget.brightness,
              ),
            ),
          ),
        ),
        child: trigger,
      ),
    );
  }
}

// The corners of a picker's popover: a phone's, and with a Mac's sizes as much rounder as the picker is smaller.
GlassShape? _pickerShape(BuildContext context) =>
    macSizesAt(context) ? const GlassShape.rounded(26) : null;

// A picker in a popover, [width] wide, which scrolls where the room is too low for it, as on a phone held sideways.
Widget _short(double width, Widget picker) => SizedBox(
  width: width,
  child: SingleChildScrollView(primary: false, child: picker),
);

// Tells when what it is around has gone: the eyedropper waits for its picker to go before the loupe comes.
class _Gone extends StatefulWidget {
  const _Gone({required this.onGone, required this.child});

  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Gone> createState() => _GoneState();
}

class _GoneState extends State<_Gone> {
  @override
  void dispose() {
    final gone = widget.onGone;
    SchedulerBinding.instance.addPostFrameCallback((_) => gone());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// The eyedropper's glyph: our own pipette at the size and weight of Apple's (along it from the tip at the lower start to the bulb at the
// upper end: 27.5 long, a filled point, a hollow tube 4.4 wide, a collar 8.4 wide, a bulb 7.6 wide).
class _EyedropperPainter extends CustomPainter {
  const _EyedropperPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = colour;
    final line = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    // Along the pipette x, from the tip (below 0) to the bulb; across it y.
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(-math.pi / 4)
      ..drawPath(
        Path()
          ..moveTo(-14.3, 0)
          ..lineTo(-11.4, -2.2)
          ..lineTo(-11.4, 2.2)
          ..close(),
        fill,
      )
      ..drawRect(const Rect.fromLTRB(-11.6, -1.6, 1.9, 1.6), line)
      ..drawRRect(
        RRect.fromLTRBR(1.9, -4.2, 4.6, 4.2, const Radius.circular(1.3)),
        fill,
      )
      ..drawPath(
        Path()
          ..moveTo(4.4, -2.6)
          ..lineTo(7.6, -3.4)
          ..lineTo(7.6, 3.4)
          ..lineTo(4.4, 2.6)
          ..close(),
        fill,
      )
      ..drawCircle(const Offset(9.85, 0), 3.8, fill)
      ..restore();
  }

  @override
  bool shouldRepaint(_EyedropperPainter old) => old.colour != colour;
}

/// Lets a colour be picked from what this app shows, as the eyedropper of iOS's colour picker does. While [active], a loupe lies over the page
/// and magnifies the pixels around its middle, a square for each; a drag anywhere moves it, and lifting the finger picks the pixel in its
/// middle. [GlassColorWell] opens one from its picker's eyedropper button.
///
/// It sees only what this app paints inside the [GlassScope] around it, as glass does: never the screen outside the app, other apps, or what
/// platform views show. It lies in the nearest [Overlay], which has to be inside that page.
///
/// The arrows move it a pixel, ten with Shift; Enter or Space picks, and Escape leaves without a colour. A screen reader hears a button with the
/// colour under its middle, which picks it, and can leave it.
///
/// ```dart
/// GlassEyedropper(
///   active: picking,
///   onPicked: (color) => setState(() {
///     tint = color;
///     picking = false;
///   }),
///   onCancelled: () => setState(() => picking = false),
///   child: page,
/// )
/// ```
class GlassEyedropper extends StatefulWidget {
  /// Creates one around [child].
  const GlassEyedropper({
    super.key,
    required this.active,
    required this.onPicked,
    required this.onCancelled,
    this.semanticLabel,
    required this.child,
  });

  /// Whether the loupe is over the page. It starts over the middle of the overlay.
  final bool active;

  /// Called with the colour of the pixel in the loupe's middle when it is picked; it is opaque.
  final ValueChanged<Color> onPicked;

  /// Called when it is left without a colour.
  final VoidCallback onCancelled;

  /// What a screen reader calls the loupe.
  final String? semanticLabel;

  /// What it is around.
  final Widget child;

  @override
  State<GlassEyedropper> createState() => _GlassEyedropperState();
}

class _GlassEyedropperState extends State<GlassEyedropper> {
  final _portal = OverlayPortalController();

  // Shown after the frame, over what opened before it, such as the picker going away.
  void _follow() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!mounted || widget.active == _portal.isShowing) return;
    widget.active ? _portal.show() : _portal.hide();
  });

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(GlassEyedropper old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) _follow();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayLocation: placeOver(context),
    overlayChildBuilder: (context) => _Loupe(
      onPicked: widget.onPicked,
      onCancelled: widget.onCancelled,
      semanticLabel: widget.semanticLabel,
    ),
    child: widget.child,
  );
}

class _Loupe extends StatefulWidget {
  const _Loupe({
    required this.onPicked,
    required this.onCancelled,
    this.semanticLabel,
  });

  final ValueChanged<Color> onPicked;
  final VoidCallback onCancelled;
  final String? semanticLabel;

  @override
  State<_Loupe> createState() => _LoupeState();
}

class _LoupeState extends State<_Loupe> {
  final _view = GlobalKey();
  final _focus = FocusNode(debugLabel: 'GlassEyedropper');

  // Its middle in the overlay, in points; the overlay's middle until it is moved.
  Offset? _at;
  bool _done = false;
  String? _hex;

  @override
  void initState() {
    super.initState();
    _read();
    // The keys go to it, away from what opened it.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  // The colour under its middle as the last frame showed it; [fresh]: after the frame to come, which shows where it is now.
  Future<Color?> _colour({bool fresh = true}) async {
    if (fresh) await SchedulerBinding.instance.endOfFrame;
    final view = _view.currentContext?.findRenderObject();
    return view is _RenderLoupe ? view.colour() : null;
  }

  // The colour under its middle, for a screen reader.
  void _read() => SchedulerBinding.instance.addPostFrameCallback((_) async {
    final c = await _colour(fresh: false);
    if (mounted && c != null) {
      setState(() => _hex = _told(context, c));
    }
  });

  void _move(Offset by, Size room) {
    final at = (_at ?? room.center(Offset.zero)) + by;
    setState(
      () =>
          _at = Offset(at.dx.clamp(0, room.width), at.dy.clamp(0, room.height)),
    );
  }

  Future<void> _pick() async {
    if (_done) return;
    _done = true;
    final c = await _colour();
    if (!mounted) return;
    c == null ? widget.onCancelled() : widget.onPicked(c);
  }

  void _leave() {
    if (_done) return;
    _done = true;
    widget.onCancelled();
  }

  KeyEventResult _key(KeyEvent e, Size room, double dpr) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final step = (HardwareKeyboard.instance.isShiftPressed ? 10 : 1) / dpr;
    final by = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft => Offset(-step, 0),
      LogicalKeyboardKey.arrowRight => Offset(step, 0),
      LogicalKeyboardKey.arrowUp => Offset(0, -step),
      LogicalKeyboardKey.arrowDown => Offset(0, step),
      _ => null,
    };
    if (by != null) {
      _move(by, room);
      _read();
      return KeyEventResult.handled;
    }
    if (e is KeyRepeatEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.numpadEnter ||
          LogicalKeyboardKey.space:
        _pick();
      case LogicalKeyboardKey.escape:
        _leave();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context),
        moves = Moves.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.biggest;
        return Focus(
          focusNode: _focus,
          onKeyEvent: (node, e) => _key(e, room, dpr),
          child: Semantics(
            container: true,
            button: true,
            label: widget.semanticLabel,
            value: _hex,
            onTap: _pick,
            onDismiss: _leave,
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onPanUpdate: (d) => _move(d.delta, room),
                onPanEnd: (_) => _pick(),
                onTap: _pick,
                // It opens from its middle and fades in; where less is to move it only fades.
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(
                    milliseconds: moves == Moves.none ? 0 : 200,
                  ),
                  curve: Curves.easeOut,
                  builder: (context, t, _) => RepaintBoundary(
                    child: _LoupeView(
                      key: _view,
                      at: _at ?? room.center(Offset.zero),
                      shown: t,
                      grows: moves == Moves.all,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoupeView extends LeafRenderObjectWidget {
  const _LoupeView({
    super.key,
    required this.at,
    required this.shown,
    required this.grows,
  });

  final Offset at;
  final double shown;
  final bool grows;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLoupe(at, shown, grows);

  @override
  void updateRenderObject(BuildContext context, _RenderLoupe renderObject) =>
      renderObject
        ..at = at
        ..shown = shown
        ..grows = grows;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('shown', shown))
      ..add(FlagProperty('grows', value: grows, ifTrue: 'grows'));
  }
}

class _RenderLoupe extends RenderBox {
  _RenderLoupe(this._at, this._shown, this._grows);

  Offset _at;
  set at(Offset v) {
    if (v == _at) return;
    _at = v;
    markNeedsPaint();
  }

  double _shown;
  set shown(double v) {
    if (v == _shown) return;
    _shown = v;
    markNeedsPaint();
  }

  bool _grows;
  set grows(bool v) {
    if (v == _grows) return;
    _grows = v;
    markNeedsPaint();
  }

  final _layer = LayerHandle<_LoupeLayer>();

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = _layer.layer ??= _LoupeLayer();
    layer
      .._at = offset + _at
      .._shown = _shown
      .._grows = _grows;
    context.pushLayer(layer, (context, offset) {}, offset);
  }

  Future<Color?> colour() => _layer.layer?.colour() ?? Future.value();

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// The loupe: a plain design of its own. The page as glass sees it under
// its middle, a square of 8 points for each pixel, 13 across; a ring in the colour of the pixel in the middle, which is outlined white on black.
class _LoupeLayer extends PaneLayer implements Pane {
  Offset _at = Offset.zero;
  double _shown = 1;
  bool _grows = true;

  ui.Picture? _picture;
  ui.Image? _pixel;
  Object? _drawn;

  static const _cells = 13, _cell = 8.0, _ring = 8.0;

  // The pixels it shows, on the page in device pixels.
  Rect _seen(PageLayer page) {
    final p = MatrixUtils.transformPoint(wayUp(this, page), _at) * page.dpr;
    return Rect.fromLTWH(
      p.dx.floorToDouble() - _cells ~/ 2,
      p.dy.floorToDouble() - _cells ~/ 2,
      _cells.toDouble(),
      _cells.toDouble(),
    );
  }

  // The page under it changes while it doesn't.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) => [this];

  @override
  Iterable<GlassProgram> get programs => const [];

  @override
  Rect box(PageLayer page) => _seen(page);

  @override
  Rect sight(PageLayer page) => _seen(page);

  @override
  Rect focus(PageLayer page) => _seen(page);

  @override
  List<PageLook> looks(PageLayer page, Rect area) => [
    (part: area, sigma: 0, within: null, mirrored: false),
  ];

  @override
  double shrink(PageLayer page) => 1;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (builder is! PageRecorder) return;
    final shot = builder.shot(this),
        seen = _seen(builder.page),
        key = (shot, seen, _at, _shown, _grows);
    if (_picture == null || _drawn != key) {
      _drop();
      _drawn = key;
      final page = shot.look(0), image = page.image;
      final mid = Rect.fromLTWH(
            seen.left + _cells ~/ 2,
            seen.top + _cells ~/ 2,
            1,
            1,
          ),
          sharp = Paint();
      const one = Rect.fromLTWH(0, 0, 1, 1);
      final pr = ui.PictureRecorder();
      Canvas(pr).drawImageRect(image, page.of(mid), one, sharp);
      final p = pr.endRecording(), pixel = _pixel = p.toImageSync(1, 1);
      p.dispose();

      const r = _cells * _cell / 2, out = r + _ring;
      final rec = ui.PictureRecorder(),
          c = Canvas(rec),
          inner = Rect.fromCircle(center: Offset.zero, radius: r);
      c
        ..translate(_at.dx, _at.dy)
        ..scale(_grows ? .5 + .5 * _shown : 1);
      if (_shown < 1) {
        c.saveLayer(
          Rect.fromCircle(center: Offset.zero, radius: out + 20),
          Paint()..color = Color.fromRGBO(0, 0, 0, _shown),
        );
      }
      final hair = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5
        ..color = const Color(0x33000000);
      c
        ..drawCircle(
          const Offset(0, 3),
          out,
          Paint()
            ..color = const Color(0x33000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCircle(center: Offset.zero, radius: out))
            ..addOval(inner),
        )
        ..drawImageRect(
          pixel,
          one,
          Rect.fromCircle(center: Offset.zero, radius: out),
          sharp,
        )
        ..restore()
        ..save()
        ..clipPath(Path()..addOval(inner))
        ..drawRect(inner, Paint()..color = const Color(0xFF808080));
      // Past the page's edge it shows grey.
      final on = seen.intersect(page.part);
      if (on.width > 0 && on.height > 0) {
        c.drawImageRect(
          image,
          page.of(on),
          Rect.fromLTRB(
            (on.left - seen.left) * _cell - r,
            (on.top - seen.top) * _cell - r,
            (on.right - seen.left) * _cell - r,
            (on.bottom - seen.top) * _cell - r,
          ),
          sharp,
        );
      }
      final grid = Paint()
        ..strokeWidth = .5
        ..color = const Color(0x1F000000);
      for (var i = 1; i < _cells; i++) {
        final x = -r + i * _cell;
        c
          ..drawLine(Offset(x, -r), Offset(x, r), grid)
          ..drawLine(Offset(-r, x), Offset(r, x), grid);
      }
      final middle = Rect.fromCenter(
        center: Offset.zero,
        width: _cell,
        height: _cell,
      ).inflate(.75);
      c
        ..restore()
        ..drawCircle(Offset.zero, r, hair)
        ..drawCircle(Offset.zero, out, hair)
        ..drawRect(
          middle,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = const Color(0xFF000000),
        )
        ..drawRect(
          middle,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(0xFFFFFFFF),
        );
      if (_shown < 1) c.restore();
      _picture = rec.endRecording();
    }
    builder.addPicture(Offset.zero, _picture!);
  }

  // The colour of the pixel in its middle when it was last drawn.
  Future<Color?> colour() async {
    final p = _pixel?.clone();
    if (p == null) return null;
    final data = await p.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    p.dispose();
    return data == null
        ? null
        : Color.fromARGB(
            255,
            data.getUint8(0),
            data.getUint8(1),
            data.getUint8(2),
          );
  }

  void _drop() {
    _picture?.dispose();
    _picture = null;
    _pixel?.dispose();
    _pixel = null;
  }

  @override
  void dispose() {
    _drop();
    super.dispose();
  }
}
