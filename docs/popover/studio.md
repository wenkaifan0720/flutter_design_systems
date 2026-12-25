# Popover in Studio

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/studio.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/studio.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/studio.md) when the app needs an answer before anything else.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Read sharing details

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

void main() => runApp(
  const StudioApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the control that opens the popover.
- `content`: Supplies the note inside the open panel.
- `semanticLabel`: Names the panel for assistive technology.
- `width`: Sets the preferred width of the open panel.

API: [StudioPopover](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
