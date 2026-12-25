# Popover in Fluent 2

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md) for a hint that shows while pointing at a control.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) for a list of commands.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md) when the app needs an answer before anything else.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Read sharing details

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Popover(
    semanticLabel: 'Sharing details',
    trigger: (_, toggle) =>
        Fluent2Button(onPressed: toggle, child: Text('Sharing details')),
    content: const Text('Only invited people can read this file.'),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ReadSharingDetails()),
  ),
);
```

## Parameters

- `trigger`: Builds the control that opens the popover.
- `content`: Supplies the note inside the open panel.
- `semanticLabel`: Names the panel for assistive technology.
- `width`: Sets the preferred width of the open panel.
- `align`: Aligns the panel with its anchor.

API: [Fluent2Popover](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Popover-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Sharing details and activate it. Try Escape and a press outside the panel to dismiss it.
- **Screen readers.** The trigger names the subject. Read the note in the open panel, then return to the trigger.
- **Direction and type.** Near the edge of a phone’s screen, and with larger type, the note stays close to its trigger.
