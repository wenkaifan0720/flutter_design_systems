# Popover in Retro Desktop

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/retro_desktop.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/retro_desktop.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/retro_desktop.md) when the app needs an answer before anything else.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read sharing details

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `label`: The label on the built-in button.
- `content`: Builds the note in the open window.
- `semanticLabel`: Names the open popover.
- `width`: Sets the preferred width of the open panel.

API: [RetroDesktopPopover](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
