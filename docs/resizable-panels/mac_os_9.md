# Resizable panels in Mac OS 9

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/mac_os_9.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md) for one view at a time.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Resize the panes

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: MacOs9SplitView(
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
  const MacOs9App(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The area at the start or at the top.
- `second`: The other area.
- `axis`: Whether the areas are side by side (`Axis.horizontal`) or one above the other.
- `fraction`: The share of `first`, from 0 to 1.
- `initialFraction`: The share of `first` at the start, when `fraction` is null.
- `onChanged`: Called with the new share of `first` when the user moves the bar.
- `minFirst`: The smallest size of `first`.
- `minSecond`: The smallest size of `second`.
- `semanticLabel`: The name of the bar for a screen reader.

API: [MacOs9SplitView](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9SplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane is at the reading start, on the right in right-to-left text.
