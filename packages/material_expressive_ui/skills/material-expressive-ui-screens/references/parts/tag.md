# Tag: `ExpressiveTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`ExpressiveBadge`](badge.md) for a number.
- [`ExpressiveChip`](chips.md) for a filter people press.
- [`ExpressiveBanner`](banner.md) for a state of the whole page.

## How it is made

`ExpressiveTag(label, …)`

- `Widget label`: The label.
- `ExpressiveTone tone = ExpressiveTone.neutral`: Its colour.
- `Widget? icon`: An icon before the label.

## Its pieces

`ExpressiveTone`: `neutral`, `primary`, `error`, `success`, `warning`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ExpressiveTone.success : ExpressiveTone.neutral,
        ),
        const SizedBox(height: 12),
        ExpressiveOutlinedButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
