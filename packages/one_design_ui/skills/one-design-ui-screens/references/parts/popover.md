# Popover: `OnePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`OneTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`OneMenu`](menu.md) for a list of commands.
- [`showOneDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`OnePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds what is on it.
- `String? semanticLabel`: The name for a screen reader.
- `double width = 320`: Its greatest width.
- `RawPopoverAlign align = RawPopoverAlign.start`: Whether it lines up with the start, the middle or the end of the button.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`OneButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => OnePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => OneButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
