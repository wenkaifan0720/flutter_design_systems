# Tag in Ant Design

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/ant.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/ant.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/ant.md) for a state of the whole page.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Label a draft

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

void main() => runApp(
  const AntApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `child`: The word.
- `status`: What it says about something, where it has no `hue`.
- `hue`: Its colour.
- `variant`: How it is coloured.
- `icon`: An icon before the word.
- `onClose`: Takes it away: a cross at its end when given.
- `closeLabel`: What a screen reader calls the cross; the reader's word for removing it when null.

API: [AntTag](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
