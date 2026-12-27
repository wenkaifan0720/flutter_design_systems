# Tooltip in Material 3 Expressive

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/material_expressive.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material_expressive.md) for help with filling in a field.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Explain a bookmark

Tab focuses Bookmark and exposes its hint to a screen reader. Hover or long-press to see the tooltip bubble.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => ExpressiveTooltip.plain(
    message: Text(saved ? 'Remove from Saved files' : 'Keep in Saved files'),
    child: ExpressiveFilledButton(
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: Hint for the button in its current state.
- `child`: The control that owns the hint.
- `position`: Preferred position relative to the control.

API: [ExpressiveTooltip](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
