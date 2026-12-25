# Tooltip in Studio

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/studio.md) for help with filling in a field.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Explain a bookmark

```dart
import 'package:studio_ui/studio_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => StudioTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: StudioButton(
      Text(saved ? 'Remove bookmark' : 'Bookmark'),
      onPressed: () => setState(() => saved = !saved),
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: Hint for the button in its current state.
- `child`: The control that owns the hint.

API: [StudioTooltip](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
