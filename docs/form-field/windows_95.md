# Form field in Windows 95

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/windows_95.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/windows_95.md) for a hint about a button.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Name a project

`Win95Field` gives the same label, help and error to a control of your own.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      child: Win95TextField(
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
  const Win95App(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty, such as "Find a task".
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: A picture inside its edge, before the text, such as a `Win95Icon`.
- `trailing`: A picture or a button inside its edge, at the end.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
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
- `suggestion`: How the text could go on, in grey after the typed letters, such as `See you on Monday` for `See`: the whole text, as the field shows it only while it begins with what is typed.
- `contextMenuBuilder`: Builds its menu, for a right click or for selected text; null for none.

API: [Win95TextField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error are at the reading start and wrap.
