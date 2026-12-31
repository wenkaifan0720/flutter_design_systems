# Search field: `OneSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`OneCombobox`](combobox.md) for one answer in a form, from a long list.
- [`showOneCommandPalette`](command-palette.md) for finding a command by its name.
- [`OneTextField`](text-field.md) for an answer that is kept.

## How it is made

`OneSearchField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`; null is "Search" in the app's language.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool showCancel = false`: Whether there is a button beside it that ends the search, while it is used.
- `bool isFloating = false`: Whether it is above the bottom of a page, with a shadow.
- `Widget? trailing`: What is at its end while it is empty, such as a `OneFieldButton` for speaking.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneSearchField(
          semanticLabel: 'Find a title',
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
