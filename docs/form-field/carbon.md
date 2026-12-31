# Form field in IBM Carbon

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/carbon.md) for a hint about a button.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Name a project

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonTextField(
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
  const CarbonApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `hintText`: Shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: Something at the start, such as an icon.
- `trailing`: Something at the end: an icon, a short text or a `CarbonIconButton`.
- `onChanged`: Called with the new text.
- `onSubmitted`: Called when the keyboard's action button is pressed.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` runs by itself; null leaves it to the form.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The keyboard's action button.
- `textCapitalization`: How text is capitalised while typing.
- `obscureText`: Whether the text is hidden, as a password is.
- `autofillHints`: What autofill can offer.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether it takes the focus when it first appears.
- `maxLines`: The most lines it grows to before it scrolls; null for no limit.
- `minLines`: The fewest lines it shows.
- `maxLength`: The most characters it takes; the label's line then shows a count, such as "12/100".
- `style`: Its style, over `CarbonThemeData.textFieldStyle`.

API: [CarbonTextField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
