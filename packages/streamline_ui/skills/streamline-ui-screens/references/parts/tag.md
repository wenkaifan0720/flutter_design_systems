# Tag: `StreamlineTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`StreamlineBadge`](badge.md) for a number.
- [`StreamlineChip`](chips.md) for a filter people press.
- [`StreamlineBanner`](banner.md) for a state of the whole page.

## How it is made

`StreamlineTag(…)`

- `required String label`: Its text.
- `StreamlineTone tone = StreamlineTone.neutral`: The colour of its light; a neutral tag has none.
- `Widget? icon`: An icon before the text in the colour of `tone`, in place of the light.
- `VoidCallback? onDeleted`: Called by the button that removes it; null shows no button.

## Its pieces

`StreamlineTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`StreamlineButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineTag(
          label: published ? 'Published' : 'Draft',
          tone: published ? StreamlineTone.success : StreamlineTone.neutral,
        ),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
