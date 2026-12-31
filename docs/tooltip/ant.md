# Tooltip in Ant Design

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ant.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/ant.md) for help with filling in a field.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Explain a bookmark

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => AntTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: AntButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text, which a screen reader says too.
- `richMessage`: Shown instead of `message`.
- `placement`: The side of the control where it opens, or the other side without space there.
- `hue`: The colour; dark when null.
- `wait`: How long the pointer must stay on the control.
- `child`: The control.

API: [AntTooltip](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
