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

- `controller`: Its text; the field makes its own when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it; the seal sits at its end.
- `semanticLabel`: Its name to a screen reader, when there is no `labelText`.
- `enabled`: Whether it takes input.
- `readOnly`: Whether its text can be read and copied but not changed.
- `obscureText`: Whether its text is hidden (a password).
- `autofocus`: Requests focus when the control first appears.
- `keyboardType`: The keyboard it asks for.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: How the keyboard capitalises.
- `autofillHints`: What autofill may put in it.
- `inputFormatters`: What its input passes through.
- `onChanged`: Called as its text change.
- `onSubmitted`: Called on the keyboard's action key.
- `onEditingComplete`: Called when editing ends.
- `validator`: In a `RawForm`: what is wrong with its text, or null.
- `onSaved`: In a `RawForm`: called with its text when the form saves.
- `autovalidateMode`: In a `RawForm`: when it checks itself.
- `maxLines`: Its most lines; null grows without end.
- `minLines`: Its fewest lines.
- `leading`: An icon at its start.
- `trailing`: An icon or a button at its end.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerTextField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
