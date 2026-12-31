# Password field: `Fluent2TextField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

## How it is made

With the constructors and parameters on the page [Text field](text-field.md): it is the same component.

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
