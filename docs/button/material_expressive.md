# Button in Material 3 Expressive

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/material_expressive.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/material_expressive.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/material_expressive.md) for an action that comes in a few variants.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Save a draft

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveFilledButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ExpressiveOutlinedButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Runs the action. Pass null to disable it.
- `shape`: Selects the button shape.
- `size`: Selects the button’s size class.
- `style`: Overrides the component’s themed appearance.
- `busy`: Suppresses activation while the action is in progress.
- `icon`: Adds an icon to the component.
- `leading`: Places a widget before the label.
- `trailingIcon`: Adds an icon after the label.
- `child`: Replaces the default button contents.
- `expand`: Allows the control to fill the available width.
- `semanticLabel`: Supplies an accessible name.
- `focusNode`: Supplies the FocusNode owned by the caller.
- `autofocus`: Requests keyboard focus when the control first appears.

API: [ExpressiveFilledButton](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveFilledButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
