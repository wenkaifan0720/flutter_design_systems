# Tag: `PixelBadge`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`PixelChip`](chips.md) for a filter people press.
- [`PixelBanner`](banner.md) for a state of the whole page.

## How it is made

`PixelBadge(…)`

- `String? label`: The label; null for a dot.
- `Widget? child`: What it is at the corner of; null for a badge by itself.
- `PixelBadgeTone tone = PixelBadgeTone.danger`: The colour.
- `PixelIconData? icon`: An icon before the label.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.

## Its pieces

`PixelBadgeTone`: `fill`, `neutral`, `success`, `warning`, `danger`, `info`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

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
```
