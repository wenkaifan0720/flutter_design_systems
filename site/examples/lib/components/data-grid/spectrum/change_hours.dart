import 'package:spectrum_ui/spectrum_ui.dart';

typedef Entry = ({int id, String task, double hours, bool isBilled});

class ChangeHours extends StatefulWidget {
  const ChangeHours({super.key});
  @override
  State<ChangeHours> createState() => _ChangeHoursState();
}

class _ChangeHoursState extends State<ChangeHours> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 2000; i++)
        (
          id: i,
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          isBilled: i % 4 == 0,
        ),
    ],
    rowKey: (entry) => entry.id,
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
        withValue: (entry, task) => (
          id: entry.id,
          task: task,
          hours: entry.hours,
          isBilled: entry.isBilled,
        ),
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 90,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
        withValue: (entry, hours) => hours != null && hours > 24
            ? throw const FormatException('24 hours at most')
            : (
                id: entry.id,
                task: entry.task,
                hours: hours?.toDouble() ?? 0,
                isBilled: entry.isBilled,
              ),
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 90,
        valueOf: (entry) => entry.isBilled,
        withValue: (entry, isBilled) => (
          id: entry.id,
          task: entry.task,
          hours: entry.hours,
          isBilled: isBilled,
        ),
      ),
    ],
  );
  final changed = <List<RawDataGridChange<Entry>>>[];

  void put(Iterable<Entry> rows) {
    final now = {for (final entry in rows) entry.id: entry};
    setState(
      () => entries.rows = [
        for (final entry in entries.rows) now[entry.id] ?? entry,
      ],
    );
  }

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: SpectrumDataGrid(
            controller: entries,
            semanticLabel: 'Time entries',
            onRowsChanged: (changes) {
              changed.add(changes);
              put([for (final change in changes) change.after]);
            },
          ),
        ),
        SpectrumButton(
          onPressed: changed.isEmpty
              ? null
              : () => put([
                  for (final change in changed.removeLast()) change.before,
                ]),
          variant: SpectrumButtonVariant.secondary,
          child: const Text('Undo'),
        ),
      ],
    ),
  );
}
