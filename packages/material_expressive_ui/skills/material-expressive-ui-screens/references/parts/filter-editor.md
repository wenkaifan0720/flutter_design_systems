# Filter editor: `ExpressiveFilterEditor`

A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list.

**Use it** above a list or a table with several facts about each item, where people look for something else each time.

**Use instead:**

- [`ExpressiveChip`](chips.md) for a few filters you know beforehand.
- [`ExpressiveMultiSelect`](multi-select.md) for one fact, such as the labels.
- [`ExpressiveSearchField`](search-field.md) to find an item by its words.

## How it is made

`ExpressiveFilterEditor(…)`

- `required List<RawFilterField<Object?>> fields`: What people can ask, in the order they see it.
- `required RawFilterGroup filter`: The filter.
- `required ValueChanged<RawFilterGroup>? onChanged`: Called with the new filter at each change, once a condition is whole; null disables it.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `RawFilterWords? words`: The texts; those of the app's language when null.
- `String? semanticLabel`: The name for a screen reader; "Filters" when null.

`ExpressiveFilterEditor.panel(…)`: A panel with the conditions open below each other, and groups of them, of which all or any count.

## Its pieces

`RawFilterField<T>.text(id, …)`: What people can ask of a row of type `T`, such as when a task is due.

- `String id`: What a condition keeps of it, such as the name of a column.
- `required String label`: Its name.
- `bool isRequired = false`: Whether every row has a value, so that nobody is offered "is empty".
- `List<RawFilterOperator>? operators`: The operators people can choose, those of its `kind` unless you gave others.
- `String? Function(T)? valueOf`: `valueOf` reads the field of a row for `RawFilter.matcher`; an app whose server does the filtering leaves it out.

`RawFilterField<T>.number(…)`: A field with a number.

`RawFilterField<T>.money(…)`: A field with an amount of money. Also takes `required String currency`.

`RawFilterField<T>.date(…)`: A field with a date.

`RawFilterField<T>.choice(…)`: A field with one of several choices, such as a project or a person. Also takes `List<RawFilterOption> options = const []`, `RawOptionSearch<RawFilterOption>? search`, `FutureOr<RawFilterOption?> Function(String)? optionOf`.

`RawFilterField<T>.choices(…)`: A field with several of several choices, such as labels. Also takes `List<RawFilterOption> options = const []`, `RawOptionSearch<RawFilterOption>? search`, `FutureOr<RawFilterOption?> Function(String)? optionOf`.

`RawFilterField<T>.yesNo(…)`: A field with yes or no.

`RawFilterGroup.all(filters)`: Several conditions, of which a row has to pass all or any.

- `List<RawFilter> filters`: The conditions and groups in it, in the order they show.

`RawFilterGroup.any(…)`: A row has to pass one of `filters`.

`RawFilterGroup.fromJson(…)`: The filter that `toJson` wrote, as JSON or as its text, such as from an address. Also takes `Object? json`, `List<RawFilterField<Object?>> fields`, `ValueChanged<Object?>? onLeftOut`. Without `filters`.

`RawFilterWords.of(context)`: The texts of a filter in the app's language, such as "Due date: before Friday".

- `BuildContext context`: The texts for the language at `context`.

`RawFilterWords.forLocale(…)`: The texts for `locale`, where there is no context. Also takes `Locale locale`. Without `context`.

Used with it: [`ExpressiveListSection`](grouped-list.md), [`ExpressiveListTile`](list-row.md).

## Filter a task list

Two tasks are due before Friday. Press the condition and choose another day, or add one for the project or the hours. Remove the condition to see all four tasks.

```dart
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
```
