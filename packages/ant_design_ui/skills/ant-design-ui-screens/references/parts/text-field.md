# Text field: `AntInput`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`AntSelect`](select.md) when the possible answers are known.
- [`AntSearch`](search-field.md) for finding something in a list.

## How it is made

`AntInput(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: What is before the text, such as an icon or a currency.
- `Widget? suffix`: What is after the text, such as a unit, an icon or an `AntButton`.
- `bool allowClear = false`: Whether a button that deletes the text is shown when there is some.
- `bool showCount = false`: Whether it shows the number of characters, and `maxLength` if it is set.
- `AntSize? size`: The size on a desktop; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputType? keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard writes as capitals.
- `bool obscureText = false`: Whether the text is hidden, for a password.
- `Iterable<String>? autofillHints`: What the device can fill in, such as an e-mail address.
- `List<TextInputFormatter>? inputFormatters`: Change or limit the text while it is typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null grows with the text.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: A whole text that starts with what the user typed.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` checks the text without being asked.
- `bool required = false`: Whether it must be filled in.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class NameDraft extends StatefulWidget {
  const NameDraft({super.key});
  @override
  State<NameDraft> createState() => _NameDraftState();
}

class _NameDraftState extends State<NameDraft> {
  String title = '';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntInput(
          labelText: 'Draft title',
          hintText: 'Name the draft',
          onChanged: (value) => setState(() => title = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(
          title.isEmpty ? 'Untitled' : title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```

## Take a suggestion

Type T, S or C. The rest of a sentence shows dimmed after the caret: Tab takes all of it, Alt or Ctrl with the arrow key takes a word, and Escape hides it. By touch, press the small button beside the words.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class TakeSuggestion extends StatefulWidget {
  const TakeSuggestion({super.key});
  @override
  State<TakeSuggestion> createState() => _TakeSuggestionState();
}

class _TakeSuggestionState extends State<TakeSuggestion> {
  static const phrases = [
    'Thank you for your help',
    'See you on Monday',
    'Could you send me the file?',
  ];

  String text = '';

  // The whole sentence, not only the rest of it.
  String? get suggestion => text.isEmpty
      ? null
      : phrases.where((phrase) => phrase.startsWith(text)).firstOrNull;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntInput(
          labelText: 'Reply',
          hintText: 'Type T, S or C',
          suggestion: suggestion,
          onChanged: (value) => setState(() => text = value),
        ),
        const SizedBox(height: 12),
        Text(text.isEmpty ? 'No reply yet' : text),
      ],
    ),
  );
}
```

## Edit in place

Choose the project name and it turns into a field. Enter or leaving the field saves, and Escape puts the old name back. The field and the button are ordinary ones; the example shows how to swap them.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

class EditInPlace extends StatefulWidget {
  const EditInPlace({super.key});
  @override
  State<EditInPlace> createState() => _EditInPlaceState();
}

class _EditInPlaceState extends State<EditInPlace> {
  final words = TextEditingController();
  var name = 'City birds';
  var editing = false;
  var edited = false;

  void edit() {
    words.value = TextEditingValue(
      text: name,
      selection: TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    setState(() => editing = edited = true);
  }

  void close({required bool save}) {
    if (!editing) return;
    final next = words.text.trim();
    setState(() {
      editing = false;
      if (save && next.isNotEmpty) name = next;
    });
  }

  @override
  void dispose() {
    words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: editing
        ? CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  close(save: false),
            },
            // Leaving the field saves too.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (inside) {
                if (!inside) close(save: true);
              },
              child: AntInput(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : AntButton(
            type: AntButtonType.text,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
