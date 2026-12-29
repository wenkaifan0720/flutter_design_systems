# Tooltip in WeUI

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/weui.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/weui.md) for help with filling in a field.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Explain a bookmark

```dart
import 'package:we_design_ui/we_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => WeTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: WeButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The words; a screen reader reads them too.
- `richMessage`: What is shown in place of `message`: words in several styles, a key.
- `child`: What it is about.

API: [WeTooltip](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
