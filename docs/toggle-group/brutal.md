# Toggle group in Brutalism

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/brutal.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/brutal.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/brutal.md) for an answer in a form.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Choose a layout

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalToggleGroup<String>(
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

void main() => runApp(
  const BrutalApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the group.
- `options`: List and Grid, in reading order.
- `selected`: Current layout.
- `onSelectionChanged`: Receives the new selection.
- `multiSelectionEnabled`: Allows a single layout when false.
- `emptySelectionAllowed`: Keeps one layout selected when false.

API: [BrutalToggleGroup](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
