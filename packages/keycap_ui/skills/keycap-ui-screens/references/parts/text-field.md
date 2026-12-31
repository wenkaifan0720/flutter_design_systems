# Text field: `KeycapTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`KeycapSelect`](select.md) when the possible answers are known.
- [`KeycapSearchField`](search-field.md) for finding something in a list.

## How it is made

`KeycapTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? suggestion`: The whole text that the user is probably typing, or null.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: A widget before the text, such as an icon.
- `Widget? trailing`: A widget after the text, such as an icon or a unit.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when it is submitted.
- `VoidCallback? onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` runs by itself; null runs it only when the form is submitted.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capitals.
- `bool obscureText = false`: Whether the text is hidden, such as a password.
- `Iterable<String>? autofillHints`: What the platform can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it shows; null has no limit.
- `int? minLines`: The number of lines while it is empty.

Used with it: [`KeycapButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTextField(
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
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTextField(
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
import 'package:keycap_ui/keycap_ui.dart';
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
              child: KeycapTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : KeycapButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
