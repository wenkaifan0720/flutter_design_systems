# Password field in Fluent 2

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/fluent2.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/fluent2.md) for anything that need not be hidden.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Check your typing

Tab from the input to the eye button and press Space to show or hide the password.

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `semanticLabel`: Optional spoken name. The surrounding Fluent2FormField supplies the visible and spoken label here.
- `onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `password`: Conceals the value and adds a keyboard-accessible reveal button.

API: [Fluent2TextField](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
