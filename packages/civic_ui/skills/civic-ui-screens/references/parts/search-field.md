# Search field: `CivicSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`CivicCombobox`](combobox.md) for one answer in a form, from a long list.
- [`showCivicCommandPalette`](command-palette.md) for finding a command by its name.
- [`CivicTextField`](text-field.md) for an answer that is kept.

## How it is made

`CivicSearchField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label; "Search" in the app's language when null.
- `String? helperText`: The help text under the label.
- `String? hintText`: Shown while it is empty.
- `String? buttonLabel`: The name of the button for a screen reader; "Search" in the app's language when null.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `ValueChanged<String>? onChanged`: Called with the text while it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text to search for; null disables the button.
- `CivicStyle? buttonStyle`: The style of the button, over `CivicThemeData.searchButtonStyle`.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicSearchField(
          labelText: 'Find a title',
          onSubmitted: filter,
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
