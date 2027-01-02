/// A week of a small office, with its views: a day, the week, the month and an
/// agenda.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

Widget kitScheduleDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Schedule',
  body: const KitScheduleDemo(),
);

/// Meetings and trips that can be moved, and are selected by a press.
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

  final List<(String, RawScheduleSlot, ExpressiveTone)> _events = [
    for (var day = 0; day < 5; day++)
      (
        'Standup',
        RawScheduleSlot(_at(day, 9), _at(day, 9, 15)),
        ExpressiveTone.neutral,
      ),
    (
      'Site visit',
      RawScheduleSlot(_at(1, 10), _at(1, 12, 30)),
      ExpressiveTone.primary,
    ),
    (
      'Call with Lisbon',
      RawScheduleSlot(_at(1, 11), _at(1, 12)),
      ExpressiveTone.success,
    ),
    (
      'Server move',
      RawScheduleSlot(_at(2, 22), _at(3, 6)),
      ExpressiveTone.error,
    ),
    (
      'Send the offer',
      RawScheduleSlot(_at(3, 14), _at(3, 14)),
      ExpressiveTone.warning,
    ),
    (
      'Trade fair',
      RawScheduleSlot.allDay(_at(1), _at(3)),
      ExpressiveTone.success,
    ),
  ];

  (String, RawScheduleSlot, ExpressiveTone)? _selected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 560,
    child: ExpressiveSchedule<(String, RawScheduleSlot, ExpressiveTone)>(
      controller: _schedule,
      events: _events,
      slotOf: (event) => event.$2,
      labelOf: (event) => event.$1,
      eventBuilder: (context, event) => ExpressiveScheduleEvent(
        event,
        tone: event.data.$3,
        isTentative: event.data.$1 == 'Call with Lisbon',
      ),
      selected: _selected,
      onEventPressed: (event) => setState(() => _selected = event),
      onCreate: (slot) => setState(
        () => _events.add(('New event', slot, ExpressiveTone.primary)),
      ),
      onMove: (event, slot) => setState(() {
        final moved = (event.$1, slot, event.$3);
        _events[_events.indexOf(event)] = moved;
        if (_selected == event) _selected = moved;
      }),
      workingHours: (day, _) => day.weekday > DateTime.friday
          ? null
          : const RawScheduleHours(
              RawTimeOfDay(hour: 9, minute: 0),
              RawTimeOfDay(hour: 17, minute: 30),
            ),
    ),
  );
}
