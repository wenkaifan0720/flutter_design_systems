# Tooltip in Liquid Glass

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/liquid_glass.md) for a note that has to be read, or that holds a control.
- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/liquid_glass.md) for help with filling in a field.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Explain a bookmark

Under Phone it never opens: an iPhone has no pointer to rest on a control. Choose Desktop to see it, a moment after the pointer rests on the button or when the keyboard reaches it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});

  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => GlassTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: GlassButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: BookmarkHint()),
  ),
);
```

## Parameters

- `message`: What it says: a few words, wrapped past 300 points.
- `child`: The control it tells of.
- `enabled`: Whether the control is on; when not, it shows nothing, and a screen reader still hears `message`.

API: [GlassTooltip](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTooltip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the button to try its focus hint. Enter or Space toggles the bookmark.
- **Screen readers.** The button has a visible action name. Read its hint and the changed name after activation.
- **Direction and type.** The hint follows its anchor. Compare the available space around the button in RTL and at 200% text.
