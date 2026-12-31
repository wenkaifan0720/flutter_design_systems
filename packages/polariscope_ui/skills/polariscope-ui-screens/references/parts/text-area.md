# Text area: `PolariscopeTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`PolariscopeMentions`](mentions.md) when the text should name people, dates or files.
- [`PolariscopeCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`PolariscopeTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The kind of keyboard to show, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says and does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard, before `onSubmitted`.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String> autofillHints = const <String>[]`: What autofill can fill in.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: Something after the text, such as a button to clear it or a unit.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PolariscopeTextSelectionMenu.editable`: Builds the menu for selected text; null for none.
- `String? semanticLabel`: The name for a screen reader, when there is no `label`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTextField(
          label: 'Delivery note',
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
```
