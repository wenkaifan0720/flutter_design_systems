# Tooltip in Adobe Spectrum

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/spectrum.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/spectrum.md) for help with filling in a field.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Explain a bookmark

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => SpectrumTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: SpectrumButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text of the tooltip.
- `richMessage`: Text with styles of its own, instead of `message`.
- `child`: The widget to explain. The tooltip shows when you point at it, give it the focus or press and hold it.

API: [SpectrumTooltip](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
