/// What a schedule shows, and what its builders are given.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'date_field.dart';
import 'drag_area.dart';
import 'localizations.dart';
import 'schedule_slot.dart';

/// The kinds of [RawScheduleView].
///
/// {@category Forms & fields}
enum RawScheduleViewKind {
  /// One day or several beside each other, with the hours running down.
  days,

  /// The days of a week, with the hours running down.
  week,

  /// The weeks of a month.
  month,

  /// A list of the events by days.
  agenda,

  /// A day, with people or rooms beside each other.
  resources,

  /// The months of a year.
  year,
}

/// What a schedule shows: days, a week, a month, a year, a list, or people
/// beside each other.
///
/// {@category Forms & fields}
@immutable
class RawScheduleView {
  /// One day.
  const RawScheduleView.day() : this.days(1);

  /// [count] days beside each other, such as three on a phone.
  const RawScheduleView.days(int count)
    : this._(RawScheduleViewKind.days, null, dayCount: count);

  /// A week, or only its [weekdays], such as those on which people work
  /// ([DateTime.monday] to [DateTime.sunday]).
  const RawScheduleView.week({Set<int>? weekdays})
    : this._(RawScheduleViewKind.week, null, weekdays: weekdays);

  /// A month. Where the days are narrow, as on a phone, they have marks, and the
  /// events of the chosen day are listed under them. The month folds to one week
  /// as that list is scrolled.
  const RawScheduleView.month() : this._(RawScheduleViewKind.month, null);

  /// The twelve months of a year, each with how many events it has. A press on one
  /// calls `RawSchedule.onMonthPressed`.
  const RawScheduleView.year() : this._(RawScheduleViewKind.year, null);

  /// A list of the events by days, without the days that have none.
  const RawScheduleView.agenda() : this._(RawScheduleViewKind.agenda, null);

  /// One day of several people or rooms. An event stands in the column of the
  /// one whose [RawScheduleResource.id] is its [RawScheduleSlot.resource], and
  /// one without a resource is everybody's.
  const RawScheduleView.resources(
    List<RawScheduleResource> resources, {
    String? label,
  }) : this._(RawScheduleViewKind.resources, label, resources: resources);

  const RawScheduleView._(
    this.kind,
    this._label, {
    this.dayCount = 1,
    this.weekdays,
    this.resources = const [],
  }) : assert(dayCount >= 1, 'At least one day.');

  /// The kind of view.
  final RawScheduleViewKind kind;

  /// How many days [RawScheduleViewKind.days] has.
  final int dayCount;

  /// The days of a week that are shown; null for all.
  final Set<int>? weekdays;

  /// The people or rooms beside each other.
  final List<RawScheduleResource> resources;

  final String? _label;

  /// What a switch between views calls it: "Day", "3 days", "Week", "Month",
  /// "Year", "Agenda".
  String labelOf(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return _label ??
        switch (kind) {
          RawScheduleViewKind.days when dayCount > 1 => words.dayCountLabel(
            dayCount,
          ),
          RawScheduleViewKind.days ||
          RawScheduleViewKind.resources => words.dateFieldDayLabel,
          RawScheduleViewKind.week => words.weekLabel,
          RawScheduleViewKind.month => words.dateFieldMonthLabel,
          RawScheduleViewKind.year => words.dateFieldYearLabel,
          RawScheduleViewKind.agenda => words.agendaLabel,
        };
  }

  @override
  bool operator ==(Object other) =>
      other is RawScheduleView &&
      other.kind == kind &&
      other.dayCount == dayCount &&
      setEquals(other.weekdays, weekdays) &&
      listEquals(other.resources, resources) &&
      other._label == _label;

  @override
  int get hashCode => Object.hash(
    kind,
    dayCount,
    weekdays == null ? null : Object.hashAllUnordered(weekdays!),
    Object.hashAll(resources),
    _label,
  );
}

/// A person, a room or anything else that has a column of its own in
/// [RawScheduleView.resources].
///
/// {@category Forms & fields}
@immutable
class RawScheduleResource {
  /// The one that events name as [RawScheduleSlot.resource] by its [id].
  const RawScheduleResource(this.id, {required this.label});

