# Toggle group in WeUI

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/weui.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/weui.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/weui.md) for an answer in a form.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose a layout

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          WeSegment(value: 'List', label: 'List'),
          WeSegment(value: 'Grid', label: 'Grid'),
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
  const WeApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `multiSelectionEnabled`: Whether several can be on.
- `emptySelectionAllowed`: Whether all of them can be off.
- `iconsOnly`: Whether options with an icon show only the icon.
- `expand`: Whether they share the whole width.
- `semanticLabel`: The name for a screen reader.

API: [WeToggleGroup](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
