# Resizable panels in Appliance

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/appliance.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/appliance.md) for one view at a time.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Resize the panes

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ApplianceSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane.
- `second`: The second pane.
- `axis`: Side by side (Axis.horizontal) or stacked.
- `fraction`: The first pane's share, when you hold it.
- `initialFraction`: The first pane's share to start with.
- `onChanged`: Called with the first pane's new share.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `semanticLabel`: The grip's name for a screen reader.

API: [ApplianceSplitView](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
