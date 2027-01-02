# Password field in Streamline

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/streamline.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/streamline.md) for anything that need not be hidden.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Check your typing

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlinePasswordField(
          label: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `focusNode`: The focus node; null creates one.
- `label`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called with Enter.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.
- `hideOnBlur`: Whether the text is hidden again when the field loses the focus.
- `textInputAction`: The action button of the keyboard.
- `autofillHints`: What a password manager may fill in.

API: [StreamlinePasswordField](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlinePasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
