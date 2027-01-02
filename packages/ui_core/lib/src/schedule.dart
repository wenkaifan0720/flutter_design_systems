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
import 'drag_area.dart';
import 'internal/announce.dart';
import 'internal/dates.dart';
import 'internal/drags.dart';
import 'internal/key_owner.dart';
import 'internal/month_fold.dart';
import 'internal/month_turn.dart';
import 'internal/pinch.dart';
import 'internal/schedule_clock.dart';
import 'internal/schedule_focus.dart';
import 'internal/schedule_moves.dart';
import 'internal/schedule_places.dart';
import 'internal/schedule_reach.dart';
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

  /// Turns to the next day, week, month or year, whatever is shown.
  void next() => _turn(1);

  /// Turns to the day, week, month or year before.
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
/// a swipe does. [onMove] lets people move the events.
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
    this.selected,
    this.onEventPressed,
    this.onCreate,
    this.onMove,
    this.canMove,
    this.onDayPressed,
    this.onMonthPressed,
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
    this.yearMonthBuilder,
    this.listHeadBuilder,
    this.listMonthBuilder,
    this.moreBuilder,
    this.freeBuilder,
    this.nowBuilder,
  });

  /// Which day is shown. Null: it keeps that itself.
  final RawScheduleController? controller;

  /// What is shown: days, a week, a month, a year, a list or people.
  final RawScheduleView view;

  /// The app's events. To change one, rebuild with a changed list.
  final List<T> events;

  /// When an event is, and whose.
  final RawScheduleSlot Function(T event) slotOf;

  /// What an event is called.
  final String Function(T event) labelOf;

  /// Draws an event, in each [RawScheduleEventForm] that the [view] has.
  final RawScheduleEventBuilder<T> eventBuilder;

  /// The selected event, such as the one whose details are open beside the
  /// schedule; null for none. Set it in [onEventPressed]: a press on the selected
  /// event calls that too, and clears nothing by itself. A screen reader says that
  /// it is selected.
  final T? selected;

  /// Called when an event is pressed. Null: events can only be read.
  final ValueChanged<T>? onEventPressed;

  /// Called for a new event in free time. Null: nothing can be made.
  ///
  /// A mouse draws it over the hours. A click, a finger that rests, and Enter on a
  /// free time make one of an hour, or of what is free. The times are the
  /// device's, or UTC with a [zone].
  final ValueChanged<RawScheduleSlot>? onCreate;

  /// Called when an event was moved or made longer, with its new place. Change it
  /// there and rebuild. Null: events stay where they are, as they always do in a
  /// list and in a narrow month.
  ///
  /// A mouse drags an event or its edge; a finger holds it first. With the
  /// keyboard Space takes it, the arrow keys move it, Shift with them moves its
  /// end, Enter puts it down and Escape puts it back. The times are the device's,
  /// or UTC with a [zone].
  final void Function(T event, RawScheduleSlot slot)? onMove;

  /// Returns whether an event can go to a place; null allows each one. Asked with
  /// the place it has too: one that can't be there can't be taken at all.
  final bool Function(T event, RawScheduleSlot slot)? canMove;

  /// Called when the head of a day, a day of a month or its "3 more" is pressed.
  /// Show the day.
  final ValueChanged<DateTime>? onDayPressed;

  /// Called when a month of a year is pressed, with the day of it that the
  /// controller has now. Show the month.
  final ValueChanged<DateTime>? onMonthPressed;

  /// Called when "12 more" beside events at the same time is pressed, with the
  /// events that have no room, to list them. The context is that of the button.
  final void Function(
    BuildContext context,
    List<RawScheduleEventDetails<T>> events,
  )?
  onMorePressed;

  /// Called with the days in sight, at first and when others are. Load their
  /// events here. While a future that it returns runs, the header says so. When it
  /// ends with an error, the header can offer to try again. An [Error] also goes
  /// to [FlutterError.reportError], and so does everything without a
  /// [headerBuilder].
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

  /// The steps in which events are moved and drawn, counted from midnight, and the
  /// shortest free time that is a place of its own.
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

  /// Draws a month of a year. Null: its name over the number of its events.
  final Widget Function(BuildContext context, RawScheduleMonthDetails month)?
  yearMonthBuilder;

  /// Draws the head of a day in a list: over its events, or with
  /// [RawScheduleSizes.listHead] beside them.
  final RawScheduleDayBuilder? listHeadBuilder;

  /// Draws the name of a month over its first day in a list; null for a list
  /// without them. A head with the whole date needs none.
  final Widget Function(BuildContext context, RawScheduleMonthDetails month)?
  listMonthBuilder;

  /// Draws "3 more".
  final Widget Function(BuildContext context, RawScheduleMoreDetails more)?
  moreBuilder;

  /// Draws a free time, which is seen with the focus, and a new event while it is
  /// drawn.
  final Widget Function(BuildContext context, RawScheduleFreeDetails free)?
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
      ..add(DiagnosticsProperty<T>('selected', selected, defaultValue: null))
      ..add(ObjectFlagProperty.has('onEventPressed', onEventPressed))
      ..add(ObjectFlagProperty.has('onCreate', onCreate))
      ..add(ObjectFlagProperty.has('onMove', onMove))
      ..add(ObjectFlagProperty.has('canMove', canMove))
      ..add(ObjectFlagProperty.has('onDayPressed', onDayPressed))
      ..add(ObjectFlagProperty.has('onMonthPressed', onMonthPressed))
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
      ..add(ObjectFlagProperty.has('yearMonthBuilder', yearMonthBuilder))
      ..add(ObjectFlagProperty.has('listHeadBuilder', listHeadBuilder))
      ..add(ObjectFlagProperty.has('listMonthBuilder', listMonthBuilder))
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

enum _Is { head, event, more, less, free, day, row, month }

// What is dragged on a schedule.
sealed class _Held<T extends Object> {
  const _Held(this.schedule);

  final _RawScheduleState<T> schedule;
}

// An event, or what one sees of it in one place.
class _Piece<T extends Object> extends _Held<T> {
  const _Piece(
    super.schedule,
    this.item, {
    required this.id,
    required this.place,
    required this.days,
    this.from = 0,
    this.to = 0,
    this.start = 0,
    required this.width,
  });

  final ScheduleItem<T> item;
  // The event and its number, and the column or the week in which it is.
  final Object id, place;
  // The days it covers there.
  final List<DateTime> days;
  // Its edges there in minutes. A short event is drawn longer than it is.
  final int from, to;
  final double start, width;

  @override
  bool operator ==(Object other) =>
      other is _Piece<T> &&
      other.schedule == schedule &&
      other.id == id &&
      other.place == place;

  @override
  int get hashCode => Object.hash(schedule, id, place);
}

// A new event that is drawn. It has these minutes at least.
class _New<T extends Object> extends _Held<T> {
  const _New(super.schedule, this.column, this.from, this.to);

