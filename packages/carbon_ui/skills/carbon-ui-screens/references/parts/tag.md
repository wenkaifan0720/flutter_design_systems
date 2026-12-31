# Tag: `CarbonTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`CarbonBadge`](badge.md) for a number.
- [`CarbonChip`](chips.md) for a filter people press.
- [`CarbonBanner`](banner.md) for a state of the whole page.

## How it is made

`CarbonTag(…)`

- `required Widget label`: Its label, usually a `Text`, on one line.
- `CarbonTone tone = CarbonTone.neutral`: What it means, which gives it its colour when there is no `type`.
- `CarbonTagType? type`: Its colour; null uses the one of `tone`.
- `CarbonTagSize size = CarbonTagSize.md`: Its size.
- `IconData? icon`: An icon before the label.
- `VoidCallback? onClose`: Called by its close button; null for a tag without one.
- `String closeSemanticLabel = 'Dismiss'`: What a screen reader calls the close button, before the label: "Dismiss Design". "Dismiss" is translated by itself; a word of your own isn't.
- `bool enabled = true`: Whether it is enabled.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Its pieces

`CarbonTagSize`: `sm`, `md`, `lg`

`CarbonTagType`: `red`, `magenta`, `purple`, `blue`, `cyan`, `teal`, `green`, `gray`, `coolGray`, `warmGray`, `highContrast`, `outline`

`CarbonTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`CarbonButton`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CarbonTone.success : CarbonTone.neutral,
        ),
        const SizedBox(height: 12),
        CarbonButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
