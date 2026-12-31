# Hover card: `NeumorphicHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`NeumorphicTooltip`](tooltip.md) for a few words about a control.
- [`NeumorphicPopover`](popover.md) for something people open with a press.

## How it is made

`NeumorphicHoverCard(…)`

- `required Widget child`: The widget that opens it.
- `required Widget content`: The content of the panel.
- `String? semanticLabel`: The name for a screen reader.
- `double width = 300`: The width.
- `Duration openDelay = const Duration(milliseconds: 600)`: How long the mouse has to be over `child` before the panel opens.

Has to be true: `width > 0`.

Used with it: [`NeumorphicLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeumorphicHoverCard(
        content: const Text('Design lead in Toronto.'),
        child: NeumorphicLink(
          child: Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
