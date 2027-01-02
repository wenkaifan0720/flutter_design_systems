# Tag: `Win95Tag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`Win95Badge`](badge.md) for a number.
- [`Win95Chip`](chips.md) for a filter people press.
- [`Win95Banner`](banner.md) for a state of the whole page.

## How it is made

`Win95Tag(…)`

- `Win95Tone tone = Win95Tone.neutral`: What it is about; a neutral one has no square.
- `Widget? icon`: An icon instead of the square, 16 pixels wide and high.
- `required Widget child`: The word, usually a `Text`.

## Its pieces

`Win95Tone`: `neutral`, `info`, `positive`, `caution`, `critical`

Used with it: [`Win95Button`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95Tag(
          tone: published ? Win95Tone.positive : Win95Tone.neutral,
          child: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        Win95Button(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
