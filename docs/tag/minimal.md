# Tag in Minimal

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/minimal.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/minimal.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/minimal.md) for a state of the whole page.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Label a draft

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTag(
          Text(published ? 'Published' : 'Draft'),
          dot: published ? MinimalTone.success : MinimalTone.neutral,
        ),
        const SizedBox(height: 12),
        MinimalButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: What it says.
- `tone`: Its tint, a MinimalTone: neutral, primary, success, warning, destructive.
- `icon`: A 12 px icon before the label, in the tone's colour.
- `dot`: Sets the tone of the dot beside the label.

API: [MinimalTag](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
