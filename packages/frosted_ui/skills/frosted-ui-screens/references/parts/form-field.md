# Form field: `FrostedTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`FrostedCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`FrostedTooltip`](tooltip.md) for a hint about a button.

## How it is made

`FrostedTextField(…)`

- `String? labelText`: Visible name for the entry.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Validates the project name as it is edited.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard's done key is pressed; the field then lets the focus go.
- `VoidCallback? onEditingComplete`: Takes the keyboard's done key in place of `onSubmitted`, for a field that keeps the focus after Enter (an "add another" field): the focus stays where it is.
- `TextEditingController? controller`: The text's controller, when the page keeps one.
- `FocusNode? focusNode`: The field's focus, when the page keeps one.
- `String? hintText`: What the empty well says (What are you saving for?).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `Widget? leading`: A glyph or word before the text, drawn in the tertiary text colour.
- `Widget? trailing`: A control after the text.
- `TextInputType? keyboardType`: Which keyboard it raises.
- `TextInputAction? textInputAction`: The keyboard's done key.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool enabled = true`: Whether the field takes text; a disabled field stands at half strength and takes no focus.
- `bool obscureText = false`: Whether the text is hidden as it is typed (a passcode).
- `Iterable<String>? autofillHints`: What the platform's autofill may offer (`AutofillHints.email`,...).
- `List<TextInputFormatter>? inputFormatters`: What the text is held to as it is typed.
- `int? maxLength`: The longest the text may grow, in characters.
- `int? minLines`: The fewest lines the well stands for; null for one.
- `int? maxLines = 1`: The most lines the well grows to before it scrolls; 1 is a single line, null grows without end (`FrostedTextArea` sets several).
- `TextDirection? textDirection`: The direction the text is typed in; null follows the page.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});
  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: FrostedTextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
