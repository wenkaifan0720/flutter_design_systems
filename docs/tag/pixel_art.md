# Tag in Pixel

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/pixel_art.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/pixel_art.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/pixel_art.md) for a state of the whole page.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Label a draft

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});

  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelBadge(
          label: published ? 'Published' : 'Draft',
          tone: published ? PixelBadgeTone.success : PixelBadgeTone.neutral,
        ),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its word.
- `tone`: Its colour; neutral is the quiet key colour.
- `icon`: A glyph before the word.
- `child`: What it pins to, as a count; null for a tag alone.
- `style`: Overrides, over PixelThemeData.badgeStyle: backgroundColor its face, foregroundColor its word, sideColor its outline.

API: [PixelBadge](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelBadge-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
