# Multi-select in HyperOS

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hyper.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hyper.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/hyper.md) for a few filters above a list.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Tag a draft

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HyperTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The chosen tags.
- `onChanged`: Called with the new list of tags.
- `options`: The suggestions. Typing filters them.
- `displayStringForOption`: The text of a tag.
- `onCreate`: Makes a tag from the typed text. Without it only `options` can be chosen.
- `maxTags`: The largest number of tags.
- `separators`: Characters that finish a tag when typed, such as a comma.
- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field, which gets a red outline.
- `enabled`: Whether the field can be used.
- `style`: The levers for this field: `corners` is how round it is. `tagStyle` is for the chosen tags and `menuStyle` for the list that opens.

API: [HyperTagInput](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
