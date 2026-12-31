# Popover: `NeumorphicPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`NeumorphicTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`showNeumorphicMenu`](menu.md) for a list of commands.
- [`NeumorphicDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`NeumorphicPopover(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required Widget Function(BuildContext, void Function()) trigger`: Builds the button, with a function that opens and closes the panel.
- `required Widget content`: The content of the panel.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the button where it opens; the opposite one when there is no space.
- `RawPopoverAlign align = RawPopoverAlign.start`: The side of the button that the panel keeps to.
- `double width = 288`: The width.

Has to be true: `width > 0`.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

`RawPopoverSide`: `below`, `above`, `start`, `end`

Used with it: [`NeumorphicButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicPopover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        NeumorphicButton(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}
```
