# Multi-select: `FrostedMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`FrostedCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`FrostedSelect`](select.md) for one answer.
- [`FrostedChip`](chips.md) for a few filters above a list.

## How it is made

`FrostedMultiSelect<T>(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `required List<T> values`: The selected values.
- `required ValueChanged<List<T>> onChanged`: Called with the values after a change.
- `Iterable<T> options = const []`: The options.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for a query, instead of filtering `options`.
- `Duration? debounceDuration`: How long to wait after the last key before `search` is called; null calls it at every change.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; null for all.
- `String Function(T) displayStringForOption`: The label of a value.
- `T? Function(String)? onCreate`: Makes a value of a typed text; null allows only `options`.
- `int? maxTags`: How many values there can be.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `String? errorText`: The error message below it, instead of `helperText`.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `double maxListHeight = 300`: The greatest height of the list, before it scrolls.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `labelText != null || label != null`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedMultiSelect<String>(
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
