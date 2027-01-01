/// A schedule: the events of days, weeks, months and people.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'calendar.dart' show RawDateRange;
import 'date_field.dart';
import 'internal/announce.dart';
import 'internal/dates.dart';
import 'internal/key_owner.dart';
import 'internal/month_turn.dart';
import 'internal/pinch.dart';
import 'internal/schedule_clock.dart';
import 'internal/schedule_focus.dart';
import 'internal/schedule_places.dart';
import 'internal/wheel_drag.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'schedule_slot.dart';
import 'schedule_view.dart';

/// Draws an event of a schedule.
///
/// {@category Forms & fields}
typedef RawScheduleEventBuilder<T> = Widget Function(
  BuildContext context,
  RawScheduleEventDetails<T> event,
);

/// Draws the head of a day or of a person, or a day of a month.
///
/// {@category Forms & fields}
typedef RawScheduleDayBuilder = Widget Function(
  BuildContext context,
  RawScheduleDayDetails day,
);

/// Which day a [RawSchedule] shows, and how large its hours are.
///
/// {@category Forms & fields}
class RawScheduleController extends ChangeNotifier {
  /// Opens on [date]; null for today.
  RawScheduleController({DateTime? date, double zoom = 1})
    : _date = date == null ? null : dateOnly(date),
      _zoom = zoom.clamp(minZoom, maxZoom);

  /// How small and how large [zoom] gets.
  static const double minZoom = 0.5, maxZoom = 4;

  DateTime? _date;
  double _zoom;
  _Shown? _shown;

  /// The day that is shown, or one of those that are: the week of this day, or
  /// its month.
  DateTime get date => _date ?? _shown?.today ?? dateOnly(DateTime.now());
  set date(DateTime value) {
    final day = dateOnly(value);
    if (day == _date) return;
    _date = day;
    notifyListeners();
  }

  /// How much larger an hour is than at first, from [minZoom] to [maxZoom]. Two
  /// fingers change it, and the wheel with Control or Command.
  double get zoom => _zoom;
  set zoom(double value) {
    final to = value.clamp(minZoom, maxZoom);
    if (to == _zoom) return;
    _zoom = to;
    notifyListeners();
  }

  /// The days in sight; null while no schedule is there.
  RawDateRange? get days => _shown?.days;

  /// Turns to the next day, week or month, whatever is shown.
  void next() => _turn(1);

  /// Turns to the day, week or month before.
  void previous() => _turn(-1);

  void _turn(int way) => date = _shown?.after(date, way) ?? date;

  /// Shows today.
  void showToday() => date = _shown?.today ?? dateOnly(DateTime.now());
}

// What a controller asks its schedule.
abstract interface class _Shown {
  DateTime get today;
  RawDateRange get days;
  DateTime after(DateTime date, int way);
}

/// The events of an app by days and hours, as in a calendar app, without a
/// style.
///
/// The [events] are of any type and in any order. Only those in sight are built,
/// so there may be years of them. It fills the height it is given.
///
/// Tab reaches one place in it. The arrow keys go from event to event, and with
/// [onCreate] through the free time between them. Page Up and Page Down turn, as
/// a swipe does.
///
/// ```dart
/// final nine = DateTime(2027, 1, 5, 9);
/// final meetings = [
///   (title: 'Review', from: nine, to: nine.add(const Duration(hours: 1))),
/// ];
/// final schedule = RawSchedule(
///   view: const RawScheduleView.days(3),
///   events: meetings,
///   slotOf: (meeting) => RawScheduleSlot(meeting.from, meeting.to),
///   labelOf: (meeting) => meeting.title,
///   eventBuilder: (context, event) => ColoredBox(
///     color: const Color(0xFFCFE0FF),
///     child: Text('${event.label}, ${event.timeLabel}'),
///   ),
/// );
/// ```
///
/// {@category Forms & fields}
class RawSchedule<T extends Object> extends StatefulWidget {
  /// The [events] in a [view].
  const RawSchedule({
    super.key,
    this.controller,
    this.view = const RawScheduleView.week(),
    required this.events,
    required this.slotOf,
    required this.labelOf,
    required this.eventBuilder,
    this.onEventPressed,
    this.onCreate,
    this.onDayPressed,
    this.onMorePressed,
    this.onDaysChanged,
    this.workingHours,
    this.zone,
    this.zonesBeside = const [],
    this.firstWeekday,
    this.step = const Duration(minutes: 15),
    this.now,
    this.sizes = const RawScheduleSizes(),
    this.hourStyle,
    this.headerBuilder,
    this.dayHeadBuilder,
    this.backgroundBuilder,
    this.monthDayBuilder,
    this.listHeadBuilder,
    this.moreBuilder,
    this.freeBuilder,
    this.nowBuilder,
  });

  /// Which day is shown. Null: it keeps that itself.
  final RawScheduleController? controller;

  /// What is shown: days, a week, a month, a list or people.
  final RawScheduleView view;

  /// The app's events. To change one, rebuild with a changed list.
  final List<T> events;

  /// When an event is, and whose.
  final RawScheduleSlot Function(T event) slotOf;

  /// What an event is called.
  final String Function(T event) labelOf;

  /// Draws an event, in each [RawScheduleEventForm] that the [view] has.
  final RawScheduleEventBuilder<T> eventBuilder;

  /// Called when an event is pressed. Null: events can only be read.
  final ValueChanged<T>? onEventPressed;

  /// Called for a new event in free time: after a click, a long press, or Enter
  /// on a free time. Null: nothing can be made.
  ///
  /// The slot is an hour, or what is free. Its times are the device's, or UTC
  /// with a [zone].
  final ValueChanged<RawScheduleSlot>? onCreate;

  /// Called when the head of a day, a day of a month or its "3 more" is pressed.
  /// Show the day.
  final ValueChanged<DateTime>? onDayPressed;

  /// Called when "12 more" beside events at the same time is pressed, with the
  /// events that have no room, to list them. The context is that of the button.
  final void Function(
    BuildContext context,
    List<RawScheduleEventDetails<T>> events,
  )?
  onMorePressed;

  /// Called with the days in sight, at first and when others are. Load their
  /// events here. While a future that it returns runs, the header says so.
  final FutureOr<void> Function(RawDateRange days)? onDaysChanged;

  /// The hours in which one works on a day, or a person does, by
  /// [RawScheduleResource.id]. Null for a day off.
  final RawScheduleHours? Function(DateTime day, Object? resource)?
  workingHours;

  /// The time zone in which it is shown; null for the device's.
  final RawScheduleZone? zone;

  /// Other time zones whose hours stand beside.
  final List<RawScheduleZone> zonesBeside;

  /// The day a week begins with, from [DateTime.monday] to [DateTime.sunday].
  /// Null: as in the app's language.
  final int? firstWeekday;

  /// The shortest free time that is a place of its own.
  final Duration step;

  /// What time it is. Null: [DateTime.now].
  final ValueGetter<DateTime>? now;

  /// How high an hour and a line are, and how narrow an event gets.
  final RawScheduleSizes sizes;

  /// The style of the hours at the side.
  final TextStyle? hourStyle;

  /// Draws the title and the buttons above it. Null: there is none.
  final Widget Function(BuildContext context, RawScheduleHeaderDetails header)?
  headerBuilder;

  /// Draws the head of a day, of a person, or of a weekday in a month.
  final RawScheduleDayBuilder? dayHeadBuilder;

  /// Draws the background of a day: the lines of the hours, and those in which
  /// nobody works.
  final Widget Function(
    BuildContext context,
    RawScheduleBackgroundDetails background,
  )?
  backgroundBuilder;

  /// Draws a day of a month under its events.
  final RawScheduleDayBuilder? monthDayBuilder;

  /// Draws the head of a day in a list.
  final RawScheduleDayBuilder? listHeadBuilder;

  /// Draws "3 more".
  final Widget Function(BuildContext context, RawScheduleMoreDetails more)?
  moreBuilder;

  /// Draws a free time. It is seen only with the focus.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  freeBuilder;

  /// Draws the line of now, across today.
  final WidgetBuilder? nowBuilder;

