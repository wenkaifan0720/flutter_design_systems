# Toggle group: `StudioToggleBank`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`StudioSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`StudioKeyRow`](button-group.md) for actions, which don’t stay on.
- [`StudioCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`StudioToggleBank<T>(…)`

- `required List<T> options`: The values of the buttons, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the new set; null disables all buttons.
- `required String Function(T) labelOf`: The label of a button, or its name for a screen reader when it shows an icon.
- `Widget Function(BuildContext, T)? labelBuilder`: Builds the label of a button, in place of the text of `labelOf`, which stays its name.
- `Widget Function(T)? iconOf`: The icon of a button; null shows labels.
- `bool multiSelectionEnabled = true`: Whether several buttons can be on at once.
- `bool emptySelectionAllowed = true`: Whether all buttons can be off.
- `bool Function(T)? isEnabled`: Whether the button of a value can be pressed; null allows all.
- `String? semanticLabel`: The name for a screen reader.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioToggleBank<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
