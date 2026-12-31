# Tag: `FrostedTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`FrostedBadge`](badge.md) for a number.
- [`FrostedChip`](chips.md) for a filter people press.
- [`FrostedBanner`](banner.md) for a state of the whole page.

## How it is made

`FrostedTag(label, …)`

- `Widget label`: The label.
- `Widget? icon`: The icon before the label; null for none.
- `FrostedTone tone = FrostedTone.quiet`: What it means, which gives the colour.
- `FrostedTagVariant variant = FrostedTagVariant.wash`: Its surface.
- `String? figure`: The number after the label.
- `String? lead`: The number before the label.

## Its pieces

`FrostedTagVariant`: `wash`, `glass`

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`

Used with it: [`FrostedButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        FrostedButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
