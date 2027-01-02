# Toggle group in Windows 95

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/windows_95.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/windows_95.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/windows_95.md) for an answer in a form.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a layout

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95ToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          Win95Segment(value: 'List', label: 'List'),
          Win95Segment(value: 'Grid', label: 'Grid'),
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
  const Win95App(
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

API: [Win95ToggleGroup](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ToggleGroup-class.html)

## Parameters of Win95Segment

- `value`: What it stands for.
- `label`: Its name.
- `icon`: A picture before the name, 16 pixels wide.
- `showsLabel`: Whether the name is shown.
- `semanticLabel`: What a screen reader says; null for the `label`.
- `enabled`: Whether it can be chosen.

API: [Win95Segment](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Segment-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
