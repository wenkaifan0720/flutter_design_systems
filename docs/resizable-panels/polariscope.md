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

- `first`: The first pane: the start one, or the top one.
- `second`: The second pane.
- `axis`: The way the panes lie.
- `fraction`: The first pane's share, when the caller holds it.
- `initialFraction`: The first pane's share to begin with.
- `onChanged`: Called with each new share.
- `minFirst`: The least the first pane keeps, in logical pixels.
- `minSecond`: The least the second pane keeps.
- `semanticLabel`: What a screen reader calls the divider.

API: [PolariscopeSplitView](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
