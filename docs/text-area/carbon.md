# Text area in IBM Carbon

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/carbon.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/carbon.md) for code to read or copy.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Write a note

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTextField(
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
  const CarbonApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: The field's focus node.
- `labelText`: The label above the field.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: The hint shown while the field is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under the field.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under the field.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `semanticLabel`: The field's name for a screen reader, when there is no `labelText`.
- `leading`: An icon at the field's start (a search field's).
- `trailing`: An icon or a short word at the field's end, 16 in; a `CarbonIconButton` sits flush at the end, as Carbon's password toggle.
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
- `maxLength`: The most characters it takes (as `TextField.maxLength`): given, the field takes no more and Carbon's counter ("12/100") sits at the end of its label row; a screen reader hears the count from the field.
- `style`: Overrides, over `CarbonThemeData.textFieldStyle`, for its state (disabled, focused, hovered, error): the background inside (`RawStyle.backgroundColor`) and its overlay (`RawStyle.overlayColor`), the line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius`, or `RawStyle.corners`, one step per corner), `RawStyle.shadows`, the text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the icons at its ends (`RawStyle.iconColor`, `RawStyle.iconSize`), the padding round the text (`RawStyle.padding`), its size (`RawStyle.minimumSize` its height), its cursor, the spring its line moves on and the layers under and over it.

API: [CarbonTextField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
