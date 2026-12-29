# Button in Streamline

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/streamline.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/streamline.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/streamline.md) for an action that comes in a few variants.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Save a draft

`StreamlineButton.primary` is a catalin key in the accent; `.chrome` a mirror chrome key; `.text` a flush plate. A press travels the key into its bezel.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      StreamlineButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the key is pressed; null turns it off.
- `child`: The legend: usually a `Text`.
- `icon`: A glyph before the legend: usually a `StreamlineIcon`.
- `onLongPress`: Called when the key is held.
- `isDestructiveAction`: Whether the action destroys something: the key's legend in the stop red.
- `small`: The compact size, for rows and bars.

API: [StreamlineButton](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
