# Popover: `BrutalPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`BrutalTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`BrutalMenu`](menu.md) for a list of commands.
- [`BrutalDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`BrutalPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function that opens and closes the box and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content, with a function that closes the box.
- `double width = 320`: The greatest width.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether the box lines up with the end of the button instead of its start.

Used with it: [`BrutalButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => BrutalPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        BrutalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
