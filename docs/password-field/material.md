# Password field in Material (Flutter)

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/material.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material.md) for anything that need not be hidden.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Check your typing

```dart
import 'package:material_ui/material_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});
  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;
  bool hidden = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          obscureText: hidden,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Sample password',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: hidden ? 'Show password' : 'Hide password',
              icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => hidden = !hidden),
            ),
          ),
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: CheckSecret())),
  ),
);
```

## Parameters

- `obscureText`: Hides the characters; toggle it to reveal them.
- `obscuringCharacter`: The character drawn for each hidden one.
- `enableSuggestions`: Whether the keyboard may suggest words; off for secrets.
- `autocorrect`: Whether the keyboard may correct words; off for secrets.
- `decoration`: The label and border; its suffixIcon holds the reveal button.

API: [TextField](https://pub.dev/documentation/material_ui/latest/material_ui/TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
