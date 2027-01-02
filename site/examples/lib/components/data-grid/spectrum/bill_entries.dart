import 'package:spectrum_ui/spectrum_ui.dart';

typedef Entry = ({int id, String task, double hours, bool isBilled});

class BillEntries extends StatefulWidget {
  const BillEntries({super.key});
  @override
  State<BillEntries> createState() => _BillEntriesState();
}

class _BillEntriesState extends State<BillEntries> {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 300; i++)
        (
          id: i,
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          isBilled: false,
        ),
    ],
    rowKey: (entry) => entry.id,
    columns: [
      const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 130,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 90,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 90,
        valueOf: (entry) => entry.isBilled,
      ),
    ],
  );

  void bill() {
    final chosen = entries.selectedKeys;
    entries
      ..rows = [
        for (final entry in entries.rows)
          (
            id: entry.id,
            task: entry.task,
            hours: entry.hours,
            isBilled: entry.isBilled || chosen.contains(entry.id),
          ),
      ]
      ..clearSelection();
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
          ),
        ),
        ListenableBuilder(
          listenable: entries,
          builder: (context, _) => SpectrumButton(
            onPressed: entries.selectedCount == 0 ? null : bill,
            variant: SpectrumButtonVariant.accent,
            child: Text('Bill ${entries.selectedCount} entries'),
          ),
        ),
      ],
    ),
  );
}
