# Toggle group: `NothingToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`NothingSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NothingButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`NothingCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`NothingToggleGroup<T>(…)`

- `required List<NothingSegment<T>> options`: The options.
- `required Set<T> selected`: The options that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the options that are on; null disables all of them.
- `bool multiSelectionEnabled = true`: Whether several can be on at once.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `bool iconsOnly = false`: Whether only the icons are shown, where an option has one.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`NothingSegment<T>(…)`: A segment of a `NothingSegmentedButton` or an option of a `NothingToggleGroup`.

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NothingToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          NothingSegment(value: 'List', label: 'List'),
          NothingSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
