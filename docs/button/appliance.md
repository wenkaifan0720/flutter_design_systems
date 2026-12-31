# Button in Appliance

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/appliance.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/appliance.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/appliance.md) for an action that comes in a few variants.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Save a draft

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ApplianceButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The label: a `Text`, which can take two lines, or any widget.
- `onPressed`: Called when pressed; null disables the button.
- `icon`: An icon before the label.
- `style`: Its style, over `ApplianceThemeData.buttonStyle`, `ApplianceThemeData.filledButtonStyle` or `ApplianceThemeData.textButtonStyle`.
- `isDestructiveAction`: Whether the action destroys something, as deleting; the button is then in the danger colour.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [ApplianceButton](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its label, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
