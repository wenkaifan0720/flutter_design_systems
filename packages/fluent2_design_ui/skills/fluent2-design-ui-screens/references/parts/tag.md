# Tag: `Fluent2Tag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`Fluent2Badge`](badge.md) for a number.
- [`Fluent2InteractionTag`](chips.md) for a filter people press.
- [`Fluent2MessageBar`](banner.md) for a state of the whole page.

## How it is made

`Fluent2Tag(label, …)`

- `Widget label`: The label.
- `Widget? secondary`: A second line under the label, only at `Fluent2TagSize.medium`.
- `Widget? icon`: An icon before the label.
- `String? avatar`: A person's name, to show their avatar before the label.
- `Fluent2TagAppearance appearance = Fluent2TagAppearance.filled`: How strongly it stands out.
- `Fluent2TagSize size = Fluent2TagSize.medium`: The size.
- `Fluent2TagShape shape = Fluent2TagShape.rounded`: The corners.
- `VoidCallback? onDeleted`: Called when the tag is pressed to remove it; null shows no remove mark.
- `bool enabled = true`: Whether it can be used; false shows it as disabled.
- `String? deleteLabel`: The name of the remove action for a screen reader; when null, made from the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2TagAppearance`: `filled`, `outline`, `brand`

`Fluent2TagShape`: `rounded`, `circular`

`Fluent2TagSize`: `medium`, `small`, `extraSmall`

Used with it: [`Fluent2Button`](button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Tag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
