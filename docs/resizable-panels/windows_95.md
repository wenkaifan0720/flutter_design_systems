# Resizable panels in Windows 95

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/windows_95.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md) for one view at a time.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Resize the panes

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Win95SplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Win95List(children: [Win95ListTile(title: Text('Files'))]),
        second: Win95List(children: [Win95ListTile(title: Text('Notes'))]),
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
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
- `onChanged`: Called with the new share of `first` when the user moves the gap.
- `minFirst`: The smallest size of `first`.
- `minSecond`: The smallest size of `second`.
- `semanticLabel`: The name of the gap for a screen reader.

API: [Win95SplitView](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95SplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane is at the reading start, on the right in right-to-left text.
