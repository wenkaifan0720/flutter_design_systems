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
