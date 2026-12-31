# Hover card: `PolariscopeHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`PolariscopeTooltip`](tooltip.md) for a few words about a control.
- [`PolariscopePopover`](popover.md) for something people open with a press.

## How it is made

`PolariscopeHoverCard(…)`

- `required WidgetBuilder card`: Builds the content of the card.
- `required Widget child`: The widget that the card is about.
- `double width = 300`: The greatest width.

Used with it: [`PolariscopeButton`](button.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Press her name to read the same on the page.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: PolariscopeButton.text(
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
