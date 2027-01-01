/// A week of a small office, with its views.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// Meetings and trips that can be moved, and say their name when they are
/// pressed.
class KitScheduleDemo extends StatefulWidget {
  /// The schedule.
  const KitScheduleDemo({super.key});

  @override
  State<KitScheduleDemo> createState() => _KitScheduleDemoState();
}

class _KitScheduleDemoState extends State<KitScheduleDemo> {
  final _schedule = RawScheduleController(date: _at(1));

  @override
  void dispose() {
    _schedule.dispose();
    super.dispose();
  }

  static final DateTime _monday = DateTime(2026, 8, 24);

  static DateTime _at(int day, [int hour = 0, int minute = 0]) =>
      DateTime(_monday.year, _monday.month, _monday.day + day, hour, minute);

  final List<(String, RawScheduleSlot, MinimalTone)> _events = [
    for (var day = 0; day < 5; day++)
      (
        'Standup',
        RawScheduleSlot(_at(day, 9), _at(day, 9, 15)),
        MinimalTone.neutral,
      ),
    (
      'Site visit',
      RawScheduleSlot(_at(1, 10), _at(1, 12, 30)),
      MinimalTone.primary,
    ),
    (
      'Call with Lisbon',
      RawScheduleSlot(_at(1, 11), _at(1, 12)),
      MinimalTone.success,
    ),
    (
      'Server move',
      RawScheduleSlot(_at(2, 22), _at(3, 6)),
      MinimalTone.destructive,
    ),
    (
      'Send the offer',
      RawScheduleSlot(_at(3, 14), _at(3, 14)),
      MinimalTone.warning,
    ),
    ('Trade fair', RawScheduleSlot.allDay(_at(1), _at(3)), MinimalTone.success),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 560,
    child: MinimalSchedule<(String, RawScheduleSlot, MinimalTone)>(
      controller: _schedule,
      events: _events,
      slotOf: (event) => event.$2,
      labelOf: (event) => event.$1,
      eventBuilder: (context, event) =>
          MinimalScheduleEvent(event, tone: event.data.$3),
      onEventPressed: (event) => showMinimalSnackBar(context, event.$1),
      onCreate: (slot) =>
          setState(() => _events.add(('New event', slot, MinimalTone.primary))),
      onMove: (event, slot) => setState(
        () => _events[_events.indexOf(event)] = (event.$1, slot, event.$3),
      ),
      workingHours: (day, _) => day.weekday > DateTime.friday
          ? null
          : const RawScheduleHours(
              RawTimeOfDay(hour: 9, minute: 0),
              RawTimeOfDay(hour: 17, minute: 30),
            ),
    ),
  );
}
