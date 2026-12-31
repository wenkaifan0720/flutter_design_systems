# Search field: `LedgerSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`LedgerCombobox`](combobox.md) for one answer in a form, from a long list.
- [`LedgerCommandPalette`](command-palette.md) for finding a command by its name.
- [`LedgerTextField`](text-field.md) for an answer that is kept.

## How it is made

`LedgerSearchField(…)`

- `String? hintText`: Shown while it is empty; null says "Search" in the app's language.
- `String? semanticLabel`: The name for a screen reader; null reads the `hintText`.
- `VoidCallback? onTap`: Called when pressed.
- `TextEditingController? controller`: The text controller; null creates one.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's search button is pressed.
- `VoidCallback? onCleared`: Called when the text is cleared; null shows no button for it.
- `String? clearLabel`: The name of the clear button; null says "Clear" in the app's language.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Key? clearKey`: The key of the clear button.

Used with it: [`LedgerTextField`](form-field.md).

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';
  bool searching = false;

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
        if (searching)
          LedgerTextField(
            labelText: 'Find a title',
            autofocus: true,
            onChanged: filter,
          )
        else
          LedgerSearchField(
            hintText: 'Search titles',
            onTap: () => setState(() => searching = true),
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
