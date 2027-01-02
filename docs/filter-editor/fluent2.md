# Filter editor in Fluent

A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list.

**Use it** above a list or a table with several facts about each item, where people look for something else each time.

**Use instead:**

- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/fluent2.md) for a few filters you know beforehand.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/fluent2.md) for one fact, such as the labels.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md) to find an item by its words.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Filter a task list

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2FilterEditor(
            fields: fields,
            filter: filter,
            today: today,
            onChanged: (next) => setState(() => filter = next),
          ),
          Fluent2ListSection(
            title: const Text('Tasks'),
            rows: [
              for (final task in tasks.where(
                filter.matcher(fields, currentDate: today),
              ))
                Fluent2ListItem(title: Text(task.title)),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: FilterTasks()),
  ),
);
```

## Parameters

- `fields`: What people can ask, in the order they see it.
- `filter`: The filter.
- `onChanged`: Called with the new filter at each change, once a condition is whole; null disables it.
- `today`: The day marked as today; the device's date when null.
- `words`: The texts; those of the app's language when null.
- `semanticLabel`: The name for a screen reader; "Filters" when null.

API: [Fluent2FilterEditor](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2FilterEditor-class.html)

## Shared behaviour

- **Conditions.** Each has a field, a comparison and a value. It counts as soon as it has all three. For questions such as “due today, or long and in the field guide”, a second form shows the conditions open below each other, with groups of which all or any count.
- **Dates.** “Before Friday” or “this week” stays what it says. Next week it means other days.
- **Keyboard and focus.** The conditions are one Tab stop: the arrow keys go from one to the next, Enter opens one, and Delete or Backspace removes it. In an open condition Tab goes through its three controls, and Escape closes it. When a condition goes, the focus goes to the one after it.
- **Screen readers.** A condition is read as one sentence, and a removed one is announced. How many items are left, your app says, such as in a line above the list.
- **Phones.** A condition opens in a sheet.
- **Motion.** With Reduce Motion an open condition fades in and out, without sliding.
- **Direction and type.** The conditions run from the reading start and wrap onto more lines. The words of a condition stand in the order of the app’s language.
