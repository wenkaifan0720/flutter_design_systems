# Toggle group in Cyberpunk

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/cyberdeck.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/cyberdeck.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/cyberdeck.md) for an answer in a form.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a layout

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

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The toggleable values, in display order.
- `selected`: The currently selected values.
- `onSelectionChanged`: Called with the updated selection; null disables the group.
- `labelOf`: Text label for each option; defaults to `value.toString()`.
- `iconOf`: Optional leading icon for each option.
- `multiSelectionEnabled`: Whether multiple options may be selected at once.
- `emptySelectionAllowed`: Whether all options may be deselected.
- `semanticLabel`: Semantic group name for screen readers.
- `style`: Overrides, over `CyberdeckThemeData.segmentedButtonStyle`.

API: [CyberdeckToggleGroup](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
