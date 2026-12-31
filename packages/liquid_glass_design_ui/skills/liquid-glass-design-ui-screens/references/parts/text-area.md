# Text area: `GlassTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`GlassMentions`](mentions.md) when the text should name people, dates or files.
- [`GlassCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`GlassTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
- `GlassTextFieldStyle? fieldStyle`: A soft grey capsule, a white box with a hairline, a capsule of glass, or no box.
- `bool enabled = true`: Whether it can be used; it is faint when not.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden, as a password's.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard begins words.
- `List<TextInputFormatter>? inputFormatters`: Run on every change.
- `Iterable<String> autofillHints = const []`: What the platform's autofill may put in it.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null to grow with its text.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `ValueChanged<String>? onChanged`: Called on every change of its text.
- `ValueChanged<String>? onSubmitted`: Called by the keyboard's action key.
- `VoidCallback? onEditingComplete`: Called when editing is done, before `onSubmitted`.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? leading`: Comes before the text, such as a small icon.
- `Widget? trailing`: Comes after the text, such as a button that clears it.
- `TextAlign textAlign = TextAlign.start`: Where the words and the hint lie across the field: at its end for a number, as Apple's are.
- `String? suggestion`: How the text could read: all of it, with what is typed so far.
- `String? errorText`: What is wrong with the words, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassTextField(
          semanticLabel: 'Delivery note',
          hintText: 'Delivery note',
          fieldStyle: GlassTextFieldStyle.bordered,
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
