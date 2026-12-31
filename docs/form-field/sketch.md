# Form field in Sketch

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/sketch.md) for a hint about a button.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Name a project

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      child: SketchTextField(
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
  const SketchApp(
    home: Center(child: NameProject()),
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
- `semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `leading`: A widget before the text, such as an icon.
- `trailing`: A widget after the text, such as an icon or a unit.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when it is submitted.
- `validator`: Checks the text in a `RawForm`.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` runs by itself.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The action button of the on-screen keyboard.
- `textCapitalization`: Which letters the on-screen keyboard makes capitals.
- `obscureText`: Whether the text is hidden, such as a password.
- `autofillHints`: What autofill can offer.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether it takes the focus when it first appears.
- `maxLines`: The most lines it grows to; null sets no limit.
- `minLines`: The fewest lines it shows.
- `style`: The style; it overrides `SketchThemeData.textFieldStyle`.

API: [SketchTextField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
