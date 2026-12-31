# Toggle group: `CyberdeckToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`CyberdeckSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`CyberdeckButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`CyberdeckCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`CyberdeckToggleGroup<T>(…)`

- `required List<T> options`: The options in their order.
- `required Set<T> selected`: The options that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the options that are on; null disables all of them.
- `String Function(T)? labelOf`: The label of an option; null takes `value.toString()`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what an option shows; null shows the `labelOf` text.
- `Widget? Function(T)? iconOf`: The icon before the label of an option; null for none.
- `bool multiSelectionEnabled = true`: Whether several can be on at once.
- `bool emptySelectionAllowed = true`: Whether all can be off.
- `String? semanticLabel`: Semantic group name for screen readers.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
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
