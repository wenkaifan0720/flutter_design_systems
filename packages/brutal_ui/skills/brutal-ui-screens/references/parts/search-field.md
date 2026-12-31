# Search field: `BrutalSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`BrutalCombobox`](combobox.md) for one answer in a form, from a long list.
- [`BrutalCommandPalette`](command-palette.md) for finding a command by its name.
- [`BrutalTextField`](text-field.md) for an answer that is kept.

## How it is made

`BrutalSearchField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: The text in the empty field; null uses "Search" in the user's language.
- `ValueChanged<String>? onChanged`: Called on every change of the text, also when it is cleared.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether the field is enabled.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`, else the text of the empty field.
- `String? clearLabel`: The name of the button that clears the field; null uses "Clear" in the user's language.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, instead of the usual action, which leaves the field.
- `Widget Function(Widget)? decorate`: Puts your own semantics around the input, instead of the name of the field (`BrutalTextField.decorate`).

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalSearchField(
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
