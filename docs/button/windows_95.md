# Button in Windows 95

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/windows_95.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/windows_95.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/windows_95.md) for an action that comes in a few variants.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Save a draft

The default button has a black frame and answers Enter. Alt and the underlined letter press a button whose label is a `Win95AccessText`. A tool button is flat, and stays pressed with `isSelected`.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Button(
        isDefault: true,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      Win95Button(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when it is pressed; null disables it.
- `child`: The text.
- `icon`: An icon before the text, 16 pixels wide and high.
- `isDefault`: Whether Enter presses it from anywhere in its `Win95Window` or `Win95Dialog`.
- `onLongPress`: Called when it is held.
- `semanticLabel`: The name for a screen reader, in place of the text.

API: [Win95Button](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Button-class.html)

## Parameters of Win95ToolButton

- `icon`: A picture, 16 pixels large.
- `onPressed`: Called when it is pressed; null disables it.
- `isSelected`: Whether it is switched on; null for a command that can't be.
- `semanticLabel`: The name for a screen reader; null uses the `child`.
- `child`: Its label, usually a `Text`.

API: [Win95ToolButton](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95ToolButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its label, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
