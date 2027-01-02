# Tooltip in Mac OS 9

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/mac_os_9.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/mac_os_9.md) for help with filling in a field.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Explain a bookmark

It opens after 0.6 seconds, as a balloon that points at the control.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => MacOs9Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: MacOs9Button(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text, which a screen reader says too.
- `child`: The control.

API: [MacOs9Tooltip](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Tooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
