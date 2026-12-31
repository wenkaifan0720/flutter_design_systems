# Tag: `TermTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`TermBadge`](badge.md) for a number.
- [`TermChip`](chips.md) for a filter people press.
- [`TermBanner`](banner.md) for a state of the whole page.

## How it is made

`TermTag(…)`

- `required Widget label`: Its text.
- `TermTone tone = TermTone.neutral`: What it means, which sets its colour and the character before the text.
- `VoidCallback? onDeleted`: Called when its remove button is pressed; null shows none.
- `bool focused = false`: Whether it has the keyboard's focus, as in a `TermTagInput`.

## Its pieces

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTag(label: Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        TermButton(
          label: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
