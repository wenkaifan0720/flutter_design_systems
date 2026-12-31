# Text area in Sketch

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/sketch.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/sketch.md) for code to read or copy.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Write a note

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchTextField(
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
  const SketchApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `controller`: The text; null creates a controller.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `leading`: A widget before the text, such as an icon.
- `trailing`: A widget after the text, such as an icon or a unit.
- `onChanged`: Called as the text changes.
- `onSubmitted`: Called with the text when it is submitted.
- `validator`: Checks the text in a `RawForm`.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` runs by itself.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The action button of the on-screen keyboard.
- `textCapitalization`: Which letters the on-screen keyboard makes capitals.
- `obscureText`: Whether the text is hidden, such as a password.
- `autofillHints`: What autofill can offer.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether it takes the focus when it first appears.
- `maxLines`: The most lines it grows to; null sets no limit.
- `minLines`: The fewest lines it shows.
- `style`: The style; it overrides `SketchThemeData.textFieldStyle`.

API: [SketchTextField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
