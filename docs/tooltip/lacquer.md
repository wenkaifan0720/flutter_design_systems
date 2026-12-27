# Tooltip in Art Deco

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/lacquer.md) for help with filling in a field.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Explain a bookmark

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => LacquerTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: LacquerButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: What it says.
- `child`: What it is the tooltip of.

API: [LacquerTooltip](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
