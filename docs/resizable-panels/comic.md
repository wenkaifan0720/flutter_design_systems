# Resizable panels in Comic

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/comic.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/comic.md) for one view at a time.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Resize the panes

```dart
import 'package:comic_ui/comic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ComicResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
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
- `minSecond`: The least size of the second pane.
- `semanticLabel`: The divider's name for a screen reader; "Resize" in the app's language when null.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `minFirst`: The least size of the first pane.

API: [ComicResizable](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
