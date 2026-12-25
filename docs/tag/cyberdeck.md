# Tag in Cyberdeck

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/cyberdeck.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/cyberdeck.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/cyberdeck.md) for a state of the whole page.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Label a draft

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CyberdeckTagTone.success : CyberdeckTagTone.neutral,
        ),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its word.
- `tone`: What it says.
- `style`: Overrides, over `CyberdeckThemeData.tagStyle`.

API: [CyberdeckTag](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
