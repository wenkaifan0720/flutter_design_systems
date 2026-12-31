# Popover: `PixelPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`PixelTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`PixelMenu`](menu.md) for a list of commands.
- [`PixelDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`PixelPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content.
- `String? semanticLabel`: The name for a screen reader.
- `int width = 150`: The width in art pixels; less in a narrow window.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`PixelButton`](button.md), [`PixelText`](drawn-in-pixels.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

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
```
