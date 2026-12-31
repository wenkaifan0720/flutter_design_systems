# Popover: `SketchPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`SketchTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`SketchMenu`](menu.md) for a list of commands.
- [`SketchDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`SketchPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function that opens and closes the panel and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content, with a function that closes the panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button where it opens; the opposite one when there is no space.
- `bool alignEnd = false`: Whether the panel is at the end of the button instead of its start.
- `double? width`: The width; null uses the style's, or else 280.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`SketchButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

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
```
