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

- `label`: Its text, in `label-01` on one line (a `Text` takes it).
- `tone`: What it says about its thing, when no `type` is given.
- `type`: Carbon's colour; null: from `tone`.
- `size`: Carbon's size.
- `icon`: A 16 icon before the label (Carbon's `renderIcon`).
- `onClose`: Called by the close key; null: no close key.
- `closeSemanticLabel`: The close key's name to a screen reader.
- `enabled`: Whether it is on; off, it is `layer` with `text-disabled`.
- `semanticLabel`: Its name to a screen reader; null: `label`'s text.
- `style`: Overrides, over `CarbonThemeData.tagStyle`: its background (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its icon (`RawStyle.iconColor`, `RawStyle.iconSize`), the padding inside (`RawStyle.padding`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonTag](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
