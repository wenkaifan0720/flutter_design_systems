# Password field in Art Deco

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/lacquer.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md) for anything that need not be hidden.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Check your typing

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerPasswordField(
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
  const LacquerApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: Its text; the field makes its own when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `onChanged`: Called as the password changes.
- `onSubmitted`: Called on the keyboard's action key.
- `validator`: In a `RawForm`: what is wrong with the password, or null.
- `onSaved`: In a `RawForm`: called with the password when the form saves.
- `enabled`: Whether it takes input.
- `autofillHints`: What autofill may offer: a password by default; give `AutofillHints.newPassword` where one is made.
- `hideOnBlur`: Whether a shown password hides again when the focus leaves it.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerPasswordField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
