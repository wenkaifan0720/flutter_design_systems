# Popover: `RetroDesktopPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`RetroDesktopTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`RetroDesktopMenuAnchor`](menu.md) for a list of commands.
- [`RetroDesktopDialog`](dialog.md) when the app needs an answer before anything else.

## How it is made

`RetroDesktopPopover(…)`

- `required WidgetBuilder content`: Builds what is in the panel.
- `Widget? label`: The label of the button; null with an `anchorBuilder`.
- `Widget? icon`: The icon of the button.
- `Widget Function(BuildContext, void Function(), bool)? anchorBuilder`: Builds a button of your own; call `toggle` when it is pressed.
- `double width = 280`: The greatest width of the panel.
- `RawPopoverAlign align = RawPopoverAlign.start`: The side of the button that the panel keeps to.
- `String? semanticLabel`: The name of the panel for a screen reader; null reads the `label`.

Has to be true: `label != null || anchorBuilder != null`.

## Its pieces

`RawPopoverAlign`: `start`, `center`, `end`

Used with it: [`RetroDesktopSurface`](page.md).

## Read sharing details

Open Sharing details to see who can read the file. Close it, then open it again with the keyboard.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopPopover(
      label: Text('Sharing details'),
      semanticLabel: 'Sharing details',
      content: (_) => const Text('Only invited people can read this file.'),
    ),
  );
}
```
