# Tag: `CivicTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`CivicBadge`](badge.md) for a number.
- [`CivicChip`](chips.md) for a filter people press.
- [`CivicNotificationBanner`](banner.md) for a state of the whole page.

## How it is made

`CivicTag(…)`

- `required Widget label`: The label.
- `CivicTone tone = CivicTone.neutral`: What the colour means.

## Its pieces

`CivicTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`CivicButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CivicTone.success : CivicTone.neutral,
        ),
        const SizedBox(height: 12),
        CivicButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
