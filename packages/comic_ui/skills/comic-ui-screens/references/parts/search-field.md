# Search field: `ComicSearchField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`ComicCombobox`](combobox.md) for one answer in a form, from a long list.
- [`ComicCommand`](command-palette.md) for finding a command by its name.
- [`ComicTextField`](text-field.md) for an answer that is kept.

## How it is made

`ComicSearchField(…)`

- `required String hintText`: Shown while it is empty.
- `TextEditingController? controller`: The text; null creates a controller.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for search on an on-screen keyboard.
- `String? clearLabel`: The clear button's name for a screen reader; one in the app's language when null.
- `String? name`: The name for a screen reader, when `hintText` doesn't say enough.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, before `onSubmitted`.
- `Widget Function(Widget)? decorate`: Puts a widget of yours around the text input.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSearchField(
          name: 'Find a title',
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
