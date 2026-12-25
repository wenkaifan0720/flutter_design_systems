# Multi-select: `FrostedMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`FrostedCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`FrostedSelect`](select.md) for one answer.
- [`FrostedChip`](chips.md) for a few filters above a list.

## How it is made

`FrostedMultiSelect<T>(…)`

- `String? labelText`: Names the collection of selected tags.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `required List<T> values`: Labels already on the draft.
- `required ValueChanged<List<T>> onChanged`: Receives the updated collection after an addition or removal.
- `Iterable<T> options = const []`: Labels available to attach.
- `FutureOr<Iterable<T>> Function(String)? search`
- `Duration? debounceDuration`
- `bool Function(T)? isOptionEnabled`
- `String Function(T) displayStringForOption = _plain`: A value's words.
- `T? Function(String)? onCreate`: Turns typed text into a value of its own; null takes only `options`.
- `int? maxTags`: The most values it takes.
- `String? hintText`: The placeholder, while nothing is typed.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `FocusNode? focusNode`: The field's focus.
- `double maxListHeight = 300`: The tallest the list stands before it scrolls.
- `bool autofocus = false`

## Tag a draft

Add Home or Travel to the draft, then remove a label and read the updated list below.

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
