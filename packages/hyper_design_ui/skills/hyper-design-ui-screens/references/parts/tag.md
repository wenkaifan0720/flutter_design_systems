# Tag: `HyperTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`HyperBadge`](badge.md) for a number.
- [`HyperChip`](chips.md) for a filter people press.
- [`HyperBanner`](banner.md) for a state of the whole page.

## How it is made

`HyperTag(…)`

- `required Widget label`: The label.
- `Widget? icon`: What is before the label, such as an icon.
- `HyperTone tone = HyperTone.neutral`: What it means; it decides the colour.

## Its pieces

`HyperTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`HyperButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? HyperTone.success : HyperTone.neutral,
        ),
        const SizedBox(height: 12),
        HyperButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
