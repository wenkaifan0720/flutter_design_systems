/// Conditions that people put together, over a list of tasks: as a bar, and as
/// a panel with groups.
library;

import 'package:minimal_ui/minimal_ui.dart';

import '../kit.dart';

typedef _Task = ({String title, String project, double hours, DateTime due});

final DateTime _today = DateTime(2026, 11, 18);

final List<_Task> _tasks = [
  (
    title: 'Draw the moss plates',
    project: 'guide',
    hours: 3.5,
    due: DateTime(2026, 11, 19),
  ),
  (
    title: 'Call the printer',
    project: 'guide',
    hours: .5,
    due: DateTime(2026, 11, 18),
  ),
  (
    title: 'Order the chairs',
    project: 'workshop',
    hours: 1,
    due: DateTime(2026, 11, 24),
  ),
  (
    title: 'Write the invitation',
    project: 'workshop',
    hours: 2,
    due: DateTime(2026, 11, 20),
  ),
];

final List<RawFilterField<_Task>> _fields = [
  RawFilterField.text('title', label: 'Title', valueOf: (task) => task.title),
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
  RawFilterField.date('due', label: 'Due date', valueOf: (task) => task.due),
];

/// The tasks that the conditions above them let through.
class KitFilterEditorDemo extends StatefulWidget {
  /// Conditions as a bar; as a panel with groups when [isPanel].
  const KitFilterEditorDemo({super.key, this.isPanel = false});

  /// Whether the conditions stand open below each other.
  final bool isPanel;

  @override
  State<KitFilterEditorDemo> createState() => _KitFilterEditorDemoState();
}

class _KitFilterEditorDemoState extends State<KitFilterEditorDemo> {
  RawFilterGroup _filter = const RawFilterGroup.all([
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
  ]);

  void _changed(RawFilterGroup filter) => setState(() => _filter = filter);

  @override
  Widget build(BuildContext context) {
    final shown = _tasks.where(_filter.matcher(_fields, currentDate: _today));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.isPanel)
          MinimalFilterEditor.panel(
            fields: _fields,
            filter: _filter,
            currentDate: _today,
            onChanged: _changed,
          )
        else
          MinimalFilterEditor(
            fields: _fields,
            filter: _filter,
            currentDate: _today,
            onChanged: _changed,
          ),
        const SizedBox(height: 16),
        for (final task in shown) MinimalListTile(title: Text(task.title)),
        if (shown.isEmpty) kitNote('No task is like this.'),
      ],
    );
  }
}
