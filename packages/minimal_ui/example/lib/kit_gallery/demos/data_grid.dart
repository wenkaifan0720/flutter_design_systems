/// Thousands of rows whose cells can be selected and copied, live.
library;

import 'package:minimal_ui/minimal_ui.dart';

import '../kit.dart';

typedef _Entry = ({String task, String person, DateTime day, double hours});

Widget kitDataGridDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Data grid',
  sections: [
    kitSection(
      'Time entries',
      children: [
        const _Entries(),
        kitNote(
          'A press on a header sorts, and one on a name closes its group. Drag '
          'over cells, or tap one and pull its dots, and copy them into a '
          'spreadsheet.',
        ),
      ],
    ),
  ],
);

class _Entries extends StatefulWidget {
  const _Entries();

  @override
  State<_Entries> createState() => _EntriesState();
}

class _EntriesState extends State<_Entries> {
  static const _tasks = ['Draw the map', 'Press check', 'Write captions'];
  static const _people = ['Sam Okafor', 'Inez Park', 'Leo Silva'];

  final _controller = RawDataGridController<_Entry>(
    rows: [
      for (var i = 0; i < 5000; i++)
        (
          task: _tasks[i % 3],
          person: _people[i * 5 % 7 % 3],
          day: DateTime(2026, 12, 18 - i ~/ 9),
          hours: (i * 7 % 15 + 1) / 4,
        ),
    ],
    groupBy: const ['person'],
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
        width: 130,
        valueOf: (entry) => entry.day,
      ),
      RawDataGridColumn.text(
        id: 'person',
        label: 'Person',
        minWidth: 130,
        valueOf: (entry) => entry.person,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 90,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (entry) => entry.hours,
      ),
    ],
  );
  RawTableLayout _layout = const RawTableLayout();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 360,
    child: MinimalDataGrid(
      controller: _controller,
      semanticLabel: 'Time entries',
      layout: _layout,
      onLayoutChanged: (now) => setState(() => _layout = now),
    ),
  );
}
