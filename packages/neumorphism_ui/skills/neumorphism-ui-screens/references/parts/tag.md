# Tag: `NeumorphicTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`NeumorphicBadge`](badge.md) for a number.
- [`NeumorphicChip`](chips.md) for a filter people press.
- [`NeumorphicBanner`](banner.md) for a state of the whole page.

## How it is made

`NeumorphicTag(…)`

- `required Widget label`: The text, usually a `Text`.

Used with it: [`NeumorphicButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTag(label: Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        NeumorphicButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
