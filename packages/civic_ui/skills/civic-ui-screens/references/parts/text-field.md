# Text field: `CivicTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`CivicSelect`](select.md) when the possible answers are known.
- [`CivicSearchField`](search-field.md) for finding something in a list.

## How it is made

`CivicTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `Widget? hint`: A widget to show while it is empty, instead of `hintText`.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `Widget? prefix`: Something in a box before the text, such as `Text('£')`.
- `Widget? suffix`: Something in a box after the text, such as `Text('kg')`.
- `Widget? suffixIcon`: A button at the end, as tall and as wide as the field is tall, such as one to search.
- `int? widthInCharacters`: The width, as a number of characters, such as 4 for a year; null fills the space.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.
- `bool isError = false`: Whether it has the colour of an error without an `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool obscureText = false`: Whether the text is hidden, for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The type of keyboard, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on the keyboard says.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard writes as capitals.
- `List<TextInputFormatter>? inputFormatters`: Change or limit the text while it is typed.
- `Iterable<String>? autofillHints`: What the device can fill in, such as an e-mail address.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The least lines it shows.
- `ValueChanged<String>? onChanged`: Called with the text while it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses the button for done on the keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses the button for done on the keyboard.

Has to be true: `maxLines == null || maxLines > 0`; `minLines == null || minLines > 0`; `widthInCharacters == null || widthInCharacters > 0`; `(prefix == null && suffix == null && suffixIcon == null) || maxLines == 1`.

Used with it: [`CivicButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicTextField(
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
import 'package:civic_ui/civic_ui.dart';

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
        CivicTextField(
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
import 'package:civic_ui/civic_ui.dart';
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
              child: CivicTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : CivicButton.secondary(
            expand: false,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
