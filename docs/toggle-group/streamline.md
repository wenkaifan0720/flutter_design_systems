# Toggle group in Streamline

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/streamline.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/streamline.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md) for an answer in a form.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose a layout

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          StreamlineToggleOption(value: 'List', label: 'List'),
          StreamlineToggleOption(value: 'Grid', label: 'Grid'),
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
  const StreamlineApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The toggles, in reading order: piano keys in one bank.
- `selected`: The values that are on: their keys latch down.
- `onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `multiSelectionEnabled`: Whether more than one can be on.
- `emptySelectionAllowed`: Whether all can be off.
- `expanded`: Whether it fills the width it is given, the keys sharing it.
- `semanticLabel`: What a screen reader calls the group.

API: [StreamlineToggleGroup](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
