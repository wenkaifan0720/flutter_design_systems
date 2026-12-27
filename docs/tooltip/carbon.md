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

- `message`: What it says: what a screen reader hears, and what the note shows unless `content` is given.
- `child`: What it is the tooltip of.
- `content`: What the note shows instead of `message` (a `Text` takes the small body text style): rich text, or a label with a keyboard shortcut beside it.
- `style`: Overrides, over `CarbonThemeData.tooltipStyle`: the note's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its padding (`RawStyle.padding`), its size (288 wide at most of its own, as Carbon's) and its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`).

API: [CarbonTooltip](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
