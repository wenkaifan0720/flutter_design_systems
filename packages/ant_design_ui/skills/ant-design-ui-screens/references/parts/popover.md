# Popover: `AntPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`AntTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`AntDropdown`](menu.md) for a list of commands.
- [`showAntModal`](dialog.md) when the app needs an answer before anything else.

## How it is made

`AntPopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor)? builder`: Builds the button.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content.
- `Widget? title`: The title.
- `String? semanticLabel`: The name for a screen reader, when the `title` isn't enough.
- `AntPlacement placement = AntPlacement.top`: The side of the button where it opens, or the other side without space there.
- `double width = 336`: The largest width.
- `bool arrow = true`: Whether it has an arrow to the button.

`AntPopover.hover(…)`: A popover that opens while the pointer is on `child` or it has the focus, such as a card about a person. Also takes `required Widget child`. Without `builder`, `semanticLabel`.

## Its pieces

`AntPlacement`: `top`, `topStart`, `topEnd`, `bottom`, `bottomStart`, `bottomEnd`, `start`, `startTop`, `startBottom`, `end`, `endTop`, `endBottom`

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`AntButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AntPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => AntButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
