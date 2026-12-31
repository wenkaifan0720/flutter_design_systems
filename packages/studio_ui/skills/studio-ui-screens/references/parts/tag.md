# Tag: `StudioTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`StudioBadge`](badge.md) for a number.
- [`StudioChip`](chips.md) for a filter people press.
- [`StudioBanner`](banner.md) for a state of the whole page.

## How it is made

`StudioTag(label, …)`

- `Widget label`: Its text.
- `StudioTagTone tone = StudioTagTone.plain`: What it means, which gives it its colour and light.

## Its pieces

`StudioTagTone`: `plain`, `lit`, `danger`

Used with it: [`StudioButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        StudioButton(
          Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