  @override
  State<RawSchedule<T>> createState() => _RawScheduleState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawScheduleController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<RawScheduleViewKind>('view', view.kind))
      ..add(IntProperty('events', events.length))
      ..add(ObjectFlagProperty.has('slotOf', slotOf))
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('eventBuilder', eventBuilder))
      ..add(ObjectFlagProperty.has('onEventPressed', onEventPressed))
      ..add(ObjectFlagProperty.has('onCreate', onCreate))
      ..add(ObjectFlagProperty.has('onDayPressed', onDayPressed))
      ..add(ObjectFlagProperty.has('onMorePressed', onMorePressed))
      ..add(ObjectFlagProperty.has('onDaysChanged', onDaysChanged))
      ..add(ObjectFlagProperty.has('workingHours', workingHours))
      ..add(StringProperty('zone', zone?.label, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'zonesBeside',
          zonesBeside.map((zone) => zone.label),
          defaultValue: const <String>[],
          ifEmpty: null,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<Duration>(
          'step',
          step,
          defaultValue: const Duration(minutes: 15),
        ),
      )
      ..add(ObjectFlagProperty.has('now', now))
      ..add(
        DiagnosticsProperty<RawScheduleSizes>(
          'sizes',
          sizes,
          defaultValue: const RawScheduleSizes(),
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'hourStyle',
          hourStyle,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('headerBuilder', headerBuilder))
      ..add(ObjectFlagProperty.has('dayHeadBuilder', dayHeadBuilder))
      ..add(ObjectFlagProperty.has('backgroundBuilder', backgroundBuilder))
      ..add(ObjectFlagProperty.has('monthDayBuilder', monthDayBuilder))
      ..add(ObjectFlagProperty.has('listHeadBuilder', listHeadBuilder))
      ..add(ObjectFlagProperty.has('moreBuilder', moreBuilder))
      ..add(ObjectFlagProperty.has('freeBuilder', freeBuilder))
      ..add(ObjectFlagProperty.has('nowBuilder', nowBuilder));
  }
}

// A day, or a day of a person.
class _Column {
  const _Column(this.day, [this.resource]);

  final DateTime day;
  final RawScheduleResource? resource;

  Object get key => (day, resource?.id);
}

// What takes the focus in the hours: the head of a day above 0, a line of whole
// days, or a time in minutes.
class _Stop {
  const _Stop(this.id, this.first, this.last, this.at, [int? to])
    : to = to ?? at;

  static const head = -1000, lines = -500;

  final Object id;
  final int first, last, at, to;

  // How far it is from a time.
  int awayFrom(int time) => time < at
      ? at - time
      : time < to
      ? 0
      : time - to;

  bool isIn(int column) => first <= column && column <= last;
}

enum _Is { head, event, more, less, free, day, row }

// Where the hours are before anybody scrolls them, and when they come back.
class _HoursScroll extends ScrollController {
  _HoursScroll(this.start) : super(keepScrollOffset: false);

  final ValueGetter<double> start;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => ScrollPositionWithSingleContext(
    physics: physics,
    context: context,
    initialPixels: start(),
    keepScrollOffset: false,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _RawScheduleState<T extends Object> extends State<RawSchedule<T>>
    with SingleTickerProviderStateMixin
    implements _Shown {
  RawScheduleController? _own;
  RawScheduleController get _controller =>
      widget.controller ?? (_own ??= RawScheduleController());

  // What the events were when they were sorted.
  List<T> _events = [];
  List<RawScheduleSlot> _slots = [];
  ScheduleIndex<T> _index = ScheduleIndex(const []);
  // Equal events are told apart by their number.
  final Map<ScheduleItem<T>, Object> _ids = {};
  List<DateTime>? _listed;

  late final MonthTurn _turn;
  late final WheelDrag _wheel;
  late final _HoursScroll _hours;
  final ScrollController _side = ScrollController(),
      _headSide = ScrollController(),
      _lineSide = ScrollController();

  final ScheduleFocus _focus = ScheduleFocus();
  final FocusNode _root = FocusNode(debugLabel: 'RawSchedule');

  ScheduleClock get _clock => switch (widget.zone) {
    null => const ScheduleClock.device(),
    final zone => ScheduleClock(zone.offsetAt),
  };

  late final ValueNotifier<DateTime> _wallNow = ValueNotifier(_readNow());
  Timer? _minute;

  DateTime _readNow() => _clock.wallOf((widget.now ?? DateTime.now)());

  DateTime get _today => wallDay(_wallNow.value);
  DateTime get _date => wallDay(_controller.date);

  static DateTime _local(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  @override
  DateTime get today => _local(_today);

  @override
  RawDateRange get days => _range;
  late RawDateRange _range = RawDateRange(today, today);

  int get _firstWeekday =>
      widget.firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;

  RawScheduleViewKind get _kind => widget.view.kind;
  bool get _hasHours => switch (_kind) {
    RawScheduleViewKind.days ||
    RawScheduleViewKind.week ||
    RawScheduleViewKind.resources => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _controller
      .._shown = this
      ..addListener(_changed);
    _shownDate = _date;
    _turn = MonthTurn(
      vsync: this,
      canTurn: (way) => true,
      turn: _controller._turn,
      changed: () => setState(() {}),
    );
    _wheel = WheelDrag(
      canStart: (way) => _canPull,
      onStart: _turn.hold,
      onUpdate: (way) => _turn.pull(_monthsOf(way), gives: false),
      onEnd: (speed) => _turn.letGo(
        _monthsOf(speed),
        thrown: speed.abs() > 300,
        still: rawReduceMotionOf(context),
      ),
    );
    _hours = _HoursScroll(() => (_topMinute ?? _opening()) / 60 * _hourHeight)
      ..addListener(() {
        if (_hours.hasClients) _topMinute = _hours.offset / _hourHeight * 60;
      });
    _side.addListener(() {
      for (final other in [_headSide, _lineSide]) {
        if (other.hasClients) other.jumpTo(_side.offset);
      }
    });
    _focus
      ..onFocus = _focused
      ..onLost = () {
        _lost = true;
        _settleLater();
      };
    _read();
    _wait();
  }

  @override
  void didUpdateWidget(RawSchedule<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.controller ?? _own;
    if (old != _controller) {
      old
        ?..removeListener(_changed)
        .._shown = null;
      _controller
        .._shown = this
        ..addListener(_changed);
      _shownDate = _date;
    }
    _wallNow.value = _readNow();
    _read(again: oldWidget.zone != widget.zone);
    if (oldWidget.view != widget.view) {
      _turn.rest();
      _listFrom = _date;
      _areLinesOpen = false;
    }
  }

  @override
  void dispose() {
    _minute?.cancel();
    _controller
      ..removeListener(_changed)
      .._shown = null;
    _own?.dispose();
    _turn.dispose();
    _wheel.dispose();
    _hours.dispose();
    _side.dispose();
    _headSide.dispose();
    _lineSide.dispose();
    _list.dispose();
    _focus
      ..onFocus = null
      ..onLost = null;
    _root.dispose();
    _wallNow.dispose();
    super.dispose();
  }

  // Looks at the clock as each minute begins.
  void _wait() {
    final now = (widget.now ?? DateTime.now)();
    _minute = Timer(
      Duration(milliseconds: 60000 - now.second * 1000 - now.millisecond),
      () {
        final day = _today;
        _wallNow.value = _readNow();
        if (_today != day) setState(() => _listed = null);
        _wait();
      },
    );
  }

  // Sorts the events if they are others, or elsewhere.
  void _read({bool again = false}) {
    final slots = [for (final event in widget.events) widget.slotOf(event)];
    if (!again &&
        _slots.length == slots.length &&
        listEquals(_events, widget.events) &&
        listEquals(_slots, slots) &&
        _ids.length == slots.length) {
      return;
    }
    _events = List.of(widget.events);
    _slots = slots;
    final clock = _clock;
    final seen = <T, int>{};
    _ids.clear();
    final items = <ScheduleItem<T>>[];
    for (final (i, event) in _events.indexed) {
      final item = ScheduleItem(event, slots[i], clock);
      final number = seen.update(event, (n) => n + 1, ifAbsent: () => 0);
      _ids[item] = (event, number);
      items.add(item);
    }
    _index = ScheduleIndex(items);
    _listed = null;
  }

  // Turning.

  late DateTime _shownDate;
  bool _isSeen = false;

  void _changed() {
    final date = _date;
    if (date != _shownDate) {
      final turns = !_isSeen && _pageOf(date) != _pageOf(_shownDate);
      _shownDate = date;
      if (!_isSeen) _listFrom = date;
      if (turns) {
        // By a button or a key: it is there at once.
        _turn.rest();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) rawAnnounce(context, _title);
        });
      }
    }
    setState(() {});
  }

  // The first day of what is shown with [date].
  DateTime _pageOf(DateTime date) => switch (_kind) {
    RawScheduleViewKind.week => daysOfWeek(date, _firstWeekday).first,
    RawScheduleViewKind.month ||
    RawScheduleViewKind.agenda => DateTime.utc(date.year, date.month),
    _ => date,
  };

