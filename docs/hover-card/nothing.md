# Hover card in Nothing OS

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/nothing.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/nothing.md) for something people open with a press.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Preview a file owner

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: NothingButton.text(
          onPressed: () => setState(() => showProfile = !showProfile),
          child: const Text('Mara Chen'),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `card`: Builds the content of the card.
- `child`: The widget that opens the card when you point at it or give it the focus.
- `width`: The width of the card.

API: [NothingHoverCard](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
