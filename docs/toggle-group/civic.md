# Toggle group in Civic

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/civic.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/civic.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/civic.md) for an answer in a form.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose a layout

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicToggleGroup<String>(
        labelText: 'Layout',
        segments: const [
          CivicSegment(value: 'List', label: 'List'),
          CivicSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        emptySelectionAllowed: false,
        // One layout at a time: the option just turned on replaces the other.
        onSelectionChanged: (next) => setState(() {
          final added = next.difference(layout);
          if (added.isNotEmpty) layout = added;
        }),
      ),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `segments`: The options, each with its value and label.
- `selected`: The options turned on.
- `onSelectionChanged`: Receives the options turned on after a press.
- `emptySelectionAllowed`: Whether every option can be turned off.
- `labelText`: Asks the question.

API: [CivicToggleGroup](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the group. Try the horizontal arrows to move focus and Space to choose the focused option.
- **Screen readers.** Read the choices in turn to hear their names and selection state. The caption also names the active layout.
- **Direction and type.** The options follow reading order in RTL. Try both labels at 200% text on a narrow page.
