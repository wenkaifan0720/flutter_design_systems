# Tag: `ApplianceTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`ApplianceBadge`](badge.md) for a number.
- [`ApplianceChip`](chips.md) for a filter people press.
- [`ApplianceBanner`](banner.md) for a state of the whole page.

## How it is made

`ApplianceTag(label, …)`

- `Widget label`: The label: a `Text`, shown in capitals, or any widget.
- `ApplianceTagTone tone = ApplianceTagTone.neutral`: What it says, which sets its light.

## Its pieces

`ApplianceTagTone`: `neutral`, `signal`, `ready`, `danger`

Used with it: [`ApplianceButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ApplianceTagTone.ready : ApplianceTagTone.neutral,
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}
```
