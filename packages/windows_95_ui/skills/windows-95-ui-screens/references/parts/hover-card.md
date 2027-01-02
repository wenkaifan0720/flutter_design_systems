# Hover card: `Win95HoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`Win95Tooltip`](tooltip.md) for a few words about a control.
- [`Win95Popover`](popover.md) for something people open with a press.

## How it is made

`Win95HoverCard(…)`

- `required WidgetBuilder card`: Builds what is in it.
- `int width = 200`: How wide it is at most, in pixels.
- `required Widget child`: What it is about.

Used with it: [`Win95Link`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95HoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: Win95Link(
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
