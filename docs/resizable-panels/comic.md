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

- `first`: The pane before the rule.
- `second`: The pane after the rule.
- `axis`: Chooses the horizontal or vertical axis.
- `fraction`: first's share, when the caller holds it.
- `initialFraction`: first's share to begin with, when the widget holds it.
- `onChanged`: Told the new share as the rule moves.
- `minSecond`: The minimum extent of the second pane.
- `semanticLabel`: What a screen reader calls the rule.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.
- `minFirst`: The minimum extent of the first pane.

API: [ComicResizable](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicResizable-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the divider and use Left or Right to adjust it. Enter collapses the first pane and restores it on a second press.
- **Screen readers.** Inspect the divider’s adjustable value. Move it and read the new position, then read the labels in both panes.
- **Direction and type.** In RTL the first pane begins on the right. At phone width and larger type, try the minimum width on each side.
