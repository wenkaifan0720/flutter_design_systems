# Popover: `CarbonPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`CarbonTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`CarbonMenu`](menu.md) for a list of commands.
- [`CarbonDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`CarbonPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button it opens on, when there is room.
- `RawPopoverAlign align = RawPopoverAlign.center`: How it is aligned with the button.
- `double? width`: Its width; null uses the style's, or as much as the content needs, up to 368.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`CarbonButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        CarbonButton(onPressed: toggle, child: const Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