  /// What events name it by.
  final Object id;

  /// Its name.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is RawScheduleResource && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// The hours of a day in which one works. The others are drawn quieter.
///
/// {@category Forms & fields}
@immutable
class RawScheduleHours {
  /// Hours from [from] to [to]. A [to] of midnight is the end of the day.
  const RawScheduleHours(this.from, this.to);

  /// When they begin and end.
  final RawTimeOfDay from, to;

  @override
  bool operator ==(Object other) =>
      other is RawScheduleHours && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// A time zone for a schedule.
///
/// ui_core has no table of the world's zones. With `package:timezone`, and a
/// location of it called `zone`, [offsetAt] is
/// `(utc) => TZDateTime.from(utc, zone).timeZoneOffset`.
///
/// {@category Forms & fields}
@immutable
class RawScheduleZone {
  /// A zone called [label]. Two with the same [label] are the same.
  const RawScheduleZone(this.label, {required this.offsetAt});

  /// Its name, over its hours.
  final String label;

  /// How far its clock is ahead of UTC at a moment, which is given in UTC.
  final Duration Function(DateTime utc) offsetAt;

  @override
  bool operator ==(Object other) =>
      other is RawScheduleZone && other.label == label;

  @override
  int get hashCode => label.hashCode;
}

/// The sizes of a schedule, at the normal text size. They grow with the text.
///
/// {@category Forms & fields}
@immutable
class RawScheduleSizes {
  /// Sizes in logical pixels.
  const RawScheduleSizes({
    this.hour = 48,
    this.event = 24,
    this.target = 0,
    this.eventWidth = 44,
    this.column = 120,
    this.monthDay = 96,
    this.monthHead = 28,
    this.yearMonth = 88,
    this.listHead = 0,
    this.listGap = 0,
    this.besideEvents = 8,
    this.lines = 3,
    this.hoursPadding = const EdgeInsetsDirectional.only(end: 8),
    this.scrollBar = 0,
  }) : assert(lines >= 2, 'One event and "more" need two lines.');

  /// How high an hour is, before anybody zooms.
  final double hour;

  /// How high an event is at least, however short it is, and how high each line
  /// of whole days or of a month is.
  final double event;

  /// How high the place to press is at least for an event that is less high, such
  /// as 40 for a finger. It takes what is free above and below.
  final double target;

  /// How narrow an event gets at most beside others. What has no room then is
  /// together as "12 more".
  final double eventWidth;

  /// How narrow the column of a person gets before the columns scroll sideways.
  final double column;

  /// How wide a day of a month is at least to have its events in it. In a
  /// narrower one they are marks.
  final double monthDay;

  /// How much room a day of a month keeps above its events for its number.
  final double monthHead;

  /// How wide a month of a year is at least. Three stand beside each other, or two
  /// or one where they have no room.
  final double yearMonth;

  /// How wide the head of a day in a list is beside its events, before large text
  /// makes it wider. With 0 it is over them.
  ///
  /// Beside them it has a weekday and a number, as over the hours. A day without
  /// events gives it the whole width, to say so.
  final double listHead;

  /// The room between the days of a list, and over the list of a narrow month.
  final double listGap;

  /// The room beside the events of a day in which one can still click on the free
  /// time under them.
  final double besideEvents;

  /// How many lines whole days have before "2 more".
  final int lines;

  /// The room round the hours at the side.
  final EdgeInsetsGeometry hoursPadding;

  /// How wide the scroll bar is where your `ScrollBehavior` puts one beside the
  /// hours or the month, as on old desktops, and not over them. The heads of the
  /// days then end where the days do.
  final double scrollBar;

  @override
  bool operator ==(Object other) =>
      other is RawScheduleSizes &&
      other.hour == hour &&
      other.event == event &&
      other.target == target &&
      other.eventWidth == eventWidth &&
      other.column == column &&
      other.monthDay == monthDay &&
      other.monthHead == monthHead &&
      other.yearMonth == yearMonth &&
      other.listHead == listHead &&
      other.listGap == listGap &&
      other.besideEvents == besideEvents &&
      other.lines == lines &&
      other.hoursPadding == hoursPadding &&
      other.scrollBar == scrollBar;

