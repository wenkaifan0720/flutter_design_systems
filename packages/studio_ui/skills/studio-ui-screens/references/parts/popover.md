# Popover: `StudioPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`StudioTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`StudioMenu`](menu.md) for a list of commands.
- [`StudioDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`StudioPopover(…)`

- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the button, with a function to open and close the panel and whether it is open.
- `required Widget Function(BuildContext, void Function()) content`: Builds the content, with a function to close the panel.
- `double width = 320`: The largest width.
- `String? semanticLabel`: The name for a screen reader.
- `bool alignEnd = false`: Whether the panel stands at the end of the button instead of its start.

Used with it: [`StudioButton`](button.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:studio_ui/studio_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => StudioPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        StudioButton(Text('Sharing details'), onPressed: toggle),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
```
