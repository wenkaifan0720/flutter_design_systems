# Text area in Mac OS 9

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/mac_os_9.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/mac_os_9.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/mac_os_9.md) for code to read or copy.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Write a note

With more than one of `maxLines` the field takes lines.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9TextField(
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
  const MacOs9App(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty, such as "Find a task".
- `helperText`: What helps to fill in the field, in small letters under it.
- `errorText`: What is wrong with the text, in red under the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: Something before the text, such as an icon.
- `trailing`: Something after the text, such as a small button.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when the user presses Return, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `keyboardType`: The kind of keyboard to show, such as one for numbers.
- `textInputAction`: What the button for done on an on-screen keyboard says and does.
- `textCapitalization`: How text is capitalised while typing.
- `textAlign`: How the text is aligned.
- `obscureText`: Whether the text is hidden.
- `autofillHints`: What autofill can fill in.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `maxLines`: The most lines it grows to; null for no limit.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `suggestion`: How the text could go on, in pale letters after the typed ones, such as `See you on Monday` for `See`: the whole text, as the field shows it only while it begins with what is typed.

API: [MacOs9TextField](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
