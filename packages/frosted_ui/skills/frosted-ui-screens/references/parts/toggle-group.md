# Toggle group: `FrostedToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`FrostedSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`FrostedButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`FrostedCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`FrostedToggleGroup<T>(…)`

- `required List<FrostedButtonSegment<T>> segments`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = false`: Whether any number may be on (else one).
- `bool emptySelectionAllowed = false`: Whether none may be on.
- `String? semanticLabel`: Names the group.

## Its pieces

`FrostedButtonSegment<T>(value, label)`

- `T value`: What choosing it sets.
- `Widget label`: The segment's words.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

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
