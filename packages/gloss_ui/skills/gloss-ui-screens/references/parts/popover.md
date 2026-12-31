# Popover: `GlossPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`GlossTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`GlossMenu`](menu.md) for a list of commands.
- [`GlossDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`GlossPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button that opens it.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content; `close` closes the popover.
- `RawPopoverSide side = RawPopoverSide.below`: The side it prefers.
- `double width = 280`: Its width.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether it lines up with the button's end, as for one at the end of a page.

## Its pieces

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`GlossButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => GlossPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        GlossButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
