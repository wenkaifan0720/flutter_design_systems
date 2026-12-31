# Toggle group in HyperOS

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hyper.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/hyper.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md) for an answer in a form.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a layout

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          HyperSegment(value: 'List', label: 'List'),
          HyperSegment(value: 'Grid', label: 'Grid'),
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
  const HyperApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options.
- `selected`: The options that are on.
- `onSelectionChanged`: Called with the options that are on; null disables all of them.
- `multiSelectionEnabled`: Whether several can be on at once.
- `emptySelectionAllowed`: Whether all can be off.
- `iconsOnly`: Whether only the icons are shown, where an option has one.
- `expand`: Whether they fill the width.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `HyperThemeData.toggleGroupStyle`: the background, the text and the icons of the options, the space inside and the mouse cursor.

API: [HyperToggleGroup](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
