# Toggle group: `ComicToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`ComicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ComicButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`ComicCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`ComicToggleGroup<T>(…)`

- `Widget Function(BuildContext, T)? labelBuilder`: Builds a label as a widget, in place of the text of `labelOf`.
- `required List<T> values`: All values, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `required String Function(T) labelOf`: The label of a value.
- `Widget? Function(T)? iconOf`: The icon of a value; null for none.
- `bool iconOnly = false`: Whether only the icons show.
- `bool multiSelectionEnabled = false`: Whether several can be on; false allows one.
- `bool emptySelectionAllowed = false`: Whether all of them can be off.
- `bool Function(T)? isEnabled`: Whether a value can be chosen; null for all.
- `String? semanticLabel`: The name for a screen reader.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicToggleGroup<String>(
        semanticLabel: 'Layout',
        values: const ['List', 'Grid'],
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
