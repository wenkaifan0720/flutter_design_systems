# Multi-select: `CarbonTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`CarbonCheckboxOptions`](checkbox-group.md) for a few answers that can all be in view.
- [`CarbonSelect`](select.md) for one answer.
- [`CarbonChip`](chips.md) for a few filters above a list.

## How it is made

`CarbonTagInput<T>(…)`

- `required List<T> values`: The values that are chosen.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `Iterable<T> options = const []`: The options.
- `T? Function(String)? onCreate`: Makes a value from a typed text; null allows only the `options`.
- `String Function(T) displayStringForOption`: The text of a value.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds what the list shows for an option, in place of its text.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `Duration? debounceDuration`: How long typing must pause before `search` runs; null runs it at once.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `int? maxTags`: How many tags are allowed; null for no limit.
- `FocusNode? focusNode`: The focus node; null creates one.
- `CarbonStyle? menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          displayStringForOption: (name) => name,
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
