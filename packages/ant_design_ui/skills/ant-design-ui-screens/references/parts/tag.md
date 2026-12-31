# Tag: `AntTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`AntBadge`](badge.md) for a number.
- [`AntCheckableTag`](chips.md) for a filter people press.
- [`AntAlert`](banner.md) for a state of the whole page.

## How it is made

`AntTag(…)`

- `Widget? icon`: An icon before the text.
- `AntHue? hue`: The colour; null for that of the `status`.
- `AntStatus status = AntStatus.neutral`: The status, which sets the colour when there is no `hue`.
- `AntTagVariant variant = AntTagVariant.filled`: How it looks.
- `VoidCallback? onClose`: Called when its close button is pressed; null shows no button.
- `String? closeLabel`: The name of the close button for a screen reader; "Close" in the app's language when null.
- `required Widget child`: The text.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

`AntTagVariant`: `filled`, `outlined`, `solid`

Used with it: [`AntButton`](icon-button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntTag(
          status: published ? AntStatus.success : AntStatus.neutral,
          child: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
