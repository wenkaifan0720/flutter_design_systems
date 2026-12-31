# Button in Fluent

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/fluent2.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/fluent2.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/fluent2.md) for an action that comes in a few variants.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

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

- `child`: The label.
- `onPressed`: Called when pressed; null disables it.
- `appearance`: How strongly it stands out.
- `shape`: The corners; when null, those of `style` or the theme, or else `Fluent2ButtonShape.rounded`.
- `size`: The size.
- `icon`: An icon beside the label.
- `iconPosition`: Whether `icon` is before or after the label.
- `expand`: Whether it fills the available width.
- `semanticLabel`: The name for a screen reader; `child` when null.
- `style`: Its style, over the theme's for its `appearance`.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [Fluent2Button](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Button-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its label, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
