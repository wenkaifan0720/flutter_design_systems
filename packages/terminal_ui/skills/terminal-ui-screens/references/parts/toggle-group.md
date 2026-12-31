# Toggle group: `TermToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`TermButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`TermCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`TermToggleGroup<T>(…)`

- `required List<T> options`: The options.
- `required Set<T> selected`: The chosen options.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new choice; null disables them.
- `required String Function(T) labelOf`: The label of an option; a screen reader reads it too.
- `Widget Function(T)? labelBuilder`: Builds what is shown for an option in place of its label, such as an icon.
- `bool multiSelectionEnabled = false`: Whether several can be chosen.
- `bool emptySelectionAllowed = false`: Whether pressing the only chosen one clears it.
- `bool Function(T)? isEnabled`: Whether an option can be chosen; null allows all.
- `String? semanticLabel`: The name for a screen reader.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
