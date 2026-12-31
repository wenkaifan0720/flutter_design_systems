# Tag: `GlassTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`GlassBadge`](badge.md) for a number.
- [`GlassChip`](chips.md) for a filter people press.
- [`GlassBanner`](banner.md) for a state of the whole page.

## How it is made

`GlassTag(…)`

- `required Widget label`: The label, usually a `Text` with no colour of its own.
- `VoidCallback? onDeleted`: Called after a tap on its cross, or Enter, Space, Delete or Backspace while the cross has the keyboard; it has no cross when null.
- `String? deleteLabel`: What a screen reader calls the cross; the word of the app's language when null.
- `bool enabled = true`: Whether it can be used: at half its strength when not, and its cross takes no press.
- `Color? color`: The colour of its tint; the page's accent (`GlassScope.accentOf`) when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The cross's focus node.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`GlassButton`](icon-button.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassTag(
          label: Text(published ? 'Published' : 'Draft'),
          color: published ? const Color(0xFF34C759) : const Color(0xFF8E8E93),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
```
