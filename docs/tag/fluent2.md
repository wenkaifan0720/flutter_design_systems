# Tag in Fluent

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/fluent2.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md) for a state of the whole page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Label a draft

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Tag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The label.
- `secondary`: A second line under the label, only at `Fluent2TagSize.medium`.
- `icon`: An icon before the label.
- `avatar`: A person's name, to show their avatar before the label.
- `appearance`: How strongly it stands out.
- `size`: The size.
- `shape`: The corners.
- `onDeleted`: Called when the tag is pressed to remove it; null shows no remove mark.
- `enabled`: Whether it can be used; false shows it as disabled.
- `deleteLabel`: The name of the remove action for a screen reader; when null, made from the label.
- `style`: Its style, over `Fluent2ThemeData.tagTheme`.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [Fluent2Tag](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Tag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
