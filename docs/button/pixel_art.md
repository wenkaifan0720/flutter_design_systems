# Button in Pixel

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/pixel_art.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/pixel_art.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/pixel_art.md) for an action that comes in a few variants.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Save a draft

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        PixelButton.primary(
          onPressed: saved ? null : () => setState(() => saved = true),
          child: Text(saved ? 'Draft saved' : 'Save draft'),
        ),
        PixelButton(
          onPressed: saved ? () => setState(() => saved = false) : null,
          child: const Text('Reset'),
        ),
      ],
    );
  }
}

void main() => runApp(
  const PixelApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: Called when the key is pressed; null turns it off.
- `child`: The label: usually a `Text`.
- `icon`: A glyph before the label: usually a `PixelIcon`.
- `onLongPress`: Called when the key is held.
- `isDestructiveAction`: Whether the action destroys something: the danger colour.
- `style`: Overrides for this key, over the theme's `buttonStyle`.

API: [PixelButton](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
