# Toggle group in Polariscope

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/polariscope.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/polariscope.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/polariscope.md) for an answer in a form.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a layout

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PolariscopeToggleOption(value: 'List', label: 'List'),
          PolariscopeToggleOption(value: 'Grid', label: 'Grid'),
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
  const PolariscopeApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The toggles, in reading order. Up to five show grooves between them.
- `selected`: The values that are on.
- `onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `multiSelectionEnabled`: Whether more than one can be on.
- `emptySelectionAllowed`: Whether all can be off.
- `iconsOnly`: Whether the toggles show only their icons (each heard by its label).
- `expanded`: Whether it fills the width it is given, the toggles sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [PolariscopeToggleGroup](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
