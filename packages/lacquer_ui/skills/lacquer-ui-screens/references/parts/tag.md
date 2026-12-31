# Tag: `LacquerTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`LacquerBadge`](badge.md) for a number.
- [`LacquerChip`](chips.md) for a filter people press.
- [`LacquerBanner`](banner.md) for a state of the whole page.

## How it is made

`LacquerTag(label, …)`

- `Widget label`: Its text.
- `LacquerTone tone = LacquerTone.neutral`: What it means, which decides its colour.
- `Widget? icon`: An icon before the label; a small diamond when null.

## Its pieces

`LacquerTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`LacquerButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? LacquerTone.success : LacquerTone.neutral,
        ),
        const SizedBox(height: 12),
        LacquerButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
