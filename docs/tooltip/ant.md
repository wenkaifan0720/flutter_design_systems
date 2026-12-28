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

- `message`: The words; a screen reader says them too.
- `richMessage`: Other content, in place of the words.
- `placement`: Where it stands; across the control where there is no room.
- `hue`: Its colour; nearly black when null.
- `wait`: How long a pointer has to rest on the control.
- `child`: The control.

API: [AntTooltip](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
