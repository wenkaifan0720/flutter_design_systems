# Resizable panels in Minimal

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/minimal.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md) for one view at a time.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Resize the panes

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: MinimalResizable(
        minFirst: 88,
        minSecond: 88,
        handle: true,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The first pane (the start side, or the top).
- `second`: The second pane.
- `axis`: Side by side (Axis.horizontal) or stacked.
- `fraction`: The first pane's share, when the app holds it.
- `initialFraction`: Where a split that holds its own share starts.
- `onChanged`: A drag's, a key's or a screen reader's new share.
- `minFirst`: The minimum extent of the first pane.
- `minSecond`: The minimum extent of the second pane.
- `handle`: Whether a grip shows on the divider's middle.
- `semanticLabel`: Supplies the component’s accessible label.
- `focusNode`: The divider's keyboard stop (the arrows move it).
- `autofocus`: Whether the divider takes focus when it first shows.

API: [MinimalResizable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
