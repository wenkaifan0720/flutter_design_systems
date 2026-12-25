# Tooltip in Fluent 2

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/fluent2.md) for help with filling in a field.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Explain a bookmark

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Fluent2Tooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: Fluent2Button(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: Hint for the button in its current state.
- `child`: The control that owns the hint.
- `position`: Preferred position relative to the control.
- `withArrow`: Draws the pointer toward the control.

API: [Fluent2Tooltip](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Tooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
