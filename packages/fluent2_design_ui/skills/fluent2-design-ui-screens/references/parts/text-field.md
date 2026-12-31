# Text field: `Fluent2TextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`Fluent2TextArea`](text-area.md) for an answer of several lines.
- [`Fluent2Select`](select.md) when the possible answers are known.
- [`Fluent2SearchBox`](search-field.md) for finding something in a list.

## How it is made

`Fluent2TextField(…)`

- `String? semanticLabel`: The name for a screen reader; when null, the label of the form field around it, or the hint.
- `String? value`: The text.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user submits it with the keyboard.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `Widget? prefixIcon`: An icon at the start.
- `Widget? suffixIcon`: An icon at the end.
- `Widget? trailing`: A small button at the end.
- `bool password = false`: Whether the text is hidden, with a button to show it.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `TextInputType? keyboardType`: The keyboard to show; the normal one when null.
- `TextInputAction? textInputAction`: The action of the keyboard's enter key; the platform's choice when null.
- `List<TextInputFormatter>? inputFormatters`: Limits or changes what is typed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the text is hidden.
- `String? validationMessage`: An error text below the field, which also makes the border red.
- `Widget? validation`: Shown instead of `validationMessage`.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md), [`Fluent2FormField`](form-field.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Draft title',
          child: Fluent2TextField(
            onChanged: (value) => setState(() => title = value.trim()),
          ),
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Reply',
          child: Fluent2TextField(
            hintText: 'Type T, S or C',
            suggestion: suggestion,
            onChanged: (value) => setState(() => text = value),
          ),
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
              child: Fluent2FormField(
                labelText: 'Project name',
                child: Fluent2TextField(
                  controller: words,
                  autofocus: true,
                  onSubmitted: (_) => close(save: true),
                ),
              ),
            ),
          )
        : Fluent2Button(
            appearance: Fluent2ButtonAppearance.subtle,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
