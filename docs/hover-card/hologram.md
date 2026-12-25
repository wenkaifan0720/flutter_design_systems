# Hover card in Hologram

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/hologram.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for something people open with a press.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Preview a file owner

The card opens on hover or keyboard focus and is a preview only: everything in it is also on the page it links to.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: HologramLink(
          const Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `card`: Builds what the card shows.
- `child`: What it is about: a link or a name.
- `width`: Its widest.
- `style`: Overrides, as `HologramPopover.style`.

API: [HologramHoverCard](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
