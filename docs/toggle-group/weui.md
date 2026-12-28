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

- `options`: The choices.
- `selected`: What is on.
- `onSelectionChanged`: Called with what is on after a press; null turns the group off.
- `multiSelectionEnabled`: Whether more than one can be on.
- `emptySelectionAllowed`: Whether none can be on.
- `iconsOnly`: Whether an option with an icon shows that alone.
- `expanded`: Whether they share the whole width.
- `semanticLabel`: The group's name for a screen reader.

API: [WeToggleGroup](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
