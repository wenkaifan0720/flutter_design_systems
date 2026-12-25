# Toggle group in Neumorphism

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/neumorphism.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/neumorphism.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/neumorphism.md) for an answer in a form.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose a layout

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          NeumorphicButtonSegment('List', label: Text('List')),
          NeumorphicButtonSegment('Grid', label: Text('Grid')),
        ],
        multiple: false,
        allowEmpty: false,
        selected: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: Names the group.
- `items`: List and Grid, in reading order.
- `selected`: Current layout.
- `onChanged`: Receives the new selection.

API: [NeumorphicToggleGroup](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
