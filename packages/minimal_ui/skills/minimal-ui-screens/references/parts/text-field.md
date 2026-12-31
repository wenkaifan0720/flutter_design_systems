# Text field: `MinimalTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`MinimalTextArea`](text-area.md) for an answer of several lines.
- [`MinimalSelect`](select.md) when the possible answers are known.
- [`MinimalSearchField`](search-field.md) for finding something in a list.

## How it is made

`MinimalTextField(…)`

- `String? labelText`: The label above it.
- `Widget? label`: Custom label content.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Custom hint content.
- `String? errorText`: The error text under it; the border turns red.
- `Widget? error`: Custom error content; the border turns red.
- `Widget? icon`: An icon at the start.
- `TextEditingController? controller`: The text; null creates a controller.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `int maxLines = 1`: The most lines it grows to; then it scrolls.
- `int? minLines`: The fewest lines it shows; `maxLines` when null.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `bool bare = false`: Whether it is only text, without a border, a label, an icon or an error.
- `TextStyle? textStyle`: The text style of a `bare` field; `MinimalThemeData.bodyLarge` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `bool autocorrect = true`: Whether the keyboard corrects spelling; never for an `obscureText` field.
- `bool? enableSuggestions`: Whether the keyboard suggests words and learns them.
- `String? helperText`: The help text under it.
- `Widget? helper`: Custom helper content.
- `bool clearable = false`: Whether it has a clear button while it holds text.
- `ValueChanged<bool>? onFocusChange`: Called when it gains or loses the focus.
- `bool mono = false`: Whether the text is in Geist Mono, for a number, an id or a time.
- `Widget? suffix`: Something at the end, such as a unit.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action button is pressed, before `onSubmitted`.
- `Widget? trailing`: A control at the end, such as a small `MinimalIconButton` that shows the password.
- `bool invalid = false`: Whether the border is red without an error text, for an app that shows the error elsewhere.
- `bool required = false`: Whether it has to be filled in: it shows an asterisk after the label.
- `Widget Function(Widget)? fieldBuilder`: Wraps the text input, to give a screen reader your own name or hint for it with a `Semantics`.
- `String? suggestion`: How the text could go on: the whole text, from its first letter.

Has to be true: `maxLines >= 1`; `minLines == null || minLines >= 1`; `minLines == null || minLines <= maxLines`; `!obscureText || maxLines == 1`; `!bare || (labelText == null && label == null && errorText == null && error == null && icon == null && trailing == null && !invalid)`; `textStyle == null || bare`.

Used with it: [`MinimalButton`](button.md), [`MinimalButtonVariant`](button.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextField(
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
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextField(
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
import 'package:minimal_ui/minimal_ui.dart';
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
              child: MinimalTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : MinimalButton(
            variant: MinimalButtonVariant.ghost,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