  @override
  int get hashCode => Object.hash(
    hour,
    event,
    target,
    eventWidth,
    column,
    monthDay,
    monthHead,
    yearMonth,
    listHead,
    listGap,
    besideEvents,
    lines,
    hoursPadding,
    scrollBar,
  );
}

/// How an event of a schedule is drawn.
///
/// {@category Forms & fields}
enum RawScheduleEventForm {
  /// At its hours, as high as it lasts.
  block,

  /// In a line: one of whole days, or one in a month.
  line,

  /// As a row of a list.
  row,

  /// As a mark in a narrow day of a month.
  mark,
}

/// An event of a schedule, for the builder that draws it.
///
/// {@category Forms & fields}
@immutable
class RawScheduleEventDetails<T> {
  /// Creates the details of [data].
  const RawScheduleEventDetails({
    required this.data,
    required this.label,
    required this.timeLabel,
    required this.startLabel,
    required this.slot,
    required this.form,
    this.height,
    this.isBar = false,
    this.startsBefore = false,
    this.endsAfter = false,
    this.isPast = false,
    this.isPreview = false,
    this.handles = const {},
    this.states = const {},
  });

  /// The app's event.
  final T data;

  /// What it is called.
  final String label;

  /// When it is: "11:00 – 12:30", "All day", "5 Jan – 7 Jan".
  final String timeLabel;

  /// When it begins, where [timeLabel] has no room: "11:00", "All day", "5 Jan".
  /// Among the hours of the next day it is when it ends: "– 6:00".
  final String startLabel;

  /// Its place in time.
  final RawScheduleSlot slot;

  /// How it is drawn.
  final RawScheduleEventForm form;

  /// How high it is; null in a list.
  final double? height;

  /// Whether it is all day or on several days, as a bar over them. Otherwise it
  /// is at a time of its day, which a [RawScheduleEventForm.line] can show too.
  final bool isBar;

  /// Whether it goes on before what is seen of it, or after it.
  final bool startsBefore, endsAfter;

  /// Whether it is over, by the clock of the line of now. Some calendars draw it
  /// paler then.
  final bool isPast;

  /// Whether this is where it would go, while it is moved or made longer. Draw it
  /// as something in the hand, over what is there.
  final bool isPreview;

  /// The edges that show a handle, as a finger has held it. Draw a dot on each;
  /// the schedule makes them work.
  final Set<RawDragEdge> handles;

  /// Whether it is hovered, pressed or focused, [WidgetState.selected] as the
  /// schedule's `selected` event, or [WidgetState.dragged] in its old place while
  /// it is moved.
  final Set<WidgetState> states;

  /// Whether it lasts nothing.
  bool get isReminder => !slot.isAllDay && slot.start == slot.end;
}

/// A free time of a schedule, for the builder that draws it.
///
/// {@category Forms & fields}
@immutable
class RawScheduleFreeDetails {
  /// Creates the details of a free time.
  const RawScheduleFreeDetails({
    required this.timeLabel,
    required this.height,
    this.isDrawn = false,
    this.states = const {},
  });

  /// When it is: "9:00 – 10:30".
  final String timeLabel;

  /// How high it is.
  final double height;

  /// Whether a new event is being drawn here, with a mouse or a finger. Else it
  /// is seen only with the focus.
  final bool isDrawn;

  /// Whether it is hovered, pressed or focused.
  final Set<WidgetState> states;
}

/// A day of a schedule, or the column of a person, for the builders that draw
/// its head and its background.
///
/// {@category Forms & fields}
@immutable
class RawScheduleDayDetails {
  /// Creates the details of [date].
  const RawScheduleDayDetails({
    required this.date,
    required this.label,
    required this.semanticLabel,
    this.numberLabel,
    this.resource,
    this.isToday = false,
    this.isInMonth = true,
    this.isChosen = false,
    this.eventCount = 0,
    this.marks = const [],
    this.states = const {},
  });

  /// The day.
  final DateTime date;

  /// Its weekday ("Tue"), the name of the [resource], or the whole date in a
  /// list.
  final String label;

