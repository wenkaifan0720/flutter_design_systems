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

- `labelText`: The label.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `onChanged`: Called with the text when it changes.
- `required`: Whether it must be filled in.
- `validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `controller`: The controller of the text; null creates one.
- `hintText`: Shown while it is empty.
- `leading`: An icon before the text.
- `trailing`: An icon or a `WeFieldButton` after the text.
- `prefixText`: A text before the user's text, such as a currency.
- `suffixText`: A text after the user's text, such as a unit.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `textInputAction`: What the button for done on an on-screen keyboard says.
- `textCapitalization`: Which letters the on-screen keyboard writes as capitals.
- `obscureText`: Whether the text is hidden, for a password.
- `autofillHints`: What the device can fill in, such as an e-mail address.
- `inputFormatters`: Change or limit the text while it is typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can only be read and copied.
- `maxLines`: The most lines it shows before it scrolls; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `suggestion`: A whole text that starts with what the user typed.
- `contextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` checks the text without being asked.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error stand at the reading start and wrap.
