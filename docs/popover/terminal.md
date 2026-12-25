# Popover in Terminal

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/terminal.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/terminal.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/terminal.md) when the app needs an answer before anything else.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Read sharing details

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => TermPopover(
    title: Text('Sharing details'),
    anchorBuilder: (_, anchor) =>
        TermButton(label: Text('Sharing details'), onPressed: anchor.toggle),
    builder: (_) => const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `anchorBuilder`: Builds the trigger for the panel.
- `builder`: Builds the note inside the panel.
- `title`: Heading of the anchored pane.

API: [TermPopover](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
