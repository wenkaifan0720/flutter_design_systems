# Resizable panels in Retro Desktop

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/retro_desktop.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md) for one view at a time.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Resize the panes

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `second`: The pane at the end, or at the bottom.
- `axis`: Whether the panes are beside or below each other.
- `initialFraction`: How much of the space `first` has at the start, from 0 to 1.
- `minSecond`: The least width of `second`, or its least height.
- `onChanged`: Called with how much of the space `first` has.
- `semanticLabel`: The name of the bar for a screen reader; null takes one in the app's language.
- `focusNode`: The focus node of the bar; null creates one.
- `autofocus`: Whether the bar takes the focus when it first appears.
- `first`: The pane at the start, or at the top.
- `minFirst`: The least width of `first`, or its least height.

API: [RetroDesktopResizable](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
