import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({String client, String task, double hours, int rate});

class AddUpHours extends StatefulWidget {
  const AddUpHours({super.key});
  @override
  State<AddUpHours> createState() => _AddUpHoursState();
}

class _AddUpHoursState extends State<AddUpHours> {
  static const clients = ['Harbour Museum', 'Café Almeida', 'City Library'];
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];

  final entries = RawDataGridController<Entry>(
    rows: [
      for (var i = 0; i < 600; i++)
        (
          client: clients[i * 5 % 7 % 3],
          task: tasks[i % 3],
          hours: (i * 7 % 15 + 1) / 4,
          rate: 80 + i % 4 * 5,
        ),
    ],
    groupBy: ['client'],
    columns: [
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.text(
        id: 'client',
        label: 'Client',
        width: 140,
        valueOf: (entry) => entry.client,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 100,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (entry) => entry.hours,
      ),
      RawDataGridColumn.money(
        id: 'amount',
        label: 'Amount',
        width: 130,
        hasTotal: true,
        valueOf: (entry) =>
            RawMoney((entry.hours * entry.rate * 100).round(), 'EUR'),
      ),
    ],
  );

  @override
  void dispose() {
    entries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640, maxHeight: 340),
    child: ExpressiveDataGrid(
      controller: entries,
      semanticLabel: 'Hours of each client',
    ),
  );
}
