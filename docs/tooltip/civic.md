# Tooltip in Civic

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/civic.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/civic.md) for help with filling in a field.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Explain a bookmark

The tip opens on hover, on a long press and while the button has the keyboard focus; the button’s own label says what it does.

```dart
import 'package:civic_ui/civic_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicTooltip(
        message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => saved = !saved),
          child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
        ),
      ),
      Text(saved ? 'In Saved files' : 'Not saved'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: What the tip says.
- `child`: What the tip belongs to.
- `side`: Which side of it the tip opens on.
- `triggerMode`: What opens the tip on a touch screen.
- `excludeFromSemantics`: Leaves the tip out for a screen reader, where the control already says it.

API: [CivicTooltip](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
