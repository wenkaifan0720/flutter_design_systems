# Password field in Mac OS 9

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/mac_os_9.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/mac_os_9.md) for anything that need not be hidden.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Check your typing

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9PasswordField(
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
  const MacOs9App(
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

API: [MacOs9PasswordField](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9PasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
