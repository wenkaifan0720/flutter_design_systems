# Password field in Cupertino (Flutter)

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cupertino.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cupertino.md) for anything that need not be hidden.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Check your typing

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        CupertinoTextField(
          placeholder: 'Sample password',
          obscureText: hidden,
          enableSuggestions: false,
          autocorrect: false,
          suffix: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            onPressed: () => setState(() => hidden = !hidden),
            child: Icon(
              hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
              semanticLabel: hidden ? 'Show password' : 'Hide password',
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: CheckSecret())),
  ),
);
```

## Parameters

- `obscureText`: Hides the characters; toggle it to reveal them.
- `obscuringCharacter`: The character drawn for each hidden one.
- `enableSuggestions`: Whether the keyboard may suggest words; off for secrets.
- `autocorrect`: Whether the keyboard may correct words; off for secrets.
- `suffix`: A widget at the end of the field; here the reveal button.

API: [CupertinoTextField](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
