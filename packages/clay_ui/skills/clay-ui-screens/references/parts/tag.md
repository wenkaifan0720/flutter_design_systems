# Tag: `ClayTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`ClayBadge`](badge.md) for a number.
- [`ClayChip`](chips.md) for a filter people press.
- [`ClayBanner`](banner.md) for a state of the whole page.

## How it is made

`ClayTag(label, …)`

- `Widget label`: The text, usually a `Text`.
- `ClayTagTone tone = ClayTagTone.neutral`: What it means, which decides its colour and mark.
- `Widget? icon`: An icon before the text.

## Its pieces

`ClayTagTone`: `neutral`, `accent`, `success`, `danger`

Used with it: [`ClayButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        ClayButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
