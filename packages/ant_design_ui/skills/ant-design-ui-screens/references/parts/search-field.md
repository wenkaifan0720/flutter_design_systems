# Search field: `AntSearch`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`AntAutoComplete`](combobox.md) for one answer in a form, from a long list.
- [`showAntCommandPalette`](command-palette.md) for finding a command by its name.
- [`AntInput`](text-field.md) for an answer that is kept.

## How it is made

`AntSearch(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`; "Search" in the app's language when null.
- `AntSize? size`: The size on a desktop; when null, that of its form, or `AntSize.middle` without one.
- `bool allowClear = true`: Whether a button that deletes the text is shown when there is some.
- `bool showButton = true`: Whether it has a button at its end on a desktop.
- `bool enterButton = false`: Whether that button is in the main colour.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter or the button is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`AntSize`: `small`, `middle`, `large`

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSearch(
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
