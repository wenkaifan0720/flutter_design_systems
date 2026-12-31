# Search field: `Fluent2SearchBox`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`Fluent2Combobox`](combobox.md) for one answer in a form, from a long list.
- [`Fluent2TextField`](text-field.md) for an answer that is kept.

## How it is made

`Fluent2SearchBox(…)`

- `String? value`: The text.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user submits it with the keyboard.
- `VoidCallback? onClear`: Called when the clear button is pressed, after `onChanged` with an empty text.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty; "Search" in the app's language when null.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `String? semanticLabel`: The name for a screen reader; the hint when null.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2SearchBox(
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
