# Search field: `LacquerSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`LacquerCombobox`](combobox.md) for one answer in a form, from a long list.
- [`LacquerCommandPalette`](command-palette.md) for finding a command by its name.
- [`LacquerTextField`](text-field.md) for an answer that is kept.

## How it is made

`LacquerSearchField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty; "Search" in the app's language when null.
- `ValueChanged<String>? onChanged`: Called when the text changes, also with an empty text when it is cleared.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; `hintText` when null.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSearchField(hintText: 'Search titles', onChanged: filter),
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
