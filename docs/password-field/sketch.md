# Password field in Sketch

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/sketch.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md) for anything that need not be hidden.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Check your typing

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchPasswordField(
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
  const SketchApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called when the text is submitted.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null if there is no error.
- `enabled`: Whether it can be used.
- `autofillHints`: What autofill can put in.

API: [SketchPasswordField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
