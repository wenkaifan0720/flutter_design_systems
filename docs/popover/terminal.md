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

- `anchorBuilder`: Builds the button that opens it; call the anchor's `toggle` when it is pressed.
- `builder`: Builds what is in the frame.
- `title`: The title in the frame.

API: [TermPopover](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
