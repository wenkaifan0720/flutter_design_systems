# Search field: `ExpressiveSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ExpressiveCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ExpressiveTextField`](text-field.md) for an answer that is kept.

## How it is made

`ExpressiveSearchField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty; "Search" when null.
- `Widget? leading`: An icon at the start; a magnifying glass when null.
- `List<Widget> trailing = const <Widget>[]`: Icon buttons at the end.
- `bool clearable = true`: Whether it has a button that clears the text.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for search on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `VoidCallback? onCancel`: Called by a back button at the start, after the text is cleared.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSearchField(hintText: 'Search titles', onChanged: filter),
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
