# Search field: `MinimalSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`MinimalCombobox`](combobox.md) for one answer in a form, from a long list.
- [`MinimalCommand`](command-palette.md) for finding a command by its name.
- [`MinimalTextField`](text-field.md) for an answer that is kept.

## How it is made

`MinimalSearchField(…)`

- `String? hintText`: Shown while it is empty; `MinimalLocalizations.search` when null.
- `MinimalSearchPresentation presentation = MinimalSearchPresentation.inline`: Whether it stands in the page or over it.
- `TextEditingController? controller`: The text; null creates a controller.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed, before `onSubmitted`; the field keeps the focus.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool showCancel = false`: Whether a cancel button shows while the field has the focus.
- `bool clearable = false`: Whether it has a clear button while it holds text.
- `VoidCallback? onCancel`: Called by the cancel button, after the text is cleared.
- `ValueChanged<bool>? onFocusChange`: Called when it gains or loses the focus.
- `List<String> scopes = const <String>[]`: What can be searched, such as `All`, `Open` and `Done`.
- `int scopeIndex = 0`: The index of the selected scope.
- `ValueChanged<int>? onScopeChanged`: Called with the index of the scope pressed; null disables them.
- `String? shortcut`: The keyboard shortcut for the search, shown in the empty field: `/` or `⌘ K`.

## Its pieces

`MinimalSearchPresentation`: `inline`, `toolbar`

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MinimalSearchField(
          clearable: true,
          hintText: 'Search titles',
          onChanged: filter,
        ),
        const SizedBox(height: 12),
        Text(
          matches.isEmpty ? 'No matching titles' : matches.join('\n'),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```
