# Tag: `KeycapTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`KeycapBadge`](badge.md) for a number.
- [`KeycapChip`](chips.md) for a filter people press.
- [`KeycapBanner`](banner.md) for a state of the whole page.

## How it is made

`KeycapTag(label, …)`

- `Widget label`: The text, usually a `Text`.
- `KeycapTone? tone`: What it means, which decides the colour of its text; null uses the usual text colour.
- `Widget? icon`: An icon before the text; null shows one only for a warning.

## Its pieces

`KeycapTone`: `info`, `success`, `warning`, `danger`

Used with it: [`KeycapButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? KeycapTone.success : null,
        ),
        const SizedBox(height: 12),
        KeycapButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
