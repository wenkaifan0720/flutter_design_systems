# Popover in Comic

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/comic.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/comic.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/comic.md) when the app needs an answer before anything else.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Read sharing details

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) =>
        ComicButton(onPressed: anchor.toggle, child: Text('Sharing details')),
    builder: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `anchorBuilder`: Builds the control that opens the popover.
- `builder`: Supplies the note inside the open panel.
- `semanticLabel`: Names the panel for assistive technology.
- `width`: Sets the preferred width of the open panel.
- `align`: Aligns the panel with its anchor.

API: [ComicPopover](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
