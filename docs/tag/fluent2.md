# Tag in Fluent 2

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/fluent2.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md) for a state of the whole page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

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

- `label`: The tag's label.
- `secondary`: A second line under the label (the medium size only).
- `icon`: An icon before the label.
- `avatar`: Places an avatar alongside the tag’s label.
- `appearance`: Selects the component’s visual treatment.
- `size`: Selects the size of the component.
- `shape`: Chooses the outline of the component.
- `onDeleted`: Runs when the reader removes the tag.
- `enabled`: False draws the disabled style (a dismissible tag goes inert).
- `deleteLabel`: Names the remove action for assistive technology.
- `style`: Overrides the component’s themed appearance for this instance.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [Fluent2Tag](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Tag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
