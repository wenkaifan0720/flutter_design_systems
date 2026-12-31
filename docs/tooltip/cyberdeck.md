# Tooltip in Cyberpunk

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cyberdeck.md) for help with filling in a field.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Explain a bookmark

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CyberdeckTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: CyberdeckButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text.
- `child`: What it explains.
- `style`: Its style, over `CyberdeckThemeData.tooltipStyle`.

API: [CyberdeckTooltip](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
