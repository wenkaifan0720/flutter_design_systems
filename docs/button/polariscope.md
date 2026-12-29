# Button in Polariscope

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/polariscope.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/polariscope.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/polariscope.md) for an action that comes in a few variants.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Save a draft

`PolariscopeButton.primary` prints its face in the key ink; a press loads the key where it is pressed, and the stress shows as interference colour.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      PolariscopeButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      PolariscopeButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the key is pressed; null turns it off (annealed: no stress).
- `child`: The label: usually a `Text`.
- `icon`: A glyph before the label: usually a `PolariscopeIcon`.
- `onLongPress`: Called when the key is held.
- `isDestructiveAction`: Whether the action destroys something: the danger ink.
- `small`: The compact size, for rows and bars.

API: [PolariscopeButton](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
