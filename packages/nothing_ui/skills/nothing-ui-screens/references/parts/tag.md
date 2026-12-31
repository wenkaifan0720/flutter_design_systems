# Tag: `NothingTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`NothingBadge`](badge.md) for a number.
- [`NothingChip`](chips.md) for a filter people press.
- [`NothingBanner`](banner.md) for a state of the whole page.

## How it is made

`NothingTag(…)`

- `required Widget label`: The label.
- `Widget? icon`: What is before the label, such as an icon.
- `bool active = false`: Whether it is filled, for something that is going on now.
- `NothingTone tone = NothingTone.neutral`: What it means.

a tone has a colour of its own.

## Its pieces

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? NothingTone.success : NothingTone.neutral,
        ),
        const SizedBox(height: 12),
        NothingButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
