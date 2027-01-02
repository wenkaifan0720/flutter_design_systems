import 'package:material_expressive_ui/material_expressive_ui.dart';

typedef Task = ({String title, String project, num hours, DateTime due});

final tasks = <Task>[
  (
    title: 'Call the printer',
    project: 'guide',
    hours: 0.5,
    due: DateTime(2026, 11, 18),
  ),
  (
    title: 'Draw the moss plates',
    project: 'guide',
    hours: 3.5,
    due: DateTime(2026, 11, 19),
  ),
  (
    title: 'Write the invitation',
    project: 'workshop',
    hours: 2,
    due: DateTime(2026, 11, 20),
  ),
  (
    title: 'Order the chairs',
    project: 'workshop',
    hours: 1,
    due: DateTime(2026, 11, 24),
  ),
];

final fields = <RawFilterField<Task>>[
  RawFilterField.date('due', label: 'Due date', valueOf: (task) => task.due),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: const [
      RawFilterOption('guide', 'Field guide'),
      RawFilterOption('workshop', 'Workshop'),
    ],
    valueOf: (task) => task.project,
  ),
  RawFilterField.number('hours', label: 'Hours', valueOf: (task) => task.hours),
];

class FilterTasks extends StatefulWidget {
  const FilterTasks({super.key});
  @override
  State<FilterTasks> createState() => _FilterTasksState();
}

class _FilterTasksState extends State<FilterTasks> {
  // An app leaves it out: the dates then count from today.
  static final today = DateTime(2026, 11, 18);

  RawFilterGroup filter = const RawFilterGroup.all([
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
  ]);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ExpressiveFilterEditor(
            fields: fields,
            filter: filter,
            currentDate: today,
            onChanged: (next) => setState(() => filter = next),
          ),
          ExpressiveListSection(
            header: const Text('Tasks'),
            children: [
              for (final task in tasks.where(
                filter.matcher(fields, currentDate: today),
              ))
                ExpressiveListTile(title: Text(task.title)),
            ],
          ),
        ],
      ),
    ),
  );
}
