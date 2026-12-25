# Popover in Cyberdeck

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cyberdeck.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/cyberdeck.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) when the app needs an answer before anything else.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `anchorBuilder`: Builds the anchor widget that opens the popover.
- `overlayBuilder`: Builds the content inside the cut popover panel.
- `controller`: Optional controller to open or close programmatically.
- `placement`: Placement relative to the anchor.
- `semanticLabel`: Semantic name for the popover surface.
- `style`: Overrides, over `CyberdeckThemeData.menuStyle`.

API: [CyberdeckPopover](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckPopover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
