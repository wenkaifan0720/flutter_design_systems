# Button in Mac OS 9

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/mac_os_9.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/mac_os_9.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/mac_os_9.md) for an action that comes in a few variants.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Save a draft

The default button has a ring and answers Return; the cancel button answers Escape. A bevel button stays pressed with `isSelected`.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        isDefault: true,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      MacOs9Button(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when it is pressed; null disables it.
- `child`: The text.
- `icon`: A picture before the text, 16 pixels large.
- `isDefault`: Whether Return presses it from anywhere in its dialog.
- `isCancel`: Whether Escape presses it from anywhere in its dialog.
- `onLongPress`: Called when it is held.
- `semanticLabel`: The name for a screen reader, in place of the text.

API: [MacOs9Button](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Button-class.html)

## Parameters of MacOs9BevelButton

- `onPressed`: Called when it is pressed; null disables it.
- `child`: A picture or a short text.
- `isSelected`: Whether it is down, for a button that stays so; null for one that doesn't.
- `semanticLabel`: The name for a screen reader, in place of the text.

API: [MacOs9BevelButton](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9BevelButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its label, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
