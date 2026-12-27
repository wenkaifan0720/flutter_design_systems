# Multi-select in Backlit

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/backlit.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/backlit.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/backlit.md) for a few filters above a list.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Tag a draft

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitTagInput<String>(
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
  const BacklitApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The tags.
- `onChanged`: Called with the new list of tags.
- `options`: Suggestions, filtered by what is typed.
- `displayStringForOption`: How a tag reads.
- `onCreate`: Turns typed words into a tag; null takes only `options`.
- `maxTags`: The most tags it holds.
- `separators`: Typed characters that end a tag.
- `controller`: The entry's text, when the caller holds it.
- `focusNode`: The entry's focus.
- `labelText`: The words over it.
- `hintText`: Shown while the entry is empty.
- `helperText`: Help under it.
- `errorText`: An error under it.
- `enabled`: Whether it takes tags.
- `required`: Whether it has to be filled in.

API: [BacklitTagInput](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
