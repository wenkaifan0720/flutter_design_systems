# Text field: `FrostedTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`FrostedTextArea`](text-area.md) for an answer of several lines.
- [`FrostedSelect`](select.md) when the possible answers are known.
- [`FrostedSearchField`](search-field.md) for finding something in a list.

## How it is made

`FrostedTextField(…)`

- `String? labelText`: Visible name of the editable field.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Updates the draft heading after each edit.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's done key is pressed; the field then lets the focus go.
- `VoidCallback? onEditingComplete`: Takes the keyboard's done key in place of `onSubmitted`, for a field that keeps the focus after Enter (an "add another" field): the focus stays where it is.
- `TextEditingController? controller`: The text's controller, when the page keeps one.
- `FocusNode? focusNode`: The field's focus, when the page keeps one.
- `String? hintText`: What the empty well says (What are you saving for?).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `Widget? leading`: A glyph or word before the text, drawn in the tertiary text colour.
- `Widget? trailing`: A control after the text.
- `TextInputType? keyboardType`: Which keyboard it raises.
- `TextInputAction? textInputAction`: The keyboard's done key.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `String? errorText`: What is wrong with the text: drawn under the well in the over text colour, in place of `helperText`, with the well's edge in the same text colour.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool enabled = true`: Whether the field takes text; a disabled field stands at half strength and takes no focus.
- `bool obscureText = false`: Whether the text is hidden as it is typed (a passcode).
- `Iterable<String>? autofillHints`: What the platform's autofill may offer (`AutofillHints.email`,...).
- `List<TextInputFormatter>? inputFormatters`: What the text is held to as it is typed.
- `int? maxLength`: The longest the text may grow, in characters.
- `int? minLines`: The fewest lines the well stands for; null for one.
- `int? maxLines = 1`: The most lines the well grows to before it scrolls; 1 is a single line, null grows without end (`FrostedTextArea` sets several).
- `TextDirection? textDirection`: The direction the text is typed in; null follows the page.

## Name a draft

Type a title, then edit or erase it. The draft heading below follows your changes and returns to Untitled when the field is empty.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class NameDraft extends StatefulWidget {
  const NameDraft({super.key});

  @override
  State<NameDraft> createState() => _NameDraftState();
}

class _NameDraftState extends State<NameDraft> {
  String title = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FrostedTextField(
          labelText: 'Draft title',
          onChanged: (value) => setState(() => title = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(
          title.isEmpty ? 'Untitled' : title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```
