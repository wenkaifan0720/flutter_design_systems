# Hover card in Gloss

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/gloss.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/gloss.md) for something people open with a press.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Preview a file owner

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: GlossLink(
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
  const GlossApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The named link that anchors the preview.
- `content`: Supplies the profile information shown on hover.
- `width`: Maximum width of the preview.

API: [GlossHoverCard](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the name and press Enter to open the profile. Moving the pointer away dismisses the hover preview.
- **Screen readers.** Read the name, activate it, then read the profile below. Some looks intentionally omit the hover copy from the accessibility tree.
- **Direction and type.** The profile text follows the page direction and wraps at large type. Check the floating copy at phone width too.
