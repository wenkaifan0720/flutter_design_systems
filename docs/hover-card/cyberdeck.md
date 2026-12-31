# Hover card in Cyberpunk

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/cyberdeck.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/cyberdeck.md) for something people open with a press.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Preview a file owner

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckHoverCard(
        content: const Text('Design lead in Toronto.'),
        child: CyberdeckLink(
          label: Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: What opens it.
- `content`: What is on the card.
- `placement`: Where it is beside `child`.
- `style`: Its style, over `CyberdeckThemeData.popoverStyle` and `CyberdeckThemeData.menuStyle`, as `CyberdeckPopover.style`.

API: [CyberdeckHoverCard](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
