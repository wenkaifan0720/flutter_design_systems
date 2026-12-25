# Tag in Keycap

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/keycap.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/keycap.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/keycap.md) for a state of the whole page.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Label a draft

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? KeycapTone.success : null,
        ),
        const SizedBox(height: 12),
        KeycapButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const KeycapApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its word.
- `tone`: Its colour; the muted colour when null.
- `icon`: An icon before the word.
- `style`: Overrides, over KeycapThemeData.tagStyle: RawStyle.foregroundColor its colour, RawStyle.backgroundColor its background.

API: [KeycapTag](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
