# Tag: `MinimalTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`MinimalBadge`](badge.md) for a number.
- [`MinimalChip`](chips.md) for a filter people press.
- [`MinimalBanner`](banner.md) for a state of the whole page.

## How it is made

`MinimalTag(label, …)`

- `Widget label`: The label.
- `MinimalTone tone = MinimalTone.neutral`: What it means, which gives it its colour.
- `Widget? icon`: An icon before the label.
- `MinimalTone? dot`: The colour of a dot before the label; the tag itself is then grey, and `tone` and `icon` are ignored.

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTag(
          Text(published ? 'Published' : 'Draft'),
          dot: published ? MinimalTone.success : MinimalTone.neutral,
        ),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
