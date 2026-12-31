# Tag: `HologramChip`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`HologramBadge`](badge.md) for a number.
- [`HologramBanner`](banner.md) for a state of the whole page.

## How it is made

With the constructors and parameters on the page [Chips](chips.md): it is the same component.

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramChip(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? HologramTone.success : null,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
