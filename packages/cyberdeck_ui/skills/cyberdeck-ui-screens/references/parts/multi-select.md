# Multi-select: `CyberdeckTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`CyberdeckCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`CyberdeckSelect`](select.md) for one answer.
- [`CyberdeckChip`](chips.md) for a few filters above a list.

## How it is made

`CyberdeckTagInput<T>(…)`

- `required List<T> values`: The chosen values.
- `required ValueChanged<List<T>> onChanged`: Called with the values when one is added or removed.
- `Iterable<T> options = const []`: The options it suggests.
- `String Function(T) displayStringForOption = RawAutocomplete.defaultStringForOption`: The text of a value.
- `T? Function(String)? onCreate`: Makes a new value from a typed text; null: only `options` can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while it is empty, in place of `hintText`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what is in a row of the list; null shows the `displayStringForOption` text.
- `CyberdeckStyle? menuStyle`: The style of its list, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTagInput<String>(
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
