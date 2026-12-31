# Hover card: `KeycapHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`KeycapTooltip`](tooltip.md) for a few words about a control.
- [`KeycapPopover`](popover.md) for something people open with a press.

## How it is made

`KeycapHoverCard(…)`

- `required Widget child`: The widget that opens it.
- `required WidgetBuilder card`: Builds the content of the panel.
- `double width = 280`: The width.
- `MenuController? controller`: Opens and closes the card, as with a tap on a phone; null creates one.

Used with it: [`KeycapLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: KeycapLink(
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
