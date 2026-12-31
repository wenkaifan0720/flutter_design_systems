# Text field: `OneTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`OneSelect`](select.md) when the possible answers are known.
- [`OneSearchField`](search-field.md) for finding something in a list.

## How it is made

`OneTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: What is before the text, such as an icon.
- `Widget? trailing`: What is after the text, such as an icon or a `OneFieldButton`.
- `String? prefixText`: Text before the value that isn't part of it, such as a currency.
- `String? suffixText`: Text after the value that isn't part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard makes capitals.
- `bool obscureText = false`: Whether dots replace the characters, as in a password.
- `Iterable<String>? autofillHints`: What the device can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and copied, but not changed.
- `bool isFloating = false`: Whether it is above the bottom of a page, as in `OneScreen.foot`, in a box and not with a line.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The greatest number of lines; null grows with the text.
- `int? minLines`: The smallest number of lines.
- `TextAlign textAlign = TextAlign.start`: How the text is aligned: at the end for a number at the end of a row.
- `int? maxLength`: The greatest number of characters.
- `String? suggestion`: A suggestion for the whole text, from its first letter.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu of selected text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called without submitting the `Form`.
- `bool required = false`: Whether it has to be filled in.

Used with it: [`OneButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTextField(
          labelText: 'Draft title',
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
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTextField(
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
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:one_design_ui/one_design_ui.dart';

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
              child: OneTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : OneButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
