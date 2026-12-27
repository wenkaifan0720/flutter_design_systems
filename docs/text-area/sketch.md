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

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: The field's focus node.
- `labelText`: The label above the field.
- `hintText`: The hint shown while the field is empty.
- `helperText`: Help under the field.
- `errorText`: What is wrong, under the field.
- `semanticLabel`: The field's name for a screen reader, when there is no `labelText`.
- `leading`: An icon at the field's start (a search field's).
- `trailing`: An icon or a short word at the field's end.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called when the reader submits.
- `validator`: Checks the text in a `RawForm`; the error it returns shows under the field.
- `onSaved`: Called with the text when the form saves.
- `autovalidateMode`: When the `validator` runs by itself.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: How the keyboard capitalises.
- `obscureText`: Whether the text is hidden (a password).
- `autofillHints`: What autofill may offer.
- `inputFormatters`: Rules for what may be entered.
- `enabled`: Whether the field is on.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether the field takes focus when it first appears.
- `maxLines`: The most lines the field grows to; null for no limit.
- `minLines`: The fewest lines it shows.
- `style`: Overrides, over `SketchThemeData.textFieldStyle`: `RawStyle.backgroundColor` the background inside, `RawStyle.sideColor` the line, `RawStyle.foregroundColor` the text, `RawStyle.textStyle` their style, `RawStyle.minimumSize` its height, `RawStyle.corners` each corner's step (one per corner).

API: [SketchTextField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
