# Text field: `FrostedTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`FrostedTextArea`](text-area.md) for an answer of several lines.
- [`FrostedSelect`](select.md) when the possible answers are known.
- [`FrostedSearchField`](search-field.md) for finding something in a list.

## How it is made

`FrostedTextField(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? value`: The text, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text at Enter, and then the field loses the focus.
- `VoidCallback? onEditingComplete`: Called at Enter instead of `onSubmitted`, for a field that keeps the focus, as to add one thing after another.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `Widget? leading`: An icon or a word before the text.
- `Widget? trailing`: A control after the text.
- `TextInputType? keyboardType`: The type of the on-screen keyboard.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `String? errorText`: The error message below the field, instead of `helperText`; the border has its colour too.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool obscureText = false`: Whether the text is hidden, as for a passcode.
- `Iterable<String>? autofillHints`: What the platform can fill in, as `AutofillHints.email`.
- `List<TextInputFormatter>? inputFormatters`: Change or refuse what is typed.
- `int? maxLength`: The greatest number of characters.
- `int? minLines`: The smallest number of lines; null for one.
- `int? maxLines = 1`: The greatest number of lines, before it scrolls; 1 is a single line, and null has no limit.
- `String? suggestion`: The whole text with a suggestion for how it goes on, which is grey after the cursor; null for none.
- `TextDirection? textDirection`: The direction of the text; null uses that of the page.

Has to be true: `labelText != null || label != null`.

Used with it: [`FrostedButton`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedTextField(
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
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedTextField(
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
import 'package:frosted_ui/frosted_ui.dart';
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
              child: FrostedTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : FrostedButton.quiet(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
