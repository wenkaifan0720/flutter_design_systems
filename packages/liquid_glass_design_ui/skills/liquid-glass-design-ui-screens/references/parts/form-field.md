# Form field: `GlassTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`GlassCheckbox`](checkbox-group.md) for several boxes under one question.
- [`GlassTooltip`](tooltip.md) for a hint about a button.

## How it is made

With the constructors and parameters on the page [Text field](text-field.md): it is the same component.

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
      height: 210,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Project name'),
            footer: const Text('For example, Field notes.'),
            children: [
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'Project name',
                hintText: 'Name',
                errorText: tooShort ? 'Use at least two letters.' : null,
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

## Correct a number in a row

Raise the guests to five to see the message under the row. Lower them again to clear it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CountGuests extends StatefulWidget {
  const CountGuests({super.key});

  @override
  State<CountGuests> createState() => _CountGuestsState();
}

class _CountGuestsState extends State<CountGuests> {
  double guests = 4;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SizedBox(
      height: 210,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Dinner'),
            children: [
              const GlassListRow(
                title: Text('Table'),
                additionalInfo: Text('By the window'),
              ),
              GlassListRow(
                title: const Text('Guests'),
                trailing: GlassNumberField(
                  semanticLabel: 'Guests',
                  min: 1,
                  value: guests,
                  errorText: guests > 4 ? 'This table seats four.' : null,
                  onChanged: (next) => setState(() => guests = next ?? guests),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
