# Resizable panels: `RetroDesktopResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showRetroDesktopSheet`](side-sheet.md) for details that come and go.
- [`RetroDesktopTabBar`](tabs.md) for one view at a time.

## How it is made

`RetroDesktopResizable(…)`

- `required Widget first`: The pane at the start, or at the top.
- `required Widget second`: The pane at the end, or at the bottom.
- `Axis axis = Axis.horizontal`: Whether the panes are beside or below each other.
- `double initialFraction = .5`: How much of the space `first` has at the start, from 0 to 1.
- `double minFirst = 0`: The least width of `first`, or its least height.
- `double minSecond = 0`: The least width of `second`, or its least height.
- `ValueChanged<double>? onChanged`: Called with how much of the space `first` has.
- `String? semanticLabel`: The name of the bar for a screen reader; null takes one in the app's language.
- `FocusNode? focusNode`: The focus node of the bar; null creates one.
- `bool autofocus = false`: Whether the bar takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Resize the panes

Drag the divider between Files and Notes, or move the focus to it and use the arrow keys. What one pane loses, the other gets.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const RetroDesktopSurface(
      child: SizedBox(
        height: 140,
        child: RetroDesktopResizable(
          minFirst: 88,
          minSecond: 88,
          first: Center(child: Text('Files')),
          second: Center(child: Text('Notes')),
        ),
      ),
    ),
  );
}
```
