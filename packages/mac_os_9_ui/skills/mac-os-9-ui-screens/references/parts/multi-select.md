# Multi-select: `MacOs9TagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`MacOs9CheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`MacOs9Select`](select.md) for one answer.
- [`MacOs9Chip`](chips.md) for a few filters above a list.

## How it is made

`MacOs9TagInput<T>(…)`

- `required List<T> values`: The values that are chosen.
- `required ValueChanged<List<T>> onChanged`: Called with the values after each change.
- `Iterable<T> options = const []`: What can be chosen.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for a text, perhaps on a server, instead of `options`.
- `Duration? debounceDuration`: How long the typing must rest before `search` is called.
- `String Function(T) displayStringForOption`: The text for a value.
- `T? Function(String)? onCreate`: Makes a value of a text that isn't among the options.
- `int? maxTags`: The most values that can be chosen; null for any number.
- `List<String> separators = const [',']`: What ends a value while the user types or pastes, besides Return.
- `TextEditingController? controller`: The text that is being typed; null lets the field keep it.
- `FocusNode? focusNode`: The focus node of the field.
- `String? labelText`: The label above the field.
- `String? hintText`: What the field shows when nothing is chosen.
- `String? helperText`: What helps to choose, in small letters under the field.
- `String? errorText`: What is wrong with the values, in red under the field.
- `bool enabled = true`: Whether the field can be used.
- `MacOs9Style? tagStyle`: The style of the tags, over `MacOs9ThemeData.tagStyle`.
- `MacOs9Style? menuStyle`: The style of the list, over `MacOs9ThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9TagInput<String>(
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
```
