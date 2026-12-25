# Tooltip in Polariscope

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/polariscope.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/polariscope.md) for help with filling in a field.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Explain a bookmark

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;
  @override
  Widget build(BuildContext context) => PolariscopeTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: PolariscopeButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: The tip's words.
- `richMessage`: A tip with styled content, in place of `message`.
- `child`: What the tip explains: on hover, focus or a long press.

API: [PolariscopeTooltip](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
