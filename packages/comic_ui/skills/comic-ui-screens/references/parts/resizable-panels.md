# Resizable panels: `ComicResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`ComicSheet`](side-sheet.md) for details that come and go.
- [`ComicTabBar`](tabs.md) for one view at a time.

## How it is made

`ComicResizable(…)`

- `required Widget first`: The first pane, at the start or at the top.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Whether the panes stand side by side or below each other.
- `double? fraction`: The first pane's share of the size, from 0 to 1; null keeps it inside, starting with `initialFraction`.
- `double initialFraction = .5`: The first pane's share at first, when `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share.
- `double minFirst = 0`: The least size of the first pane.
- `double minSecond = 0`: The least size of the second pane.
- `String? semanticLabel`: The divider's name for a screen reader; "Resize" in the app's language when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `fraction == null || (fraction >= 0 && fraction <= 1)`.

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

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
```
