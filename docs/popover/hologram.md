# Popover in Hologram

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/hologram.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hologram.md) when the app needs an answer before anything else.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read sharing details

Focus moves into the popover; Escape or a tap outside closes it and returns focus to its control.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => HologramButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, _) => const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the control that opens it, given its anchor: `anchor.toggle` opens and closes it.
- `content`: What it holds, given a way to close it.
- `semanticLabel`: What a screen reader calls it.
- `width`: Its widest; a narrow window takes it in.
- `style`: Overrides, over `HologramThemeData.popoverStyle`.

API: [HologramPopover](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
