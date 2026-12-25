# Tooltip in Material (Flutter)

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material.md) for help with filling in a field.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Explain a bookmark

```dart
import 'package:material_ui/material_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: OutlinedButton.icon(
      onPressed: () => setState(() => saved = !saved),
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
      label: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: BookmarkHint())),
  ),
);
```

## Parameters

- `message`: The text shown on hover, focus or a long press.
- `child`: The widget the tip explains.
- `waitDuration`: How long the pointer rests before the tip shows.
- `showDuration`: How long the tip stays after a long press.
- `triggerMode`: Whether a long press or a tap shows the tip on a touch screen.

API: [Tooltip](https://pub.dev/documentation/material_ui/latest/material_ui/Tooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
