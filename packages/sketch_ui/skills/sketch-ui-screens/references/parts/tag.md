# Tag: `SketchTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`SketchBadge`](badge.md) for a number.
- [`SketchChip`](chips.md) for a filter people press.
- [`SketchBanner`](banner.md) for a state of the whole page.

## How it is made

`SketchTag(…)`

- `required Widget label`: The text, on one line.
- `SketchTone tone = SketchTone.neutral`: What it means, which decides its colour and mark.
- `Widget? icon`: An icon before the text, in place of the mark of `tone`.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Its pieces

`SketchTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`SketchButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? SketchTone.success : SketchTone.neutral,
        ),
        const SizedBox(height: 12),
        SketchButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
