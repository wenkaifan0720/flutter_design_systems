# Popover in Cyberpunk

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cyberdeck.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cyberdeck.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) when the app needs an answer before anything else.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read sharing details

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) => CyberdeckButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    overlayBuilder: (_, _) =>
        const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `anchorBuilder`: Builds the button that opens it.
- `overlayBuilder`: Builds what is in the panel.
- `controller`: Opens and closes it from outside.
- `placement`: Where it is beside the button.
- `semanticLabel`: The name for a screen reader.
- `style`: Its style, over `CyberdeckThemeData.popoverStyle` and `CyberdeckThemeData.menuStyle`.

API: [CyberdeckPopover](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and Tab stays inside. Escape or a press beside it closes it, and the focus goes back to the button.
- **Screen readers.** Begin the panel with a heading or a sentence that says what it is about.
- **Direction and type.** It takes the side of the button with room, and stays inside the screen.
