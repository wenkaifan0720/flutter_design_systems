# Password field in Windows 95

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/windows_95.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/windows_95.md) for anything that need not be hidden.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Check your typing

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95PasswordField(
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
  const Win95App(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The text; null lets the field keep it.
- `labelText`: The label above the field.
- `hintText`: What the empty field shows.
- `helperText`: What helps to fill in the field, in small letters under it.
- `errorText`: What is wrong with the password, in red under the field.
- `semanticLabel`: The name for screen readers, if there is no `labelText`.
- `onChanged`: Called with the text after each change.
- `onSubmitted`: Called with the text when the user presses Return.
- `textInputAction`: The key for Return on a keyboard on the screen.
- `autofillHints`: What a password manager fills in here.
- `enabled`: Whether the field can be used.
- `hideOnBlur`: Whether the password is hidden again when the field loses the focus.

API: [Win95PasswordField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95PasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
