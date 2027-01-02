import 'package:ant_design_ui/ant_design_ui.dart';

typedef Booking = ({String title, RawScheduleSlot slot, AntHue hue});

class PlanWeek extends StatefulWidget {
  const PlanWeek({super.key});
  @override
  State<PlanWeek> createState() => _PlanWeekState();
}

class _PlanWeekState extends State<PlanWeek> {
  final schedule = RawScheduleController(date: DateTime(2027, 1, 5));
  final bookings = <Booking>[
    booking('Site visit', 4, 10, hours: 2.5),
    booking('Interview', 5, 9, hours: 1, hue: AntHue.cyan),
    booking('Call with Lisbon', 5, 9.5, hours: 1, hue: AntHue.green),
    booking('Design review', 6, 13, hours: 2, hue: AntHue.gold),
    booking('Lunch with Ana', 7, 12, hours: 1),
    (
      title: 'Trade fair',
      slot: RawScheduleSlot.allDay(DateTime(2027, 1, 6), DateTime(2027, 1, 8)),
      hue: AntHue.green,
    ),
  ];

  static Booking booking(
    String title,
    int day,
    double hour, {
    required double hours,
    AntHue hue = AntHue.blue,
  }) {
    final start = DateTime(2027, 1, day, 0, (hour * 60).round());
    final end = start.add(Duration(minutes: (hours * 60).round()));
    return (title: title, slot: RawScheduleSlot(start, end), hue: hue);
  }

  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(600),
    child: AntSchedule<Booking>(
      controller: schedule,
      events: bookings,
      slotOf: (booking) => booking.slot,
      labelOf: (booking) => booking.title,
      eventBuilder: (context, event) =>
          AntScheduleEvent(event, hue: event.data.hue),
      onEventPressed: (booking) => setState(() => bookings.remove(booking)),
      onCreate: (slot) => setState(
        () =>
            bookings.add((title: 'New booking', slot: slot, hue: AntHue.blue)),
      ),
      onMove: (booking, slot) => setState(
        () => bookings[bookings.indexOf(booking)] = (
          title: booking.title,
          slot: slot,
          hue: booking.hue,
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
