# Popover in Pixel

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/pixel_art.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/pixel_art.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/pixel_art.md) when the app needs an answer before anything else.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read sharing details

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => PixelPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => PixelButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const PixelText('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Draws the key that opens it.
- `content`: What it holds; `close` puts it away.
- `semanticLabel`: Its name, for a screen reader.
- `width`: Its width, in art pixels; a narrow screen takes it in.
- `style`: Overrides for the window, over the theme's `popoverStyle`.

API: [PixelPopover](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
