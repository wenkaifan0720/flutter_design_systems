# Password field in WeUI

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/weui.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md) for anything that need not be hidden.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Check your typing

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WePasswordField(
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
  const WeApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `onChanged`: Called with the text when it changes.
- `onSubmitted`: Called with the text when Enter is pressed.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.
- `hideOnBlur`: Whether the password is hidden again when the field loses the focus.
- `textInputAction`: What the button for done on an on-screen keyboard says.
- `autofillHints`: What a password manager can fill in.
- `required`: Whether it must be filled in.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [WePasswordField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WePasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
