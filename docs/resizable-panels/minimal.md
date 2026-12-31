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

- `first`: The first pane, at the start or at the top.
- `second`: The second pane.
- `axis`: Whether the panes stand side by side or below each other.
- `fraction`: The first pane's share of the size, from 0 to 1; null keeps it inside, starting with `initialFraction`.
- `initialFraction`: The first pane's share at first, when `fraction` is null.
- `onChanged`: Called with the first pane's new share.
- `minFirst`: The least size of the first pane.
- `minSecond`: The least size of the second pane.
- `handle`: Whether the divider has a grip.
- `semanticLabel`: The divider's name for a screen reader; `MinimalLocalizations.resize` when null.
- `focusNode`: The divider's focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [MinimalResizable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
