# Form field in WeUI

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/weui.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/weui.md) for a hint about a button.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Name a project

With an error the words turn red, and a line under them says what to do.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      child: WeTextField(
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
  const WeApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `labelText`: Its name, before the text.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `onChanged`: Called with the text at each change.
- `required`: Whether it has to be filled in.
- `validator`: Says what is wrong with the text, or null, in a `Form`.
- `controller`: Its text; its own when null.
- `hintText`: What stands in it while it is empty.
- `leading`: An icon before the text.
- `trailing`: An icon or a small button after it; in a field for several lines a `WeFieldButton` stands on the last.
- `prefixText`: Words before the text that are not part of it, such as a currency.
- `suffixText`: Words after the text that are not part of it, such as a unit.
- `onSubmitted`: Called with the text when the reader is done with it.
- `onEditingComplete`: Called as `onSubmitted`, in place of moving the focus on.
- `keyboardType`: The keyboard a phone shows.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: What the keyboard capitalises.
- `obscureText`: Whether the text is hidden, as a password's.
- `autofillHints`: What the platform can fill in.
- `inputFormatters`: What may be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether it can be read and copied but not changed.
- `maxLines`: The most lines it shows; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters it takes.
- `suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the same letters goes on with it. On a phone a small button beside it takes it. Null: none.
- `contextMenuBuilder`: The menu over a selection.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` runs by itself.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
