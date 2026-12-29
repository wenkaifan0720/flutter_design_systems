# Tooltip in HyperOS

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hyper.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hyper.md) for help with filling in a field.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Explain a bookmark

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => HyperTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: HyperButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text of the tooltip.
- `richMessage`: Text with styles of its own, instead of `message`.
- `child`: The widget to explain. The tooltip shows when you point at it, give it the focus or press and hold it.
- `style`: The background, the text style, the corners and the padding of the tooltip.

API: [HyperTooltip](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
