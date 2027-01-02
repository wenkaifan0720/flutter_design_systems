import 'package:civic_ui/civic_ui.dart';

typedef Entry = ({String task, String person, DateTime day, double hours});

class CopyHours extends StatefulWidget {
  const CopyHours({super.key});
  @override
  State<CopyHours> createState() => _CopyHoursState();
}

class _CopyHoursState extends State<CopyHours> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];
  static const people = ['Sam Okafor', 'Inez Park', 'Leo Silva'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 2000; i++)
        (
          task: tasks[i % 3],
          person: people[i % 3],
          day: DateTime(2026, 12, 18 - i ~/ 9),
          hours: (i * 7 % 15 + 1) / 4,
        ),
    ],
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        width: 150,
        pinned: RawDataGridPin.start,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.date(
        id: 'day',
        label: 'Day',
        width: 140,
        valueOf: (entry) => entry.day,
      ),
      RawDataGridColumn.text(
        id: 'person',
        label: 'Person',
        minWidth: 140,
        valueOf: (entry) => entry.person,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 110,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
      ),
    ],
  );
  RawTableLayout layout = const RawTableLayout();

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 660, maxHeight: 340),
    child: CivicDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
      layout: layout,
      onLayoutChanged: (now) => setState(() => layout = now),
    ),
  );
}
