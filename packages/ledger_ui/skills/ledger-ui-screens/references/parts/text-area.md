# Text area: `LedgerTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`LedgerTextField`](text-field.md) for an answer of a few words.
- [`LedgerMentions`](mentions.md) when the text should name people, dates or files.
- [`LedgerCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`LedgerTextArea(…)`

- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `int minLines = 4`: The least number of lines.
- `int? maxLines = 8`: The number of lines it grows to before it scrolls; null for no limit.
- `int? maxLength`: The most characters it takes; it then shows how many are left.
- `bool isRequired = false`: Whether something must be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `FormFieldValidator<String>? validator`: Checks the text in a form and returns an error text, or null when it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.

Has to be true: `minLines > 0`; `maxLines == null || maxLines >= minLines`; `maxLength == null || maxLength > 0`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerTextArea(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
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
```
