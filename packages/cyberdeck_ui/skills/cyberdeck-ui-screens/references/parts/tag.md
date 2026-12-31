# Tag: `CyberdeckTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`CyberdeckBadge`](badge.md) for a number.
- [`CyberdeckChip`](chips.md) for a filter people press.
- [`CyberdeckBanner`](banner.md) for a state of the whole page.

## How it is made

`CyberdeckTag(…)`

- `required Widget label`: The text.
- `CyberdeckTagTone tone = CyberdeckTagTone.neutral`: What it means.

## Its pieces

`CyberdeckTagTone`: `neutral`, `info`, `success`, `warning`, `danger`, `fill`

Used with it: [`CyberdeckButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CyberdeckTagTone.success : CyberdeckTagTone.neutral,
        ),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
