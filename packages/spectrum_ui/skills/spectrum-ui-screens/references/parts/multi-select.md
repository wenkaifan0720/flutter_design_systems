# Multi-select: `SpectrumTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`SpectrumCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`SpectrumPicker`](select.md) for one answer.
- [`SpectrumTag`](chips.md) for a few filters above a list.

## How it is made

`SpectrumTagInput<T>(…)`

- `required List<T> values`: The values.
- `required ValueChanged<List<T>> onChanged`: Called with all the values when a tag is added or removed.
- `Iterable<T> options = const []`: The options that are suggested while the user types.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `Duration? debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `String Function(T) displayStringForOption`: The label of a value, which is also what the typed text is compared with.
- `T? Function(String)? onCreate`: Makes a value from the typed text; null when the text isn't good.
- `int? maxTags`: The most tags; null for any number.
- `List<String> separators = const [',']`: The characters that end a tag, besides Enter.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `SpectrumStyle? tagStyle`: The style of the tags, over `SpectrumThemeData.tagStyle`.
- `SpectrumStyle? menuStyle`: The style of the list, over `SpectrumThemeData.menuStyle`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTagInput<String>(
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
