# Form field in Art Deco

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/lacquer.md) for a hint about a button.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Name a project

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerTextField(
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
  const LacquerApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `obscureText`: Whether the text is hidden, as for a password.
- `autofocus`: Whether it takes the focus when it first appears.
- `keyboardType`: The on-screen keyboard to show.
- `textInputAction`: The button for done on an on-screen keyboard.
- `textCapitalization`: Which letters the on-screen keyboard makes capitals.
- `autofillHints`: What autofill can put in.
- `inputFormatters`: Rules for what can be typed.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` checks the text by itself, in a form.
- `maxLines`: The most lines before it scrolls; null has no limit.
- `minLines`: The least number of lines it is high.
- `leading`: Something at the start, such as an icon.
- `trailing`: Something at the end, such as an icon or a button.
- `style`: Its style, over `LacquerThemeData.textFieldStyle`.

API: [LacquerTextField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
