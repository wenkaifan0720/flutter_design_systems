# Search field: `PixelSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`PixelCombobox`](combobox.md) for one answer in a form, from a long list.
- [`PixelCommandPalette`](command-palette.md) for finding a command by its name.
- [`PixelTextField`](text-field.md) for an answer that is kept.

## How it is made

`PixelSearchField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? semanticLabel`: The name for a screen reader; "Search" when this and `labelText` are null.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelSearchField(
          semanticLabel: 'Find a title',
          hintText: 'Search titles',
          onChanged: filter,
        ),
        const PixelGapY(6),
        PixelText(
          matches.isEmpty ? 'No matching titles' : matches.join('\n'),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```
