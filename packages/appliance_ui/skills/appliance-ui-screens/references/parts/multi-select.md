# Multi-select: `ApplianceTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ApplianceCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ApplianceSelect`](select.md) for one answer.
- [`ApplianceChip`](chips.md) for a few filters above a list.

## How it is made

`ApplianceTagInput<T>(…)`

- `required List<T> values`: The chosen options, in order.
- `required ValueChanged<List<T>>? onChanged`: Called with the options after a change; null disables it.
- `List<T> options = const []`: The options to choose from.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of a filter over `options`.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `T? Function(String)? onCreate`: Makes an option from a text that isn't one of `options`; null allows only those.
- `String Function(T)? displayStringForOption`: The text of an option; null uses its `toString`.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the field has an error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String? deleteLabel`: The name of the button that removes an option, for a screen reader; null says "Remove" in the user's language.
- `int? maxTags`: The largest number of options; null has no limit.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTagInput<String>(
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
