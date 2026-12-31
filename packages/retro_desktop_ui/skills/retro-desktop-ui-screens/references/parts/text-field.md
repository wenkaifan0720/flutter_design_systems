# Text field: `RetroDesktopTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`RetroDesktopTextArea`](text-area.md) for an answer of several lines.
- [`RetroDesktopSelect`](select.md) when the possible answers are known.
- [`RetroDesktopSearchField`](search-field.md) for finding something in a list.

## How it is made

`RetroDesktopTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `String? initialValue`: The first text, for a field without a `controller`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `Widget? leading`: What is before the text, usually an icon.
- `Widget? trailing`: What is after the text, such as a small button or a `RetroDesktopKbd`.
- `int lines = 1`: The number of lines.
- `int? maxLines`: The number of lines it grows to before it scrolls; null keeps it at `lines`.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `TextInputType? keyboardType`: The kind of keyboard.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText` and before that of the `validator`.
- `Widget? error`: A widget in place of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool obscureText = false`: Whether the text is hidden.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed, before `onSubmitted`.
- `FormFieldValidator<String>? validator`: Checks the text in a form and returns an error text, or null when it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.

Has to be true: `lines >= 1`; `maxLines == null || maxLines >= lines`; `!obscureText || maxLines == null || maxLines == 1`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextField(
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
    ),
  );
}
```

## Take a suggestion

Type T, S or C. The rest of a sentence shows dimmed after the caret: Tab takes all of it, Alt or Ctrl with the arrow key takes a word, and Escape hides it. By touch, press the small button beside the words.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextField(
            labelText: 'Reply',
            hintText: 'Type T, S or C',
            suggestion: suggestion,
            onChanged: (value) => setState(() => text = value),
          ),
          const SizedBox(height: 12),
          Text(text.isEmpty ? 'No reply yet' : text),
        ],
      ),
    ),
  );
}
```

## Edit in place

Choose the project name and it turns into a field. Enter or leaving the field saves, and Escape puts the old name back. The field and the button are ordinary ones; the example shows how to swap them.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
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
    child: RetroDesktopSurface(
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
                child: RetroDesktopTextField(
                  labelText: 'Project name',
                  controller: words,
                  autofocus: true,
                  onSubmitted: (_) => close(save: true),
                ),
              ),
            )
          : RetroDesktopButton.text(
              Text(name, semanticsLabel: 'Rename $name'),
              autofocus: edited,
              onPressed: edit,
            ),
    ),
  );
}
```
