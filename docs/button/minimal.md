# Button in Minimal

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/minimal.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/minimal.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/minimal.md) for an action that comes in a few variants.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Save a draft

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      MinimalButton(
        variant: MinimalButtonVariant.secondary,
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `child`: The label, usually a `Text`.
- `onPressed`: Called when pressed; null disables the button.
- `variant`: What the button is for.
- `size`: Its height.
- `icon`: An icon before the label.
- `expand`: Whether it fills the width, up to `MinimalLayout.controlMax` on a window wider than a phone.
- `busy`: Whether its action is running: it shows a spinner and can't be pressed.
- `style`: Its style, over the theme's for its `variant`, such as `MinimalComponentThemes.primaryButton`.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [MinimalButton](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
