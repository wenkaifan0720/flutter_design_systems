# Search field: `CarbonSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`CarbonCombobox`](combobox.md) for one answer in a form, from a long list.
- [`CarbonCommandPalette`](command-palette.md) for finding a command by its name.
- [`CarbonTextField`](text-field.md) for an answer that is kept.

## How it is made

`CarbonSearchField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? semanticLabel`: The name for a screen reader; "Search" when this and `labelText` are null.
- `ValueChanged<String>? onChanged`: Called with the new text; an empty one when it is cleared.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSearchField(hintText: 'Search titles', onChanged: filter),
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
