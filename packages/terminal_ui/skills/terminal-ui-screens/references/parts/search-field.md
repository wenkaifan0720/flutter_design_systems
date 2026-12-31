# Search field: `TermTextField`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`TermCombobox`](combobox.md) for one answer in a form, from a long list.
- [`TermCommandPalette`](command-palette.md) for finding a command by its name.

## How it is made

`TermTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label, in the top of the frame.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `Widget? prompt`: What is before the text, such as a "$" or an icon.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called when Enter is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool autocorrect = true`: Whether the device corrects the spelling.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `TextDirection? textDirection`: The direction of the text; null takes the app's.
- `int lines = 1`: The number of lines.
- `int? maxLines`: The number of lines it grows to before it scrolls; null keeps it at `lines`.
- `String? prefixText`: A fixed text before what is typed, such as "https://".
- `String? suffixText`: A fixed text after what is typed, such as "MB".
- `Widget? suffix`: A button at the end, such as one to clear the text.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `bool framed = true`: Whether it draws its frame.

`TermTextField.inline(…)`: A field on one line, with the label before it. Also takes `int? labelCols`. Without `lines`, `maxLines`, `framed`.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTextField(
          prompt: Text('/'),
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
