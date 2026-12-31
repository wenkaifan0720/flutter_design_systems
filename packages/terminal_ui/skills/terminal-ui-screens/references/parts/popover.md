# Popover: `TermPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`TermTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`TermMenu`](menu.md) for a list of commands.
- [`TermDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`TermPopover(…)`

- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the button that opens it; call the anchor's `toggle` when it is pressed.
- `required WidgetBuilder builder`: Builds what is in the frame.
- `Widget? title`: The title in the frame.
- `int cols = 36`: Its greatest width, in cells.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.
- `String? semanticLabel`: The name for a screen reader; null reads the `title`.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`TermButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => TermPopover(
    title: Text('Sharing details'),
    anchorBuilder: (_, anchor) =>
        TermButton(label: Text('Sharing details'), onPressed: anchor.toggle),
    builder: (_) => const Text('Only invited people can read this file.'),
  );
}
```
