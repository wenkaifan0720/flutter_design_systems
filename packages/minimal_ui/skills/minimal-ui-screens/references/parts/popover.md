# Popover: `MinimalPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`MinimalTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`MinimalMenu`](menu.md) for a list of commands.
- [`MinimalDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`MinimalPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) anchor`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds what the card holds; `close` closes it.
- `MinimalSide side = MinimalSide.bottom`: The side of the button where the card opens.
- `RawPopoverAlign align = RawPopoverAlign.start`: How the card lines up with the button.
- `double width = 280`: The width of the card.
- `String? semanticLabel`: The name of the card for a screen reader.

## Its pieces

`MinimalSide`: `top`, `bottom`, `start`, `end`

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`MinimalButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, toggle, open) =>
        MinimalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
