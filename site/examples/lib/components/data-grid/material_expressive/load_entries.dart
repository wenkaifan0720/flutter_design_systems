import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Entry = ({int id, String task, double hours});

/// In place of your server: it has 20,000 entries and takes half a second.
class Server {
  static const tasks = ['Draw the map', 'Press check', 'Write captions'];
  static const pause = Duration(milliseconds: 500);

  final all = <Entry>[
    for (var i = 0; i < 20000; i++)
      (id: i, task: tasks[i % 3], hours: (i * 7 % 15 + 1) / 4),
  ];

  Future<(List<Entry>, int)> entries({
    required int from,
    required int count,
    required String? sortBy,
    required bool descending,
  }) async {
    await Future<void>.delayed(pause);
    final sorted = [...all];
    if (sortBy != null) {
      sorted.sort((a, b) {
        final order = sortBy == 'task'
            ? a.task.compareTo(b.task)
            : a.hours.compareTo(b.hours);
        if (order == 0) return a.id.compareTo(b.id);
        return descending ? -order : order;
      });
    }
    return (sorted.skip(from).take(count).toList(), all.length);
  }

  /// Gives the reasons for those it refuses.
  Future<Map<int, String>> save(Iterable<Entry> entries) async {
    await Future<void>.delayed(pause);
    final refused = <int, String>{};
    for (final entry in entries) {
      if (entry.hours > 12) {
        refused[entry.id] = '12 hours at most';
      } else {
        all[entry.id] = entry;
      }
    }
    return refused;
  }
}

class LoadEntries extends StatefulWidget {
  const LoadEntries({super.key});
  @override
  State<LoadEntries> createState() => _LoadEntriesState();
}

class _LoadEntriesState extends State<LoadEntries> {
  final server = Server();

  late final entries = RawDataGridController<Entry>.lazy(
    rowKey: (entry) => entry.id,
    load: (request) async {
      final (rows, count) = await server.entries(
        from: request.first,
        count: request.count,
        sortBy: request.sortColumn,
        descending: request.sortDirection == RawSortDirection.descending,
      );
      return RawDataGridResponse(rows: rows, rowCount: count);
    },
    save: (changes) async {
      final refused = await server.save([
        for (final change in changes) change.after,
      ]);
      return RawDataGridSaved(refused: refused);
    },
    columns: [
      RawDataGridColumn.number(
        id: 'id',
        label: 'No.',
        width: 96,
        valueOf: (entry) => entry.id + 1,
      ),
      RawDataGridColumn.text(
        id: 'task',
        label: 'Task',
        minWidth: 150,
        valueOf: (entry) => entry.task,
      ),
      RawDataGridColumn.number(
        id: 'hours',
        label: 'Hours',
        width: 96,
        fractionDigits: 2,
        valueOf: (entry) => entry.hours,
        withValue: (entry, hours) =>
            (id: entry.id, task: entry.task, hours: hours?.toDouble() ?? 0),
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
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 340),
    child: ExpressiveDataGrid(
      controller: entries,
      semanticLabel: 'Time entries',
    ),
  );
}
