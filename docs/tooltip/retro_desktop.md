# Tooltip in Retro Desktop

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/retro_desktop.md) for help with filling in a field.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Explain a bookmark

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopTooltip(
      message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
      child: RetroDesktopButton(
        Text(saved ? 'Remove bookmark' : 'Bookmark'),
        onPressed: () => setState(() => saved = !saved),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: Hint for the button in its current state.
- `child`: The control that owns the hint.
- `waitDuration`: Delay before the hint appears on hover.

API: [RetroDesktopTooltip](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
