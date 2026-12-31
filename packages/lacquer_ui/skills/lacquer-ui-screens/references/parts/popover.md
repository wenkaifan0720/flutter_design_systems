# Popover: `LacquerPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`LacquerTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`LacquerMenu`](menu.md) for a list of commands.
- [`LacquerDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`LacquerPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button it opens on, when there is room.
- `double width = 280`: Its width.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether it lines up with the button's end, as for one at the end of a page.

## Its pieces

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`LacquerButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        LacquerButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
