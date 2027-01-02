# Hover card: `MacOs9HoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`MacOs9Tooltip`](tooltip.md) for a few words about a control.
- [`MacOs9Popover`](popover.md) for something people open with a press.

## How it is made

`MacOs9HoverCard(…)`

- `required WidgetBuilder card`: Builds what stands in the balloon.
- `int width = 200`: How wide that is at most, in pixels of the design.
- `required Widget child`: What it is about.

Used with it: [`MacOs9Link`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9HoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: MacOs9Link(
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
