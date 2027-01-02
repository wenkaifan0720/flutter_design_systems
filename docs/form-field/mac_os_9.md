# Form field in Mac OS 9

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/mac_os_9.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/mac_os_9.md) for a hint about a button.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Name a project

`MacOs9Field` gives the same label, help and error to a control of your own.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});
  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: MacOs9TextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty, such as "Find a task".
- `helperText`: What helps to fill in the field, in small letters under it.
- `errorText`: What is wrong with the text, in red under the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: Something before the text, such as an icon.
- `trailing`: Something after the text, such as a small button.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when the user presses Return, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `keyboardType`: The kind of keyboard to show, such as one for numbers.
- `textInputAction`: What the button for done on an on-screen keyboard says and does.
- `textCapitalization`: How text is capitalised while typing.
- `textAlign`: How the text is aligned.
- `obscureText`: Whether the text is hidden.
- `autofillHints`: What autofill can fill in.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `maxLines`: The most lines it grows to; null for no limit.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `suggestion`: How the text could go on, in pale letters after the typed ones, such as `See you on Monday` for `See`: the whole text, as the field shows it only while it begins with what is typed.

API: [MacOs9TextField](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error are at the reading start and wrap.
