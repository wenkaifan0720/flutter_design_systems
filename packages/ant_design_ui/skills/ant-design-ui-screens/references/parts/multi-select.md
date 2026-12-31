# Multi-select: `AntMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`AntCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`AntSelect`](select.md) for one answer.
- [`AntCheckableTag`](chips.md) for a few filters above a list.

## How it is made

`AntMultiSelect<T>(…)`

- `required List<T> values`: The values.
- `required ValueChanged<List<T>>? onChanged`: Called with the new values when a tag is added or deleted; null disables it.
- `Iterable<T> options = const []`: The options, in order.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `Duration? debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `String Function(T) displayStringForOption = _words`: The label of an option.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; all can when null.
- `T? Function(String)? onCreate`: Makes a value from the typed text; null when the text isn't good.
- `int? maxCount`: How many values it can have; null for no limit.
- `List<String> separators = const [',']`: The characters that end a tag, besides Enter.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `bool required = false`: Whether it must be filled in.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `AntStyle? popupStyle`: The style of the list, over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMultiSelect<String>(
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