  final _Column column;
  final int from, to;
}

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
  late final MonthFold _fold = MonthFold(_folded);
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
      _inHours = _inDays = null;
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
    _fold.dispose();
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
        final before = _wallNow.value, day = _today;
        _wallNow.value = _readNow();
        if (_today != day) {
          setState(() => _listed = null);
        } else if (_index
            .between(day, day)
            .any((item) => _isPast(item) != _isPast(item, before))) {
          setState(() {});
        }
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
    if (_landed case (:final id, :final slot, :final label, :final byKeys)?) {
      for (final item in items) {
        if (!isSameSlot(item.slot, slot) ||
            widget.labelOf(item.data) != label) {
          continue;
        }
        _landed = null;
        _arrived = (id: _ids[item]!, byKeys: byKeys);
        if (_gripped == id) _gripped = _ids[item];
        break;
      }
    }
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
          if (!mounted) return;
          // From week to week the title stays, and a day with the focus is read.
          if (!_fold.isFolded) {
            rawAnnounce(context, _title);
          } else if (!_root.hasFocus) {
            rawAnnounce(context, _words.formatFullDate(_controller.date));
          }
        });
      }
    }
    setState(() {});
  }

  // The first day of what is shown with [date].
  DateTime _pageOf(DateTime date) => switch (_kind) {
    RawScheduleViewKind.week => daysOfWeek(date, _firstWeekday).first,
    RawScheduleViewKind.month when _fold.isFolded => daysOfWeek(
      date,
      _firstWeekday,
    ).first,
    RawScheduleViewKind.month ||
    RawScheduleViewKind.agenda => DateTime.utc(date.year, date.month),
    RawScheduleViewKind.year => DateTime.utc(date.year),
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
    RawScheduleViewKind.month when _fold.isFolded => DateTime(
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
    RawScheduleViewKind.year => DateTime(
      date.year + way,
      date.month,
      math.min(date.day, DateTime(date.year + way, date.month + 1, 0).day),
    ),
  };

  // A page keeps what is on it, such as the focus, as its month folds to a week.
  Map<DateTime, Key> _pageKeys = {};

  // A month that is one week now turns by weeks, and by months again.
  void _folded() {
    final key = _pageKeys.values.firstOrNull;
    _pageKeys = {_pageOf(_date): ?key};
    _turn.rest();
    setState(() {});
  }

  // A swipe turns, unless it scrolls people sideways.
  bool get _canPull => !_scrollsAside && _kind != RawScheduleViewKind.agenda;
  bool _scrollsAside = false;

  double _monthsOf(double way) =>
      _turn.monthsOf(way, Directionality.of(context));

  Widget _pulled(
    Widget Function(DateTime date, {required bool isShown}) pageOf,
  ) {
    final keys = _pageKeys;
    _pageKeys = {};
    return Listener(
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
                key: _pageKeys[_pageOf(date)] =
                    keys[_pageOf(date)] ?? UniqueKey(),
                isMoving: _turn.beside != 0,
                child: ExcludeSemantics(
                  excluding: way != 0,
                  child: pageOf(date, isShown: way == 0),
                ),
              ),
        ],
      ),
    );
  }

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

  // From a minute of [day] to another.
  String _hoursLabel(DateTime day, int from, int to) =>
      '${_time(day.add(Duration(minutes: from)))} – '
      '${_time(day.add(Duration(minutes: to)))}';

  // When [item] is, for the eye or for a screen reader.
  String _when(ScheduleItem<Object?> item, {bool isSaid = false}) {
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
    RawScheduleViewKind.year => _words.formatYear(_controller.date),
    RawScheduleViewKind.resources => [
      _words.formatMediumWeekday(_date.weekday),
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
      RawScheduleViewKind.year => (
        DateTime.utc(date.year),
        DateTime.utc(date.year, 12, 31),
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
    bool isPreview = false,
    Set<RawDragEdge> handles = const {},
    Set<WidgetState> states = const {},
  }) => RawScheduleEventDetails(
    data: item.data,
    label: widget.labelOf(item.data),
    timeLabel: _when(item),
    startLabel: startsBefore && form == RawScheduleEventForm.block
        ? '– ${_time(_clock.wallOf(item.slot.end))}'
        : _from(item),
    slot: item.slot,
    form: form,
    height: height,
    isBar: item.slot.isAllDay || item.firstDay != item.lastDay,
    startsBefore: startsBefore,
    endsAfter: endsAfter,
    isPast: _isPast(item),
    isPreview: isPreview,
    handles: handles,
    states: {...states, if (_isSelected(item)) WidgetState.selected},
  );

  // Whether it is over by [now]. One that lasts nothing isn't in its own minute.
  bool _isPast(ScheduleItem<T> item, [DateTime? now]) {
    now ??= _wallNow.value;
    return item.to.isBefore(now) || item.to == now && item.from != now;
  }

  bool _isSelected(ScheduleItem<T> item) => item.data == widget.selected;

  Widget _event(
    ScheduleItem<T> item,
    RawScheduleEventForm form, {
    required Object id,
    required bool isShown,
    bool Function(Object? current)? isReached,
    double? height,
    bool startsBefore = false,
    bool endsAfter = false,
    _Piece<T>? piece,
  }) {
    Widget draw(
      BuildContext context,
      Set<WidgetState> states, [
      Set<RawDragEdge> handles = const {},
    ]) => widget.eventBuilder(
      context,
      _details(
        item,
        form,
        height: height,
        startsBefore: startsBefore,
        endsAfter: endsAfter,
        handles: handles,
        states: states,
      ),
    );
    final label = _labelOf(item);
    final onPressed = widget.onEventPressed;
    if (onPressed == null && piece == null) {
      return Semantics(
        key: ValueKey(id),
        container: true,
        label: label,
        selected: _isSelected(item) ? true : null,
        child: ExcludeSemantics(child: draw(context, const {})),
      );
    }
    return ScheduleStop(
      key: ValueKey(id),
      places: _focus,
      id: id,
      isShown: isShown,
      isReached: isReached,
      builder: (context, node) {
        final press = onPressed == null
            ? null
            : () {
                if (isReached == null) _focused(id);
                onPressed(item.data);
              };
        if (piece == null) {
          return RawButton(
            focusNode: node,
            semanticLabel: label,
            excludeSemantics: true,
            semanticSelected: _isSelected(item) ? true : null,
            onPressed: press,
            builder: (context, states, _) => draw(context, states),
          );
        }
        // One of some hours has no edge in a month.
        final edges = {
          if (form == RawScheduleEventForm.block || item.isBar) ...[
            if (!startsBefore) RawDragEdge.start,
            if (!endsAfter) RawDragEdge.end,
          ],
        };
        final isGripped = _gripped == piece.id;
        return Listener(
          onPointerDown: isGripped ? (_) => _isOnGripped = true : null,
          child: RawDraggable<_Held<T>>(
            data: piece,
            label: widget.labelOf(item.data),
            focusNode: node,
            edges: edges,
            onPressed: press,
            // It is seen where it would go.
            feedbackBuilder: (context, drag) => const SizedBox.shrink(),
            builder: (context, states) => _handled(
              Semantics(
                label: label,
                selected: _isSelected(item) ? true : null,
                child: ExcludeSemantics(
                  child: draw(context, states, isGripped ? edges : const {}),
                ),
              ),
              // A finger that begins to scroll on an edge doesn't drag it.
              isGripped || states.contains(WidgetState.hovered)
                  ? edges
                  : const {},
              form: form,
              isGripped: isGripped,
              height: height ?? 0,
            ),
          ),
        );
      },
    );
  }

  String _labelOf(ScheduleItem<T> item) => [
    widget.labelOf(item.data),
    _when(item, isSaid: true),
  ].join(_words.listSeparator);

  // [child] with its edges, which are dragged by themselves.
  Widget _handled(
    Widget child,
    Set<RawDragEdge> edges, {
    required RawScheduleEventForm form,
    required bool isGripped,
    required double height,
  }) {
    final isBlock = form == RawScheduleEventForm.block;
    final size = isGripped
        ? isBlock
              ? math.min(24.0, height / 3)
              : 24.0
        : isBlock
        ? math.min(6.0, height / 4)
        : 6.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        for (final edge in edges)
          PositionedDirectional(
            key: ValueKey(edge),
            start: isBlock || edge == RawDragEdge.start ? 0 : null,
            end: isBlock || edge == RawDragEdge.end ? 0 : null,
            top: !isBlock || edge == RawDragEdge.start ? 0 : null,
            bottom: !isBlock || edge == RawDragEdge.end ? 0 : null,
            width: isBlock ? null : size,
            height: isBlock ? size : null,
            child: RawDragHandle(
              edge: edge,
              mouseCursor: isBlock ? null : SystemMouseCursors.resizeLeftRight,
              child: const SizedBox.expand(),
            ),
          ),
      ],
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

  // A row over what scrolls, which ends where the days beside the bar do.
  Widget _aboveBar(Widget row, {bool scrolls = true}) =>
      !scrolls || widget.sizes.scrollBar == 0
      ? row
      : Padding(
          padding: EdgeInsetsDirectional.only(end: widget.sizes.scrollBar),
          child: row,
        );

  Widget _hoursView(BuildContext context, BoxConstraints constraints) {
    final sizes = widget.sizes;
    final scale = _textScale(context);
    final side = _sideOf(context, scale);
    final width = math.max(
      0.0,
      constraints.maxWidth - side.width - sizes.scrollBar,
    );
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
      Widget Function(DateTime date, {required bool isShown}) pageOf, [
      Widget Function(Widget page)? places,
    ]) => _scrollsAside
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
                  child: (places ?? _asItIs)(pageOf(_date, isShown: true)),
                ),
              ),
            ),
          )
        : (places ?? _asItIs)(_pulled(pageOf));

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
        _aboveBar(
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
        ),
        if (hasLines)
          _aboveBar(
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
                    (page) => _dayPlaces(
                      page,
                      label: _words.allDayLabel,
                      rows: [_columnsOf(_date)],
                      linesOf: (_) => linesOf(_date),
                      column: column,
                      row: linesOf(_date).count * line,
                      line: line,
                    ),
                  ),
                ),
              ],
            ),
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
                          (page) => _hourPlaces(page, column, line),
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

  static Widget _asItIs(Widget page) => page;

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
                      _words.formatMediumWeekday(column.day.weekday),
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
              if (isShown && _takesFocus(bar.item)) {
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
                  piece: !isShown || !_canTake(bar.item)
                      ? null
                      : _Piece(
                          this,
                          bar.item,
                          id: _ids[bar.item]!,
                          place: columns[first].key,
                          days: [
                            for (final column in columns.sublist(
                              first,
                              last + 1,
                            ))
                              column.day,
                          ],
                          width: (last - first + 1) * column,
                        ),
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
        label:
            column.resource?.label ?? _words.formatMediumWeekday(day.weekday),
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
          // The one with handles is over what is beside it.
          for (final place in [
            for (final isOver in [false, true])
              for (final place in places)
                if ((!place.isMore &&
                        _gripped != null &&
                        _ids[place.pieces.first.item] == _gripped) ==
                    isOver)
                  place,
          ])
            () {
              final first = place.pieces.first;
              final id = place.isMore
                  ? (_Is.more, column.key, place.from)
                  : (_Is.event, _ids[first.item], column.key);
              final height = y(place.to - place.from);
              final canPress = place.isMore
                  ? widget.onMorePressed != null
                  : _takesFocus(first.item);
              if (isShown && canPress) {
                _stops.add(_Stop(id, at, at, place.from, place.to));
              }
              final start = room * place.column / place.columns;
              final width = room * place.span / place.columns;
              final reach = canPress
                  ? _reachOf(place, places, height)
                  : (above: 0.0, below: 0.0);
              return PositionedDirectional(
                key: ValueKey(id),
                start: start,
                width: width,
                top: y(place.from),
                height: height,
                child: ScheduleReach(
                  above: reach.above,
                  below: reach.below,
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
                            piece: !isShown || !_canTake(first.item)
                                ? null
                                : _Piece(
                                    this,
                                    first.item,
                                    id: _ids[first.item]!,
                                    place: column.key,
                                    days: [day],
                                    from: place.from,
                                    to: place.to,
                                    start: start,
                                    width: width,
                                  ),
                          ),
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
          widget.freeBuilder?.call(
            context,
            RawScheduleFreeDetails(
              timeLabel: _hoursLabel(column.day, time.from, time.to),
              height: (time.to - time.from) * _hourHeight / 60,
              states: states,
            ),
          ) ??
          const SizedBox.expand(),
    ),
  );

  // Hears a click on the free time of a day, a mouse that draws over it, and a
  // finger that rests on it.
  Widget _background(_Column column, List<SchedulePiece<T>> pieces, int at) {
    double minuteAt(double y) => y / _hourHeight * 60;
    // An hour round [minute], or what is free of it.
    ({int from, int to}) hourAt(double minute) {
      final step = math.max(30, widget.step.inMinutes);
      final from = (minute ~/ step * step).clamp(0, minutesOfDay - step);
      var to = math.min(from + 60, minutesOfDay);
      for (final piece in pieces) {
        if (piece.from >= from + widget.step.inMinutes) {
          to = math.min(to, piece.from);
        }
      }
      return (from: from, to: to);
    }

    void create(Offset place) {
      final minute = minuteAt(place.dy);
      // Tab goes on from here.
      for (final stop in _stopsIn(at)) {
        if (stop.id case (_Is.free, _, _)
            when stop.at <= minute && minute < stop.to) {
          _focused(stop.id);
        }
      }
      final hour = hourAt(minute);
      widget.onCreate?.call(_slot(column, hour.from, hour.to));
    }

    Drag draw(BuildContext context, Offset place, {required bool isFinger}) {
      final box = context.findRenderObject()! as RenderBox;
      final minute = minuteAt(box.globalToLocal(place).dy);
      final step = widget.step.inMinutes;
      final from = (minute ~/ step * step).clamp(0, minutesOfDay - step);
      final (from: first, to: last) = isFinger
          ? hourAt(minute)
          : (from: from, to: from + step);
      return RawDragArea.of(_root.context!).startDrag(
        [_New(this, column, first, last)],
        place,
        edge: RawDragEdge.end,
      );
    }

    return Builder(
      builder: (context) => RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(
                  debugOwner: this,
                  supportedDevices: const {PointerDeviceKind.mouse},
                ),
                (tap) =>
                    tap.onTapUp = (details) => create(details.localPosition),
              ),
          SlopDragRecognizer:
              GestureRecognizerFactoryWithHandlers<SlopDragRecognizer>(
                () =>
                    SlopDragRecognizer(debugOwner: this)
                      ..supportedDevices = const {PointerDeviceKind.mouse},
                (drag) =>
                    drag.onStart = (place) =>
                        draw(context, place, isFinger: false),
              ),
          DelayedMultiDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                DelayedMultiDragGestureRecognizer
              >(
                () => DelayedMultiDragGestureRecognizer(
                  debugOwner: this,
                  supportedDevices: const {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.stylus,
                    PointerDeviceKind.invertedStylus,
                  },
                ),
                (press) => press.onStart = (place) {
                  unawaited(Feedback.forLongPress(context));
                  return draw(context, place, isFinger: true);
                },
              ),
        },
      ),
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

  // Moving.

  // What is over the hours, and over the lines of whole days or a month.
  RawDrag<_Held<T>>? _inHours, _inDays;
  bool get _isHeld => _inHours != null || _inDays != null;

  // The day that was shown before something held turned the page.
  DateTime? _turnedFrom;

  // What was put down, until the app has it there, and then the event that it is.
  ({Object id, RawScheduleSlot slot, String label, bool byKeys})? _landed;
  ({Object id, bool byKeys})? _arrived;

  // The event that a finger held, which has handles until another is touched.
  Object? _gripped;
  bool _isOnGripped = false;

  // Whether a finger touched last, and what holds something: it, or the keyboard.
  bool _isFinger = false, _isInFinger = false, _isOnKeys = false;
  int _pointers = 0;

  // Something is over places now that had [before].
  void _holds(RawDrag<_Held<T>>? drag, RawDrag<_Held<T>>? before) {
    if (drag == null) {
      if (before != null) _letGo();
    } else if (!_isHeld) {
      _isOnKeys = _pointers == 0;
      _isInFinger = _isFinger && !_isOnKeys;
    }
  }

  void _pointerDown(PointerDownEvent event) {
    _pointers++;
    _isFinger = event.kind != PointerDeviceKind.mouse;
    if (_gripped != null && !_isOnGripped) setState(() => _gripped = null);
    _isOnGripped = false;
  }

  void _pointerUp(PointerEvent event) {
    _pointers = math.max(0, _pointers - 1);
    if (_turnedFrom != null) _letGo();
  }

  ScheduleMoves get _moves =>
      ScheduleMoves(_clock, widget.step.inMinutes, isUtc: widget.zone != null);

  bool _canTake(ScheduleItem<T> item) =>
      widget.onMove != null &&
      (widget.canMove?.call(item.data, item.slot) ?? true);

  bool _takesFocus(ScheduleItem<T> item) =>
      widget.onEventPressed != null || _canTake(item);

  // [slot] if [item] can go there.
  RawScheduleSlot? _allowed(ScheduleItem<T> item, RawScheduleSlot? slot) =>
      slot == null ||
          slot == item.slot ||
          (widget.canMove?.call(item.data, slot) ?? true)
      ? slot
      : null;

  static bool _isOf(_Column column, Object? resource) =>
      column.resource == null ||
      resource == null ||
      column.resource!.id == resource;

  // Whose an event of [resource] is over [column]. One of everybody stays so.
  static Object? _whose(_Column column, Object? resource) =>
      resource == null ? null : column.resource?.id ?? resource;

  // How far a press beside an event is one on it: up to what is next to it.
  ({double above, double below}) _reachOf(
    SchedulePlace<T> place,
    List<SchedulePlace<T>> places,
    double height,
  ) {
    if (!place.isMore && _ids[place.pieces.first.item] == _gripped) {
      return (above: 16, below: 16);
    }
    final wanted = (widget.sizes.target * _textScale(context) - height) / 2;
    if (wanted <= 0) return (above: 0, below: 0);
    var above = wanted, below = wanted;
    for (final other in places) {
      final isBeside =
          other.column * place.columns >=
              (place.column + place.span) * other.columns ||
          place.column * other.columns >=
              (other.column + other.span) * place.columns;
      if (identical(other, place) || isBeside) continue;
      double half(int minutes) => math.max(0, minutes * _hourHeight / 120);
      if (other.to <= place.from) {
        above = math.min(above, half(place.from - other.to));
      } else if (other.from >= place.to) {
        below = math.min(below, half(other.from - place.to));
      }
    }
    return (above: above, below: below);
  }

  // The places for what is dragged in the hours of [page].
  Widget _hourPlaces(Widget page, double column, double line) {
    if (widget.onMove == null && widget.onCreate == null) return page;
    final columns = _columnsOf(_date);
    return RawDragPlaces<_Held<T>, RawScheduleSlot>(
      label: _title,
      onWillAccept: (drag) =>
          drag.taken.schedule == this &&
          switch (drag.taken) {
            _Piece(:final item) => !item.isBar,
            _New() => true,
          },
      placeAt: (drag, at) => _hourAt(drag, at, columns, column),
      nextPlace: _hourAfter,
      rectOf: (slot) {
        for (final (i, piece) in _piecesOf(slot, columns)) {
          final height = _heightOf(piece, line);
          return Rect.fromLTWH(
            (_isRtl ? columns.length - 1 - i : i) * column,
            _topOf(piece, height),
            column,
            height,
          );
        }
        return null;
      },
      placeLabel: _placeLabel,
      onAccept: _put,
      onTurnPage: _kind == RawScheduleViewKind.resources
          ? null
          : (way) {
              final isAside = axisDirectionToAxis(way) == Axis.horizontal;
              if (isAside && _inHours?.edge == null) _turnWith(way);
            },
      builder: (context, drag, slot) {
        _holds(drag, _inHours);
        _inHours = drag;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            _quiet(page, drag),
            if (drag != null)
              ..._hourPreview(drag, slot, columns, column, line),
          ],
        );
      },
    );
  }

  // Nothing in [page] is hovered while a pointer carries [drag] over it.
  Widget _quiet(Widget page, RawDrag<_Held<T>>? drag) =>
      IgnorePointer(ignoring: drag != null && !_isOnKeys, child: page);

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  List<(int, SchedulePiece<Object?>)> _piecesOf(
    RawScheduleSlot slot,
    List<_Column> columns,
  ) {
    final item = ScheduleItem<Object?>(null, slot, _clock);
    return [
      for (final (i, column) in columns.indexed)
        if (_isOf(column, slot.resource))
          if (item.on(column.day) case final piece?) (i, piece),
    ];
  }

  double _heightOf(SchedulePiece<Object?> piece, double line) =>
      math.max(line, (piece.to - piece.from) * _hourHeight / 60);

  double _topOf(SchedulePiece<Object?> piece, double height) => math.min(
    piece.from * _hourHeight / 60,
    minutesOfDay * _hourHeight / 60 - height,
  );

  RawScheduleSlot? _hourAt(
    RawDrag<_Held<T>> drag,
    Offset at,
    List<_Column> columns,
    double width,
  ) {
    if (columns.isEmpty) return null;
    final minute = (at - drag.grab).dy / _hourHeight * 60;
    final moves = _moves;
    switch (drag.taken) {
      case _New(:final column, :final from, :final to):
        final step = widget.step.inMinutes;
        final steps = minute.clamp(0, minutesOfDay) / step;
        return _slot(
          column,
          math.min(from, steps.floor() * step),
          math.min(minutesOfDay, math.max(to, steps.ceil() * step)),
        );
      case final _Piece<T> piece:
        final item = piece.item, slot = item.slot, day = piece.days.first;
        final isEnd = drag.edge == RawDragEdge.end;
        final by = Duration(
          milliseconds: ((minute - (isEnd ? piece.to : piece.from)) * 60000)
              .round(),
        );
        if (drag.edge != null) {
          final own = isEnd ? item.to : item.from;
          var wall = own.add(by);
          final end = addWallDays(day, 1);
          if (wall.isBefore(day)) wall = day;
          if (wall.isAfter(end)) wall = end;
          final to = moves.nearest(wall, own);
          return to == own
              ? slot
              : _allowed(item, moves.stretchedTo(slot, to, isEnd: isEnd));
        }
        final along = _isRtl ? columns.length * width - at.dx : at.dx;
        final column =
            columns[(along / width).floor().clamp(0, columns.length - 1)];
        final own = item.from.add(column.day.difference(day));
        var wall = own.add(by);
        // One that begins here goes on beginning on the day it is put on.
        if (item.firstDay == day) {
          final last = addWallDays(column.day, 1).subtract(widget.step);
          if (wall.isBefore(column.day)) wall = column.day;
          if (wall.isAfter(last)) wall = last;
        }
        return _allowed(
          item,
          moves.startingAt(
            slot,
            moves.nearest(wall, own),
            resource: _whose(column, slot.resource),
          ),
        );
    }
  }

  // Where an arrow key goes: a step up and down, a day or a person aside. It
  // passes over what isn't allowed.
  RawScheduleSlot? _hourAfter(
    RawDrag<_Held<T>> drag,
    RawScheduleSlot? from,
    AxisDirection way,
  ) {
    final piece = drag.taken;
    if (piece is! _Piece<T>) return null;
    final moves = _moves, sign = _signOf(way);
    final isAside = axisDirectionToAxis(way) == Axis.horizontal;
    RawScheduleSlot? after(RawScheduleSlot slot) {
      if (isAside) return drag.edge == null ? _aside(slot, sign) : null;
      final forward = sign > 0;
      if (drag.edge case final edge?) {
        final next = moves.edgeStepped(
          slot,
          isEnd: edge == RawDragEdge.end,
          forward: forward,
        );
        return next == null || ScheduleItem<Object?>(null, next, _clock).isBar
            ? null
            : next;
      }
      final next = moves.stepped(slot, forward: forward);
      DateTime dayOf(RawScheduleSlot slot) =>
          wallDay(_clock.wallOf(slot.start));
      return dayOf(next) == dayOf(slot) ? next : null;
    }

    return _firstAllowed(piece.item, from, after);
  }

  RawScheduleSlot? _firstAllowed(
    ScheduleItem<T> item,
    RawScheduleSlot? from,
    RawScheduleSlot? Function(RawScheduleSlot slot) after,
  ) {
    var slot = from ?? item.slot;
    for (var tries = 0; tries < 100; tries++) {
      final next = after(slot);
      if (next == null || next == slot) return null;
      if (_allowed(item, next) != null) return next;
      slot = next;
    }
    return null;
  }

  // Forward is 1, in the direction of reading.
  int _signOf(AxisDirection way) => switch (way) {
    AxisDirection.up => -1,
    AxisDirection.down => 1,
    AxisDirection.left => _isRtl ? 1 : -1,
    AxisDirection.right => _isRtl ? -1 : 1,
  };

  // [slot] with the next person, or on the next day that the view has.
  RawScheduleSlot? _aside(RawScheduleSlot slot, int sign) {
    if (_kind == RawScheduleViewKind.resources) {
      final people = widget.view.resources;
      final at = people.indexWhere((person) => person.id == slot.resource);
      if (at < 0 || at + sign < 0 || at + sign >= people.length) return null;
      return _moves.daysLater(slot, 0, resource: people[at + sign].id);
    }
    final day = wallDay(slot.isAllDay ? slot.start : _clock.wallOf(slot.start));
    final shown = widget.view.weekdays;
    var to = day;
    do {
      to = addWallDays(to, sign);
    } while (shown != null && !shown.contains(to.weekday));
    return _moves.daysLater(
      slot,
      wallDaysBetween(day, to),
      resource: slot.resource,
    );
  }

  List<Widget> _hourPreview(
    RawDrag<_Held<T>> drag,
    RawScheduleSlot? slot,
    List<_Column> columns,
    double width,
    double line,
  ) {
    switch (drag.taken) {
      case _New(:final column):
        if (slot == null) return const [];
        return [
          for (final (i, piece) in _piecesOf(slot, [
            for (final c in columns)
              if (c.key == column.key) c,
          ]).take(1))
            _previewAt(
              i: columns.indexWhere((c) => c.key == column.key) + i,
              piece: piece,
              width: width,
              line: line,
              (height) {
                final free = RawScheduleFreeDetails(
                  timeLabel: _hoursLabel(piece.day, piece.from, piece.to),
                  height: height,
                  isDrawn: true,
                );
                return widget.freeBuilder?.call(context, free) ??
                    Text(free.timeLabel);
              },
            ),
        ];
      case final _Piece<T> taken:
        final at = slot ?? taken.item.slot;
        final item = ScheduleItem(taken.item.data, at, _clock);
        final pieces = _piecesOf(at, columns);
        // Its own widget is on another page.
        final isGone = !columns.any((column) => column.key == taken.place);
        return [
          for (final (i, piece) in pieces)
            () {
              // Until it goes elsewhere it is as wide as it was.
              final isOwn =
                  columns[i].key == taken.place &&
                  (drag.edge != null || at == taken.item.slot);
              return _previewAt(
                i: i,
                piece: piece,
                width: width,
                line: line,
                start: isOwn ? taken.start : 0,
                own: isOwn ? taken.width : null,
                (height) => _carried(
                  taken,
                  _details(
                    item,
                    RawScheduleEventForm.block,
                    height: height,
                    startsBefore: piece.startsBefore,
                    endsAfter: piece.endsAfter,
                    isPreview: true,
                    handles: _isInFinger
                        ? {
                            if (!piece.startsBefore) RawDragEdge.start,
                            if (!piece.endsAfter) RawDragEdge.end,
                          }
                        : const {},
                  ),
                  isSource: isGone && piece == pieces.first.$2,
                ),
              );
            }(),
        ];
    }
  }

  Widget _previewAt(
    Widget Function(double height) build, {
    required int i,
    required SchedulePiece<Object?> piece,
    required double width,
    required double line,
    double start = 0,
    double? own,
  }) {
    final height = _heightOf(piece, line);
    return PositionedDirectional(
      start: i * width + start,
      width: own ?? math.max(0, width - widget.sizes.besideEvents),
      top: _topOf(piece, height),
      height: height,
      child: IgnorePointer(child: ExcludeSemantics(child: build(height))),
    );
  }

  // What is held, where it would go. With [isSource] the keyboard goes on with it
  // here.
  Widget _carried(
    _Piece<T> piece,
    RawScheduleEventDetails<T> details, {
    required bool isSource,
  }) {
    final shown = widget.eventBuilder(context, details);
    return isSource
        ? RawDraggable<_Held<T>>(
            data: piece,
            label: details.label,
            feedbackBuilder: (context, drag) => const SizedBox.shrink(),
            builder: (context, states) => shown,
          )
        : shown;
  }

  // The places for what is dragged over whole days: the lines over the hours, or
  // the weeks of a month in [rows].
  Widget _dayPlaces(
    Widget page, {
    required String label,
    required List<List<_Column>> rows,
    required _Lines<T> Function(int row) linesOf,
    required double column,
    required double row,
    required double line,
    double head = 0,
  }) {
    if (widget.onMove == null) return page;
    final isMonth = _kind == RawScheduleViewKind.month;
    final moves = _moves;

    RawScheduleSlot? moved(
      RawDrag<_Held<T>> drag,
      RawScheduleSlot slot,
      int days,
      Object? resource,
    ) => switch (drag.edge) {
      null => moves.daysLater(slot, days, resource: resource),
      final edge => moves.stretchedBy(
        slot,
        days,
        isEnd: edge == RawDragEdge.end,
      ),
    };

    // The days of a row that [item] covers.
    (int, int)? covered(ScheduleItem<Object?> item, List<_Column> cells) {
      final on = [
        for (final (i, cell) in cells.indexed)
          if (_isOf(cell, item.slot.resource) && item.on(cell.day) != null) i,
      ];
      return on.isEmpty ? null : (on.first, on.last);
    }

    return RawDragPlaces<_Held<T>, RawScheduleSlot>(
      label: label,
      onWillAccept: (drag) => switch (drag.taken) {
        _Piece(:final schedule, :final item) =>
          schedule == this && (isMonth || item.isBar),
        _New() => false,
      },
      placeAt: (drag, at) {
        final piece = drag.taken;
        if (piece is! _Piece<T> || row <= 0) return null;
        double along(double x, double width) => _isRtl ? width - x : x;
        final cells = rows[(at.dy / row).floor().clamp(0, rows.length - 1)];
        final cell =
            cells[(along(at.dx, cells.length * column) / column).floor().clamp(
              0,
              cells.length - 1,
            )];
        final item = piece.item;
        final from = switch (drag.edge) {
          RawDragEdge.start => item.firstDay,
          RawDragEdge.end => item.lastDay,
          null =>
            piece.days[(along(drag.grab.dx, piece.width) / column)
                .floor()
                .clamp(0, piece.days.length - 1)],
        };
        return _allowed(
          item,
          moved(
            drag,
            item.slot,
            wallDaysBetween(from, cell.day),
            _whose(cell, item.slot.resource),
          ),
        );
      },
      nextPlace: (drag, from, way) {
        final piece = drag.taken;
        if (piece is! _Piece<T>) return null;
        final isAside = axisDirectionToAxis(way) == Axis.horizontal;
        if (!isAside && !isMonth) return null;
        final sign = _signOf(way);
        return _firstAllowed(
          piece.item,
          from,
          (slot) => isAside && drag.edge == null
              ? _aside(slot, sign)
              : moved(drag, slot, isAside ? sign : 7 * sign, slot.resource),
        );
      },
      rectOf: (slot) {
        final item = ScheduleItem<Object?>(null, slot, _clock);
        for (final (r, cells) in rows.indexed) {
          final (first, last) = covered(item, cells) ?? (-1, -1);
          if (first < 0) continue;
          return Rect.fromLTWH(
            (_isRtl ? cells.length - 1 - last : first) * column,
            r * row,
            (last - first + 1) * column,
            row,
          );
        }
        return null;
      },
      placeLabel: _placeLabel,
      onAccept: _put,
      onTurnPage: _kind == RawScheduleViewKind.resources
          ? null
          : (way) {
              final isAside = axisDirectionToAxis(way) == Axis.horizontal;
              if (isAside || isMonth) _turnWith(way);
            },
      builder: (context, drag, slot) {
        _holds(drag, _inDays);
        _inDays = drag;
        final piece = drag?.taken;
        if (drag == null || piece is! _Piece<T>) {
          return Stack(
            fit: StackFit.passthrough,
            children: [_quiet(page, null)],
          );
        }
        final at = slot ?? piece.item.slot;
        final item = ScheduleItem(piece.item.data, at, _clock);
        var isSource = !rows.any(
          (cells) => cells.any((cell) => cell.key == piece.place),
        );
        return Stack(
          fit: StackFit.passthrough,
          children: [
            _quiet(page, drag),
            for (final (r, cells) in rows.indexed)
              if (covered(item, cells) case (final first, final last)?)
                PositionedDirectional(
                  start: first * column,
                  width: (last - first + 1) * column,
                  top:
                      r * row +
                      head +
                      linesOf(r).freeFor(piece.item, first, last) * line,
                  height: line,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: () {
                        final source = isSource;
                        isSource = false;
                        return _carried(
                          piece,
                          _details(
                            item,
                            RawScheduleEventForm.line,
                            height: line,
                            startsBefore: item.firstDay.isBefore(
                              cells[first].day,
                            ),
                            endsAfter: item.lastDay.isAfter(cells[last].day),
                            isPreview: true,
                          ),
                          isSource: source,
                        );
                      }(),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  // Turns as something held rests at an edge, or as the keyboard goes past it.
  void _turnWith(AxisDirection way) {
    _turnedFrom ??= _controller.date;
    _controller._turn(_signOf(way));
  }

  void _put(RawDrag<_Held<T>> drag, RawScheduleSlot slot) {
    _turnedFrom = null;
    switch (drag.taken) {
      case _New():
        widget.onCreate?.call(slot);
      case _Piece(:final item, :final id):
        setState(() => _gripped = _isInFinger ? id : null);
        if (slot == item.slot) return;
        _landed = (
          id: id,
          slot: slot,
          label: widget.labelOf(item.data),
          byKeys: _isOnKeys,
        );
        widget.onMove?.call(item.data, slot);
    }
  }

  // Nothing is held any more. What was put back is on the page it came from.
  void _letGo() {
    final byKeys = _isOnKeys;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || _isHeld) return;
        if (_turnedFrom case final date? when _pointers == 0) {
          _turnedFrom = null;
          _controller.date = date;
        }
        _lost |= byKeys;
        _settleLater();
      })
      ..ensureVisualUpdate();
  }

  String _placeLabel(RawScheduleSlot slot) {
    final item = ScheduleItem<Object?>(null, slot, _clock);
    return [
      _when(item, isSaid: true),
      if (_kind == RawScheduleViewKind.resources)
        for (final person in widget.view.resources)
          if (person.id == slot.resource) person.label,
      if (!item.isBar || item.firstDay == item.lastDay)
        _words.formatFullDate(_local(item.firstDay)),
    ].join(_words.listSeparator);
  }

  // The month.

  // The rows of the day under a narrow month.
  List<Object> _rows = [];

  Widget _monthView(BuildContext context, BoxConstraints constraints) {
    final scale = _textScale(context);
    final sizes = widget.sizes;
    final line = sizes.event * scale, head = sizes.monthHead * scale;
    final isNarrow = constraints.maxWidth / 7 < sizes.monthDay * scale;
    final count = weeksOfMonth(_date, _firstWeekday).length;
    // With large text a month may not fit, and scrolls with its list.
    final isTall = count * (head + line) + head > constraints.maxHeight;
    final least = head + line * (isNarrow ? 1 : 2);
    // Whether that many weeks are all in sight, with no scroll bar.
    bool fit(int weeks) => !isNarrow && weeks * least <= constraints.maxHeight;
    final column =
        (constraints.maxWidth - (fit(count) ? 0 : sizes.scrollBar)) / 7;
    _rows = [];
    if (!isNarrow || isTall) _fold.unfold();

    double rowOf(double height, int weeks) => isNarrow
        ? least
        : fit(weeks)
        ? height / weeks
        : math.max(least, height / weeks);

    Widget pages(double height) => _pulled((date, {required isShown}) {
      final weeks = weeksOfMonth(date, _firstWeekday);
      final row = rowOf(height, weeks.length);
      final page = Column(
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
      if (!isNarrow || isTall) return page;
      return FoldedWeeks(
        fold: _fold,
        index: weeks.indexWhere((week) => week.contains(date)),
        row: row,
        child: page,
      );
    });

    Widget grid(double height) {
      if (isNarrow) return pages(height);
      final weeks = weeksOfMonth(_date, _firstWeekday);
      final row = rowOf(height, weeks.length);
      return _dayPlaces(
        pages(height),
        label: _title,
        rows: [
          for (final week in weeks) [for (final day in week) _Column(day)],
        ],
        linesOf: (r) => _Lines.ofWeek(
          placeInLines(
            _index.between(weeks[r].first, weeks[r].last),
            weeks[r],
            most: math.max(1, (row - head) ~/ line),
          ),
          math.max(1, (row - head) ~/ line),
        ),
        column: column,
        row: row,
        line: line,
        head: head,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: _aboveBar(
            scrolls: !fit(count),
            Row(
              children: [
                for (final day in daysOfWeek(_date, _firstWeekday))
                  Expanded(
                    child: _head(
                      RawScheduleDayDetails(
                        date: _local(day),
                        label: isNarrow
                            ? _words.formatNarrowWeekday(day.weekday)
                            : _words.formatMediumWeekday(day.weekday),
                        semanticLabel: '',
                      ),
                    ),
                  ),
              ],
            ),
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
                  SizedBox(height: sizes.listGap),
                  _section(_date, isReached: (_) => true),
                ],
              ),
            ),
          )
        else if (isNarrow)
          Expanded(
            child: MonthOverList(
              fold: _fold,
              row: rowOf(0, 1),
              weeks: weeksOfMonth(_date, _firstWeekday).length,
              day: _date,
              month: grid(0),
              list: Padding(
                padding: _below(context).copyWith(top: sizes.listGap),
                child: _section(_date, isReached: (_) => true),
              ),
            ),
          )
        else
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
                      piece: !isShown || !_canTake(bar.item)
                          ? null
                          : _Piece(
                              this,
                              bar.item,
                              id: _ids[bar.item]!,
                              place: _Column(first).key,
                              days: week.sublist(bar.first, bar.last + 1),
                              width: (bar.last - bar.first + 1) * column,
                            ),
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
      label: _words.formatMediumWeekday(day.weekday),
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

  // The year.

  // How many months stand beside each other.
  int _across = 3;

  Widget _yearView(BuildContext context, BoxConstraints constraints) {
    final sizes = widget.sizes;
    final scale = _textScale(context);
    final below = _below(context);
    _across = (constraints.maxWidth ~/ (sizes.yearMonth * scale)).clamp(1, 3);
    final rows = 12 ~/ _across;
    final row = math.max(
      (sizes.monthHead + 2 * sizes.event) * scale,
      (constraints.maxHeight - below.vertical) / rows,
    );
    return SingleChildScrollView(
      padding: below,
      child: _pulled(
        (date, {required isShown}) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows; r++)
              SizedBox(
                height: row,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 1; i <= _across; i++)
                      Expanded(
                        child: _yearMonth(
                          DateTime.utc(date.year, r * _across + i),
                          isShown: isShown,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isIn(DateTime month, DateTime day) =>
      day.year == month.year && day.month == month.month;

  // The day that a month is shown with: the one it has now, today, or its first.
  DateTime _dayIn(DateTime month) => _isIn(month, _date)
      ? _date
      : _isIn(month, _today)
      ? _today
      : month;

  RawScheduleMonthDetails _monthDetails(DateTime month) {
    final first = _local(month);
    final count = _index
        .between(month, DateTime.utc(month.year, month.month + 1, 0))
        .length;
    return RawScheduleMonthDetails(
      month: first,
      label: _words.formatMonth(first),
      semanticLabel: [
        _words.formatMonthYear(first),
        _words.eventCountLabel(count),
      ].join(_words.listSeparator),
      isCurrent: _isIn(month, _today),
      isChosen: _isIn(month, _date),
      eventCount: count,
    );
  }

  Widget _yearMonth(DateTime month, {required bool isShown}) {
    final its = _monthDetails(month);
    RawScheduleMonthDetails details(Set<WidgetState> states) =>
        RawScheduleMonthDetails(
          month: its.month,
          label: its.label,
          semanticLabel: its.semanticLabel,
          isCurrent: its.isCurrent,
          isChosen: its.isChosen,
          eventCount: its.eventCount,
          states: states,
        );
    final id = (_Is.month, month);
    return ScheduleStop(
      key: ValueKey(id),
      places: _focus,
      id: id,
      isShown: isShown,
      builder: (context, node) => RawButton(
        focusNode: node,
        semanticLabel: its.semanticLabel,
        semanticSelected: its.isChosen,
        excludeSemantics: true,
        onPressed: () {
          _controller.date = _local(_dayIn(month));
          _focus.current = id;
          widget.onMonthPressed?.call(_controller.date);
        },
        builder: (context, states, _) {
          final month = details(states);
          return widget.yearMonthBuilder?.call(context, month) ??
              Column(
                children: [
                  Text(month.label),
                  if (month.eventCount > 0)
                    Text(_words.eventCountLabel(month.eventCount)),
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
    Widget section(int i) {
      final day = days[i];
      final isFirst = i == 0 || !_isIn(day, days[i - 1]);
      final its = Padding(
        padding: EdgeInsets.only(bottom: widget.sizes.listGap),
        child: _section(day),
      );
      return _ListedDay(
        key: ValueKey(day),
        day: day,
        sections: _sections,
        child: switch (widget.listMonthBuilder) {
          final builder? when isFirst => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                container: true,
                header: true,
                label: _words.formatMonthYear(_local(day)),
                child: ExcludeSemantics(
                  child: builder(
                    context,
                    _monthDetails(DateTime.utc(day.year, day.month)),
                  ),
                ),
              ),
              its,
            ],
          ),
          _ => its,
        },
      );
    }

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
            itemBuilder: (context, i) => section(from - 1 - i),
          ),
          SliverPadding(
            key: _listCentre,
            padding: _below(context),
            sliver: SliverList.builder(
              itemCount: days.length - from,
              itemBuilder: (context, i) => section(from + i),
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
    final beside = MediaQuery.textScalerOf(context)
        .scale(widget.sizes.listHead);
    final details = _dayDetails(
      day,
      label: beside > 0
          ? _words.formatMediumWeekday(day.weekday)
          : _words.formatFullDate(_local(day)),
      numberLabel: beside > 0 ? _number(day) : null,
      count: items.length,
    );
    final head = Semantics(
      container: true,
      header: true,
      label: details.semanticLabel,
      child: ExcludeSemantics(
        child:
            widget.listHeadBuilder?.call(context, details) ??
            Text(details.semanticLabel),
      ),
    );
    final events = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (beside <= 0 || items.isEmpty) head,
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
    return beside <= 0 || items.isEmpty
        ? events
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: beside, child: head),
              Expanded(child: events),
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
      case RawScheduleViewKind.year:
        return (_Is.month, DateTime.utc(_date.year, _date.month));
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
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _isDue = false;
        if (mounted) _settle();
      })
      ..ensureVisualUpdate();
  }

  // The page is built: says which days there are, and finds the place of the
  // focus.
  void _settle() {
    _report();
    // The keyboard goes on with what it holds.
    if (_isHeld) return;
    final want = _want;
    _want = null;
    final current = _focus.current;
    final next = want == null && current != null && _focus.has(current)
        ? current
        : _placeFor(want);
    final holder = FocusManager.instance.primaryFocus;
    final isLost = _lost && (holder == null || holder is FocusScopeNode);
    _lost = false;
    if (_arrived case (:final id, :final byKeys)?) {
      _arrived = null;
      final there = _focus.firstWhere(
        (there) => switch (there) {
          (_Is.event, final Object? its, _) => its == id,
          _ => false,
        },
      );
      if (there != null) {
        _root.canRequestFocus = false;
        return isLost || byKeys
            ? _focus.focus(there, scrolls: byKeys)
            : _focused(there);
      }
    }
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
  Object? _error;

  void _report() {
    if (_range == _reported) return;
    _reported = _range;
    _load();
  }

  void _load() {
    final answer = widget.onDaysChanged?.call(_range);
    final load = ++_loads;
    void show({required bool isLoading, Object? error}) {
      if (!mounted || load != _loads) return;
      if (isLoading == _isLoading && error == _error) return;
      setState(() {
        _isLoading = isLoading;
        _error = error;
      });
    }

    if (answer is! Future<void>) return show(isLoading: false);
    show(isLoading: true);
    unawaited(
      answer.then(
        (_) => show(isLoading: false),
        onError: (Object error, StackTrace stack) {
          // A fault in the code of the app, or one that nobody sees.
          if (error is Error || widget.headerBuilder == null) {
            FlutterError.reportError(
              FlutterErrorDetails(
                exception: error,
                stack: stack,
                library: 'ui_core',
                context: ErrorDescription(
                  'while the events of a schedule were loaded',
                ),
              ),
            );
          }
          if (!mounted || load != _loads) return;
          show(isLoading: false, error: error);
          rawAnnounce(context, _words.searchFailedMessage, ownRegion: true);
        },
      ),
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
    if (_isHeld) return KeyEventResult.handled;
    if (page != 0) {
      _want = (column: _column ?? 0, way: 1);
      _controller._turn(page);
      return KeyEventResult.handled;
    }
    switch (_kind) {
      case RawScheduleViewKind.month:
        _moveInMonth(aside, down, edge);
      case RawScheduleViewKind.year:
        _moveInYear(aside, down, edge);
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

  // Home and End are the first and the last month beside it, as in a month they
  // are the days of a week.
  void _moveInYear(int aside, int down, int edge) {
    final at = _date.month - 1;
    final to = edge != 0
        ? at - at % _across + (edge < 0 ? 0 : _across - 1)
        : at + aside + down * _across;
    final month = DateTime.utc(_date.year, to + 1);
    _focus.current = (_Is.month, month);
    _want = (column: 0, way: 1);
    _settleLater();
    _controller.date = _local(_dayIn(month));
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
        showToday:
            range.contains(today) &&
                _kind != RawScheduleViewKind.agenda &&
                (!_fold.isFolded || _pageOf(_today) == _pageOf(_date))
            ? null
            : _controller.showToday,
        isLoading: _isLoading,
        error: _error,
        retry: _error == null ? null : _load,
        isFolded: _fold.isFolded,
      ),
    );
    Widget view = Focus(
      focusNode: _root,
      canRequestFocus: _root.canRequestFocus,
      onKeyEvent: _key,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _settleLater();
          _rows = [];
          return switch (_kind) {
            RawScheduleViewKind.month => _monthView(context, constraints),
            RawScheduleViewKind.year => _yearView(context, constraints),
            RawScheduleViewKind.agenda => _agenda(context, constraints),
            _ => _hoursView(context, constraints),
          };
        },
      ),
    );
    if (widget.onMove != null || widget.onCreate != null) {
      view = Listener(
        onPointerDown: _pointerDown,
        onPointerUp: _pointerUp,
        onPointerCancel: _pointerUp,
        child: view,
      );
      if (RawDragArea.maybeOf(context) == null) {
        view = RawDragArea(motion: RawMotion.none, child: view);
      }
    }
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

  // The lines of a week in a month, of which there is room for [count].
  _Lines.ofWeek(ScheduleLines<T> lines, this.count)
    : bars = [
        for (final bar in lines.bars)
          (bar: bar, first: bar.first, last: bar.last),
      ],
      hidden = [for (final items in lines.hidden) items.length],
      closesAt = null;

  // The line in which nothing stands from [first] to [last], for [item]. Where
  // there is none it is over what stands in its own, or in the last.
  int freeFor(ScheduleItem<T> item, int first, int last) {
    final taken = {
      for (final bar in bars)
        if (bar.bar.item != item && bar.first <= last && first <= bar.last)
          bar.bar.line,
      for (var i = first; i <= last; i++)
        if (hidden[i] > 0 || closesAt == i) count - 1,
    };
    for (var line = 0; line < count; line++) {
      if (!taken.contains(line)) return line;
    }
    return bars.where((bar) => bar.bar.item == item).firstOrNull?.bar.line ??
        math.max(0, count - 1);
  }

  final List<({ScheduleBar<T> bar, int first, int last})> bars;
  final List<int> hidden;
  final int count;
  final int? closesAt;
}
