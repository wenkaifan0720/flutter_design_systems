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

- `first`: The pane at the start or the top.
- `second`: The pane at the end or the bottom.
- `axis`: Whether the panes stand side by side or one above the other.
- `fraction`: The share of the first pane, from 0 to 1; null keeps it inside.
- `initialFraction`: The share of the first pane at first, when `fraction` is null.
- `onChanged`: Called with the new share of the first pane.
- `minFirst`: The least width or height of the first pane.
- `minSecond`: The least width or height of the second pane.
- `semanticLabel`: The name of the handle for a screen reader; null says "Resize" in the user's language.

API: [ApplianceSplitView](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
