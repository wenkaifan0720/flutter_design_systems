# Tag in Backlit

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/backlit.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/backlit.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/backlit.md) for a state of the whole page.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Label a draft

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? BacklitTone.success : BacklitTone.neutral,
        ),
        const SizedBox(height: 12),
        BacklitButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The tag's words.
- `tone`: What it tells: neutral by default, or success, warning or danger, in its words.
- `icon`: An icon before the words.
- `active`: Whether what it speaks of is going on: it glows.

API: [BacklitTag](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
