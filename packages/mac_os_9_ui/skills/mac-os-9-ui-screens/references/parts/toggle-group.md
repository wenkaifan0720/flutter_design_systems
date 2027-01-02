# Toggle group: `MacOs9ToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`MacOs9SegmentedControl`](segmented-control.md) when exactly one is always on.
- [`MacOs9ButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`MacOs9CheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`MacOs9ToggleGroup<T>(…)`

- `required List<MacOs9Segment<T>> options`: The buttons.
- `required Set<T> selected`: Those that are pressed.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with those that are pressed now.
- `bool multiSelectionEnabled = true`: Whether more than one can be pressed.
- `bool emptySelectionAllowed = true`: Whether the last one can be let go.
- `bool expand = false`: Whether the buttons share the whole width.
- `String? semanticLabel`: What the buttons are for, for screen readers.

## Its pieces

`MacOs9Segment<T>(…)`: A choice of a `MacOs9SegmentedControl` or a `MacOs9ToggleGroup`.

- `required T value`: What it stands for.
- `required String label`: Its name.
- `Widget? icon`: A picture before the name, 16 pixels wide.
- `bool showsLabel = true`: Whether the name is shown.
- `String? semanticLabel`: What a screen reader says; null for the `label`.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9ToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          MacOs9Segment(value: 'List', label: 'List'),
          MacOs9Segment(value: 'Grid', label: 'Grid'),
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
