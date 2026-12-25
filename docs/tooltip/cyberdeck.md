# Tooltip in Cyberdeck

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/cyberdeck.md) for help with filling in a field.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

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

- `message`: Tooltip copy.
- `child`: Target widget.
- `style`: Overrides, over `CyberdeckThemeData.tagStyle`.

API: [CyberdeckTooltip](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
