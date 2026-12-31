# Text area in Cyberpunk

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/cyberdeck.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/cyberdeck.md) for code to read or copy.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Write a note

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTextField(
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

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `leading`: What is at the start, such as an icon.
- `trailing`: What is at the end, such as an icon or a unit.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called on Enter.
- `onEditingComplete`: Called when somebody has finished typing.
- `validator`: Returns an error for a text in a `RawForm`, or null if it is right.
- `onSaved`: Called with the text when the `RawForm` is saved.
- `autovalidateMode`: When the `validator` runs; null runs it only when the form is sent.
- `keyboardType`: The kind of keyboard.
- `textInputAction`: The keyboard's action button.
- `textCapitalization`: When the keyboard writes capitals.
- `obscureText`: Whether the text is hidden, as for a password.
- `autofillHints`: What the system can fill in.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether it can only be read and selected.
- `autofocus`: Whether it takes the focus when it first appears.
- `maxLines`: How many lines it can grow to; null for no limit.
- `minLines`: How many lines it has at least.
- `style`: Its style, over `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckTextField](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
