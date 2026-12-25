# Button in Fluent 2

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/fluent2.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/fluent2.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/fluent2.md) for an action that comes in a few variants.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Save a draft

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Button(
        appearance: Fluent2ButtonAppearance.primary,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      Fluent2Button(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The widget shown on the control.
- `onPressed`: Runs the action. Pass null to disable it.
- `appearance`: Applies the primary, secondary or another Fluent appearance.
- `shape`: Overrides the theme’s button shape.
- `size`: Selects the component’s size.
- `icon`: Adds an icon to the component.
- `iconPosition`: Places the icon before or after the label.
- `expand`: Allows the control to fill the available width.
- `semanticLabel`: Supplies an accessible name.
- `style`: Overrides the component’s themed appearance.
- `focusNode`: Supplies the FocusNode owned by the caller.
- `autofocus`: Requests keyboard focus when the control first appears.

API: [Fluent2Button](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Button-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves focus to an enabled button. Enter or Space activates it. A disabled action leaves the focus order.
- **Screen readers.** The button exposes its label, role and enabled state. The visible label changes when the draft is saved.
- **Direction and type.** The actions follow reading order in RTL. At larger text sizes they can wrap onto separate lines.
