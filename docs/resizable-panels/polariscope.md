# Resizable panels in Polariscope

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/polariscope.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/polariscope.md) for one view at a time.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Resize the panes

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: PolariscopeSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start or at the top.
- `second`: The second pane.
- `axis`: Whether the panes are side by side or below each other.
- `fraction`: The share of the first pane, from 0 to 1; when null, the widget keeps it itself.
- `initialFraction`: The first pane's share at first.
- `onChanged`: Called with the new share while the line is moved.
- `minFirst`: The least width or height of the first pane.
- `minSecond`: The least width or height of the second pane.
- `semanticLabel`: The name for a screen reader.

API: [PolariscopeSplitView](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
