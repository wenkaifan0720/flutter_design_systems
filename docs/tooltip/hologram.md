# Tooltip in Hologram

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/hologram.md) for help with filling in a field.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Explain a bookmark

It shows on hover, on keyboard focus and on a long press, and Escape hides it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});

  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => HologramTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: HologramButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: What it says; a screen reader hears it with the control.
- `richMessage`: What it shows in place of the message.
- `child`: The control it explains.
- `style`: Overrides, over `HologramThemeData.tooltipStyle`.

API: [HologramTooltip](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
