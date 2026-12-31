# Text field: `ExpressiveTextField`

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [`ExpressiveTextArea`](text-area.md) for an answer of several lines.
- [`ExpressiveSelect`](select.md) when the possible answers are known.
- [`ExpressiveSearchField`](search-field.md) for finding something in a list.

## How it is made

`ExpressiveTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: Whether it is filled or has a border.
- `bool rounded = false`: Whether it has round ends.
- `bool tonal = false`: Whether it has the tonal colours.
- `String? labelText`: The label.
- `Widget? label`: A widget in place of `labelText`.
- `ExpressiveLabelPosition? labelPosition`: Where the label goes when the field has text or the focus; when null, it depends on `kind` and `tonal`.
- `bool alwaysMinimizeLabel = false`: Whether the label is always small, also while the field is empty.
- `String? hintText`: Shown while the field is empty and its label is small.
- `Widget? hint`: A widget in place of `hintText`.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `Widget? leading`: An icon at the start.
- `Widget? trailing`: An icon or a small button at the end.
- `Widget? prefix`: A text before the input, such as "$".
- `Widget? suffix`: A text after the input, such as "kg".
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`, which comes first when both are given.
- `int? maxLength`: The most characters.
- `bool obscureText = false`: Whether the text is hidden, as a password is.
- `bool revealable = true`: Whether a hidden text has a button to show it.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The button for done on an on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capital.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules that change the text while it is typed.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `GestureTapCallback? onTap`: Called when the field is pressed.
- `String? semanticLabel`: The name for a screen reader; when null, `labelText` or else `hintText`.
- `Widget Function(Widget)? decorate`: Wraps only the input, to give a screen reader your own name for it.
- `TextStyle? textStyle`: The style of the text.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns the error text, or null when the text is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself; when null, only with the `Form`.

## Its pieces

`ExpressiveLabelPosition`: `inside`, `cutout`

`ExpressiveTextFieldKind`: `filled`, `outlined`

Used with it: [`ExpressiveTextButton`](buttons.md).

## Name a draft

Type a title, then edit or erase it. The heading below changes with it, and is Untitled while the field is empty.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTextField(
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
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTextField(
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
import 'package:material_expressive_ui/material_expressive_ui.dart';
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
              child: ExpressiveTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : ExpressiveTextButton(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}
```
