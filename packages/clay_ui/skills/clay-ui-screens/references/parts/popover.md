# Popover: `ClayPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ClayTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ClayMenu`](menu.md) for a list of commands.
- [`ClayDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`ClayPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function that opens and closes the panel.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content, with a function that closes the panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button where it opens; the opposite one when there is no space.
- `bool alignEnd = false`: Whether the panel is at the end of the button instead of its start.
- `double width = 280`: The width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`ClayButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ClayPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        ClayButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
