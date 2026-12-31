# Toggle group: `KeycapToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`KeycapSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`KeycapToolbar`](button-group.md) for actions, which don’t stay on.
- [`KeycapCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`KeycapToggleGroup<T>(…)`

- `required List<KeycapToggleOption<T>> options`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new values after a press; null disables all.
- `bool multiSelectionEnabled = true`: Whether several can be on at once.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`KeycapToggleOption<T>(…)`: An option of a `KeycapToggleGroup`, with an icon, a label or both.

- `required T value`: The value it stands for.
- `Widget? icon`: An icon before the label.
- `Widget? label`: The label.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `bool enabled = true`: Whether it can be used.

Has to be true: `icon != null || label != null`.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          KeycapToggleOption(value: 'List', label: Text('List')),
          KeycapToggleOption(value: 'Grid', label: Text('Grid')),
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
