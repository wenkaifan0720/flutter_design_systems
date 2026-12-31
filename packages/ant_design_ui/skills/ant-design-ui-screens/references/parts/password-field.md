# Password field: `AntPassword`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`AntOtp`](one-time-code.md) for a code that is used once.
- [`AntInput`](text-field.md) for anything that need not be hidden.

## How it is made

`AntPassword(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: What is before the text, such as an icon.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says.
- `Iterable<String> autofillHints = const [AutofillHints.password]`: What a password manager can fill in.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool required = false`: Whether it must be filled in.
- `bool hideOnBlur = true`: Whether the password is hidden again when the field loses the focus.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Check your typing

Type a word, show it, then hide it again. The text below says whether something is entered.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntPassword(
          labelText: 'Sample password',
          hintText: 'Any word',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
