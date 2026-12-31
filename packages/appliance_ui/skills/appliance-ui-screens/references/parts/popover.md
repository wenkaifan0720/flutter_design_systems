# Popover: `AppliancePopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`ApplianceTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`ApplianceMenu`](menu.md) for a list of commands.
- [`ApplianceDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`AppliancePopover(…)`

- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button; `anchor.toggle` opens and closes the popover.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content; `close` closes the popover.
- `String? semanticLabel`: The name for a screen reader.
- `double width = 300`: The width.
- `bool alignEnd = false`: Whether it lines up with the end of the button instead of its start, as for a button at the end of a page.

## Its pieces

`RawOverlayAnchor(…)`: What `RawPopover.anchorBuilder` gets to open and close the popover.

- `required MenuController controller`: The popover's controller.
- `required bool isOpen`: Whether the popover is open; false as soon as it begins to close.
- `required VoidCallback open`: Opens it.
- `required VoidCallback close`: Closes it.
- `required VoidCallback toggle`: Opens or closes it.

Used with it: [`ApplianceButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => AppliancePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => ApplianceButton(
      onPressed: anchor.toggle,
      child: Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
