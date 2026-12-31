# Search field: `ApplianceSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ApplianceCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ApplianceCommandPalette`](command-palette.md) for finding a command by its name.
- [`ApplianceTextField`](text-field.md) for an answer that is kept.

## How it is made

`ApplianceSearchField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `String? semanticLabel`: The name for a screen reader; null says "Search" in the user's language.
- `String? clearLabel`: The name of the button that clears it, for a screen reader; null says "Clear" in the user's language.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter or the search key.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSearchField(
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
