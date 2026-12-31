# Tag in Civic

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/civic.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/civic.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/civic.md) for a state of the whole page.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Label a draft

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? CivicTone.success : CivicTone.neutral,
        ),
        const SizedBox(height: 12),
        CivicButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The label.
- `tone`: What the colour means.
- `style`: Its style, over `CivicThemeData.tagStyle`.

API: [CivicTag](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
