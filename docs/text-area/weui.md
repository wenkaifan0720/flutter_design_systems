# Text area in WeUI

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/weui.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/weui.md) for code to read or copy.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Write a note

```dart
import 'package:we_design_ui/we_design_ui.dart';

class WriteNote extends StatefulWidget {
  const WriteNote({super.key});
  @override
  State<WriteNote> createState() => _WriteNoteState();
}

class _WriteNoteState extends State<WriteNote> {
  int lines = 0;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `minLines`: The least lines it shows.
- `maxLines`: The most lines it shows before it scrolls; null grows with the text.
- `labelText`: The label.
- `onChanged`: Called with the text when it changes.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `maxLength`: The most characters; null for no limit.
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
- `suggestion`: A whole text that starts with what the user typed.
- `contextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` checks the text without being asked.
- `required`: Whether it must be filled in.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
