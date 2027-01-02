# Schedule: `ExpressiveSchedule`

A schedule shows events by days and hours, as a calendar app does.

**Use it** for meetings, bookings or shifts, which have a start and an end.

**Use instead:**

- [`ExpressiveCalendar`](calendar.md) for choosing a day.
- [`ExpressiveBoard`](board.md) for work that has no time.
- [`ExpressiveTimeline`](timeline.md) for what has happened, in order.

## How it is made

`ExpressiveSchedule<T>(…)`

- `required List<T> events`: All events, in any order.
- `required RawScheduleSlot Function(T) slotOf`: When an event is, and whose.
- `required String Function(T) labelOf`: What an event is called.
- `RawScheduleEventBuilder<T>? eventBuilder`: Draws an event; null for an `ExpressiveScheduleEvent`.
- `T? selected`: The selected event, such as the one whose details are open beside the schedule; null for none.
- `ValueChanged<T>? onEventPressed`: Called when an event is pressed; null for events that can't be pressed.
- `ValueChanged<RawScheduleSlot>? onCreate`: Called with the time of a new event, drawn over free time with a mouse or with a finger that rests there; a click is an hour.
- `void Function(T, RawScheduleSlot)? onMove`: Called when an event was moved or made longer, with its new time.
- `bool Function(T, RawScheduleSlot)? canMove`: Whether an event can go to a time; null allows each one.
- `FutureOr<void> Function(RawDateRange)? onDaysChanged`: Called with the days in sight, first when it is built, to load their events.
- `RawScheduleController? controller`: Turns it, and says which days it shows; dispose it yourself.
- `List<RawScheduleView>? views`: The views to choose from.
- `RawScheduleView? view`: The view that is shown; null leaves the choice to the schedule.
- `ValueChanged<RawScheduleView>? onViewChanged`: Called with the view that is chosen.
- `RawScheduleHours? Function(DateTime, Object?)? workingHours`: The hours in which one works on a day, or a person does; null for a day off.
- `RawScheduleZone? zone`: The time zone of the hours; null for the device's.
- `List<RawScheduleZone> zonesBeside = const []`: Other time zones, each with its hours beside the first ones.
- `int? firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null for the language's.

## Its pieces

`ExpressiveScheduleEvent(event, …)`: An event of an `ExpressiveSchedule`: a tile at its hours, a line over a day, a row of a list, or a dot in a narrow month.

- `RawScheduleEventDetails<Object?> event`: What the schedule gives its `eventBuilder`.
- `ExpressiveTone tone = ExpressiveTone.primary`: What it means, which gives it its colour.
- `Color? color`: A colour of your own, such as that of a calendar, or the theme's `ExpressiveColorScheme.tertiary`; null for the colours of `tone`.
- `bool isTentative = false`: Whether it isn't certain yet, such as an invitation without an answer: it is an outline.

`RawDateRange(start, end)`: A range of days from `start` to `end`, both included.

- `DateTime start`: The first day.
- `DateTime? end`: The last day; null while only the start is selected.

`RawScheduleController(…)`: Which day a `RawSchedule` shows, and how large its hours are.

- `DateTime? date`: The day that is shown, or one of those that are: the week of this day, or its month.
- `double zoom = 1`: How much larger an hour is than at first, from `minZoom` to `maxZoom`.

`RawScheduleEventDetails<T>(…)`: An event of a schedule, for the builder that draws it.

- `required T data`: The app's event.
- `required String label`: What it is called.
- `required String timeLabel`: When it is: "11:00 – 12:30", "All day", "5 Jan – 7 Jan".
- `required String startLabel`: When it begins, where `timeLabel` has no room: "11:00", "All day", "5 Jan".
- `required RawScheduleSlot slot`: Its place in time.
- `required RawScheduleEventForm form`: How it is drawn.
- `double? height`: How high it is; null in a list.
- `bool isBar = false`: Whether it is all day or on several days, as a bar over them.
- `bool startsBefore = false`: Whether it goes on before what is seen of it, or after it.
- `bool endsAfter = false`: Whether it goes on before what is seen of it, or after it.
- `bool isPast = false`: Whether it is over, by the clock of the line of now.
- `bool isPreview = false`: Whether this is where it would go, while it is moved or made longer.
- `Set<RawDragEdge> handles = const {}`: The edges that show a handle, as a finger has held it.
- `Set<WidgetState> states = const {}`: Whether it is hovered, pressed or focused, `WidgetState.selected` as the schedule's `selected` event, or `WidgetState.dragged` in its old place while it is moved.

`RawScheduleHours(from, to)`: The hours of a day in which one works.

- `RawTimeOfDay from`: When they begin and end.
- `RawTimeOfDay to`: When they begin and end.

`RawScheduleSlot(start, end, …)`: A place in time: where an event of a schedule is, where it goes when it is moved, and what was drawn over free time.

- `DateTime start`: When it starts.
- `DateTime end`: When it ends.
- `Object? resource`: Whose it is, such as the id of a person or a room; null without one.

Has to be true: `!end.isBefore(start)`.

`RawScheduleSlot.allDay(…)`: Whole days from `firstDay` to `lastDay`, BOTH counted: a single day has the same one twice. Also takes `DateTime firstDay`, `DateTime lastDay`. Without `start`, `end`. The last day is not before the first.

`RawScheduleView.day()`: What a schedule shows: days, a week, a month, a year, a list, or people beside each other.

`RawScheduleView.days(…)`: `count` days beside each other, such as three on a phone. Also takes `int count`.

`RawScheduleView.week(…)`: A week, or only its `weekdays`, such as those on which people work (`DateTime.monday` to `DateTime.sunday`). Also takes `Set<int>? weekdays`.

`RawScheduleView.month(…)`: A month.

`RawScheduleView.year(…)`: The twelve months of a year, each with how many events it has.

`RawScheduleView.agenda(…)`: A list of the events by days, without the days that have none.

`RawScheduleView.resources(…)`: One day of several people or rooms. Also takes `List<RawScheduleResource> resources`, `String? label`.

`RawScheduleZone(label, …)`: A time zone for a schedule.

- `String label`: Its name, over its hours.
- `required Duration Function(DateTime) offsetAt`: How far its clock is ahead of UTC at a moment, which is given in UTC.

Used with it: [`ExpressiveTone`](tag.md).

## Plan a week

Drag over free hours to book them, or hold a finger on one. Drag a booking to another time, or its edge to make it longer. Press a booking to cancel it. The same bookings are in the day, the month and the agenda. At phone width three days stand in place of the week.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Booking = ({String title, RawScheduleSlot slot, ExpressiveTone tone});

class PlanWeek extends StatefulWidget {
  const PlanWeek({super.key});
  @override
  State<PlanWeek> createState() => _PlanWeekState();
}

class _PlanWeekState extends State<PlanWeek> {
  final schedule = RawScheduleController(date: DateTime(2027, 1, 5));
  final bookings = <Booking>[
    booking('Site visit', 4, 10, hours: 2.5),
    booking('Interview', 5, 9, hours: 1, tone: ExpressiveTone.neutral),
    booking('Call with Lisbon', 5, 9.5, hours: 1, tone: ExpressiveTone.success),
    booking('Design review', 6, 13, hours: 2, tone: ExpressiveTone.warning),
    booking('Lunch with Ana', 7, 12, hours: 1),
    (
      title: 'Trade fair',
      slot: RawScheduleSlot.allDay(DateTime(2027, 1, 6), DateTime(2027, 1, 8)),
      tone: ExpressiveTone.success,
    ),
  ];

  static Booking booking(
    String title,
    int day,
    double hour, {
    required double hours,
    ExpressiveTone tone = ExpressiveTone.primary,
  }) {
    final start = DateTime(2027, 1, day, 0, (hour * 60).round());
    final end = start.add(Duration(minutes: (hours * 60).round()));
    return (title: title, slot: RawScheduleSlot(start, end), tone: tone);
  }

  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(600),
    child: ExpressiveSchedule<Booking>(
      controller: schedule,
      events: bookings,
      slotOf: (booking) => booking.slot,
      labelOf: (booking) => booking.title,
      eventBuilder: (context, event) =>
          ExpressiveScheduleEvent(event, tone: event.data.tone),
      onEventPressed: (booking) => setState(() => bookings.remove(booking)),
      onCreate: (slot) => setState(
        () => bookings.add((
          title: 'New booking',
          slot: slot,
          tone: ExpressiveTone.primary,
        )),
      ),
      onMove: (booking, slot) => setState(
        () => bookings[bookings.indexOf(booking)] = (
          title: booking.title,
          slot: slot,
          tone: booking.tone,
        ),
      ),
      workingHours: (day, person) => day.weekday > DateTime.friday
          ? null
          : const RawScheduleHours(
              RawTimeOfDay(hour: 9, minute: 0),
              RawTimeOfDay(hour: 17, minute: 30),
            ),
    ),
  );
}
```