  @override
  DateTime after(DateTime date, int way) => switch (_kind) {
    RawScheduleViewKind.days => DateTime(
      date.year,
      date.month,
      date.day + way * widget.view.dayCount,
    ),
    RawScheduleViewKind.week => DateTime(
      date.year,
      date.month,
      date.day + way * 7,
    ),
    RawScheduleViewKind.resources => DateTime(
      date.year,
      date.month,
      date.day + way,
    ),
    RawScheduleViewKind.agenda => DateTime(date.year, date.month + way),
    RawScheduleViewKind.month => DateTime(
      date.year,
      date.month + way,
      math.min(date.day, DateTime(date.year, date.month + way + 1, 0).day),
    ),
  };

  // A swipe turns, unless it scrolls people sideways.
  bool get _canPull => !_scrollsAside && _kind != RawScheduleViewKind.agenda;
  bool _scrollsAside = false;

  double _monthsOf(double way) =>
      _turn.monthsOf(way, Directionality.of(context));

  Widget _pulled(
    Widget Function(DateTime date, {required bool isShown}) pageOf,
  ) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerSignal: _signal,
    child: PulledWeeks(
      turn: _turn,
      enabled: true,
      trackpad: true,
      children: [
        for (final way in [0, if (_turn.beside != 0) _turn.beside])
          if (wallDay(
                way == 0 ? _controller.date : after(_controller.date, way),
              )
              case final date)
            MonthLayer(
              key: ValueKey(_pageOf(date)),
              isMoving: _turn.beside != 0,
              child: ExcludeSemantics(
                excluding: way != 0,
                child: pageOf(date, isShown: way == 0),
              ),
            ),
      ],
    ),
  );

  // Zoom.

  final GlobalKey _body = GlobalKey();
  double _hourHeight = 48;
  double _anchor = 0;
  double? _topMinute;

  void _zoom(double by, Offset at) {
    final body = _body.currentContext?.findRenderObject();
    if (body is! RenderBox) return;
    _anchor = body.globalToLocal(at).dy;
    _controller.zoom *= by;
    _anchor = _controller.zoom * _baseHour == _hourHeight ? 0 : _anchor;
  }

  void _signal(PointerSignalEvent event) {
    final keys = HardwareKeyboard.instance;
    final by = switch (event) {
      PointerScaleEvent(:final scale) => scale,
      PointerScrollEvent(:final scrollDelta)
          when keys.isControlPressed || keys.isMetaPressed =>
        math.exp(-scrollDelta.dy / 400),
      _ => null,
    };
    if (by == null || !_hasHours) {
      if (_kind != RawScheduleViewKind.agenda) _wheel.handle(event);
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (event) => _zoom(by, event.position),
    );
  }

  double _pinched = 1;

  // The minute that is at the top when it opens: now, if it is in sight, or the
  // beginning of the working hours.
  double _opening() {
    final columns = _columnsOf(_date);
    final hours = [
      if (widget.workingHours case final of?)
        for (final column in columns)
          ?of(_local(column.day), column.resource?.id),
    ];
    final from = hours.isEmpty
        ? 8 * 60
        : math.max(
            0,
            hours.map((h) => _minuteOf(h.from)).reduce(math.min) - 30,
          );
    if (!columns.any((column) => column.day == _today)) return from * 1.0;
    final now = _wallNow.value.difference(_today).inMinutes;
    final seen = _viewport / _hourHeight * 60;
    return now > from + 30 && now < from + seen - 60
        ? from * 1.0
        : math.max(0, now - math.min(120, seen / 3));
  }

  double _viewport = 600;

  static int _minuteOf(RawTimeOfDay time) => time.hour * 60 + time.minute;

  // Words.

  RawWidgetsLocalizations get _words => RawWidgetsLocalizations.of(context);

  String _time(DateTime wall) => _words.formatTimeOfDay(
    RawTimeOfDay.fromDateTime(wall),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );

  String _hour(DateTime wall) {
    final label = _time(wall);
    if (wall.minute != 0 || MediaQuery.alwaysUse24HourFormatOf(context)) {
      return label;
    }
    // "9 AM", but "09:00" where the day has 24 hours.
    final short = label.replaceFirst(
      RegExp('[:.]${_words.formatMinute(RawTimeOfDay.fromDateTime(wall))}'),
      '',
    );
    return short.contains(RegExp(r'[^\d]')) ? short : label;
  }

  // When [item] is, for the eye or for a screen reader.
  String _when(ScheduleItem<T> item, {bool isSaid = false}) {
    String range(String from, String to) =>
        isSaid ? _words.chartRangeLabel(from, to) : '$from – $to';
    final first = item.firstDay, last = item.lastDay;
    if (item.slot.isAllDay) {
      return first == last
          ? _words.allDayLabel
          : range(
              _words.formatShortMonthDay(_local(first)),
              _words.formatShortMonthDay(_local(last)),
            );
    }
    if (item.slot.start == item.slot.end) return _time(item.from);
    final to = _clock.wallOf(item.slot.end);
    if (!item.isBar) return range(_time(item.from), _time(to));
    return range(
      '${_words.formatShortMonthDay(_local(first))}, ${_time(item.from)}',
      '${_words.formatShortMonthDay(_local(last))}, ${_time(to)}',
    );
  }

  String _from(ScheduleItem<T> item) {
    final first = item.firstDay;
    if (item.slot.isAllDay) {
      return first == item.lastDay
          ? _words.allDayLabel
          : _words.formatShortMonthDay(_local(first));
    }
    final time = _time(item.from);
    return item.isBar
        ? '${_words.formatShortMonthDay(_local(first))}, $time'
        : time;
  }

  // The heads of the days have their numbers, so the title is the month, or the
  // two that a week has days of.
  String get _title => switch (_kind) {
    RawScheduleViewKind.month ||
    RawScheduleViewKind.agenda => _words.formatMonthYear(_controller.date),
    RawScheduleViewKind.resources => [
      _words.formatShortWeekday(_date.weekday),
      _words.formatMediumDate(_local(_date)),
    ].join(_words.listSeparator),
    _ => _words.formatMonthRange(
      _local(wallDay(_range.start)),
      _local(addWallDays(wallDay(_range.start), _range.dayCount - 1)),
    ),
  };

  RawScheduleDayDetails _dayDetails(
    DateTime day, {
    required String label,
    String? numberLabel,
    RawScheduleResource? resource,
    int count = 0,
    bool isInMonth = true,
    bool isChosen = false,
    List<Widget> marks = const [],
    Set<WidgetState> states = const {},
  }) => RawScheduleDayDetails(
    date: _local(day),
    label: label,
    numberLabel: numberLabel,
    semanticLabel: [
      resource?.label ?? _words.formatFullDate(_local(day)),
      _words.eventCountLabel(count),
    ].join(_words.listSeparator),
    resource: resource,
    isToday: day == _today,
    isInMonth: isInMonth,
    isChosen: isChosen,
    eventCount: count,
    marks: marks,
    states: states,
  );

  String _number(DateTime day) => _words.formatDecimal(day.day);

  // What there is to see.

  List<_Column> _columnsOf(DateTime date) => switch (_kind) {
    RawScheduleViewKind.resources => [
      for (final resource in widget.view.resources) _Column(date, resource),
    ],
    RawScheduleViewKind.week => [
      for (final day in daysOfWeek(
        date,
        _firstWeekday,
        weekdays: widget.view.weekdays,
      ))
        _Column(day),
    ],
    _ => [
      for (var i = 0; i < widget.view.dayCount; i++)
        _Column(addWallDays(date, i)),
    ],
  };

  RawDateRange _rangeOf(DateTime date) {
    final (first, last) = switch (_kind) {
      RawScheduleViewKind.month => () {
        final weeks = weeksOfMonth(date, _firstWeekday);
        return (weeks.first.first, weeks.last.last);
      }(),
      // A list is read on: what is before and after the month is there too.
      RawScheduleViewKind.agenda => (
        DateTime.utc(date.year, date.month - 1),
        DateTime.utc(date.year, date.month + 2, 0),
      ),
      _ => () {
        final columns = _columnsOf(date);
        return (columns.first.day, columns.last.day);
      }(),
    };
    return RawDateRange(_local(first), _local(last));
  }

  List<ScheduleItem<T>> _itemsIn(_Column column) => [
    for (final item in _index.between(column.day, column.day))
      if (column.resource == null ||
          item.slot.resource == null ||
          item.slot.resource == column.resource!.id)
        item,
  ];

  // Those of whole days first.
  List<ScheduleItem<T>> _listOf(DateTime day) {
    final items = _index.between(day, day);
    return [
      for (final bars in [true, false])
        for (final item in items)
          if (item.isBar == bars) item,
    ];
  }

  // The events.

  RawScheduleEventDetails<T> _details(
    ScheduleItem<T> item,
    RawScheduleEventForm form, {
    double? height,
    bool startsBefore = false,
    bool endsAfter = false,
    Set<WidgetState> states = const {},
  }) => RawScheduleEventDetails(
    data: item.data,
    label: widget.labelOf(item.data),
    timeLabel: _when(item),
    startLabel: _from(item),
    slot: item.slot,
    form: form,
    height: height,
    startsBefore: startsBefore,
    endsAfter: endsAfter,
    states: states,
  );

  Widget _event(
    ScheduleItem<T> item,
    RawScheduleEventForm form, {
    required Object id,
    required bool isShown,
    bool Function(Object? current)? isReached,
    double? height,
    bool startsBefore = false,
    bool endsAfter = false,
  }) {
    Widget draw(BuildContext context, Set<WidgetState> states) =>
        widget.eventBuilder(
          context,
          _details(
            item,
            form,
            height: height,
            startsBefore: startsBefore,
            endsAfter: endsAfter,
            states: states,
          ),
        );
    final label = [
      widget.labelOf(item.data),
      _when(item, isSaid: true),
    ].join(_words.listSeparator);
    final onPressed = widget.onEventPressed;
    if (onPressed == null) {
      return Semantics(
        key: ValueKey(id),
        container: true,
        label: label,
        child: ExcludeSemantics(child: draw(context, const {})),
      );
    }
    return ScheduleStop(
      key: ValueKey(id),
      places: _focus,
      id: id,
      isShown: isShown,
      isReached: isReached,
      builder: (context, node) => RawButton(
        focusNode: node,
        semanticLabel: label,
        excludeSemantics: true,
        onPressed: () {
          if (isReached == null) _focused(id);
          onPressed(item.data);
        },
        builder: (context, states, _) => draw(context, states),
      ),
    );
  }

  Widget _more(
    RawScheduleMoreDetails more, {
    required Object id,
    required bool isShown,
    required DateTime day,
    required void Function(BuildContext context)? onPressed,
  }) {
    Widget draw(BuildContext context, Set<WidgetState> states) {
      final details = RawScheduleMoreDetails(
        count: more.count,
        label: more.label,
        form: more.form,
        states: states,
      );
      return widget.moreBuilder?.call(context, details) ??
          Text(more.label, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    if (onPressed == null) {
      return KeyedSubtree(key: ValueKey(id), child: draw(context, const {}));
    }
    return ScheduleStop(
      key: ValueKey(id),
      places: _focus,
      id: id,
      isShown: isShown,
      isReached: _kind == RawScheduleViewKind.month
          ? (current) => current == (_Is.day, day)
          : null,
      builder: (context, node) => Builder(
        builder: (context) => RawButton(
          focusNode: node,
          semanticLabel: [
            _words.formatFullDate(_local(day)),
            more.label,
          ].join(_words.listSeparator),
          excludeSemantics: true,
          onPressed: () {
            if (_kind != RawScheduleViewKind.month) _focused(id);
            onPressed(context);
          },
          builder: (context, states, _) => draw(context, states),
        ),
      ),
    );
  }

  // What a screen reader reads at [order] among what is beside it. By place alone
  // it would go from side to side.
  static Widget _inOrder(double order, Widget child) =>
      Semantics(sortKey: OrdinalSortKey(order), child: child);

  // The hours.

  List<_Stop> _stops = [];
  double _baseHour = 48;
  bool _areLinesOpen = false;

  Widget _hoursView(BuildContext context, BoxConstraints constraints) {
    final sizes = widget.sizes;
    final scale = _textScale(context);
    final side = _sideOf(context, scale);
    final width = math.max(0.0, constraints.maxWidth - side.width);
    _viewport = constraints.maxHeight;

    // The hours stay where they are under the fingers.
    _baseHour = sizes.hour * scale;
    final hour = _baseHour * _controller.zoom;
    if (hour != _hourHeight) {
      if (_hours.hasClients) {
        final position = _hours.position;
        final to = (position.pixels + _anchor) / _hourHeight * hour - _anchor;
        final most = math.max(
          0.0,
          hour * 24 + _below(context).bottom - position.viewportDimension,
        );
        position.correctPixels(to.clamp(0.0, most));
        _topMinute = position.pixels / hour * 60;
      }
      _hourHeight = hour;
    }
    _anchor = 0;

    final count = _columnsOf(_date).length;
    var column = count == 0 ? width : width / count;
    _scrollsAside =
        _kind == RawScheduleViewKind.resources && column < sizes.column * scale;
    if (_scrollsAside) column = sizes.column * scale;

    Widget strip(
      ScrollController controller,
      Widget Function(DateTime date, {required bool isShown}) pageOf,
    ) => _scrollsAside
        ? Listener(
            onPointerSignal: _signal,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                controller: controller,
                scrollDirection: Axis.horizontal,
                physics: controller == _side
                    ? null
                    : const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  width: column * count,
                  child: pageOf(_date, isShown: true),
                ),
              ),
            ),
          )
        : _pulled(pageOf);

    _stops = [];
    final line = sizes.event * scale;
    final lines = <DateTime, _Lines<T>>{};
    _Lines<T> linesOf(DateTime date) => lines[date] ??= _Lines.of(
      [for (final c in _columnsOf(date)) (c.day, _itemsIn(c))],
      lines: sizes.lines,
      isOpen: _areLinesOpen,
      arePeople: _kind == RawScheduleViewKind.resources,
    );
    final hasLines = [
      _date,
      if (_turn.beside != 0) wallDay(after(_controller.date, _turn.beside)),
    ].any((date) => linesOf(date).count > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(width: side.width, child: side.zones),
            Expanded(
              child: strip(
                _headSide,
                (date, {required isShown}) =>
                    _heads(date, column, isShown: isShown),
              ),
            ),
          ],
        ),
        if (hasLines)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: side.width,
                child: ExcludeSemantics(
                  child: Padding(
                    padding: sizes.hoursPadding,
                    child: Text(
                      _words.allDayLabel,
                      style: widget.hourStyle,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: strip(
                  _lineSide,
                  (date, {required isShown}) => _linesOf(
                    _columnsOf(date),
                    linesOf(date),
                    column,
                    line,
                    isShown: isShown,
                  ),
                ),
              ),
            ],
          ),
        Expanded(
          child: RawGestureDetector(
            key: _body,
            excludeFromSemantics: true,
            gestures: {
              PinchRecognizer:
                  GestureRecognizerFactoryWithHandlers<PinchRecognizer>(
                    () => PinchRecognizer(debugOwner: this),
                    (pinch) => pinch.onUpdate = _zoom,
                  ),
            },
            child: Listener(
              onPointerPanZoomStart: (_) => _pinched = 1,
              onPointerPanZoomUpdate: (event) {
                if (event.scale == _pinched) return;
                _zoom(event.scale / _pinched, event.position);
                _pinched = event.scale;
              },
              child: SingleChildScrollView(
                controller: _hours,
                padding: _below(context),
                child: SizedBox(
                  height: hour * 24,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(child: side.hours(hour)),
                      Expanded(
                        child: strip(
                          _side,
                          (date, {required isShown}) => SizedBox(
                            height: hour * 24,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, c) in _columnsOf(date).indexed)
                                  SizedBox(
                                    width: column,
                                    child: _hoursOf(
                                      c,
                                      i,
                                      column,
                                      line,
                                      isShown: isShown,
                                    ),
                                  ),
                              ],
                            ),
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
      ],
    );
  }

  // What a phone has at its lower edge, such as the home indicator. The hours
  // and the lists go on behind it, and scroll past it.
  EdgeInsets _below(BuildContext context) =>
      EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);

  double _textScale(BuildContext context) =>
      math.max(1, MediaQuery.textScalerOf(context).scale(14) / 14);

  // The hours at the side, those of each zone in a column.
  ({double width, Widget zones, Widget Function(double hour) hours}) _sideOf(
    BuildContext context,
    double scale,
  ) {
    final style = DefaultTextStyle.of(context).style.merge(widget.hourStyle);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final padding = widget.sizes.hoursPadding.resolve(direction);
    final painter = TextPainter(
      textDirection: direction,
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );
    Size measure(String text) {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout();
      return painter.size;
    }

    final own = _clock;
    final day = _date;
    final zones = [
      for (final zone in widget.zonesBeside.reversed)
        (
          label: zone.label,
          hours: [
            for (var hour = 1; hour < 24; hour++)
              _hour(
                ScheduleClock(zone.offsetAt)
                    .wallOf(own.momentOf(day.add(Duration(hours: hour)))),
              ),
          ],
        ),
      (
        label: widget.zonesBeside.isEmpty ? '' : widget.zone?.label ?? '',
        hours: [
          for (var hour = 1; hour < 24; hour++)
            _hour(day.add(Duration(hours: hour))),
        ],
      ),
    ];
    var height = 0.0;
    final widths = [
      for (final zone in zones)
        () {
          var width = 0.0;
          for (final text in [zone.label, ...zone.hours]) {
            final size = measure(text);
            width = math.max(width, size.width);
            height = math.max(height, size.height);
          }
          return width.ceilToDouble() + padding.horizontal;
        }(),
    ];
    // A column that is a little too narrow for "All day" grows for it. Where it
    // would grow much, the label has two lines, and room for its longest word.
    final sum = widths.fold(0.0, (sum, width) => sum + width);
    final label = measure(_words.allDayLabel).width + padding.horizontal;
    final word = [
      for (final word in _words.allDayLabel.split(' ')) measure(word).width,
    ].reduce(math.max);
    final wanted = label <= sum * 1.6 ? label : word + padding.horizontal;
    if (wanted > sum) widths.last += (wanted - sum).ceilToDouble();
    painter.dispose();

    Widget text(String label) => Padding(
      padding: padding,
      child: Text(
        label,
        style: widget.hourStyle,
        textAlign: TextAlign.end,
        maxLines: 1,
        softWrap: false,
      ),
    );
    return (
      width: widths.fold(0, (sum, width) => sum + width),
      zones: Row(
        children: [
          for (final (i, zone) in zones.indexed)
            SizedBox(width: widths[i], child: text(zone.label)),
        ],
      ),
      hours: (hour) => Row(
        children: [
          for (final (i, zone) in zones.indexed)
            SizedBox(
              width: widths[i],
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (at, label) in zone.hours.indexed)
                    Positioned(
                      top: (at + 1) * hour - height / 2,
                      left: 0,
                      right: 0,
                      child: text(label),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _head(RawScheduleDayDetails day) {
    final head = widget.dayHeadBuilder?.call(context, day);
    if (head != null) return head;
    return Text(
      [day.label, ?day.numberLabel].join(' '),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _heads(DateTime date, double width, {required bool isShown}) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final (i, column) in _columnsOf(date).indexed)
        SizedBox(
          width: width,
          child: () {
            RawScheduleDayDetails details(Set<WidgetState> states) =>
                _dayDetails(
                  column.day,
                  label:
                      column.resource?.label ??
                      _words.formatShortWeekday(column.day.weekday),
                  numberLabel: column.resource == null
                      ? _number(column.day)
                      : null,
                  resource: column.resource,
                  count: _itemsIn(column).length,
                  states: states,
                );
            final onPressed = widget.onDayPressed;
            // The background of the events is the heading for a screen reader.
            if (onPressed == null || column.resource != null) {
              return ExcludeSemantics(child: _head(details(const {})));
            }
            final id = (_Is.head, column.key);
            if (isShown) _stops.add(_Stop(id, i, i, _Stop.head));
            return ScheduleStop(
              key: ValueKey(id),
              places: _focus,
              id: id,
              isShown: isShown,
              builder: (context, node) => RawButton(
                focusNode: node,
                semanticLabel: _words.formatFullDate(_local(column.day)),
                excludeSemantics: true,
                onPressed: () => onPressed(_local(column.day)),
                builder: (context, states, _) => _head(details(states)),
              ),
            );
          }(),
        ),
    ],
  );

  Widget _linesOf(
    List<_Column> columns,
    _Lines<T> lines,
    double column,
    double line, {
    required bool isShown,
  }) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: SizedBox(
      height: lines.count * line,
      child: Stack(
        children: [
          for (final (:bar, :first, :last) in lines.bars)
            () {
              final id = (_Is.event, _ids[bar.item], columns[first].key);
              if (isShown && widget.onEventPressed != null) {
                _stops.add(_Stop(id, first, last, _Stop.lines + bar.line));
              }
              return PositionedDirectional(
                key: ValueKey(id),
                start: first * column,
                width: (last - first + 1) * column,
                top: bar.line * line,
                height: line,
                child: _event(
                  bar.item,
                  RawScheduleEventForm.line,
                  id: id,
                  isShown: isShown,
                  height: line,
                  startsBefore: bar.startsBefore,
                  endsAfter: bar.endsAfter,
                ),
              );
            }(),
          for (final (i, hidden) in lines.hidden.indexed)
            if (hidden > 0 || lines.closesAt == i)
              () {
                final id = (_Is.less, columns[i].key);
                if (isShown) {
                  _stops.add(_Stop(id, i, i, _Stop.lines + lines.count - 1));
                }
                return PositionedDirectional(
                  key: ValueKey(id),
                  start: i * column,
                  width: column,
                  top: (lines.count - 1) * line,
                  height: line,
                  child: _more(
                    RawScheduleMoreDetails(
                      count: hidden,
                      label: hidden > 0
                          ? _words.moreCountLabel(hidden)
                          : _words.showLessLabel,
                      form: RawScheduleEventForm.line,
                    ),
                    id: id,
                    isShown: isShown,
                    day: columns[i].day,
                    onPressed: (_) =>
                        setState(() => _areLinesOpen = hidden > 0),
                  ),
                );
              }(),
        ],
      ),
    ),
  );

  Widget _hoursOf(
    _Column column,
    int at,
    double width,
    double line, {
    required bool isShown,
  }) {
    final day = column.day;
    final hour = _hourHeight;
    double y(int minute) => minute * hour / 60;
    final items = _itemsIn(column);
    final pieces = [
      for (final item in items)
        if (!item.isBar) ?item.on(day),
    ];
    final onCreate = widget.onCreate;
    final room = math.max(
      0.0,
      width - (onCreate == null ? 0 : widget.sizes.besideEvents),
    );
    final places = placeBeside(
      pieces,
      least: (line / hour * 60).ceil(),
      most: math.max(
        2,
        room ~/ (widget.sizes.eventWidth * _textScale(context)),
      ),
    );

    final hours = widget.workingHours?.call(_local(day), column.resource?.id);
    final works = hours == null
        ? null
        : (
            from: _minuteOf(hours.from),
            to: _minuteOf(hours.to) == 0 ? minutesOfDay : _minuteOf(hours.to),
          );
    final leftOut = _clock.leftOutOn(day);
    final background = RawScheduleBackgroundDetails(
      day: _dayDetails(
        day,
        label: column.resource?.label ?? _words.formatShortWeekday(day.weekday),
        numberLabel: _number(day),
        resource: column.resource,
        count: items.length,
      ),
      hourHeight: hour,
      rest: [
        if (widget.workingHours != null)
          if (works == null)
            (top: 0, bottom: y(minutesOfDay))
          else ...[
            if (works.from > 0) (top: 0, bottom: y(works.from)),
            if (works.to < minutesOfDay)
              (top: y(works.to), bottom: y(minutesOfDay)),
          ],
      ],
      leftOut: leftOut == null
          ? null
          : (top: y(leftOut.from), bottom: y(leftOut.to)),
    );

    final free = [
      if (onCreate != null)
        ...freeBetween(
          pieces,
          least: widget.step.inMinutes,
          breaks: [
            if (works != null) ...[works.from, works.to],
          ],
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              container: true,
              header: true,
              label: background.day.semanticLabel,
              sortKey: const OrdinalSortKey(-1),
              child: ExcludeSemantics(
                child:
                    widget.backgroundBuilder?.call(context, background) ??
                    const SizedBox.expand(),
              ),
            ),
          ),
          for (final time in free)
            () {
              final id = (_Is.free, column.key, time.from);
              if (isShown) _stops.add(_Stop(id, at, at, time.from, time.to));
              return Positioned(
                key: ValueKey(id),
                left: 0,
                right: 0,
                top: y(time.from),
                height: y(time.to - time.from),
                child: _inOrder(
                  time.from.toDouble(),
                  _free(column, time, id, isShown: isShown),
                ),
              );
            }(),
          if (onCreate != null)
            Positioned.fill(child: _background(column, pieces, at)),
          for (final place in places)
            () {
              final first = place.pieces.first;
              final id = place.isMore
                  ? (_Is.more, column.key, place.from)
                  : (_Is.event, _ids[first.item], column.key);
              final height = y(place.to - place.from);
              final canPress = place.isMore
                  ? widget.onMorePressed != null
                  : widget.onEventPressed != null;
              if (isShown && canPress) {
                _stops.add(_Stop(id, at, at, place.from, place.to));
              }
              return PositionedDirectional(
                key: ValueKey(id),
                start: room * place.column / place.columns,
                width: room * place.span / place.columns,
                top: y(place.from),
                height: height,
                child: _inOrder(
                  place.from + place.column / (place.columns + 1),
                  place.isMore
                      ? _more(
                          RawScheduleMoreDetails(
                            count: place.pieces.length,
                            label: _words.moreCountLabel(place.pieces.length),
                            form: RawScheduleEventForm.block,
                          ),
                          id: id,
                          isShown: isShown,
                          day: day,
                          onPressed: widget.onMorePressed == null
                              ? null
                              : (context) => widget.onMorePressed!(context, [
                                  for (final piece in place.pieces)
                                    _details(
                                      piece.item,
                                      RawScheduleEventForm.row,
                                    ),
                                ]),
                        )
                      : _event(
                          first.item,
                          RawScheduleEventForm.block,
                          id: id,
                          isShown: isShown,
                          height: height,
                          startsBefore: first.startsBefore,
                          endsAfter: first.endsAfter,
                        ),
                ),
              );
            }(),
          if (day == _today)
            ValueListenableBuilder(
              valueListenable: _wallNow,
              builder: (context, now, _) => PositionedDirectional(
                top: y(now.difference(day).inMinutes),
                start: 0,
                end: 0,
                child: FractionalTranslation(
                  translation: const Offset(0, -0.5),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child:
                          widget.nowBuilder?.call(context) ??
                          ColoredBox(
                            color:
                                DefaultTextStyle.of(context).style.color ??
                                const Color(0xFF000000),
                            child: const SizedBox(height: 1),
                          ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _free(
    _Column column,
    ({int from, int to}) time,
    Object id, {
    required bool isShown,
  }) => ScheduleStop(
    key: ValueKey(id),
    places: _focus,
    id: id,
    isShown: isShown,
    builder: (context, node) => RawButton(
      focusNode: node,
      semanticLabel: [
        _words.freeTimeLabel,
        time.from == 0 && time.to == minutesOfDay
            ? _words.allDayLabel
            : _words.chartRangeLabel(
                _time(column.day.add(Duration(minutes: time.from))),
                _time(column.day.add(Duration(minutes: time.to))),
              ),
      ].join(_words.listSeparator),
      semanticHint: _words.createButtonLabel,
      excludeSemantics: true,
      onPressed: () => widget.onCreate!(
        _slot(column, time.from, math.min(time.to, time.from + 60)),
      ),
      builder: (context, states, _) =>
          widget.freeBuilder?.call(context, states) ?? const SizedBox.expand(),
    ),
  );

  // Hears a click on the free time of a day, and a finger that rests on it.
  Widget _background(_Column column, List<SchedulePiece<T>> pieces, int at) {
    void create(Offset place) {
      final minute = place.dy / _hourHeight * 60;
      final step = math.max(30, widget.step.inMinutes);
      final from = (minute ~/ step * step).clamp(0, minutesOfDay - step);
      var to = math.min(from + 60, minutesOfDay);
      for (final piece in pieces) {
        if (piece.from >= from + widget.step.inMinutes) {
          to = math.min(to, piece.from);
        }
      }
      // Tab goes on from here.
      for (final stop in _stopsIn(at)) {
        if (stop.id case (_Is.free, _, _)
            when stop.at <= minute && minute < stop.to) {
          _focused(stop.id);
        }
      }
      widget.onCreate?.call(_slot(column, from, to));
    }

    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              () => TapGestureRecognizer(
                debugOwner: this,
                supportedDevices: const {PointerDeviceKind.mouse},
              ),
              (tap) => tap.onTapUp = (details) => create(details.localPosition),
            ),
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                debugOwner: this,
                supportedDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.stylus,
                },
              ),
              (press) => press.onLongPressStart = (details) {
                unawaited(Feedback.forLongPress(context));
                create(details.localPosition);
              },
            ),
      },
    );
  }

  RawScheduleSlot _slot(_Column column, int from, int to) {
    final clock = _clock;
    DateTime at(int minute) {
      final moment = clock.momentOf(column.day.add(Duration(minutes: minute)));
      return widget.zone == null ? moment.toLocal() : moment;
    }

    final start = at(from), end = at(to);
    return RawScheduleSlot(
      start,
      end.isBefore(start) ? start : end,
      resource: column.resource?.id,
    );
  }

  // The month.

  // The rows of the day under a narrow month.
  List<Object> _rows = [];

  Widget _monthView(BuildContext context, BoxConstraints constraints) {
    final scale = _textScale(context);
    final sizes = widget.sizes;
    final column = constraints.maxWidth / 7;
    final line = sizes.event * scale, head = sizes.monthHead * scale;
    final isNarrow = column < sizes.monthDay * scale;
    // With large text a month may leave no room for its list, and scrolls with
    // it.
    final isTall =
        weeksOfMonth(_date, _firstWeekday).length * (head + line) +
            head +
            2 * line >
        constraints.maxHeight;
    _rows = [];

    Widget grid(double height) => _pulled((date, {required isShown}) {
      final weeks = weeksOfMonth(date, _firstWeekday);
      final least = head + line * (isNarrow ? 1 : 2);
      final row = isNarrow ? least : math.max(least, height / weeks.length);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final week in weeks)
            SizedBox(
              height: row,
              child: _week(
                week,
                date,
                column: column,
                row: row,
                head: head,
                line: line,
                isNarrow: isNarrow,
                isShown: isShown,
              ),
            ),
        ],
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final day in daysOfWeek(_date, _firstWeekday))
                Expanded(
                  child: _head(
                    RawScheduleDayDetails(
                      date: _local(day),
                      label: isNarrow
                          ? _words.formatNarrowWeekday(day.weekday)
                          : _words.formatShortWeekday(day.weekday),
                      semanticLabel: '',
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (isNarrow && isTall)
          Expanded(
            child: SingleChildScrollView(
              padding: _below(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  grid(0),
                  _section(_date, isReached: (_) => true),
                ],
              ),
            ),
          )
        else if (isNarrow) ...[
          grid(0),
          Expanded(
            child: ListView(
              key: ValueKey(_date),
              padding: _below(context),
              children: [_section(_date, isReached: (_) => true)],
            ),
          ),
        ] else
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  SingleChildScrollView(child: grid(constraints.maxHeight)),
            ),
          ),
      ],
    );
  }

  Widget _week(
    List<DateTime> week,
    DateTime month, {
    required double column,
    required double row,
    required double head,
    required double line,
    required bool isNarrow,
    required bool isShown,
  }) {
    final items = _index.between(week.first, week.last);
    final lines = placeInLines(
      items,
      week,
      most: math.max(1, (row - head) ~/ line),
    );
    Widget read(int day, int order, Widget child) =>
        _inOrder(day * 100.0 + order, child);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Stack(
        children: [
          for (final (i, day) in week.indexed)
            PositionedDirectional(
              key: ValueKey((_Is.day, day)),
              start: i * column,
              width: column,
              top: 0,
              bottom: 0,
              child: read(
                i,
                0,
                _monthDay(
                  day,
                  month,
                  [
                    for (final item in items)
                      if (item.on(day) != null) item,
                  ],
                  isNarrow: isNarrow,
                  isShown: isShown,
                ),
              ),
            ),
          if (!isNarrow) ...[
            for (final bar in lines.bars)
              () {
                final first = week[bar.first], last = week[bar.last];
                final id = (_Is.event, _ids[bar.item], first);
                return PositionedDirectional(
                  key: ValueKey(id),
                  start: bar.first * column,
                  width: (bar.last - bar.first + 1) * column,
                  top: head + bar.line * line,
                  height: line,
                  child: read(
                    bar.first,
                    bar.line + 1,
                    _event(
                      bar.item,
                      RawScheduleEventForm.line,
                      id: id,
                      isShown: isShown,
                      isReached: (current) =>
                          current is (_Is, DateTime) &&
                          !current.$2.isBefore(first) &&
                          !current.$2.isAfter(last),
                      height: line,
                      startsBefore: bar.startsBefore,
                      endsAfter: bar.endsAfter,
                    ),
                  ),
                );
              }(),
            for (final (i, hidden) in lines.hidden.indexed)
              if (hidden.isNotEmpty)
                PositionedDirectional(
                  key: ValueKey((_Is.more, week[i])),
                  start: i * column,
                  width: column,
                  top: head + (math.max(1, (row - head) ~/ line) - 1) * line,
                  height: line,
                  child: read(
                    i,
                    99,
                    _more(
                      RawScheduleMoreDetails(
                        count: hidden.length,
                        label: _words.moreCountLabel(hidden.length),
                        form: RawScheduleEventForm.line,
                      ),
                      id: (_Is.more, week[i]),
                      isShown: isShown,
                      day: week[i],
                      onPressed: widget.onDayPressed == null
                          ? null
                          : (_) => widget.onDayPressed!(_local(week[i])),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }

  Widget _monthDay(
    DateTime day,
    DateTime month,
    List<ScheduleItem<T>> items, {
    required bool isNarrow,
    required bool isShown,
  }) {
    final isInMonth = day.month == month.month;
    final isChosen = isNarrow && day == _date;
    RawScheduleDayDetails details(Set<WidgetState> states) => _dayDetails(
      day,
      label: _words.formatShortWeekday(day.weekday),
      numberLabel: _number(day),
      count: items.length,
      isInMonth: isInMonth,
      isChosen: isChosen,
      marks: [
        if (isNarrow)
          for (final item in items.take(3))
            widget.eventBuilder(
              context,
              _details(item, RawScheduleEventForm.mark),
            ),
      ],
      states: states,
    );
    final id = (_Is.day, day);
    return ScheduleStop(
      key: ValueKey(id),
      places: _focus,
      id: id,
      isShown: isShown,
      builder: (context, node) => RawButton(
        focusNode: node,
        semanticLabel: details(const {}).semanticLabel,
        semanticSelected: isNarrow ? isChosen : null,
        excludeSemantics: true,
        onPressed: () {
          _controller.date = _local(day);
          _focus.current = id;
          if (!isNarrow) widget.onDayPressed?.call(_local(day));
        },
        builder: (context, states, _) {
          final day = details(states);
          return widget.monthDayBuilder?.call(context, day) ??
              Column(
                children: [
                  Text(day.numberLabel!),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: day.marks,
                  ),
                ],
              );
        },
      ),
    );
  }

  // The list.

  final ScrollController _list = ScrollController();
  final GlobalKey _listBody = GlobalKey();
  static const _listCentre = ValueKey('centre');
  // The day that the list begins with.
  late DateTime _listFrom = _date;
  final Map<DateTime, BuildContext> _sections = {};

  // The days with events, and today.
  List<DateTime> get _days =>
      _listed ??= ({..._index.days, _today}.toList()..sort());

  Widget _agenda(BuildContext context, BoxConstraints constraints) {
    final days = _days;
    var from = days.indexWhere((day) => !day.isBefore(_listFrom));
    if (from < 0) from = days.length - 1;
    Widget section(DateTime day) => _ListedDay(
      key: ValueKey(day),
      day: day,
      sections: _sections,
      child: _section(day),
    );
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (_) {
        if (!_looks) {
          _looks = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _looks = false;
            if (mounted) _see();
          });
        }
        return false;
      },
      child: CustomScrollView(
        key: _listBody,
        controller: _list,
        center: _listCentre,
        slivers: [
          SliverList.builder(
            itemCount: from,
            itemBuilder: (context, i) => section(days[from - 1 - i]),
          ),
          SliverPadding(
            key: _listCentre,
            padding: _below(context),
            sliver: SliverList.builder(
              itemCount: days.length - from,
              itemBuilder: (context, i) => section(days[from + i]),
            ),
          ),
        ],
      ),
    );
  }

  bool _looks = false;

  // The day at the top of the list is the one that is shown.
  void _see() {
    final body = _listBody.currentContext?.findRenderObject();
    if (body is! RenderBox) return;
    DateTime? seen;
    for (final MapEntry(key: day, value: context) in _sections.entries) {
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: body).dy;
      if (top + box.size.height <= 1 || top >= body.size.height) continue;
      if (seen == null || day.isBefore(seen)) seen = day;
    }
    if (seen == null || seen == _date) return;
    _isSeen = true;
    _controller.date = _local(seen);
    _isSeen = false;
  }

  Widget _section(DateTime day, {bool Function(Object? current)? isReached}) {
    final items = _listOf(day);
    final details = _dayDetails(
      day,
      label: _words.formatFullDate(_local(day)),
      count: items.length,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          header: true,
          label: details.semanticLabel,
          child: ExcludeSemantics(
            child:
                widget.listHeadBuilder?.call(context, details) ??
                Text(details.semanticLabel),
          ),
        ),
        for (final item in items)
          () {
            final id = (_Is.row, _ids[item], day);
            _rows.add(id);
            return _event(
              item,
              RawScheduleEventForm.row,
              id: id,
              isShown: true,
              isReached: isReached,
              startsBefore: item.firstDay.isBefore(day),
              endsAfter: item.lastDay.isAfter(day),
            );
          }(),
      ],
    );
  }

  // The focus.

  int? _column;
  int _at = 0;
  // Where the focus goes on a page that is not built yet: to this column, or the
  // next one that way which has a place.
  ({int column, int way})? _want;
  bool _lost = false;
  bool _isDue = false;

  void _focused(Object id) {
    if (id case (_Is.event || _Is.more, _, final DateTime first)) {
      // In a month its day is the one that the arrow keys go on from.
      final day = _focus.current;
      if (_kind == RawScheduleViewKind.month && day is! (_Is, DateTime)) {
        _focus.current = (_Is.day, first);
      }
      if (_kind == RawScheduleViewKind.month) return;
    }
    if (_kind == RawScheduleViewKind.month && id is! (_Is, DateTime)) return;
    _focus.current = id;
    final stop = _stops.where((stop) => stop.id == id).firstOrNull;
    if (stop == null) return;
    _at = _keep ?? stop.at;
    _keep = null;
    if (!stop.isIn(_column ?? -1)) _column = stop.first;
  }

  // The places of a column from the top.
  List<_Stop> _stopsIn(int column) {
    final stops = [
      for (final stop in _stops)
        if (stop.isIn(column)) stop,
    ];
    final order = {for (final (i, stop) in stops.indexed) stop: i};
    return stops..sort((a, b) {
      final by = a.at.compareTo(b.at);
      return by != 0 ? by : order[a]!.compareTo(order[b]!);
    });
  }

  // The place of a column at [_at], or the one nearest to it. Of several at that
  // time it is the last one that began.
  _Stop? _stopAt(int column) {
    // The head of a day, a line over the hours and an hour are of three kinds.
    int kind(int at) => at >= 0
        ? 0
        : at == _Stop.head
        ? 1
        : 2;
    final stops = _stopsIn(column);
    final alike = stops.where((stop) => kind(stop.at) == kind(_at));
    _Stop? found;
    for (final stop in alike) {
      if (found == null || stop.awayFrom(_at) <= found.awayFrom(_at)) {
        found = stop;
      }
    }
    return found ??
        stops.where((stop) => stop.at >= 0).firstOrNull ??
        stops.lastOrNull;
  }

  Object? _placeFor(({int column, int way})? want) {
    switch (_kind) {
      case RawScheduleViewKind.month:
        return (_Is.day, _date);
      case RawScheduleViewKind.agenda:
        final days = _days;
        for (final day in [
          ...days.where((day) => !day.isBefore(_listFrom)),
          ...days.reversed.where((day) => day.isBefore(_listFrom)),
        ]) {
          if (_listOf(day).firstOrNull case final first?
              when widget.onEventPressed != null) {
            return (_Is.row, _ids[first], day);
          }
        }
        return null;
      case _:
        final columns = _columnsOf(_date);
        if (_column == null) {
          final today = columns.indexWhere((column) => column.day == _today);
          final shown = columns.indexWhere((column) => column.day == _date);
          _column = math.max(0, today >= 0 ? today : shown);
          _at = today >= 0
              ? _wallNow.value.difference(_today).inMinutes
              : (_opening() + 30).round();
        }
        final from = (want?.column ?? _column!).clamp(0, columns.length - 1);
        final way = want?.way ?? 1;
        for (final step in [way, -way]) {
          for (var c = from; c >= 0 && c < columns.length; c += step) {
            if (_stopAt(c) case final stop?) {
              _column = c;
              return stop.id;
            }
          }
        }
        return null;
    }
  }

  void _settleLater() {
    if (_isDue) return;
    _isDue = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isDue = false;
      if (mounted) _settle();
    });
  }

  // The page is built: says which days there are, and finds the place of the
  // focus.
  void _settle() {
    _report();
    final want = _want;
    _want = null;
    final current = _focus.current;
    final next = want == null && current != null && _focus.has(current)
        ? current
        : _placeFor(want);
    final holder = FocusManager.instance.primaryFocus;
    final isLost = _lost && (holder == null || holder is FocusScopeNode);
    _lost = false;
    _root.canRequestFocus = next == null;
    if (want != null || isLost || _root.hasPrimaryFocus && next != null) {
      if (want != null) _keep = _at;
      next == null ? _root.requestFocus() : _focus.focus(next);
    } else {
      _focus.current = next;
    }
  }

  RawDateRange? _reported;
  int _loads = 0;
  bool _isLoading = false;

  void _report() {
    if (_range == _reported) return;
    _reported = _range;
    final answer = widget.onDaysChanged?.call(_range);
    final load = ++_loads;
    if (answer is! Future<void>) {
      if (_isLoading) setState(() => _isLoading = false);
      return;
    }
    setState(() => _isLoading = true);
    unawaited(
      answer.whenComplete(() {
        if (mounted && load == _loads) setState(() => _isLoading = false);
      }),
    );
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent ||
        isShortcutHeld ||
        HardwareKeyboard.instance.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final onward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final aside = key == LogicalKeyboardKey.arrowRight
        ? onward
        : key == LogicalKeyboardKey.arrowLeft
        ? -onward
        : 0;
    final down = key == LogicalKeyboardKey.arrowDown
        ? 1
        : key == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    final page = key == LogicalKeyboardKey.pageDown
        ? 1
        : key == LogicalKeyboardKey.pageUp
        ? -1
        : 0;
    final edge = key == LogicalKeyboardKey.end
        ? 1
        : key == LogicalKeyboardKey.home
        ? -1
        : 0;
    if (aside == 0 && down == 0 && page == 0 && edge == 0) {
      return KeyEventResult.ignored;
    }
    if (page != 0) {
      _want = (column: _column ?? 0, way: 1);
      _controller._turn(page);
      return KeyEventResult.handled;
    }
    switch (_kind) {
      case RawScheduleViewKind.month:
        _moveInMonth(aside, down, edge);
      case RawScheduleViewKind.agenda:
        if (edge != 0) return KeyEventResult.ignored;
        _moveInList(aside, down);
      case _:
        _moveInHours(aside, down, edge);
    }
    return KeyEventResult.handled;
  }

  void _moveInHours(int aside, int down, int edge) {
    final count = _columnsOf(_date).length;
    final column = (_column ?? 0).clamp(0, math.max<int>(0, count - 1));
    if (down != 0) {
      _keep = null;
      if (_stops.isEmpty) {
        if (!_hours.hasClients) return;
        _hours.jumpTo(
          (_hours.offset + down * _hourHeight).clamp(
            0.0,
            _hours.position.maxScrollExtent,
          ),
        );
        return;
      }
      final stops = _stopsIn(column);
      final at = stops.indexWhere((stop) => stop.id == _focus.focused);
      final to = at + down;
      if (to >= 0 && to < stops.length) _focus.focus(stops[to].id);
      return;
    }
    final way = edge != 0 ? -edge : aside;
    final minute = _at;
    for (
      var c = edge < 0
          ? 0
          : edge > 0
          ? count - 1
          : column + aside;
      c >= 0 && c < count;
      c += way
    ) {
      if (_stopAt(c) case final stop?) {
        _column = c;
        _keep = minute;
        _focus.focus(stop.id);
        return;
      }
    }
    if (edge != 0 || _kind == RawScheduleViewKind.resources) return;
    _want = (column: aside > 0 ? 0 : count - 1, way: aside);
    _controller._turn(aside);
  }

  // The time at which the arrow keys go from day to day, and not where each of
  // the events on the way begins.
  int? _keep;

  void _moveInMonth(int aside, int down, int edge) {
    final focused = _focus.focused;
    final row = _rows.indexOf(focused ?? 0);
    if (row >= 0 && down != 0) {
      if (row + down < 0) return _focus.focus((_Is.day, _date));
      if (row + down < _rows.length) _focus.focus(_rows[row + down]);
      return;
    }
    final day = switch (_focus.current) {
      (_Is.day, final DateTime day) => day,
      _ => _date,
    };
    final first = daysOfWeek(day, _firstWeekday).first;
    final to = edge != 0
        ? addWallDays(first, edge < 0 ? 0 : 6)
        : addWallDays(day, aside + 7 * down);
    _focus.current = (_Is.day, to);
    _want = (column: 0, way: 1);
    _settleLater();
    _controller.date = _local(to);
  }

  void _moveInList(int aside, int down) {
    final Object? from = _focus.focused ?? _focus.current;
    if (from case (_Is.row, final Object id, final DateTime day)) {
      final items = _listOf(day);
      final at = items.indexWhere((item) => _ids[item] == id);
      if (down != 0 && at + down >= 0 && at + down < items.length) {
        return _focusRow((_Is.row, _ids[items[at + down]], day), down);
      }
      final way = aside + down;
      final days = _days;
      for (
        var i = days.indexOf(day) + way;
        i >= 0 && i < days.length;
        i += way
      ) {
        final items = _listOf(days[i]);
        if (items.isEmpty) continue;
        final item = down < 0 ? items.last : items.first;
        return _focusRow((_Is.row, _ids[item], days[i]), way);
      }
    }
  }

  // A row that isn't built yet is a little further.
  void _focusRow(Object id, int way, [int tries = 20]) {
    if (_focus.has(id)) return _focus.focus(id);
    if (tries == 0 || !_list.hasClients) return;
    final position = _list.position;
    _list.jumpTo(
      (position.pixels + way * position.viewportDimension / 2).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusRow(id, way, tries - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final range = _rangeOf(_date);
    _range = range;
    final header = widget.headerBuilder?.call(
      context,
      RawScheduleHeaderDetails(
        title: _title,
        previous: _controller.previous,
        next: _controller.next,
        showToday: range.contains(today) && _kind != RawScheduleViewKind.agenda
            ? null
            : _controller.showToday,
        isLoading: _isLoading,
      ),
    );
    final view = Focus(
      focusNode: _root,
      canRequestFocus: _root.canRequestFocus,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _settleLater();
          _rows = [];
          return switch (_kind) {
            RawScheduleViewKind.month => _monthView(context, constraints),
            RawScheduleViewKind.agenda => _agenda(context, constraints),
            _ => _hoursView(context, constraints),
          };
        },
      ),
    );
    if (header == null) return view;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: view),
      ],
    );
  }
}

