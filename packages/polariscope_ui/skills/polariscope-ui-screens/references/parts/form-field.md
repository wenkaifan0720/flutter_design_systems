# Form field: `PolariscopeTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`PolariscopeCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`PolariscopeTooltip`](tooltip.md) for a hint about a button.

## How it is made

`PolariscopeTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The kind of keyboard to show, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says and does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard, before `onSubmitted`.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String> autofillHints = const <String>[]`: What autofill can fill in.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: Something after the text, such as a button to clear it or a unit.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PolariscopeTextSelectionMenu.editable`: Builds the menu for selected text; null for none.
- `String? semanticLabel`: The name for a screen reader, when there is no `label`.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      child: PolariscopeTextField(
        label: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
