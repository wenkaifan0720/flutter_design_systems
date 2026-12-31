# Search field: `NeumorphicSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`NeumorphicCombobox`](combobox.md) for one answer in a form, from a long list.
- [`NeumorphicCommand`](command-palette.md) for finding a command by its name.
- [`NeumorphicTextField`](text-field.md) for an answer that is kept.

## How it is made

`NeumorphicSearchField(…)`

- `required String hintText`: Shown while it is empty.
- `String? labelText`: The label above it.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Called as the text changes, also when it is cleared.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `String? clearLabel`: The name of the button that clears it, for a screen reader; null uses a text in the user's language.
- `VoidCallback? onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `String? errorText`: The error text under it.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `TextInputType? keyboardType`: The keyboard to show.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSearchField(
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