// A day of the list, which says where it is.
class _ListedDay extends StatefulWidget {
  const _ListedDay({
    super.key,
    required this.day,
    required this.sections,
    required this.child,
  });

  final DateTime day;
  final Map<DateTime, BuildContext> sections;
  final Widget child;

  @override
  State<_ListedDay> createState() => _ListedDayState();
}

class _ListedDayState extends State<_ListedDay> {
  @override
  void initState() {
    super.initState();
    widget.sections[widget.day] = context;
  }

  @override
  void dispose() {
    if (widget.sections[widget.day] == context) {
      widget.sections.remove(widget.day);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// The lines of whole days over the hours, across the columns.
class _Lines<T> {
  const _Lines(this.bars, this.hidden, this.count, this.closesAt);

  // [columns] are days with their events. With [arePeople] a line goes over one
  // column alone. With [isOpen] all lines show, and the last one closes them.
  factory _Lines.of(
    List<(DateTime, List<ScheduleItem<T>>)> columns, {
    required int lines,
    required bool isOpen,
    required bool arePeople,
  }) {
    final bars = <({ScheduleBar<T> bar, int first, int last})>[];
    final hidden = List.filled(columns.length, 0);
    var count = 0;
    int? closesAt;
    for (final (at, part) in [
      if (arePeople)
        for (final (i, column) in columns.indexed) (i, [column])
      else
        (0, columns),
    ]) {
      final placed = placeInLines(
        {
          for (final (_, items) in part)
            for (final item in items)
              if (item.isBar) item,
        }.toList(),
        [for (final (day, _) in part) day],
        most: isOpen ? null : lines,
      );
      for (final bar in placed.bars) {
        bars.add((bar: bar, first: at + bar.first, last: at + bar.last));
      }
      for (final (i, items) in placed.hidden.indexed) {
        hidden[at + i] = items.length;
      }
      if (isOpen && placed.count > lines) closesAt ??= at;
      count = math.max(
        count,
        isOpen ? placed.count : math.min(lines, placed.count),
      );
    }
    return _Lines(bars, hidden, closesAt == null ? count : count + 1, closesAt);
  }

  final List<({ScheduleBar<T> bar, int first, int last})> bars;
  final List<int> hidden;
  final int count;
  final int? closesAt;
}
