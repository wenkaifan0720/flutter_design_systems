# Tag: `WeTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`WeBadge`](badge.md) for a number.
- [`WeChip`](chips.md) for a filter people press.
- [`WeBanner`](banner.md) for a state of the whole page.

## How it is made

`WeTag(…)`

- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `WeTone tone = WeTone.neutral`: The meaning, which sets the colour.

## Its pieces

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? WeTone.success : WeTone.neutral,
        ),
        const SizedBox(height: 12),
        WeButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
