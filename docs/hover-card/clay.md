# Hover card in Claymorphism

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/clay.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/clay.md) for something people open with a press.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Preview a file owner

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: ClayLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The widget that opens the card on hover or focus.
- `content`: What it holds.
- `width`: Its width.

API: [ClayHoverCard](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
