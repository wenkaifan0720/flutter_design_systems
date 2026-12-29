# Hover card in Studio

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/studio.md) for a few words about a control.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/studio.md) for something people open with a press.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Preview a file owner

Activate the owner link to open the profile with a keyboard or screen reader.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioHoverCard(
        content: (_) => const Text('Design lead in Toronto.'),
        child: StudioLink(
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
  const StudioApp(
    home: Center(child: PreviewOwner()),
  ),
);
```

## Parameters

- `child`: The named link that anchors the preview.
- `content`: Supplies the profile information shown on hover.
- `width`: Maximum width of the preview.

API: [StudioHoverCard](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioHoverCard-class.html)

## Shared behaviour

- **Keyboard and focus.** The card opens as the keyboard reaches the name, and the focus stays on the name. Escape closes it.
- **Screen readers.** A finger has no hover, and some design systems leave the card out for a screen reader. Put nothing in it that isn’t also on the page the name opens.
- **Direction and type.** The card takes the side with room and stays inside the screen.
