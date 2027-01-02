# Filter editor

A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list.

**Use it** above a list or a table with several facts about each item, where people look for something else each time.

**Use instead:**

- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips.md) for a few filters you know beforehand.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select.md) for one fact, such as the labels.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field.md) to find an item by its words.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/filter-editor/cupertino.md).

## Filter a task list

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntFilterEditor(
            fields: fields,
            filter: filter,
            currentDate: today,
            onChanged: (next) => setState(() => filter = next),
          ),
          AntList(
            children: [
              for (final task in tasks.where(
                filter.matcher(fields, currentDate: today),
              ))
                AntListItem(title: Text(task.title)),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FilterTasks()),
  ),
);
```

## Parameters

- `fields`: What people can ask, in the order they see it.
- `filter`: The filter.
- `onChanged`: Called with the new filter at each change, once a condition is whole; null disables it.
- `currentDate`: The day marked as today; null uses the device's date.
- `words`: The texts; null uses those of the app's language.
- `semanticLabel`: The name for a screen reader; "Filters" when null.

API: [AntFilterEditor](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntFilterEditor-class.html)

## Shared behaviour

- **Conditions.** Each has a field, a comparison and a value. It counts as soon as it has all three. For questions such as “due today, or long and in the field guide”, a second form shows the conditions open below each other, with groups of which all or any count.
- **Dates.** “Before Friday” or “this week” stays what it says. Next week it means other days.
- **Keyboard and focus.** The conditions are one Tab stop: the arrow keys go from one to the next, Enter opens one, and Delete or Backspace removes it. In an open condition Tab goes through its three controls, and Escape closes it. When a condition goes, the focus goes to the one after it.
- **Screen readers.** A condition is read as one sentence, and a removed one is announced. How many items are left, your app says, such as in a line above the list.
- **Phones.** A condition opens in a sheet.
- **Motion.** With Reduce Motion an open condition fades in and out, without sliding.
- **Direction and type.** The conditions run from the reading start and wrap onto more lines. The words of a condition stand in the order of the app’s language.
