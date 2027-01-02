# Toggle group in Mac OS 9

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/mac_os_9.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/mac_os_9.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/mac_os_9.md) for an answer in a form.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a layout

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9ToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          MacOs9Segment(value: 'List', label: 'List'),
          MacOs9Segment(value: 'Grid', label: 'Grid'),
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
  const MacOs9App(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The buttons.
- `selected`: Those that are pressed.
- `onSelectionChanged`: Called with those that are pressed now.
- `multiSelectionEnabled`: Whether more than one can be pressed.
- `emptySelectionAllowed`: Whether the last one can be let go.
- `expand`: Whether the buttons share the whole width.
- `semanticLabel`: What the buttons are for, for screen readers.

API: [MacOs9ToggleGroup](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9ToggleGroup-class.html)

## Parameters of MacOs9Segment

- `value`: What it stands for.
- `label`: Its name.
- `icon`: A picture before the name, 16 pixels wide.
- `showsLabel`: Whether the name is shown.
- `enabled`: Whether it can be chosen.

API: [MacOs9Segment](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Segment-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
