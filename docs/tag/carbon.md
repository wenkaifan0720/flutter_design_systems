# Tag in IBM Carbon

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/carbon.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/carbon.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/carbon.md) for a state of the whole page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Label a draft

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its label, usually a `Text`, on one line.
- `tone`: What it means, which gives it its colour when there is no `type`.
- `type`: Its colour; null uses the one of `tone`.
- `size`: Its size.
- `icon`: An icon before the label.
- `onClose`: Called by its close button; null for a tag without one.
- `closeSemanticLabel`: What a screen reader calls the close button, before the label: "Dismiss Design". "Dismiss" is translated by itself; a word of your own isn't.
- `enabled`: Whether it is enabled.
- `semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `style`: Its style, over `CarbonThemeData.tagStyle`.

API: [CarbonTag](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
