# Tag in WeUI

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/weui.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/weui.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/weui.md) for a state of the whole page.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Label a draft

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? WeTone.success : WeTone.neutral,
        ),
        const SizedBox(height: 12),
        WeButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its words.
- `tone`: What it says about its words, and its colour.
- `icon`: What stands before them.

API: [WeTag](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
