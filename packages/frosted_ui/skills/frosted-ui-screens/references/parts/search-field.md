# Search field: `FrostedSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`FrostedCombobox`](combobox.md) for one answer in a form, from a long list.
- [`FrostedCommand`](command-palette.md) for finding a command by its name.
- [`FrostedTextField`](text-field.md) for an answer that is kept.

## How it is made

`FrostedSearchField(…)`

- `String? hintText`: Prompt shown before a query is entered.
- `String? value`: The query, when the page owns it.
- `ValueChanged<String>? onChanged`: Filters the titles as the query changes.
- `ValueChanged<String>? onSubmitted`: Called with the query when the keyboard's search key is pressed.
- `TextEditingController? controller`: The query's controller, when the page keeps one.
- `FocusNode? focusNode`: The field's focus, when the page keeps one.
- `String? labelText`: The field's spoken name; null speaks `hintText`.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `VoidCallback? onClear`: Where the clear goes instead of emptying the field: the page's own way back to the plain list.
- `String? clearLabel`: What a screen reader calls the clear; null says `RawWidgetsLocalizations.clearButtonTooltip` ("Clear").
- `Key? clearKey`: The walkthrough key set on the clear's hit target.

## Find a title

Type “field” to find two titles, then “travel” to find one. Delete the query to see all three again.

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
