# Schedule in Windows 95

A schedule shows events by days and hours, as a calendar app does.

**Use it** for meetings, bookings or shifts, which have a start and an end.

**Use instead:**

- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/windows_95.md) for choosing a day.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/windows_95.md) for work that has no time.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/windows_95.md) for what has happened, in order.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Plan a week

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

typedef Booking = ({String title, RawScheduleSlot slot, Win95Tone tone});

class PlanWeek extends StatefulWidget {
  const PlanWeek({super.key});
  @override
  State<PlanWeek> createState() => _PlanWeekState();
}

class _PlanWeekState extends State<PlanWeek> {
  final schedule = RawScheduleController(date: DateTime(2027, 1, 5));
  final bookings = <Booking>[
    booking('Site visit', 4, 10, hours: 2.5),
    booking('Interview', 5, 9, hours: 1, tone: Win95Tone.neutral),
    booking('Call with Lisbon', 5, 9.5, hours: 1, tone: Win95Tone.positive),
    booking('Design review', 6, 13, hours: 2, tone: Win95Tone.caution),
    booking('Lunch with Ana', 7, 12, hours: 1),
    (
      title: 'Trade fair',
      slot: RawScheduleSlot.allDay(DateTime(2027, 1, 6), DateTime(2027, 1, 8)),
      tone: Win95Tone.positive,
    ),
  ];

  static Booking booking(
    String title,
    int day,
    double hour, {
    required double hours,
    Win95Tone tone = Win95Tone.info,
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
    child: Win95Schedule<Booking>(
      controller: schedule,
      events: bookings,
      slotOf: (booking) => booking.slot,
      labelOf: (booking) => booking.title,
      eventBuilder: (context, event) =>
          Win95ScheduleEvent(event, tone: event.data.tone),
      onEventPressed: (booking) => setState(() => bookings.remove(booking)),
      onCreate: (slot) => setState(
        () => bookings.add((
          title: 'New booking',
          slot: slot,
          tone: Win95Tone.info,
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

void main() => runApp(
  const Win95App(
    home: Center(child: PlanWeek()),
  ),
);
```

## Parameters

- `events`: All events, in any order.
- `slotOf`: When an event is, and whose.
- `labelOf`: What an event is called.
- `eventBuilder`: Draws an event; null for a `Win95ScheduleEvent`.
- `onEventPressed`: Called when an event is pressed; null for events that can't be pressed.
- `onCreate`: Called with the time of a new event, drawn over free time with a mouse or with a finger that rests there; a click is an hour.
- `onMove`: Called when an event was moved or made longer, with its new time.
- `canMove`: Whether an event can go to a time; null allows each one.
- `onDaysChanged`: Called with the days in sight, first when it is built, to load their events.
- `controller`: Turns it, and says which days it shows; dispose it yourself.
- `views`: The views to choose from.
- `view`: The view that is shown; null leaves the choice to the schedule.
- `onViewChanged`: Called with the view that is chosen.
- `workingHours`: The hours in which one works on a day, or a person does; null for a day off.
- `zone`: The time zone of the hours; null for the device's.
- `zonesBeside`: Other time zones, each with its hours beside the first ones.
- `firstWeekday`: The first day of a week, from `DateTime.monday` to `DateTime.sunday`; null for the language's.

API: [Win95Schedule](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Schedule-class.html)

## Parameters of Win95ScheduleEvent

- `event`: What the schedule gives its `eventBuilder`.
- `tone`: What it means, which gives it its colour.
- `color`: A colour of your own, such as that of a project, for its bar; null for that of `tone`.

API: [Win95ScheduleEvent](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ScheduleEvent-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab goes to one place in the schedule. Up and Down go through a day with its free time, Left and Right to the day beside it. Enter opens an event or books the hour. Page Up and Page Down turn. Space takes an event, the arrow keys move it, and Shift with them moves its end. Enter puts it down, Escape puts it back.
- **Touch.** A swipe turns, and two fingers make the hours larger. Hold an event to move it. After that it has a handle at each end. In a narrow month a day has dots, and its events are listed below. Scroll that list, and the month folds to one week. Pull it down at its top to open the month again.
- **Screen readers.** Each day is a heading with its date and how many events it has. Each event is read with its time, and with each step while it is moved.
- **Crowded hours.** Events at the same time stand beside each other. What has no room is behind a button such as "+12".
- **Direction and type.** In right-to-left text the first day is at the right. The language decides on 12 or 24 hours and the first day of a week. With larger text the hours grow, and a phone shows fewer days.
