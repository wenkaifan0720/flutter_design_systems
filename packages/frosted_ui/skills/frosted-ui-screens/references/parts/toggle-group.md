# Toggle group: `FrostedToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`FrostedSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`FrostedButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`FrostedCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`FrostedToggleGroup<T>(…)`

- `required List<FrostedButtonSegment<T>> segments`: The buttons.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values that are on after a press; null disables the row.
- `bool multiSelectionEnabled = false`: Whether several can be on.
- `bool emptySelectionAllowed = false`: Whether none can be on.
- `String? semanticLabel`: Its name for a screen reader.

## Its pieces

`FrostedButtonSegment<T>(value, label)`: A segment of a `FrostedSegmentedButton`.

- `T value`: The value that it stands for.
- `Widget label`: Its label.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedToggleGroup<String>(
        semanticLabel: 'Layout',
        segments: const [
          FrostedButtonSegment('List', Text('List')),
          FrostedButtonSegment('Grid', Text('Grid')),
        ],
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
