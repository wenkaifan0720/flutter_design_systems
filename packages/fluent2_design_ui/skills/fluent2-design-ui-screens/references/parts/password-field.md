# Password field: `Fluent2TextField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

## How it is made

`Fluent2TextField(…)`

- `String? semanticLabel`: The name for a screen reader; when null, the label of the form field around it, or the hint.
- `String? value`: The text.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user submits it with the keyboard.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `Widget? prefixIcon`: An icon at the start.
- `Widget? suffixIcon`: An icon at the end.
- `Widget? trailing`: A small button at the end.
- `bool password = false`: Whether the text is hidden, with a button to show it.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `TextInputType? keyboardType`: The keyboard to show; the normal one when null.
- `TextInputAction? textInputAction`: The action of the keyboard's enter key; the platform's choice when null.
- `List<TextInputFormatter>? inputFormatters`: Limits or changes what is typed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the text is hidden.
- `String? validationMessage`: An error text below the field, which also makes the border red.
- `Widget? validation`: Shown instead of `validationMessage`.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2FormField`](form-field.md).

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2FormField(
          labelText: 'Sample password',
          child: Fluent2TextField(
            password: true,
            onChanged: (value) => setState(() => entered = value.isNotEmpty),
          ),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
