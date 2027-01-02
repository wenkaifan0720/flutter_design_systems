# Tag: `MacOs9Tag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`MacOs9Badge`](badge.md) for a number.
- [`MacOs9Chip`](chips.md) for a filter people press.
- [`MacOs9Banner`](banner.md) for a state of the whole page.

## How it is made

`MacOs9Tag(…)`

- `MacOs9Tone tone = MacOs9Tone.neutral`: What its colour says.
- `Widget? icon`: A picture before the label, 16 pixels wide and high.
- `required Widget child`: The text.

## Its pieces

`MacOs9Tone`: `neutral`, `info`, `positive`, `caution`, `critical`

Used with it: [`MacOs9Button`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Tag(
          tone: published ? MacOs9Tone.positive : MacOs9Tone.neutral,
          child: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        MacOs9Button(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
