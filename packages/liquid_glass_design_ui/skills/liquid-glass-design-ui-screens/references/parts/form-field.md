# Form field: `GlassTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`GlassCheckbox`](checkbox-group.md) for several boxes under one question.
- [`GlassTooltip`](tooltip.md) for a hint about a button.

## How it is made

`GlassTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
- `GlassTextFieldStyle? fieldStyle`: A soft grey capsule, a white box with a hairline, a capsule of glass, or no box.
- `bool enabled = true`: Whether it can be used; it is faint when not.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden, as a password's.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard begins words.
- `List<TextInputFormatter>? inputFormatters`: Run on every change.
- `Iterable<String> autofillHints = const []`: What the platform's autofill may put in it.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null to grow with its text.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `ValueChanged<String>? onChanged`: Called on every change of its text.
- `ValueChanged<String>? onSubmitted`: Called by the keyboard's action key.
- `VoidCallback? onEditingComplete`: Called when editing is done, before `onSubmitted`.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? leading`: Comes before the text, such as a small icon.
- `Widget? trailing`: Comes after the text, such as a button that clears it.
- `TextAlign textAlign = TextAlign.start`: Where the words and the hint lie across the field: at its end for a number, as Apple's are.
- `String? suggestion`: How the text could read: all of it, with what is typed so far.
- `String? errorText`: What is wrong with the words, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

Used with it: [`GlassList`](app-and-page.md), [`GlassListSection`](section-header.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});

  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SizedBox(
      height: 170,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Project name'),
            footer: Text(
              tooShort
                  ? 'Use at least two letters.'
                  : 'For example, Field notes.',
              style: tooShort
                  ? const TextStyle(color: Color(0xFFFF3B30))
                  : null,
            ),
            children: [
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'Project name',
                hintText: 'Name',
                onChanged: (value) =>
                    setState(() => tooShort = value.trim().length == 1),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
