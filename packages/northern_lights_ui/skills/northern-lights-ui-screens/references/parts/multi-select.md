# Multi-select: `AuroraTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`AuroraCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`AuroraSelect`](select.md) for one answer.
- [`AuroraChip`](chips.md) for a few filters above a list.

## How it is made

`AuroraTagInput<T>(…)`

- `required List<T> values`: The values.
- `required ValueChanged<List<T>> onChanged`: Called with the new values when a tag is added or removed.
- `Iterable<T> options = const []`: The options that typing finds.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for what is typed, such as on a server, in place of `options`.
- `Duration? debounceDuration`: How long to wait after the last letter before `search` is called; null calls it at every letter.
- `String Function(T) displayStringForOption = _words`: The text of a value.
- `T? Function(String)? onCreate`: Makes a value from what was typed, or returns null if it can't be one.
- `int? maxTags`: The greatest number of tags; null for no limit.
- `List<String> separators = const [',']`: The characters that end a tag, besides Enter.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `AuroraStyle? tagStyle`: The style of the tags, over `AuroraThemeData.chipStyle`: the background and the text.
- `AuroraStyle? menuStyle`: The style of the list, over `AuroraThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraTagInput<String>(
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
