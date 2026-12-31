# Search field: `FrostedSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`FrostedCombobox`](combobox.md) for one answer in a form, from a long list.
- [`FrostedCommand`](command-palette.md) for finding a command by its name.
- [`FrostedTextField`](text-field.md) for an answer that is kept.

## How it is made

`FrostedSearchField(…)`

- `String? hintText`: The hint in the empty field; null uses `RawWidgetsLocalizations.searchFieldLabel`, "Search".
- `String? value`: The text, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text at the search key of the keyboard.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? labelText`: Its name for a screen reader; null uses `hintText`.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `VoidCallback? onClear`: Called by the clear button instead of emptying the field, as to leave the search.
- `String? clearLabel`: The name of the clear button for a screen reader; null uses `RawWidgetsLocalizations.clearButtonTooltip`, "Clear".
- `Key? clearKey`: The key of the clear button.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedSearchField(
          labelText: 'Find a title',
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
