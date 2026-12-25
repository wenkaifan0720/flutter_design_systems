# Tag in Liquid Glass

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/liquid_glass.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/liquid_glass.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/liquid_glass.md) for a state of the whole page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Label a draft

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

void main() => runApp(
  const GlassApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its words, usually a `Text` with no colour of its own.
- `color`: The colour of its tint; the page's accent (`GlassScope.accentOf`) when null.
- `onDeleted`: Called after a tap on its cross, or Enter, Space, Delete or Backspace while the cross has the keyboard; it has no cross when null.
- `deleteLabel`: What a screen reader calls the cross.
- `enabled`: Whether it can be used: at half its strength when not, and its cross takes no press.

API: [GlassTag](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
