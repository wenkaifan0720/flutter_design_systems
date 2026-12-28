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
- `maxLines`: The most lines it shows; null grows with the text.
- `labelText`: Its name, before the text.
- `onChanged`: Called with the text at each change.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `maxLength`: The most characters it takes.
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
- `suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the same letters goes on with it. On a phone a small button beside it takes it. Null: none.
- `contextMenuBuilder`: The menu over a selection.
- `validator`: Says what is wrong with the text, or null, in a `Form`.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` runs by itself.
- `required`: Whether it has to be filled in.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
