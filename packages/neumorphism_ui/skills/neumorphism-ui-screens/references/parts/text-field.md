# Text field: `NeumorphicTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`NeumorphicTextArea`](text-area.md) for an answer of several lines.
- [`NeumorphicSelect`](select.md) when the possible answers are known.
- [`NeumorphicSearchField`](search-field.md) for finding something in a list.

## How it is made

`NeumorphicTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `String? initialValue`: The first text, for a field without a `controller`.
- `Widget? label`: A widget in place of `labelText`.
- `String? labelText`: The label above it.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? hintText`: Shown while it is empty.
- `Widget? helper`: A widget in place of `helperText`.
- `String? helperText`: The help text under it.
- `Widget? error`: A widget in place of `errorText`.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when it is submitted.
- `VoidCallback? onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `Widget? leading`: A widget before the text, such as an icon.
- `Widget? trailing`: A widget after the text, such as an icon or a unit.
- `int maxLines = 1`: The most lines it shows.
- `int? minLines`: The lines it shows while it is empty; it grows to `maxLines` as the user types.
- `String? suggestion`: The whole text that the user is probably typing, or null.
- `Widget? counter`: A widget in place of `counterText`.
- `String? counterText`: A text at the end below the field, such as "12 of 100".
- `double? minHeight`: The smallest height of a field with one line; null uses 48.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, such as a password.
- `int? maxLength`: The most characters it takes; null sets no limit.
- `(String, String)? revealLabels`: The names of the button that shows and hides a password, for a screen reader; null uses texts in the user's language.

Has to be true: `maxLines > 0`; `minLines == null || minLines > 0 && minLines <= maxLines`; `!obscureText || maxLines == 1`.

Used with it: [`NeumorphicButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextField(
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
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextField(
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
import 'package:neumorphism_ui/neumorphism_ui.dart';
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
              child: NeumorphicTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : NeumorphicButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
