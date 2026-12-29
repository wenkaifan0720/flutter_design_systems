# Popover in Material 3 Expressive

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/material_expressive.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/material_expressive.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material_expressive.md) when the app needs an answer before anything else.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read sharing details

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressivePopover(
    label: 'Sharing details',
    builder: (_, popover) => ExpressiveFilledButton(
      onPressed: popover.toggle,
      child: Text('Sharing details'),
    ),
    content: (_) => const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `builder`: Builds the control that opens the popover.
- `content`: Supplies the note inside the open panel.
- `label`: Names the panel for assistive technology.
- `position`: Places the popover relative to its anchor.

API: [ExpressivePopover](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressivePopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
