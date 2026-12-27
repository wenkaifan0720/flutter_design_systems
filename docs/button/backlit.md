# Button in Backlit

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/backlit.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/backlit.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/backlit.md) for an action that comes in a few variants.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Save a draft

`BacklitButton.primary` glows and is the main action of a page; `BacklitButton.text` shows no panel at rest.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    spacing: 24,
    runSpacing: 24,
    children: [
      BacklitButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      BacklitButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when it is pressed; null turns it off.
- `child`: The label: usually a `Text`.
- `icon`: An icon before the label: usually a `BacklitIcon`.
- `onLongPress`: Called when it is held.
- `isDestructiveAction`: Whether the action destroys something: red words.
- `loading`: Whether work goes on: a light runs round its edge, and it takes no press.
- `semanticLabel`: What a screen reader hears in place of the label.

API: [BacklitButton](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves focus to an enabled button. Enter or Space activates it. A disabled action leaves the focus order.
- **Screen readers.** The button exposes its label, role and enabled state. The visible label changes when the draft is saved.
- **Direction and type.** The actions follow reading order in RTL. At larger text sizes they can wrap onto separate lines.
