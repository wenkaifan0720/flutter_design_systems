# Tooltip in Pixel

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/pixel_art.md) for help with filling in a field.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Explain a bookmark

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => PixelTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: PixelButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: Its text; a screen reader hears it with what it names.
- `child`: What it names.
- `richMessage`: What the plate shows instead of `message`: a `Text.rich`, say.

API: [PixelTooltip](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
