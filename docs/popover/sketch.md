# Popover in Sketch

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/sketch.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/sketch.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/sketch.md) when the app needs an answer before anything else.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Read sharing details

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        SketchButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the button, with a function that opens and closes the panel and whether it is open.
- `content`: Builds the content, with a function that closes the panel.
- `side`: The side of the button where it opens; the opposite one when there is no space.
- `width`: The width; null uses the style's, or else 280.
- `semanticLabel`: The name for a screen reader.

API: [SketchPopover](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
