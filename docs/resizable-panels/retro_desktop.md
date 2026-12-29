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

- `second`: The panes, start then end (or top then bottom).
- `axis`: Which way they are laid out.
- `initialFraction`: Where the bar starts, 0 to 1.
- `minSecond`: The minimum extent of the second pane.
- `onChanged`: Reports where the bar moved to.
- `semanticLabel`: The bar's name for a screen reader.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Whether the bar takes the focus when it first appears and nothing else has it.
- `first`: The pane on the reading-start side.
- `minFirst`: The minimum extent of the first pane.

API: [RetroDesktopResizable](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
