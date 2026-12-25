# Text area: `FrostedTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`FrostedTextField`](text-field.md) for an answer of a few words.

## How it is made

`FrostedTextArea(…)`

- `String? labelText`: Name that stays with the note.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) is the name a screen reader hears.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `TextEditingController? controller`: The text's controller, when the page keeps one.
- `FocusNode? focusNode`: The field's focus, when the page keeps one.
- `String? hintText`: The text in the empty well.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in the empty field in its place.
- `String? helperText`: One line of help under the well.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the help's type and text colour; `helperText` (or a `Text`'s words) is what a screen reader hears.
- `String? errorText`: What is wrong with the text, in place of `helperText`.
- `Widget? error`: `errorText` as a widget of the app's own, drawn in its place in the over text colour; the field is wrong while either is given, and `errorText` (or a `Text`'s words) is what a screen reader hears.
- `bool enabled = true`: Whether it takes text.
- `bool autofocus = false`: Whether it takes focus when it first shows.
- `int? maxLength`: The longest the text may grow, in characters.
- `int minLines = 3`: Height of the empty editing area, in lines.
- `int maxLines = 8`: Maximum visible lines before the text scrolls.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedTextArea(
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
