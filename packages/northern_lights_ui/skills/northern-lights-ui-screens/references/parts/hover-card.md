# Hover card: `AuroraHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`AuroraTooltip`](tooltip.md) for a few words about a control.
- [`AuroraPopover`](popover.md) for something people open with a press.

## How it is made

`AuroraHoverCard(…)`

- `required WidgetBuilder card`: Builds the card.
- `double width = 300`: The greatest width of the card.
- `required Widget child`: What the card is for.

Used with it: [`AuroraButton`](button.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: AuroraButton.text(
          onPressed: () => setState(() => showProfile = !showProfile),
          child: const Text('Mara Chen'),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```
