# Password field in Backlit

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/backlit.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/backlit.md) for anything that need not be hidden.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Check your typing

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The text; the field keeps its own when null.
- `focusNode`: Its focus node.
- `labelText`: Its name, above it.
- `hintText`: What shows while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, under it; puts it in error.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called on the keyboard's action.
- `enabled`: Whether it takes input.
- `autofocus`: Whether it takes focus when it appears.
- `hideOnBlur`: Whether a shown password hides when focus leaves the field.
- `textInputAction`: The keyboard's action key.
- `autofillHints`: What autofill may put in it (`AutofillHints.newPassword` for a new one).
- `required`: Whether it has to be filled in.
- `semanticLabel`: What a screen reader calls it; `labelText` when null.

API: [BacklitPasswordField](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
