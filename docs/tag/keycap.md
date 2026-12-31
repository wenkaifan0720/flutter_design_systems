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

- `label`: The text, usually a `Text`.
- `tone`: What it means, which decides the colour of its text; null uses the usual text colour.
- `icon`: An icon before the text; null shows one only for a warning.
- `style`: The style; it overrides `KeycapThemeData.tagStyle`.

API: [KeycapTag](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
