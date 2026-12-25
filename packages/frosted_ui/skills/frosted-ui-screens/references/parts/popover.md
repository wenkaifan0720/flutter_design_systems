# Popover: `FrostedPopover`

A popover attaches a short explanation or a small control to the object it describes. Keep the anchor visible so readers can recover their place.

## How it is made

`FrostedPopover(…)`

- `required Widget Function(BuildContext, MenuController, Widget?) builder`: Builds the trigger with the overlay controller.
- `required Widget content`: The note displayed in the popover.
- `Widget? child`: Handed to `builder` as it is, so it is not rebuilt with the control.
- `double width = 288`: The panel's width.
- `RawPopoverPlacement placement`: Which side of the control the panel prefers, and how far off.
- `String? semanticLabel`: Names the panel.
- `MenuController? controller`: Opens and closes it from outside; null makes its own.
- `ValueChanged<bool>? onOpenChanged`: Called as the panel opens (true) and closes (false).

Used with it: [`FrostedButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => FrostedPopover(
    semanticLabel: 'Sharing details',
    builder: (_, controller, child) => FrostedButton.glass(
      child: Text('Sharing details'),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
    content: const Text('Only invited people can read this file.'),
  );
}
```
