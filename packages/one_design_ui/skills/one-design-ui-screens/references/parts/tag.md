# Tag: `OneTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`OneBadge`](badge.md) for a number.
- [`OneChip`](chips.md) for a filter people press.
- [`OneBanner`](banner.md) for a state of the whole page.

## How it is made

`OneTag(…)`

- `required Widget label`: The label.
- `Widget? icon`: What is before the label, such as an icon.
- `OneTone tone = OneTone.neutral`: What it means; it decides the colour.

## Its pieces

`OneTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`OneButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? OneTone.success : OneTone.neutral,
        ),
        const SizedBox(height: 12),
        OneButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
