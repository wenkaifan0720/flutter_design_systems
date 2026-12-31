# Tooltip in IBM Carbon

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/carbon.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/carbon.md) for help with filling in a field.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Explain a bookmark

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CarbonTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: CarbonButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The text.
- `child`: What the tooltip is about.
- `content`: What it shows in place of `message`, such as a text with a shortcut.
- `style`: Its style, over `CarbonThemeData.tooltipStyle`.

API: [CarbonTooltip](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** The hint shows as well when the keyboard reaches the button. Escape hides it.
- **Screen readers.** The hint is read with the button. One that only repeats the button’s name is read once.
- **Direction and type.** It takes the side of the button with room.