  /// The number of the day; null where [label] says all.
  final String? numberLabel;

  /// What a screen reader says: "Tuesday, January 5, 2027, 4 events".
  final String semanticLabel;

  /// The person or room whose column it is.
  final RawScheduleResource? resource;

  /// Whether it is today.
  final bool isToday;

  /// Whether it is in the month shown, and not in the one before or after.
  final bool isInMonth;

  /// Whether its events are listed under the month.
  final bool isChosen;

  /// How many events it has.
  final int eventCount;

  /// Its first events as marks, in a narrow day of a month.
  final List<Widget> marks;

  /// Whether it is hovered, pressed or focused.
  final Set<WidgetState> states;
}

/// A month of a year, for the builder that draws it.
///
/// {@category Forms & fields}
@immutable
class RawScheduleMonthDetails {
  /// Creates the details of [month].
  const RawScheduleMonthDetails({
    required this.month,
    required this.label,
    required this.semanticLabel,
    this.isCurrent = false,
    this.isChosen = false,
    this.eventCount = 0,
    this.states = const {},
  });

  /// Its first day.
  final DateTime month;

  /// Its name: "January".
  final String label;

  /// What a screen reader says: "January 2027, 12 events".
  final String semanticLabel;

  /// Whether today is in it.
  final bool isCurrent;

  /// Whether the day of the controller is in it, such as the one whose month was
  /// shown before.
  final bool isChosen;

  /// How many events it has. One over two months is in both.
  final int eventCount;

  /// Whether it is hovered, pressed or focused.
  final Set<WidgetState> states;
}

/// The background of a day, behind its events.
///
/// {@category Forms & fields}
@immutable
class RawScheduleBackgroundDetails {
  /// Creates the details of the background of [day].
  const RawScheduleBackgroundDetails({
    required this.day,
    required this.hourHeight,
    this.rest = const [],
    this.leftOut,
  });

  /// The day.
  final RawScheduleDayDetails day;

  /// How high an hour is. There are 24.
  final double hourHeight;

  /// Where nobody works, from its top to its bottom in pixels.
  final List<({double top, double bottom})> rest;

  /// The hour that the clock leaves out when summer time begins; null on any
  /// other day.
  final ({double top, double bottom})? leftOut;
}

/// What there is no room for: "3 more".
///
/// {@category Forms & fields}
@immutable
class RawScheduleMoreDetails {
  /// Creates the details of [count] more.
  const RawScheduleMoreDetails({
    required this.count,
    required this.label,
    required this.form,
    this.states = const {},
  });

  /// How many there are, or 0 where the lines are open and close again.
  final int count;

  /// "3 more", or "Show less".
  final String label;

  /// Whether it stands beside events at their hours ([RawScheduleEventForm.block])
  /// or in a line.
  final RawScheduleEventForm form;

  /// Whether it is hovered, pressed or focused.
  final Set<WidgetState> states;
}

/// The title of a schedule, and what its buttons do.
///
/// {@category Forms & fields}
@immutable
class RawScheduleHeaderDetails {
  /// Creates the details of a header.
  const RawScheduleHeaderDetails({
    required this.title,
    required this.previous,
    required this.next,
    required this.showToday,
    required this.isLoading,
    this.error,
    this.retry,
    this.isFolded = false,
  });

  /// What is in sight: "January 2027", or the date of the day of several people.
  final String title;

  /// Turns to what is before, or after.
  final VoidCallback previous, next;

  /// Turns to today; null while it is in sight.
  final VoidCallback? showToday;

  /// Whether events are still on their way, as said by
  /// `RawSchedule.onDaysChanged`.
  final bool isLoading;

  /// Why the events of the days in sight couldn't be loaded: what the last call of
  /// `RawSchedule.onDaysChanged` ended with. Null unless it failed. Say so with
  /// `RawWidgetsLocalizations.searchFailedMessage` in a live region, where a screen
  /// reader on Android hears it.
  final Object? error;

  /// Loads them again; null unless it failed.
  final VoidCallback? retry;

  /// Whether a narrow month is folded to one week, over the list of its day.
  /// [previous] and [next] turn by weeks then.
  final bool isFolded;
}
