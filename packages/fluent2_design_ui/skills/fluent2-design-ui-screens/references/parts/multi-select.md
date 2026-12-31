# Multi-select: `Fluent2MultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`Fluent2CheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`Fluent2Select`](select.md) for one answer.
- [`Fluent2InteractionTag`](chips.md) for a few filters above a list.

## How it is made

`Fluent2MultiSelect<T>(…)`

- `required List<Fluent2Option<T>> options`: The options, in order.
- `required List<T> selected`: The values of the chosen options, in the order they were chosen.
- `required ValueChanged<List<T>>? onChanged`: Called with the new values; null disables the field.
- `String? semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `String? hintText`: Shown while nothing is chosen; "Add people" in the app's language when null.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2MultiSelectSize size = Fluent2MultiSelectSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FutureOr<Iterable<Fluent2Option<T>>> Function(String)? search`: Finds the options for the typed text, instead of filtering `options`.
- `Duration? debounceDuration`: How long to wait after the last key before `search` runs; null runs it on every change.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2MultiSelectSize`: `medium`, `large`

`Fluent2Option<T>(value, label, …)`: An option of a `Fluent2Select` or a `Fluent2Combobox`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end.
- `bool enabled = true`: Whether it can be selected.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2MultiSelect<String>(
          semanticLabel: 'Labels',
          options: const [
            Fluent2Option('Work', 'Work'),
            Fluent2Option('Home', 'Home'),
            Fluent2Option('Travel', 'Travel'),
          ],
          selected: labels,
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
