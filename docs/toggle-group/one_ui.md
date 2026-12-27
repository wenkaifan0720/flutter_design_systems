# Toggle group in One UI

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/one_ui.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/one_ui.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/one_ui.md) for an answer in a form.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a layout

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          OneSegment(value: 'List', label: 'List'),
          OneSegment(value: 'Grid', label: 'Grid'),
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

void main() => runApp(
  const OneApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The toggles, in reading order. Each is an `OneSegment`.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with the values that are on after a press. Null disables the group.
- `multiSelectionEnabled`: Whether several can be on at once.
- `emptySelectionAllowed`: Whether all of them can be off.
- `iconsOnly`: Whether to show only the icons. A screen reader still reads the labels.
- `expanded`: Whether the toggles share the whole width.
- `semanticLabel`: The name of the group, for a screen reader.

API: [OneToggleGroup](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
