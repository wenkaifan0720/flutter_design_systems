# Text field: `ComicTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ComicTextArea`](text-area.md) for an answer of several lines.
- [`ComicSelect`](select.md) when the possible answers are known.
- [`ComicSearchField`](search-field.md) for finding something in a list.

## How it is made

`ComicTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `String? initialValue`: The text at first, when there is no `controller`.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `Widget? trailing`: Content after the main words.
- `Widget? leading`: Content before the main words.
- `int maxLines = 1`: The most lines it shows before it scrolls.
- `int? minLines`: The least lines it shows; `maxLines` when null.
- `String? prefixText`: A text before the user's text, such as a currency.
- `TextInputType? keyboardType`: The on-screen keyboard to show.
- `TextDirection? textDirection`: The direction of the text; the app's when null.
- `bool onPaper = false`: Whether its background is the colour of paper, in light mode.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The button for done on an on-screen keyboard.
- `Iterable<String>? autofillHints`: What the browser or the phone can fill in, such as `AutofillHints.email`.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool password = false`: A password editor with a reveal control, initially hidden.
- `(String, String)? revealLabels`: The names for a screen reader of the button that shows the password and of the one that hides it; in the app's language when null.
- `VoidCallback? onEditingComplete`: Called on Enter in place of leaving the field.
- `Widget Function(Widget)? decorate`: Wraps the text input, to give a screen reader your own name and hint with a `Semantics`; the field's own are then left out.
- `Widget Function(Widget)? failureLine`: Wraps the error text, to change how a screen reader reads it.
- `bool showLabel = true`: Whether the label is shown.
- `bool required = false`: Whether it must be filled in.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm` or a `Form`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` checks the text by itself; as the form says when null.

Has to be true: `maxLines > 0`; `minLines == null || (minLines > 0 && minLines <= maxLines)`.

Used with it: [`ComicButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextField(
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
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextField(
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
import 'package:comic_ui/comic_ui.dart';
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
              child: ComicTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ComicButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
