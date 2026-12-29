# Multi-select in Nothing OS

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/nothing.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/nothing.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/nothing.md) for a few filters above a list.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Tag a draft

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingTagInput<String>(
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
  const NothingApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The chosen tags.
- `onChanged`: Called with the new list of tags.
- `options`: The suggestions. Typing filters them.
- `search`: Finds the suggestions for the typed text itself, for example on a server. The list says while they load, and offers "Try again" if they do not come.
- `debounceDuration`: How long typing pauses before `search` runs. By default it runs at every letter.
- `displayStringForOption`: The text of a tag.
- `onCreate`: Makes a tag from the typed text. Without it only `options` can be chosen.
- `maxTags`: The largest number of tags.
- `separators`: Characters that finish a tag when typed, such as a comma.
- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The edge turns red.
- `enabled`: Whether the field can be used.

API: [NothingTagInput](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
