# Tag in Comic

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/comic.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/comic.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/comic.md) for a state of the whole page.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Label a draft

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The word printed by this label.
- `tone`: The semantic or surface tone of this component.
- `icon`: The optional icon beside the label.
- `iconEnd`: The icon after the word, for an arrow that says where a press goes.

API: [ComicTag](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
