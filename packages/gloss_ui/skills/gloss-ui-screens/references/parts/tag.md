# Tag: `GlossTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`GlossBadge`](badge.md) for a number.
- [`GlossChip`](chips.md) for a filter people press.
- [`GlossBanner`](banner.md) for a state of the whole page.

## How it is made

`GlossTag(label, …)`

- `Widget label`: Its text.
- `GlossTagTone tone = GlossTagTone.neutral`: Its colour.
- `Widget? icon`: An icon before the text; an `Icon` takes the tag's size and colour.

## Its pieces

`GlossTagTone`: `neutral`, `accent`, `danger`, `success`

Used with it: [`GlossButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        GlossButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
