# Tag: `FrostedTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`FrostedBadge`](badge.md) for a number.
- [`FrostedChip`](chips.md) for a filter people press.
- [`FrostedBanner`](banner.md) for a state of the whole page.

## How it is made

`FrostedTag(label, …)`

- `Widget label`: The visible tag text.
- `Widget? icon`: Adds an icon to the tag.
- `FrostedTone tone = FrostedTone.quiet`: Sets the semantic colour treatment.
- `FrostedTagVariant variant = FrostedTagVariant.wash`: Selects the tag’s visual treatment.
- `String? figure`: Figures after the text, in the display style at 14.
- `String? lead`: Figures before the text, in the display style at 14.

## Its pieces

`FrostedTagVariant`: `wash`, `glass`

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`

Used with it: [`FrostedButton`](button.md).

## Label a draft

The item starts as Draft. Publish it to change its tag, then return it to Draft.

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
